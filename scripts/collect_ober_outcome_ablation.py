#!/usr/bin/env python3
"""Validate and summarize raw Foundry output for the paired OBER ablation.

This collector reads actual `AblationObservation` trace lines. It never uses
the Solidity test's expected classification as a substitute for measured
success, balances, nonce, strikes, violation code, or evidence.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
import subprocess
from collections import defaultdict
from pathlib import Path


FIELD = re.compile(r"(\w+): (.*?)(?=, \w+: |$)")


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def scalar(fields: dict[str, str], key: str) -> str:
    if key not in fields:
        raise ValueError(f"missing event field: {key}")
    return fields[key]


def number(value: str) -> int:
    m = re.match(r"(\d+)", value)
    if not m:
        raise ValueError(f"not an integer field: {value}")
    return int(m.group(1))


def boolean(value: str) -> bool:
    if value not in ("true", "false"):
        raise ValueError(f"not a boolean field: {value}")
    return value == "true"


def quoted(value: str) -> str:
    m = re.fullmatch(r'"(.*)"', value)
    if not m:
        raise ValueError(f"not a quoted string field: {value}")
    return m.group(1)


def parse_trace(path: Path) -> list[dict]:
    trace_text = path.read_text()
    rows = []
    for line_no, line in enumerate(trace_text.splitlines(), 1):
        marker = "emit AblationObservation("
        if marker not in line:
            continue
        body = line[line.index(marker) + len(marker) :]
        if not body.endswith(")"):
            raise ValueError(f"malformed observation event on line {line_no}")
        fields = dict(FIELD.findall(body[:-1]))
        amounts_text = scalar(fields, "amounts")
        amounts = [int(x) for x in re.findall(r"(?<![A-Za-z])\d+(?= \[|,|\])", amounts_text)]
        if not amounts:
            raise ValueError(f"empty/unreadable amount vector on line {line_no}")
        evidence = scalar(fields, "evidence")
        row = {
            "scenario": quoted(scalar(fields, "scenario")),
            "stratum": quoted(scalar(fields, "stratum")),
            "declared_policy_violation": boolean(scalar(fields, "policyViolation")),
            "arm": quoted(scalar(fields, "arm")),
            "profile": number(scalar(fields, "profile")),
            "historical_maximum": number(scalar(fields, "historicalMaximum")),
            "signed_maximum": number(scalar(fields, "signedMaximum")),
            "amounts": amounts,
            "actual_total_outflow": sum(amounts),
            "success": boolean(scalar(fields, "success")),
            "source_before": number(scalar(fields, "sourceBefore")),
            "source_after": number(scalar(fields, "sourceAfter")),
            "recipient_before": number(scalar(fields, "recipientBefore")),
            "recipient_after": number(scalar(fields, "recipientAfter")),
            "nonce_used": boolean(scalar(fields, "nonceUsed")),
            "strikes": number(scalar(fields, "strikes")),
            "violation_code": number(scalar(fields, "violationCode")),
            "evidence": evidence,
            "trace_line": line_no,
        }
        # Classification comes from observed total vs signed bound; the emitted
        # expected label is checked for consistency, never used as the result.
        row["observed_policy_violation"] = row["actual_total_outflow"] > row["signed_maximum"]
        if row["observed_policy_violation"] != row["declared_policy_violation"]:
            raise ValueError(f"ground-truth label inconsistent with amounts: {row['scenario']}")
        row["source_spent"] = row["source_before"] - row["source_after"]
        row["recipient_received"] = row["recipient_after"] - row["recipient_before"]
        if row["source_spent"] < 0 or row["recipient_received"] < 0:
            raise ValueError(f"negative balance delta: {row['scenario']} {row['arm']}")
        row["effects_persisted"] = row["source_spent"] == row["actual_total_outflow"] and row[
            "recipient_received"
        ] == row["actual_total_outflow"]
        row["effects_rolled_back"] = row["source_spent"] == 0 and row["recipient_received"] == 0
        rows.append(row)
    # Independently establish target reachability from the call trace. There is
    # one executeIntent frame per emitted arm observation in this test file.
    frame_starts = list(
        re.finditer(r"^\s*├─ \[\d+\] Phase4TrainingControlFlowAccount::executeIntent\(", trace_text, re.M)
    )
    if len(frame_starts) != len(rows):
        raise ValueError(f"expected one execution trace frame per observation: {len(frame_starts)} != {len(rows)}")
    for i, start in enumerate(frame_starts):
        end = frame_starts[i + 1].start() if i + 1 < len(frame_starts) else len(trace_text)
        frame = trace_text[start.start() : end]
        rows[i]["target_transfer_calls_observed"] = frame.count("InstrumentedPathERC20::transfer(")
    return rows


def validate(rows: list[dict]) -> None:
    if len(rows) != 30:
        raise ValueError(f"expected 30 observed case-arm rows, found {len(rows)}")
    cases = defaultdict(list)
    for row in rows:
        cases[row["scenario"]].append(row)
        if not row["nonce_used"]:
            raise ValueError(f"nonce not consumed: {row['scenario']} {row['arm']}")
        if row["target_transfer_calls_observed"] != len(row["amounts"]):
            raise ValueError(
                f"trace does not show every target transfer reached: {row['scenario']} {row['arm']}"
            )
        if row["arm"] not in {"ober_disabled", "ober_enabled"}:
            raise ValueError(f"unknown arm: {row['arm']}")
    if len(cases) != 15 or any(len(pair) != 2 for pair in cases.values()):
        raise ValueError("missing/duplicate case-arm observations")
    for scenario, pair in cases.items():
        by_arm = {r["arm"]: r for r in pair}
        if set(by_arm) != {"ober_disabled", "ober_enabled"}:
            raise ValueError(f"missing arm for {scenario}")
        off, on = by_arm["ober_disabled"], by_arm["ober_enabled"]
        shared = (
            "stratum", "observed_policy_violation", "profile", "historical_maximum", "signed_maximum",
            "amounts", "actual_total_outflow", "source_before", "recipient_before"
        )
        if any(off[k] != on[k] for k in shared):
            raise ValueError(f"paired workload/state mismatch: {scenario}")
        if off["source_before"] != 10_000_000_000:
            raise ValueError(f"unexpected source starting balance: {scenario}")
        if off["observed_policy_violation"]:
            if not off["success"] or not off["effects_persisted"] or off["strikes"] != 0:
                raise ValueError(f"OBER-off harmful effect not observed: {scenario}")
            if on["success"] or not on["effects_rolled_back"] or on["strikes"] != 1:
                raise ValueError(f"OBER-on rollback/evidence state missing: {scenario}")
            if on["violation_code"] != 1 or int(on["evidence"], 16) == 0:
                raise ValueError(f"OBER violation evidence missing: {scenario}")
        else:
            if not off["success"] or not on["success"]:
                raise ValueError(f"compliant execution rejected: {scenario}")
            for arm in (off, on):
                if not arm["effects_persisted"] or arm["strikes"] != 0 or int(arm["evidence"], 16) != 0:
                    raise ValueError(f"compliant outcome/evidence mismatch: {scenario}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("trace", type=Path)
    parser.add_argument("output_dir", type=Path)
    parser.add_argument("--test-source", type=Path, required=True)
    parser.add_argument("--account-source", type=Path, required=True)
    parser.add_argument("--validator-source", type=Path, required=True)
    parser.add_argument("--token-source", type=Path, required=True)
    parser.add_argument("--prior-trace", type=Path, required=True)
    parser.add_argument("--prior-observations", type=Path, required=True)
    parser.add_argument("--regression-log", type=Path, required=True)
    args = parser.parse_args()
    rows = parse_trace(args.trace)
    validate(rows)

    violations = [r for r in rows if r["observed_policy_violation"]]
    controls = [r for r in rows if not r["observed_policy_violation"]]
    by_arm = {}
    for arm in ("ober_disabled", "ober_enabled"):
        arm_rows = [r for r in rows if r["arm"] == arm]
        arm_violations = [r for r in arm_rows if r["observed_policy_violation"]]
        arm_controls = [r for r in arm_rows if not r["observed_policy_violation"]]
        blocked = sum(r["effects_rolled_back"] and not r["success"] for r in arm_violations)
        false_positives = sum(not r["success"] for r in arm_controls)
        by_arm[arm] = {
            "policy_violations_blocked": blocked,
            "policy_violations_tested": len(arm_violations),
            "policy_violation_prevention_rate": blocked / len(arm_violations),
            "false_positives": false_positives,
            "compliant_cases": len(arm_controls),
            "false_positive_rate": false_positives / len(arm_controls),
            "compliant_successes": sum(r["success"] for r in arm_controls),
            "compliant_success_rate": sum(r["success"] for r in arm_controls) / len(arm_controls),
        }
    ober_specific = sum(
        r["observed_policy_violation"]
        and r["arm"] == "ober_enabled"
        and not r["success"]
        and r["effects_rolled_back"]
        for r in rows
    )
    args.output_dir.mkdir(parents=True, exist_ok=True)
    csv_path = args.output_dir / "observations.csv"
    flat_rows = [{k: json.dumps(v, separators=(",", ":")) if isinstance(v, list) else v for k, v in r.items()} for r in rows]
    with csv_path.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(flat_rows[0]))
        writer.writeheader()
        writer.writerows(flat_rows)
    manifest = {
        "method": "paired research-only OBER outcome-enforcement ablation",
        "classification_source": "observed transfer sum compared with signed maximum; test label checked for consistency",
        "records": len(rows),
        "cases": len({r["scenario"] for r in rows}),
        "raw_trace_sha256": sha256(args.trace),
        "csv_sha256": sha256(csv_path),
        "full_regression_log_sha256": sha256(args.regression_log),
        "foundry_version": subprocess.run(["forge", "--version"], check=True, capture_output=True, text=True).stdout.strip(),
        "source_sha256": {
            "test": sha256(args.test_source),
            "account": sha256(args.account_source),
            "validator": sha256(args.validator_source),
            "token": sha256(args.token_source),
            "collector": sha256(Path(__file__).resolve()),
        },
        "preserved_phase4_evidence_sha256": {
            "raw_foundry_trace": sha256(args.prior_trace),
            "per_case_observations_csv": sha256(args.prior_observations),
        },
        "classification_counts": {"synthetic_policy_violations": len(violations) // 2, "compliant_controls": len(controls) // 2},
        "metrics": {
            "arms": by_arm,
            "ober_specific_prevention": {
                "blocked_by_ober_after_persisting_without_ober": ober_specific,
                "matched_policy_violations": len(violations) // 2,
                "rate": ober_specific / (len(violations) // 2),
            },
        },
        "limitations": [
            "15 cumulative mock-token cases are reused from the Phase 4 cumulative-outflow workload.",
            "All 10 attack-stratum rows are synthetic signed-policy violations, not demonstrated exploits against vulnerable targets.",
            "The training profile is created in test setup before evaluation, but this correction did not independently freeze a preregistered source/protocol manifest before the first exploratory run.",
            "Foundry trace gas is test-harness gas, not transaction-receipt gas.",
        ],
    }
    json_path = args.output_dir / "results.json"
    json_path.write_text(json.dumps(manifest, indent=2) + "\n")
    manifest["results_json_sha256"] = sha256(json_path)
    (args.output_dir / "artifact-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
