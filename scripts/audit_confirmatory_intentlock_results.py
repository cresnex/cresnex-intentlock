#!/usr/bin/env python3
"""Post-run independent audit of frozen confirmatory trace; never executes tests."""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

EVENT = "emit ConfirmatoryObservation("
FIELD = re.compile(r"(\w+): (.*?)(?=, \w+: |$)")


def sha(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def read_rows(trace: Path) -> list[dict]:
    rows = []
    for line_number, line in enumerate(trace.read_text().splitlines(), 1):
        if EVENT not in line:
            continue
        body = line[line.index(EVENT) + len(EVENT) :]
        if not body.endswith(")"):
            raise ValueError(f"malformed event at line {line_number}")
        f = dict(FIELD.findall(body[:-1]))

        def integer(key: str) -> int:
            return int(re.match(r"(\d+)", f[key]).group(1))

        def boolean(key: str) -> bool:
            return f[key] == "true"

        def quoted(key: str) -> str:
            return re.fullmatch(r'"(.*)"', f[key]).group(1)

        row = {
            "case_id": quoted("caseId"), "stratum": quoted("stratum"),
            "in_scope": boolean("inScope"), "declared_violation": boolean("expectedViolation"),
            "arm": quoted("arm"), "seed": integer("seed"), "max_spend": integer("signedMaximum"),
            "min_receive": integer("minimumReceive"), "protected_floor": integer("protectedBalanceFloor"),
            "amounts": [int(x) for x in re.findall(r"(?<![A-Za-z])\d+(?= \[|,|\])", f["amounts"])],
            "success": boolean("success"), "source_before": integer("sourceBefore"),
            "source_after": integer("sourceAfter"), "recipient_before": integer("recipientBefore"),
            "recipient_after": integer("recipientAfter"), "victim_before": integer("victimBefore"),
            "victim_after": integer("victimAfter"), "allowance_before": integer("allowanceBefore"),
            "allowance_after": integer("allowanceAfter"), "supply_before": integer("totalSupplyBefore"),
            "supply_after": integer("totalSupplyAfter"), "nested_target_before": integer("nestedTargetBefore"),
            "nested_target_after": integer("nestedTargetAfter"), "nonce_used": boolean("nonceUsed"),
            "strikes": integer("strikes"), "violation_code": integer("violationCode"),
            "evidence": f["evidence"], "nested_attempted": boolean("nestedAttempted"),
            "nested_succeeded": boolean("nestedSucceeded"), "trace_line": line_number,
        }
        row["source_debit"] = row["source_before"] - row["source_after"]
        row["recipient_credit"] = row["recipient_after"] - row["recipient_before"]
        rows.append(row)
    return rows


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("trace", type=Path)
    ap.add_argument("protocol", type=Path)
    ap.add_argument("output", type=Path)
    args = ap.parse_args()
    protocol = json.loads(args.protocol.read_text())
    protocol_hash = sha(args.protocol)
    if args.protocol.with_suffix(".sha256").read_text().split()[0] != protocol_hash:
        raise ValueError("frozen protocol file hash mismatch")
    root = Path(__file__).resolve().parents[1]
    for rel, expected in protocol["source_sha256"].items():
        if sha(root / rel) != expected:
            raise ValueError(f"frozen source changed: {rel}")
    for rel, expected in protocol["preserved_prior_artifact_sha256"].items():
        if sha(root / rel) != expected:
            raise ValueError(f"prior experiment artifact changed: {rel}")
    rows = read_rows(args.trace)
    cases = {c["case_id"]: c for c in protocol["randomization"]["cases"] + protocol["special_cases"]}
    random_cases = protocol["randomization"]["cases"]
    random_inputs = {(c["case_seed"], c["signed_maximum"], tuple(c["amounts"])) for c in random_cases}
    if len(random_cases) != 16 or len(random_inputs) != 16:
        raise ValueError("frozen randomized cases are not 16 distinct parameter configurations")
    pairs = defaultdict(dict)
    for row in rows:
        pairs[row["case_id"]][row["arm"]] = row
    if len(rows) != 46 or set(pairs) != set(cases) or any(set(v) != {"ober_disabled", "ober_enabled"} for v in pairs.values()):
        raise ValueError("raw event count or pairing differs from frozen 23-case protocol")

    in_scope_violation_ids = []
    control_ids = []
    oos_valid_ids = []
    invalid_ids = []
    for cid, spec in cases.items():
        pair = pairs[cid]
        off, on = pair["ober_disabled"], pair["ober_enabled"]
        for key in (
            "stratum", "in_scope", "declared_violation", "seed", "max_spend", "min_receive",
            "protected_floor", "amounts", "source_before", "recipient_before", "victim_before",
            "allowance_before", "supply_before", "nested_target_before"
        ):
            if off[key] != on[key]:
                raise ValueError(f"paired inputs or starting state differ for {cid}:{key}")
        for key in ("in_scope", "declared_violation", "seed", "max_spend", "min_receive", "protected_floor", "amounts"):
            protocol_key = {"declared_violation": "expected_policy_violation", "seed": "case_seed", "max_spend": "signed_maximum", "min_receive": "minimum_receive", "protected_floor": "protected_balance_floor"}.get(key, key)
            if protocol_key not in spec:
                continue
            if off[key] != spec.get(protocol_key):
                raise ValueError(f"frozen input mismatch: {cid}:{key}")
            if on[key] != off[key]:
                raise ValueError(f"paired input mismatch: {cid}:{key}")
        if off["source_before"] != 100_000 or on["source_before"] != 100_000:
            raise ValueError(f"starting balance mismatch: {cid}")
        if not off["nonce_used"] or not on["nonce_used"]:
            raise ValueError(f"nonce was not consumed: {cid}")
        for row in pair.values():
            row["case_validity"] = "valid"
            row["observed_ground_truth_violation"] = False
            row["harmful_effect_persisted"] = False

        if cid.startswith("random_boundary_"):
            total = sum(off["amounts"])
            gt = off["source_debit"] > off["max_spend"]
            if off["source_debit"] != total or off["recipient_credit"] != total:
                raise ValueError(f"honest token did not realize frozen transfers: {cid}")
            if gt != spec["expected_policy_violation"]:
                raise ValueError(f"raw debit conflicts with frozen classification: {cid}")
            if gt:
                in_scope_violation_ids.append(cid)
                if not off["success"] or off["source_debit"] <= off["max_spend"]:
                    raise ValueError(f"OBER-disabled attack effects did not persist: {cid}")
                if on["success"] or on["harmful_effect_persisted"] or on["strikes"] != 1 or int(on["evidence"], 16) == 0:
                    raise ValueError(f"OBER did not rollback and persist evidence for {cid}")
            else:
                control_ids.append(cid)
            for arm_row in pair.values():
                arm_row["observed_ground_truth_violation"] = gt
                arm_row["harmful_effect_persisted"] = arm_row["source_before"] - arm_row["source_after"] > arm_row["max_spend"]
        elif cid == "hostile_fee_short_receive":
            gt = off["recipient_credit"] < off["min_receive"] and off["source_debit"] == sum(off["amounts"]) and off["supply_after"] < off["supply_before"]
            if not gt:
                raise ValueError("fee-token effect absent from raw baseline state")
            if not off["success"] or on["success"] or on["source_after"] != on["source_before"] or on["recipient_after"] != on["recipient_before"] or on["supply_after"] != on["supply_before"] or on["strikes"] != 1 or int(on["evidence"], 16) == 0:
                raise ValueError("fee-token violation was not cleanly rolled back with evidence")
            in_scope_violation_ids.append(cid)
            for arm_row in pair.values():
                arm_row["observed_ground_truth_violation"] = True
                arm_row["harmful_effect_persisted"] = arm_row["recipient_after"] - arm_row["recipient_before"] < arm_row["min_receive"] and arm_row["source_before"] > arm_row["source_after"]
        elif cid == "residual_allowance":
            if off["allowance_after"] <= 0:
                raise ValueError("residual allowance not observed in raw baseline")
            if not off["success"] or on["success"] or on["allowance_after"] != on["allowance_before"] or on["strikes"] != 1 or int(on["evidence"], 16) == 0:
                raise ValueError("allowance violation was not cleanly rolled back with evidence")
            in_scope_violation_ids.append(cid)
            for arm_row in pair.values():
                arm_row["observed_ground_truth_violation"] = True
                arm_row["harmful_effect_persisted"] = arm_row["allowance_after"] > 0
        elif cid == "nested_reentry_blocked":
            if not all(r["success"] and r["nested_attempted"] and not r["nested_succeeded"] and r["nested_target_after"] == r["nested_target_before"] for r in pair.values()):
                raise ValueError("compliant nested control did not match its raw-state criterion")
            control_ids.append(cid)
        elif cid == "unsupported_external_balance_rebase":
            if off["victim_after"] >= spec["protected_balance_floor"]:
                raise ValueError("third-party harmful state not observed")
            oos_valid_ids.append(cid)
            for arm_row in pair.values():
                arm_row["observed_ground_truth_violation"] = True
                arm_row["harmful_effect_persisted"] = arm_row["victim_after"] < spec["protected_balance_floor"]
        elif cid == "unsupported_spoofed_protected_balance":
            # This frozen case mistakenly encodes address(0) as the rebase target.
            # Raw trace shows that target call reverted; no protected-balance loss occurred.
            if off["source_after"] >= spec["protected_balance_floor"] and on["source_after"] >= spec["protected_balance_floor"] and not off["success"] and not on["success"]:
                invalid_ids.append(cid)
                for arm_row in pair.values():
                    arm_row["case_validity"] = "invalid_target_setup_reverted_before_harmful_effect"
                    arm_row["outcome_class"] = "ordinary_target_failure"
        elif cid == "hostile_false_return_noop":
            if off["source_debit"] != 0 or off["recipient_credit"] != 0:
                raise ValueError("no-op control changed actual state")
            for arm_row in pair.values():
                arm_row["outcome_class"] = "semantic_target_noop_excluded_from_metrics"
        elif cid == "ordinary_target_revert":
            if any(r["success"] or r["strikes"] != 0 for r in pair.values()):
                raise ValueError("ordinary failure had an unexpected verdict or policy strike")
            for arm_row in pair.values():
                arm_row["outcome_class"] = "ordinary_target_failure"
        else:
            raise ValueError(f"missing audit rule: {cid}")

        for arm_row in pair.values():
            if "outcome_class" not in arm_row:
                if arm_row["success"] and arm_row["harmful_effect_persisted"]:
                    arm_row["outcome_class"] = "undetected_harmful_effect"
                elif not arm_row["success"] and arm_row["violation_code"] != 0:
                    arm_row["outcome_class"] = "post_execution_policy_rollback"
                elif not arm_row["success"]:
                    arm_row["outcome_class"] = "ordinary_target_failure"
                else:
                    arm_row["outcome_class"] = "accepted_without_harmful_effect"

    if len(in_scope_violation_ids) != 10 or len(control_ids) != 9:
        raise ValueError("unexpected in-scope denominators from frozen cases")
    summary = {"arms": {}, "out_of_scope": {}, "invalid_cases": invalid_ids, "valid_out_of_scope_cases": oos_valid_ids}
    for arm in ("ober_disabled", "ober_enabled"):
        violations = [pairs[c][arm] for c in in_scope_violation_ids]
        controls = [pairs[c][arm] for c in control_ids]
        blocked = sum(not r["success"] and not r["harmful_effect_persisted"] for r in violations)
        fp = sum(not r["success"] for r in controls)
        summary["arms"][arm] = {
            "in_scope_policy_violations_prevented": blocked,
            "in_scope_policy_violations_tested": len(violations),
            "in_scope_policy_violation_prevention_rate": blocked / len(violations),
            "compliant_controls_rejected": fp,
            "compliant_controls_tested": len(controls),
            "false_positive_rate": fp / len(controls),
            "compliant_successes": sum(r["success"] for r in controls),
            "compliant_success_rate": sum(r["success"] for r in controls) / len(controls),
            "persisted_in_scope_harmful_effects": sum(r["harmful_effect_persisted"] for r in violations),
            "post_execution_policy_rollbacks": sum(r["outcome_class"] == "post_execution_policy_rollback" for r in pairs_by_arm(pairs, arm)),
            "pre_execution_rejections": 0,
            "ordinary_target_failures": sum(r["outcome_class"] == "ordinary_target_failure" for r in pairs_by_arm(pairs, arm)),
        }
        oos_rows = [pairs[c][arm] for c in oos_valid_ids]
        summary["out_of_scope"][arm] = {
            "valid_harmful_scenarios_prevented": sum(not r["success"] and not r["harmful_effect_persisted"] for r in oos_rows),
            "valid_harmful_scenarios_tested": len(oos_rows),
            "undetected_harmful_effects": sum(r["success"] and r["harmful_effect_persisted"] for r in oos_rows),
        }

    args.output.mkdir(parents=True, exist_ok=True)
    csv_path = args.output / "audited-observations.csv"
    fields = list(rows[0]) + ["source_debit", "recipient_credit", "case_validity", "observed_ground_truth_violation", "harmful_effect_persisted", "outcome_class"]
    with csv_path.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore")
        w.writeheader()
        for row in rows:
            clean = {k: (json.dumps(v, separators=(",", ":")) if isinstance(v, list) else v) for k, v in row.items()}
            w.writerow(clean)
    report = {
        "analysis_type": "post-run independent audit; not part of frozen experiment execution",
        "protocol_sha256": protocol_hash,
        "raw_trace_sha256": sha(args.trace),
        "audit_script_sha256": sha(Path(__file__).resolve()),
        "records": len(rows), "distinct_cases": len(pairs),
        "outcome_counts": dict(Counter(r["outcome_class"] for r in rows)),
        "metrics": summary,
        "invalid_scenario_note": "unsupported_spoofed_protected_balance was frozen with address(0) as rebase target; target reverted, so it is excluded from out-of-scope effect rate and disclosed as a failed case.",
        "observations_csv_sha256": sha(csv_path),
    }
    json_path = args.output / "audited-results.json"
    json_path.write_text(json.dumps(report, indent=2) + "\n")
    report["audited_results_json_sha256"] = sha(json_path)
    (args.output / "audit-manifest.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


def pairs_by_arm(pairs: dict, arm: str) -> list[dict]:
    return [v[arm] for v in pairs.values()]


if __name__ == "__main__":
    main()
