#!/usr/bin/env python3
"""Aggregate new Phase 2 smoke runs without executing transactions."""
import argparse
from collections import defaultdict
import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys

from analyze_scope_baseline import decode, load, require, summarize

ROOT = Path(__file__).resolve().parents[2]


def hash_bytes(data):
    return hashlib.sha256(data).hexdigest()


def quantity(value):
    require(not isinstance(value, bool) and isinstance(value, (str, int)), "invalid quantity")
    result = int(value, 16) if isinstance(value, str) and value.startswith("0x") else int(value)
    require(result >= 0, "negative quantity")
    return result


def latency_summary(values):
    summary = summarize(values)
    if not values:
        return summary
    ordered = sorted(values)

    def quantile(p):
        position = (len(ordered) - 1) * p
        lower = math.floor(position)
        upper = math.ceil(position)
        return ordered[lower] + (ordered[upper] - ordered[lower]) * (position - lower)

    summary.update(q1=quantile(.25), q3=quantile(.75), iqr=quantile(.75) - quantile(.25), p95=quantile(.95))
    return summary


def validate_run(directory, mode):
    directory = Path(directory)
    attempt = load(directory / "attempt.json")
    require(attempt["mode"] == mode and attempt["status"] == "STARTED_NO_RETRY", "attempt mode/status")
    require(attempt["plan"]["dataset_role"] == "PHASE2_MICROBENCH", "dataset role")
    expected = {t["key"]: t for t in attempt["plan"]["schedule"]}
    require(len(expected) == len(attempt["plan"]["schedule"]), "duplicate scheduled key")
    rows = [decode(line) for line in (directory / "observations.jsonl").read_text().splitlines()]
    seen = set()
    for row in rows:
        key = row["key"]
        require(key not in seen and key in expected, "duplicate/unknown execution key")
        seen.add(key)
        trial = expected[key]
        require(row["dataset_role"] == "PHASE2_MICROBENCH" and row["mode"] == mode, "record mode/role")
        require(row["protocolHash"] == attempt["protocolHash"], "protocol mismatch")
        require(row["phase"] == trial["phase"] and row["scenario_id"] == trial["row"]["scenario_id"]
                and row["baseline"] == trial["row"]["baseline"], "trial identity")
        receipt = row["receipt"]
        require(row["transactionHash"] == receipt["transactionHash"], "receipt identity")
        require(quantity(receipt["gasUsed"]) > 0 and row["runtime"].startswith("0x"), "gas/runtime")
        if mode == "latency":
            require(row["trace"] is None and row["executionTimeNs"] is not None, "tracing inside EL")
            ns = quantity(row["executionTimeNs"])
            require(ns > 0 and abs(ns / 1e6 - row["executionTimeMs"]) < 1e-8, "timing units")
            require(row["pollingInterval"] > 0, "missing polling interval")
        else:
            require(row["executionTimeNs"] is None and row["executionTimeMs"] is None, "profile timing cannot substitute EL")
            require(isinstance(row["trace"], dict) and row["trace"].get("structLogs"), "missing profile trace")
    complete = (directory / "complete.json").exists()
    if complete:
        completion = load(directory / "complete.json")
        require(completion["status"] == "COMPLETE_SMOKE_ONLY" and len(seen) == len(expected)
                and completion["trials"] == attempt["plan"]["measured_trials"], "incomplete completion record")
    return attempt, rows, {"complete": complete, "enrolled": len(expected), "observed": len(rows),
                            "missing": len(expected) - len(rows)}


