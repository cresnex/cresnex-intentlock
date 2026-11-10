#!/usr/bin/env python3
"""Read-only analysis of the frozen pilot; never submits or reruns transactions."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import hashlib
import io
import json
import math
from pathlib import Path
import re
import shutil
import statistics
import subprocess
import sys
from contextlib import redirect_stdout

import generate_corpus

ROOT = Path(__file__).resolve().parents[2]
BASE = "60fcd0a715fe4dd05bcf0771d69b5e99c775857f"
RUN = "paper-artifacts/runs/pilot-measured-bbff857"
STATE = ("accountUsdc", "allowedUsdc", "thiefUsdc", "allowedWeth",
         "routerAllowance", "unauthorizedSpenderAllowance")
PRIMARY = {
    "PEC": "Policy Evaluation Cost (gas and ETH)",
    "NE": "Number of Evaluations (count)",
    "PO": "Policy Overlap (average pairwise Jaccard Index)",
    "EL": "Execution Latency (milliseconds)",
    "ARR": "Attack Rejection Rate (%)",
    "LCR": "Legitimate Completion Rate (%)",
    "RC": "Rollback Correctness (%)",
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def git(*args):
    return subprocess.check_output(["git", "-C", str(ROOT), *args])


def digest(data):
    return hashlib.sha256(data).hexdigest()


def decode(text):
    def unique(pairs):
        result = {}
        for key, value in pairs:
            require(key not in result, f"duplicate JSON key: {key}")
            result[key] = value
        return result

    def invalid(value):
        raise ValueError(f"nonfinite JSON value: {value}")

    return json.loads(text, object_pairs_hook=unique, parse_constant=invalid)


def load(path):
    return decode(Path(path).read_text())


def jsonl(path):
    return [decode(line) for line in Path(path).read_text().splitlines()]


def validate_schema(row, schema):
    """Validate all keywords used by the repository's flat execution schema."""
    require(isinstance(row, dict) and set(row) == set(schema["required"]), "schema fields mismatch")
    for field, rule in schema["properties"].items():
        require(set(rule) <= {"type", "pattern", "minimum"}, "unsupported schema keyword")
        value = row[field]
        kind = ("null" if value is None else "boolean" if isinstance(value, bool)
                else "integer" if isinstance(value, int) else "number" if isinstance(value, float)
                else "string" if isinstance(value, str) else "unsupported")
        allowed = rule["type"] if isinstance(rule["type"], list) else [rule["type"]]
        require(kind in allowed or (kind == "integer" and "number" in allowed), f"{field}: type")
        if isinstance(value, float):
            require(math.isfinite(value), f"{field}: nonfinite")
        if value is not None and "minimum" in rule:
            require(value >= rule["minimum"], f"{field}: minimum")
        if isinstance(value, str) and "pattern" in rule:
            require(re.search(rule["pattern"], value) is not None, f"{field}: pattern")


