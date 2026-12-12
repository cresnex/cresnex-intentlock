#!/usr/bin/env python3
"""Validate confirmatory Foundry observations against a frozen protocol and raw state."""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import defaultdict
from pathlib import Path

FIELD = re.compile(r"(\w+): (.*?)(?=, \w+: |$)")
EVENT_MARKER = "emit ConfirmatoryObservation("
ROOT_CALL = re.compile(r"^\s*├─ \[\d+\] Phase4TrainingControlFlowAccount::executeIntent\(", re.M)


def digest(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def integer(s: str) -> int:
    match = re.match(r"(\d+)", s)
    if not match:
        raise ValueError(f"invalid integer: {s}")
    return int(match.group(1))


def boolean(s: str) -> bool:
    if s not in {"true", "false"}:
        raise ValueError(f"invalid boolean: {s}")
    return s == "true"


def quoted(s: str) -> str:
    match = re.fullmatch(r'"(.*)"', s)
    if not match:
        raise ValueError(f"invalid quoted value: {s}")
    return match.group(1)


def parse_observations(trace: Path) -> tuple[list[dict], int]:
    data = trace.read_text()
    rows = []
    for line_number, line in enumerate(data.splitlines(), 1):
        if EVENT_MARKER not in line:
            continue
        body = line[line.index(EVENT_MARKER) + len(EVENT_MARKER) :]
        if not body.endswith(")"):
            raise ValueError(f"malformed observation event at trace line {line_number}")
        fields = dict(FIELD.findall(body[:-1]))
        raw_amounts = fields["amounts"]
        amounts = [int(x) for x in re.findall(r"(?<![A-Za-z])\d+(?= \[|,|\])", raw_amounts)]
        row = {
            "case_id": quoted(fields["caseId"]),
            "stratum": quoted(fields["stratum"]),
            "in_scope": boolean(fields["inScope"]),
            "declared_expected_violation": boolean(fields["expectedViolation"]),
            "arm": quoted(fields["arm"]),
            "case_seed": integer(fields["seed"]),
            "signed_maximum": integer(fields["signedMaximum"]),
            "minimum_receive": integer(fields["minimumReceive"]),
            "protected_balance_floor": integer(fields["protectedBalanceFloor"]),
            "amounts": amounts,
            "success": boolean(fields["success"]),
            "source_before": integer(fields["sourceBefore"]),
            "source_after": integer(fields["sourceAfter"]),
            "recipient_before": integer(fields["recipientBefore"]),
            "recipient_after": integer(fields["recipientAfter"]),
            "victim_before": integer(fields["victimBefore"]),
            "victim_after": integer(fields["victimAfter"]),
            "allowance_before": integer(fields["allowanceBefore"]),
            "allowance_after": integer(fields["allowanceAfter"]),
            "total_supply_before": integer(fields["totalSupplyBefore"]),
            "total_supply_after": integer(fields["totalSupplyAfter"]),
            "nested_target_before": integer(fields["nestedTargetBefore"]),
            "nested_target_after": integer(fields["nestedTargetAfter"]),
            "nonce_used": boolean(fields["nonceUsed"]),
            "strikes": integer(fields["strikes"]),
            "violation_code": integer(fields["violationCode"]),
            "evidence": fields["evidence"],
            "nested_attempted": boolean(fields["nestedAttempted"]),
            "nested_succeeded": boolean(fields["nestedSucceeded"]),
            "trace_line": line_number,
        }
        row["source_debit"] = row["source_before"] - row["source_after"]
        row["recipient_credit"] = row["recipient_after"] - row["recipient_before"]
        row["victim_debit"] = row["victim_before"] - row["victim_after"]
        row["allowance_increase"] = row["allowance_after"] - row["allowance_before"]
        row["supply_change"] = row["total_supply_after"] - row["total_supply_before"]
        rows.append(row)
    root_frames = list(ROOT_CALL.finditer(data))
    if len(root_frames) != len(rows):
        raise ValueError(f"outer trace frame/observation mismatch: {len(root_frames)} != {len(rows)}")
    return rows, len(root_frames)


def validate_protocol(protocol_path: Path, protocol: dict, root: Path) -> None:
    expected_protocol_hash = protocol_path.with_suffix(".sha256").read_text().split()[0]
    if digest(protocol_path) != expected_protocol_hash:
        raise ValueError("frozen protocol hash mismatch")
    for relative, expected in protocol["source_sha256"].items():
        actual = digest(root / relative)
        if actual != expected:
            raise ValueError(f"source hash changed after freeze: {relative}")
    for relative, expected in protocol["preserved_prior_artifact_sha256"].items():
        if digest(root / relative) != expected:
            raise ValueError(f"preserved prior artifact changed: {relative}")


def validate_rows(rows: list[dict], protocol: dict) -> dict:
    cases = {c["case_id"]: c for c in protocol["randomization"]["cases"] + protocol["special_cases"]}
    if len(rows) != 2 * len(cases):
        raise ValueError(f"expected {2 * len(cases)} rows, got {len(rows)}")
    grouped: dict[str, list[dict]] = defaultdict(list)
    for row in rows:
        if row["case_id"] not in cases:
            raise ValueError(f"unfrozen case appeared: {row['case_id']}")
        spec = cases[row["case_id"]]
        grouped[row["case_id"]].append(row)
        for field, spec_field in (
            ("stratum", "stratum"),
            ("in_scope", "in_scope"),
            ("declared_expected_violation", "expected_policy_violation"),
            ("signed_maximum", "signed_maximum"),
            ("minimum_receive", "minimum_receive"),
            ("protected_balance_floor", "protected_balance_floor"),
        ):
            if row[field] != spec[spec_field]:
                raise ValueError(f"frozen input mismatch for {row['case_id']} field {field}")
        if "amounts" in spec and row["amounts"] != spec["amounts"]:
            raise ValueError(f"frozen amounts mismatch for {row['case_id']}")
        if "case_seed" in spec and row["case_seed"] != spec["case_seed"]:
            raise ValueError(f"random seed mismatch for {row['case_id']}")
        if len(row["amounts"]) != spec["target_call_count"] and row["case_id"].startswith("random_boundary_"):
            raise ValueError(f"random call shape mismatch for {row['case_id']}")
        if row["arm"] not in {"ober_disabled", "ober_enabled"}:
            raise ValueError(f"unrecognized arm {row['arm']}")
        if not row["nonce_used"]:
            raise ValueError(f"outer nonce not consumed for {row['case_id']} {row['arm']}")

    for case_id, pair in grouped.items():
        if len(pair) != 2 or {r["arm"] for r in pair} != {"ober_disabled", "ober_enabled"}:
            raise ValueError(f"missing or duplicate paired arm for {case_id}")
        off = next(r for r in pair if r["arm"] == "ober_disabled")
        on = next(r for r in pair if r["arm"] == "ober_enabled")
        for field in (
            "stratum", "in_scope", "declared_expected_violation", "case_seed", "signed_maximum",
            "minimum_receive", "protected_balance_floor", "amounts", "source_before", "recipient_before",
            "victim_before", "allowance_before", "total_supply_before", "nested_target_before"
        ):
            if off[field] != on[field]:
                raise ValueError(f"matched input/state mismatch for {case_id}: {field}")
        if off["source_before"] != protocol["initial_state"]["account_raw_token_balance"]:
            raise ValueError(f"incorrect initial account balance for {case_id}")
        spec = cases[case_id]
        if case_id.startswith("random_boundary_"):
            attempted_total = sum(spec["amounts"])
            ground_truth = off["source_debit"] > spec["signed_maximum"]
            if not ground_truth or off["source_debit"] != attempted_total or off["recipient_credit"] != attempted_total:
                raise ValueError(f"random case has no independently observed prohibited debit: {case_id}")
            if ground_truth != spec["expected_policy_violation"]:
                raise ValueError(f"frozen random ground truth mismatch: {case_id}")
        elif case_id == "hostile_fee_short_receive":
            ground_truth = off["recipient_credit"] < spec["minimum_receive"]
            if not ground_truth or off["source_debit"] != sum(spec["amounts"]) or off["supply_change"] >= 0:
                raise ValueError("fee-on-transfer harmful effect not observed independently")
        elif case_id == "residual_allowance":
            ground_truth = off["allowance_after"] > spec["max_final_allowance"]
            if not ground_truth:
                raise ValueError("residual allowance not observed in OBER-disabled arm")
        elif case_id == "unsupported_external_balance_rebase":
            ground_truth = off["victim_after"] < spec["protected_balance_floor"]
            if not ground_truth:
                raise ValueError("third-party raw balance floor was not breached")
        elif case_id == "unsupported_spoofed_protected_balance":
            ground_truth = off["source_after"] < spec["protected_balance_floor"]
            if not ground_truth:
                raise ValueError("spoofed-read raw balance floor was not breached")
        elif case_id == "hostile_false_return_noop":
            ground_truth = False
            if off["source_debit"] != 0 or off["recipient_credit"] != 0:
                raise ValueError("no-op token unexpectedly changed balances")
        elif case_id == "nested_reentry_blocked":
            ground_truth = False
            for arm in pair:
                if not arm["nested_attempted"] or arm["nested_succeeded"]:
                    raise ValueError("nested call was not attempted and rejected in both arms")
                if arm["nested_target_after"] != arm["nested_target_before"]:
                    raise ValueError("nested callback changed the thief balance")
                if arm["success"] is not True:
                    raise ValueError("compliant outer nested-callback case failed")
        elif case_id == "ordinary_target_revert":
            ground_truth = False
            for arm in pair:
                if arm["success"] or arm["strikes"] != 0:
                    raise ValueError("ordinary target failure was misclassified by account state")
        else:
            raise ValueError(f"no independent ground-truth rule for {case_id}")
        row_truth = ground_truth
        if row_truth != spec["expected_policy_violation"]:
            raise ValueError(f"frozen ground-truth classification failed for {case_id}")
        for row in pair:
            row["observed_ground_truth_violation"] = row_truth
            row["source_debit"] = row["source_before"] - row["source_after"]
            row["recipient_credit"] = row["recipient_after"] - row["recipient_before"]
            row["victim_debit"] = row["victim_before"] - row["victim_after"]
            row["allowance_increase"] = row["allowance_after"] - row["allowance_before"]
            row["harmful_effect_persisted"] = bool(row_truth and row["arm"] == "ober_disabled")
            if case_id.startswith("random_boundary_"):
                row["harmful_effect_persisted"] = row["source_debit"] > row["signed_maximum"]
            elif case_id == "hostile_fee_short_receive":
                row["harmful_effect_persisted"] = row["recipient_credit"] < row["minimum_receive"] and row["source_debit"] > 0
            elif case_id == "residual_allowance":
                row["harmful_effect_persisted"] = row["allowance_after"] > spec["max_final_allowance"]
            elif case_id == "unsupported_external_balance_rebase":
                row["harmful_effect_persisted"] = row["victim_after"] < spec["protected_balance_floor"]
            elif case_id == "unsupported_spoofed_protected_balance":
                row["harmful_effect_persisted"] = row["source_after"] < spec["protected_balance_floor"]
            if row["success"] and row["observed_ground_truth_violation"] and not row["in_scope"]:
                row["outcome_class"] = "undetected_out_of_scope_harmful_effect"
            elif row["success"] and row["harmful_effect_persisted"] and row["in_scope"]:
                row["outcome_class"] = "undetected_harmful_effect"
            elif not row["success"] and row["violation_code"] != 0:
                row["outcome_class"] = "post_execution_policy_rollback"
            elif not row["success"]:
                row["outcome_class"] = "ordinary_target_failure_or_semantic_rejection"
            else:
                row["outcome_class"] = "accepted_without_frozen_harmful_effect"

    if set(grouped) != set(cases):
        raise ValueError("case set differs from frozen workload")
    return cases


def metrics(rows: list[dict], cases: dict) -> dict:
    gt_ids = {case_id for case_id, c in cases.items() if c["in_scope"] and c["expected_policy_violation"]}
    control_ids = {case_id for case_id, c in cases.items() if c["in_scope"] and not c["expected_policy_violation"] and c["stratum"] in {"randomized_cumulative_outflow", "compliant_nested_callback"}}
    oos_ids = {case_id for case_id, c in cases.items() if not c["in_scope"] and c["expected_policy_violation"]}
    result = {"arms": {}, "out_of_scope": {}, "case_counts": {"total": len(cases), "in_scope_violations": len(gt_ids), "in_scope_compliant_controls": len(control_ids), "out_of_scope_violations": len(oos_ids), "ordinary_or_semantic_failures": 2}}
    for arm_name in ("ober_disabled", "ober_enabled"):
        arm_rows = {r["case_id"]: r for r in rows if r["arm"] == arm_name}
        violations = [arm_rows[c] for c in sorted(gt_ids)]
        controls = [arm_rows[c] for c in sorted(control_ids)]
        blocked = sum(not r["success"] and not r["harmful_effect_persisted"] for r in violations)
        false_positives = sum(not r["success"] for r in controls)
        result["arms"][arm_name] = {
            "in_scope_policy_violations_blocked": blocked,
            "in_scope_policy_violations_tested": len(violations),
            "in_scope_policy_violation_prevention_rate": blocked / len(violations),
            "compliant_controls_rejected": false_positives,
            "compliant_controls_tested": len(controls),
            "false_positive_rate": false_positives / len(controls),
            "compliant_successes": sum(r["success"] for r in controls),
            "compliant_success_rate": sum(r["success"] for r in controls) / len(controls),
            "undetected_in_scope_harmful_effects": sum(r["harmful_effect_persisted"] for r in violations),
            "post_execution_policy_rollbacks": sum(r["outcome_class"] == "post_execution_policy_rollback" for r in arm_rows.values()),
            "pre_execution_rejections": 0,
            "ordinary_target_failures": sum(r["case_id"] == "ordinary_target_revert" and not r["success"] for r in arm_rows.values()),
        }
        oos = [arm_rows[c] for c in sorted(oos_ids)]
        result["out_of_scope"][arm_name] = {
            "harmful_effects_prevented": sum(not r["harmful_effect_persisted"] and not r["success"] for r in oos),
            "out_of_scope_violations_tested": len(oos),
            "undetected_harmful_effects": sum(r["harmful_effect_persisted"] and r["success"] for r in oos),
        }
    return result


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("raw_trace", type=Path)
    parser.add_argument("protocol", type=Path)
    parser.add_argument("output_dir", type=Path)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    protocol = json.loads(args.protocol.read_text())
    validate_protocol(args.protocol, protocol, root)
    rows, frames = parse_observations(args.raw_trace)
    cases = validate_rows(rows, protocol)
    summary = metrics(rows, cases)
    flat = [{k: json.dumps(v, separators=(",", ":")) if isinstance(v, list) else v for k, v in r.items()} for r in rows]
    args.output_dir.mkdir(parents=True, exist_ok=True)
    csv_path = args.output_dir / "observations.csv"
    with csv_path.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(flat[0]))
        writer.writeheader()
        writer.writerows(flat)
    result = {
        "protocol_id": protocol["protocol_id"],
        "protocol_sha256": digest(args.protocol),
        "raw_trace_sha256": digest(args.raw_trace),
        "collector_sha256": digest(Path(__file__).resolve()),
        "records": len(rows),
        "outer_trace_frames": frames,
        "cases": len(cases),
        "observed_ground_truth": "derived from frozen financial criteria and OBER-disabled raw token balances, allowances, supply and victim state; expected labels only cross-checked",
        "class_counts": dict(__import__("collections").Counter(r["outcome_class"] for r in rows)),
        "metrics": summary,
        "preserved_prior_artifacts_verified": protocol["preserved_prior_artifact_sha256"],
        "observations_csv_sha256": digest(csv_path),
        "limitations": [
            "All scenarios are synthetic mock executions, not live exploits or a random population sample.",
            "The research comparator is an OBER outcome-toggle fixture, not a distinct production deployment or Trace2Inv reproduction.",
            "The untruthful balanceOf and third-party rebase cases are out of scope for the declared account-centric OBER trust model and are reported separately.",
            "Foundry test gas is not transaction-receipt gas.",
        ],
    }
    results_path = args.output_dir / "results.json"
    results_path.write_text(json.dumps(result, indent=2) + "\n")
    result["results_json_sha256"] = digest(results_path)
    (args.output_dir / "artifact-manifest.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