def aggregate(profile_rows, latency_rows, analyses=()):
    profile = {r["key"]: r for r in profile_rows if r["phase"] == "MEASURED"}
    latency = {r["key"]: r for r in latency_rows if r["phase"] == "MEASURED"}
    matches = set(profile) & set(latency)
    for key in matches:
        require(profile[key]["runtime"] == latency[key]["runtime"], "profile/latency bytecode mismatch")
        require(profile[key]["receipt"]["status"] == latency[key]["receipt"]["status"], "profile/latency outcome mismatch")
    mapped = {}
    for analysis in analyses:
        key = analysis["key"]
        require(key in profile and key not in mapped, "unknown/duplicate analysis key")
        row = profile[key]
        raw = json.dumps(row["trace"]["structLogs"], separators=(",", ":"), ensure_ascii=False).encode()
        require(analysis["traceSha256"] == hash_bytes(raw), "trace analysis hash mismatch")
        require(analysis["transactionHash"] == row["transactionHash"], "trace transaction mismatch")
        require(quantity(analysis["receiptTransactionGas"]) == quantity(row["receipt"]["gasUsed"]), "analyzed receipt gas mismatch")
        price = row["receipt"].get("effectiveGasPrice")
        fee = None if price is None else quantity(price) * quantity(row["receipt"]["gasUsed"])
        require((None if analysis["totalTransactionFeeWei"] is None else quantity(analysis["totalTransactionFeeWei"])) == fee,
                "analyzed transaction fee mismatch")
        mapped[key] = analysis
    groups = defaultdict(list)
    for row in latency.values():
        groups[f"{row['scenario_id']}/{row['baseline']}/{row['receipt']['status']}"].append(row["executionTimeMs"])
    gas = defaultdict(list)
    fees = {}
    for key, row in profile.items():
        gas[f"{row['scenario_id']}/{row['baseline']}/{row['receipt']['status']}"].append(quantity(row["receipt"]["gasUsed"]))
        price = row["receipt"].get("effectiveGasPrice")
        wei = None if price is None else quantity(price) * quantity(row["receipt"]["gasUsed"])
        fees[key] = {"wei": str(wei) if wei is not None else None,
                     "ETH": f"{wei // 10**18}.{wei % 10**18:018d}" if wei is not None else None}
    # Reuse the Node predicate-set implementation rather than a second Jaccard algorithm.
    policies = [{**r["predicates"], "instanceId": f"{r['scenario_id']}/{r['baseline']}"} for r in profile.values()]
    program = "import {readFileSync} from 'node:fs'; const {overlapMatrix}=await import(process.argv[1]); console.log(JSON.stringify(overlapMatrix(JSON.parse(readFileSync(0,'utf8')))));"
    result = subprocess.run(["node", "--experimental-strip-types", "--input-type=module", "-e", program,
                             (ROOT / "web/scripts/scope-phase2-predicates.mjs").as_uri()],
                            input=json.dumps(policies), text=True, capture_output=True, check=True)
    overlap = decode(result.stdout)
    return {"status": "PHASE2_MICROBENCH_ONLY_NO_SCOPE_IMPROVEMENT_CLAIM", "paired_keys": len(matches),
            "PEC": {"mapped": {k: a["PEC"] for k, a in mapped.items()}, "missing_mapping": len(profile) - len(mapped)},
            "NE": {"mapped": {k: a["NE"] for k, a in mapped.items()}, "unresolved_without_mapping": len(profile) - len(mapped)},
            "internalPredicateChecks": {k: a["internalPredicateChecks"] for k, a in mapped.items()},
            "PO": overlap, "EL_ms_by_scenario_baseline_receipt": {k: latency_summary(v) for k, v in groups.items()},
            "supplementary_receipt_transaction_gas": {k: summarize(v) for k, v in gas.items()},
            "supplementary_total_transaction_fees": fees,
            "ARR_LCR_RC": "NOT_ESTIMATED: smoke receipt/timing records lack complete scenario-specific outcome and containment readback",
            "warmups_excluded": sum(r["phase"] == "WARMUP" for r in profile_rows + latency_rows)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile", type=Path, required=True)
    parser.add_argument("--latency", type=Path, required=True)
    parser.add_argument("--analyses", type=Path, help="optional JSON list of offline trace results, each with key")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    require(subprocess.check_output(["git", "-C", str(ROOT), "branch", "--show-current"], text=True).strip() == "research/scope", "research/scope required")
    output = args.output.resolve()
    require(not output.exists() and not output.is_relative_to(ROOT / "paper-artifacts"), "output existing/frozen")
    profile_attempt, profile, p_status = validate_run(args.profile, "profile")
    latency_attempt, latency, l_status = validate_run(args.latency, "latency")
    require(profile_attempt["protocolHash"] == latency_attempt["protocolHash"], "cross-run protocol mismatch")
    require(profile_attempt["sourceCommit"] == latency_attempt["sourceCommit"]
            and profile_attempt["analyzerHashes"] == latency_attempt["analyzerHashes"], "cross-run source mismatch")
    result = aggregate(profile, latency, load(args.analyses) if args.analyses else [])
    result["run_validation"] = {"profile": p_status, "latency": l_status}
    result["provenance"] = {"profile": profile_attempt, "latency": latency_attempt}
    result["input_sha256"] = {str(p): hash_bytes(p.read_bytes()) for d in [args.profile, args.latency]
                               for p in sorted(d.iterdir()) if p.is_file()}
    output.mkdir(parents=True, exist_ok=False)
    (output / "phase2-report.json").write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    print(f"Validated offline smoke records; wrote {output / 'phase2-report.json'}")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError, subprocess.CalledProcessError) as error:
        print(f"Validation failed: {error}", file=sys.stderr)
        sys.exit(1)