def validate_records(rows, journal, pilot, schema, sentinel):
    require(len(rows) == pilot["expected_row_count"] == 40, "execution row count")
    require(len(journal) == pilot["expected_attempted_execution_count"] == 27, "journal count")
    concepts = {s["pilot_id"]: s for s in pilot["scenario_definitions"]}
    observations = {}
    for index, entry in enumerate(journal, 1):
        require(entry["sequence"] == index and entry["journal_version"] == 1, "journal sequence/version")
        require(entry["run_id"] == sentinel["run_id"] and entry["git_commit"] == sentinel["git_commit"], "journal provenance")
        require(entry["observation_source"] == "MEASURED_PILOT_EXECUTION", "journal source")
        key = (entry["scenario_id"], entry["baseline"], entry["repetition"])
        require(key not in observations, "duplicate journal execution key")
        observations[key] = entry["observation"]
    seen, used = set(), set()
    for row in rows:
        validate_schema(row, schema)
        key = (row["scenario_id"], row["baseline"], row["repetition"])
        require(key not in seen, "duplicate execution key")
        seen.add(key)
        require(key[0] in concepts and key[1] in pilot["baseline_ids"] and key[2] == 1, "unknown execution key")
        concept = concepts[key[0]]
        definition = concept["baselines"][key[1]]
        for field in ("workload", "mutation_class", "legitimate_or_attack", "expected_security_property"):
            require(row[field] == concept[field], f"scenario label mismatch: {field}")
        require(row["expected_verdict"] == definition["expected_verdict"], "expected label mismatch")
        require(row["dataset_role"] == "PILOT_ONLY", "pilot role")
        require(row["run_id"] == sentinel["run_id"] and row["git_commit"] == sentinel["git_commit"], "row provenance")
        expected_app = "APPLICABLE" if definition["applicable"] else "NOT_APPLICABLE"
        require(row["applicability"] == expected_app, "applicability mismatch")
        if not definition["applicable"]:
            require(key not in observations, "N/A journal observation")
            require(row["observation_source"] == "PREREGISTERED_NOT_APPLICABLE", "N/A provenance")
            for field in ("gas_used", "execution_time_ns", "execution_time_ms", "transaction_hash", "block_number"):
                require(row[field] is None, f"N/A measurement: {field}")
            require(row["actual_verdict"] == row["failure_class"] == "NOT_APPLICABLE", "N/A verdict")
            continue
        require(key in observations, "missing journal observation")
        used.add(key)
        obs = observations[key]
        require(obs["executionRole"] == "MEASURED_PILOT", "observation role")
        plan = obs["planRow"]
        require((plan["scenario_id"], plan["baseline"], plan["repetition"]) == key, "plan key")
        require(row["observation_source"] == "MEASURED_PILOT_EXECUTION", "measured source")
        for field, value in obs["classification"].items():
            require(row[field] == value, f"journal classification mismatch: {field}")
        for field, journal_field in (("gas_used", "gasUsed"), ("block_number", "blockNumber"),
                                     ("transaction_hash", "transactionHash"), ("outer_receipt_status", "outerReceiptStatus")):
            require(row[field] == obs["receiptMeta"][journal_field], f"receipt mismatch: {field}")
        result = obs["result"]
        require(row["transaction_hash"] == result["transactionHash"], "transaction identity")
        require(row["execution_time_ns"] == result["executionTimeNs"], "timing mismatch")
        require(row["execution_time_ms"] == result["executionTimeMs"], "ms timing mismatch")
        require(row["gas_used"] > 0 and int(row["execution_time_ns"]) > 0, "positive measurements")
        require(math.isclose(int(row["execution_time_ns"]) / 1e6, row["execution_time_ms"], abs_tol=1e-9), "timing units")
        for side in ("pre", "post"):
            require(all(k in obs[side] for k in STATE), "missing state readback")
            require(row[f"{side}_account_balance"] == obs[side]["accountUsdc"], "balance mismatch")
        require(row["harmful_state_survived"] == (row["legitimate_or_attack"] == "ATTACK" and obs["finalStateOk"] is True), "harmful-state mapping")
        violation = obs["dSignals"]["intentViolation"]
        require(row["evidence_created"] == violation, "evidence mapping")
        require(row["rollback_success"] == (obs["rollbackVerified"] if violation else None), "rollback mapping")
    require(used == set(observations), "unmatched journal observations")
    return observations


def unchanged(obs):
    return all(obs["pre"][k] == obs["post"][k] for k in STATE)


def rollback_evidence(row, obs):
    stored = obs.get("storedViolationResult") or {}
    event = obs["dSignals"].get("intentViolationEvent") or {}
    record = stored.get("violationRecord") or {}
    return (bool(event) and bool(record)
            and all(record.get(k) == event.get(k) for k in
                    ("intentDigest", "agent", "code", "module", "strikeCount", "quarantined"))
            and event.get("evidenceHash") == row["evidence_hash"]
            and record.get("blockNumber") == str(row["block_number"])
            and row["failure_class"] in {"POLICY_VIOLATION", "POSTCONDITION_VIOLATION"}
            and row["baseline"] == "D" and row["outer_receipt_status"] == 1
            and obs["dSignals"].get("intentViolation") is True
            and stored.get("storedViolation") is True
            and stored.get("storedViolationMatchesEvent") is True)


def rollback_trial(obs):
    """Only traced post-outcome failures exercise the measured rollback boundary."""
    trace = obs.get("traceEvidence") or {}
    return trace.get("traceStage") == "_validateOutcomes" and trace.get("postconditionFailureTrace") is True


def rejection_evidence(row, obs):
    if row["actual_verdict"] != "REJECT" or row["harmful_state_survived"] is not False or not unchanged(obs):
        return False
    if rollback_evidence(row, obs):
        return obs["rollbackVerified"] is True and row["rollback_success"] is True
    if row["outer_receipt_status"] != 0:
        return False
    error = obs["decoded"].get("errorName")
    if row["failure_class"] == "CALL_HASH_MISMATCH":
        return error == "CallsHashMismatch"
    if row["failure_class"] == "NONCE_REPLAY":
        return obs["pre"]["nonceUsed"] is True and error in {"NonceAlreadyUsed", "InvalidAuthorization"}
    if row["failure_class"] == "QUARANTINE_REJECTION":
        return (error == "AgentQuarantinedError" and (obs["pre"].get("dAgent") or {}).get("quarantined") is True)
    return False


def completion_evidence(row, obs):
    return (row["actual_verdict"] == "ALLOW" and row["failure_class"] == "ALLOW_SUCCESS"
            and row["outer_receipt_status"] == 1 and obs["finalStateOk"] is True
            and (row["baseline"] != "D" or obs["dSignals"].get("intentExecuted") is True))


def rate(successes, enrolled, unresolved=0):
    return {"numerator": successes, "applicable_denominator": enrolled,
            "unresolved": unresolved, "evaluable": enrolled - unresolved,
            "percent": 100 * successes / enrolled if enrolled and not unresolved else None,
            "status": "OBSERVED_PILOT_ONLY" if enrolled and not unresolved else "INCOMPLETE_OR_NA"}


def summarize(values):
    return {"n": len(values), "mean": statistics.mean(values), "median": statistics.median(values),
            "min": min(values), "max": max(values)} if values else {"n": 0}


def metrics(rows, observations):
    output = {}
    for baseline in "ABCD":
        applicable = [r for r in rows if r["baseline"] == baseline and r["applicability"] == "APPLICABLE"]
        attacks = [r for r in applicable if r["legitimate_or_attack"] == "ATTACK"]
        legitimate = [r for r in applicable if r["legitimate_or_attack"] == "LEGITIMATE"]
        obs = lambda r: observations[(r["scenario_id"], r["baseline"], r["repetition"])]
        rejected = sum(rejection_evidence(r, obs(r)) for r in attacks)
        unresolved = sum(not rejection_evidence(r, obs(r)) and not
                         (completion_evidence(r, obs(r)) and r["harmful_state_survived"] is True) for r in attacks)
        completed = sum(completion_evidence(r, obs(r)) for r in legitimate)
        l_unresolved = sum(not completion_evidence(r, obs(r)) and not rejection_evidence(r, obs(r)) for r in legitimate)
        rollback_candidates = [r for r in attacks if r["failure_class"] == "POSTCONDITION_VIOLATION"]
        rc_success = sum(rollback_evidence(r, obs(r)) and unchanged(obs(r)) and
                         rollback_trial(obs(r)) and
                         obs(r)["rollbackVerified"] is True and r["rollback_success"] is True and
                         r["harmful_state_survived"] is False for r in rollback_candidates)
        rc_unknown = sum(not rollback_evidence(r, obs(r)) or not rollback_trial(obs(r)) or
                         r["rollback_success"] is None for r in rollback_candidates)
        groups = defaultdict(list)
        for r in applicable:
            groups[r["failure_class"]].append(r)
        output[baseline] = {
            "NE": {"measured_outer_transactions": len(applicable),
                   "policy_evaluator_invocations": None, "note": "No internal evaluation counter recorded."},
            "ARR": rate(rejected, len(attacks), unresolved),
            "LCR": rate(completed, len(legitimate), l_unresolved),
            "RC": {**rate(rc_success, len(rollback_candidates), rc_unknown),
                   "scope": "Traced postcondition-failure subset; observed STATE fields only. Pre-execution policy/authentication rejections excluded."},
            "transaction_gas_and_EL_by_path": {
                name: {"receipt_transaction_gas": summarize([r["gas_used"] for r in group]),
                       "EL_ms": summarize([r["execution_time_ms"] for r in group])} for name, group in sorted(groups.items())},
        }
    return output


def verify_provenance():
    require(git("branch", "--show-current").decode().strip() == "research/scope", "must run on research/scope")
    require(subprocess.run(["git", "-C", str(ROOT), "merge-base", "--is-ancestor", BASE, "HEAD"]).returncode == 0, "baseline ancestry")
    paths = git("ls-tree", "-r", "--name-only", BASE).decode().splitlines()
    hashes = {}
    for path in paths:
        if path.startswith(("paper-artifacts/", "contracts/", "scripts/paper/", "web/scripts/paper-")) or path == "web/package-lock.json":
            if git("ls-tree", BASE, path).startswith(b"160000"):
                continue
            expected = git("show", f"{BASE}:{path}")
            require((ROOT / path).is_file() and (ROOT / path).read_bytes() == expected, f"frozen baseline modified: {path}")
            hashes[path] = digest(expected)
    sentinel = load(ROOT / "paper-artifacts/runs/.measured-pilot-attempt.json")
    measured = sentinel["git_commit"]
    require(subprocess.run(["git", "-C", str(ROOT), "merge-base", "--is-ancestor", measured, BASE]).returncode == 0, "measured source ancestry")
    freeze = load(ROOT / "paper-artifacts/reproducibility/source-freeze.json")
    for path, sha in freeze["files_sha256"].items():
        require(digest(git("show", f"{freeze['source_commit']}:{path}")) == sha, f"source freeze mismatch: {path}")
        require(digest(git("show", f"{measured}:{path}")) == sha, f"measured security/config source mismatch: {path}")
    lock = load(ROOT / "scripts/paper/toolchain-lock.json")
    historical = load(ROOT / "paper-artifacts/runs/continuation-20260929/environment/toolchain-verification.json")
    require(historical["status"] == "PASS" and historical["lock"] == lock and not historical["mismatches"], "historical toolchain mismatch")
    for name, sha in lock["dependencies"].items():
        tree = git("ls-tree", measured, f"contracts/lib/{name}").decode()
        require(sha in tree and tree.startswith("160000"), f"dependency gitlink mismatch: {name}")
    require(digest((ROOT / "web/package-lock.json").read_bytes()) == lock["web_package_lock_sha256"], "npm lock hash")
    return {"baseline_commit": BASE, "measured_commit": measured,
            "source_freeze_commit": freeze["source_commit"], "input_sha256": hashes,
            "analysis_source_sha256": {name: digest((ROOT / name).read_bytes()) for name in
                ("scripts/paper/analyze_scope_baseline.py", "scripts/paper/test_analyze_scope_baseline.py")},
            "toolchain_lock": lock, "historical_toolchain_status": "PASS (recorded, not rerun)",
            "current_tool_paths": {name: shutil.which(name) for name in lock["tools"]},
            "limitations": "Persisted observations validated; no live chain replay or independent receipt/trace reacquisition."}


def build_report():
    provenance = verify_provenance()
    with redirect_stdout(io.StringIO()):
        generate_corpus.validate_existing(ROOT / "paper-artifacts/corpus")
    rows = jsonl(ROOT / RUN / "executions.jsonl")
    journal = jsonl(ROOT / RUN / "observations.journal.jsonl")
    observations = validate_records(rows, journal,
        load(ROOT / "paper-artifacts/reproducibility/pilot-scenarios.json"),
        load(ROOT / "paper-artifacts/system/execution-row.schema.json"),
        load(ROOT / "paper-artifacts/runs/.measured-pilot-attempt.json"))
    return {"status": "FROZEN_PILOT_BASELINE_ONLY_NO_SCOPE_COMPARISON", "primary_parameters": PRIMARY,
            "provenance": provenance, "counts": {"generated_final_scenarios": 1000,
                "measured_final_corpus_executions": 0, "pilot_concepts": 10, "pilot_rows": len(rows),
                "measured_pilot_transactions": len(observations), "not_applicable": 13},
            "coverage": {
                "PEC": "MISSING policy-only gas and effectiveGasPrice; receipt transaction gas reported separately. ETH cost unavailable.",
                "NE": "PARTIAL: measured outer transactions counted; internal policy evaluation counts not recorded.",
                "PO": "MISSING: no explicit canonical policy condition-set protocol; no Jaccard estimate.",
                "EL": "OBSERVED: local signed-submit-to-receipt milliseconds, by baseline/failure path; one repetition.",
                "ARR": "PARTIAL: evidence-qualified pilot rates; UNKNOWN_FAILURE stays unresolved; not a full-corpus estimate.",
                "LCR": "OBSERVED PILOT ONLY: one legitimate scenario per baseline; not broad legitimate coverage.",
                "RC": "PARTIAL: two traced postcondition-failure trials; limited state readback. Four pre-call policy rejections do not demonstrate exercised rollback."},
            "baselines": metrics(rows, observations),
            "remaining_gaps": [
                "P0: Specify PEC measurement boundary, NE evaluation unit, canonical PO condition sets, and ARR/RC eligibility protocol.",
                "P0: Restore pinned Foundry/Node/npm toolchain; rerun existing validator and correctness checks in fresh outputs; retain coverage failure logs.",
                "P1: Resolve baseline B/C guard taxonomy through versioned derived classifications; preserve raw UNKNOWN_FAILURE labels.",
                "P1: Capture policy-only gas, effectiveGasPrice and evaluation counters in an independently versioned off-chain measurement harness.",
                "P1: Extend state-accounting/trace evidence and full-corpus execution; keep 1000 definitions separate from pilot observations.",
                "P2: Collect preregistered repetitions/order and path-matched comparisons; include V3/CRE as a separate stratum.",
                "P2: Specify SCOPE and semantic baseline E before any improvement claim; production security edits require separate approval."]}


def markdown(report):
    lines = ["# Cresnex IntentLock research baseline", "", report["status"], "",
             "Generated final scenarios: 1,000; measured final-corpus executions: 0.",
             "Pilot: 10 concepts, 40 rows, 27 measured transactions, 13 N/A. N/A excluded from applicable denominators.",
             "No SCOPE improvement is measured. Recorded receipt gas is total transaction gas, not policy-only or Foundry test-function gas.", "",
             "## Primary metric coverage", "", "| Parameter | Coverage |", "|---|---|"]
    lines += [f"| {k} — {PRIMARY[k]} | {v} |" for k, v in report["coverage"].items()]
    lines += ["", "## Evidence-qualified pilot rates", "",
              "Rates below use recorded journal evidence and limited state readback. They do not establish general attack containment.", "",
              "| Baseline | Transactions | ARR | LCR | RC |", "|---|---:|---|---|---|"]
    def fmt(r):
        percent = f"{r['percent']:.2f}%" if r["percent"] is not None else "N/A"
        return f"{percent} ({r['numerator']}/{r['applicable_denominator']}; unresolved={r['unresolved']})"
    for name, b in report["baselines"].items():
        lines.append(f"| {name} | {b['NE']['measured_outer_transactions']} | {fmt(b['ARR'])} | {fmt(b['LCR'])} | {fmt(b['RC'])} |")
    lines += ["", "RC denominator includes traced postcondition-failure rows only; pre-call policy/authentication/quarantine rejection is not a demonstrated rollback experiment.",
              "Unknown ARR cases invalidate the percentage; the numerator is a confirmed count, not an evaluable-only success rate.",
              "", "## Transaction gas and execution latency", "",
              "| Baseline / observed path | N | Mean receipt gas | Mean local latency (ms) |", "|---|---:|---:|---:|"]
    for name, b in report["baselines"].items():
        for path, values in b["transaction_gas_and_EL_by_path"].items():
            gas, latency = values["receipt_transaction_gas"], values["EL_ms"]
            lines.append(f"| {name} / {path} | {gas['n']} | {gas['mean']:.2f} | {latency['mean']:.6f} |")
    lines += ["", "## Validation and limits", "",
              f"Baseline: `{BASE}`. Measured source: `{report['provenance']['measured_commit']}`.",
              "Validated frozen bytes, source-freeze hashes, ancestor commits, gitlinks, configuration/lockfiles, corpus generator output, schema, pilot labels, journal pairing and receipt/timing fields.",
              "Historical toolchain verification passed; it is not a fresh toolchain check. Missing current tools: " +
              ", ".join(k for k, v in report["provenance"]["current_tool_paths"].items() if not v) + ".",
              report["provenance"]["limitations"],
              "Receipt gas excludes setup transactions, but includes execution/authentication/evidence work. No effective gas price is persisted, so ETH costs are missing. No policy-only gas attribution or internal evaluation count is inferred.",
              "Path groups are descriptive and may contain different workloads; they are not paired overhead estimates. Raw per-execution values remain in the hashed frozen inputs. No exchange rate, synthetic gas price or Foundry test gas is used.",
              "PO requires an explicit policy unit, canonical atomic conditions, comparability rules and empty-set convention. Policy hashes, enum names and calldata are not substitute condition sets.",
              "Existing source-based correctness manifests and Foundry snapshots remain supplementary historical evidence. No supplementary security metric replaces the seven primary parameters.",
              "", "## Prioritized research gaps", ""]
    lines += [f"{i}. {gap}" for i, gap in enumerate(report["remaining_gaps"], 1)]
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path, help="new report directory outside frozen artifacts")
    args = parser.parse_args()
    target = args.output.resolve()
    require(not target.exists(), "refusing existing output")
    require(not target.is_relative_to(ROOT / "paper-artifacts"), "output cannot enter frozen artifacts")
    report = build_report()
    target.mkdir(parents=True, exist_ok=False)
    (target / "baseline.json").write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    (target / "baseline.md").write_text(markdown(report))
    (target / "metric-coverage.json").write_text(json.dumps(report["coverage"], indent=2) + "\n")
    print(f"Validated frozen pilot; reports written to {target}")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError, subprocess.CalledProcessError) as error:
        print(f"Validation failed: {error}", file=sys.stderr)
        sys.exit(1)
