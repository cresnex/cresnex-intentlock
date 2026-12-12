#!/usr/bin/env python3
"""Convert Foundry --json output from the deterministic ContractGuard Phase 1 suite."""
import argparse
import csv
import hashlib
import json
import platform
import subprocess
from datetime import datetime, timezone
from pathlib import Path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True, type=Path, help="Foundry forge test --json output")
    parser.add_argument("--output-prefix", required=True, type=Path)
    args = parser.parse_args()
    raw = json.loads(args.input.read_text())
    snapshots = {}
    test_rows = []
    for suite_name, suite in raw.items():
        for test_name, result in suite.get("test_results", {}).items():
            test_rows.append({"suite": suite_name, "test": test_name, "status": result.get("status")})
            for group, labels in result.get("gas_snapshots", {}).items():
                for label, gas in labels.items():
                    snapshots[label] = int(gas)

    rows = []
    def add(label, scenario, classification, **values):
        arm, nonce = label.split("_")
        rows.append({
            "experiment_id": "contractguard-inspired-phase1",
            "arm": arm,
            "arm_classification": {"A": "authorization_replay", "B": "path_guard", "C": "ober", "D": "path_guard_ober"}[arm],
            "scenario_id": scenario,
            "scenario_class": classification,
            "test_status": values.pop("test_status", "Success"),
            "nonce": int(nonce),
            "execution_gas": snapshots.get(label),
            "precheck_passed": values.pop("precheck_passed", ""),
            "target_execution_reached": values.pop("target_execution_reached", ""),
            "violation_detected": values.pop("violation_detected", ""),
            "detection_type": values.pop("detection_type", ""),
            "execution_blocked": values.pop("execution_blocked", ""),
            "harmful_effect_prevented": values.pop("harmful_effect_prevented", ""),
            "compliant_success": values.pop("compliant_success", ""),
            "false_positive": values.pop("false_positive", ""),
            "rollback_succeeded": values.pop("rollback_succeeded", ""),
            "evidence_returned": values.pop("evidence_returned", ""),
            "evidence_persisted": values.pop("evidence_persisted", ""),
            "evidence_event_persisted": values.pop("evidence_event_persisted", ""),
            "ordinary_target_failure": values.pop("ordinary_target_failure", ""),
            "notes": values.pop("notes", ""),
        })

    name_to_status = {}
    for suite in raw.values():
        for name, result in suite.get("test_results", {}).items():
            name_to_status[name.split("(")[0]] = result.get("status", "Unknown")
    # Same-path financial violation: expected policy is unchanged; runtime mock under-delivers.
    for arm, nonce in [("A", 900), ("B", 900), ("C", 900), ("D", 900)]:
        detected = arm in ("C", "D")
        label = f"{arm}_{nonce}"
        add(label, "same_path_under_delivery", "financial_policy_violation",
            test_status=name_to_status.get({"A":"testA_AuthorizationOnlySamePathFinancialViolationPasses", "B":"testB_PathGuardSamePathFinancialViolationPasses", "C":"testC_OBERDetectsRollsBackAndPersistsEvidence", "D":"testD_PathGuardAndOBERDetectsRollsBackAndPersistsEvidence"}[arm], "Unknown"),
            precheck_passed=True, target_execution_reached=True, violation_detected=detected,
            detection_type="financial_outcome" if detected else "none", execution_blocked=detected, harmful_effect_prevented=detected, compliant_success="", false_positive=False,
            rollback_succeeded=detected, evidence_returned=detected, evidence_persisted=detected, evidence_event_persisted=detected,
            notes="A/B allow same-profile under-delivery; C/D report MinOutputNotMet and preserve outer evidence.")
    # Normal same-path success; one snapshot per arm in the aggregate Foundry test.
    for arm, nonce in zip("ABCD", [910, 910, 910, 910]):
        add(f"{arm}_{nonce}", "same_path_compliant", "benign_control",
            test_status=name_to_status.get(f"test{arm}_CompliantSamePathSucceeds", "Unknown"),
            precheck_passed=True, target_execution_reached=True, violation_detected=False,
            detection_type="none", execution_blocked=False, harmful_effect_prevented=False, compliant_success=True, false_positive=False,
            rollback_succeeded=False, evidence_returned=False, evidence_persisted=False)
    # A previously unseen but policy-compliant router path tests profile false positives.
    for arm, nonce in [("B", 904), ("D", 914)]:
        add(f"{arm}_{nonce}", "held_out_compliant_path", "abnormal_path_control",
            test_status=name_to_status.get(f"test{arm}_AbnormalButPolicyCompliantPathIsBlockedBeforeTarget", "Unknown"),
            precheck_passed=True, target_execution_reached=False, violation_detected=True,
            detection_type="path_anomaly", execution_blocked=True, harmful_effect_prevented=False, compliant_success=False, false_positive=True,
            rollback_succeeded=True, evidence_returned=True, evidence_persisted=False, evidence_event_persisted=True,
            notes="Safe-profile membership rejects an approved alternate path; this is a path false positive.")
    # Arm C controls for a legitimate alternate path and an ordinary router revert.
    add("C_905", "alternate_path_compliant", "benign_control",
        test_status=name_to_status.get("testC_AlternateCompliantPathSucceedsAndOrdinaryTargetFailureIsNotPolicyEvidence", "Unknown"),
        precheck_passed=True, target_execution_reached=True, violation_detected=False,
        detection_type="none", execution_blocked=False, harmful_effect_prevented=False, compliant_success=True, false_positive=False,
        rollback_succeeded=False, evidence_returned=False, evidence_persisted=False)
    add("C_906", "ordinary_target_revert", "target_failure_control",
        test_status=name_to_status.get("testC_AlternateCompliantPathSucceedsAndOrdinaryTargetFailureIsNotPolicyEvidence", "Unknown"),
        precheck_passed=True, target_execution_reached=True, violation_detected=False,
        detection_type="target_failure", execution_blocked=True, harmful_effect_prevented=True, compliant_success=False, false_positive=False,
        rollback_succeeded=True, evidence_returned=True, evidence_persisted=False, evidence_event_persisted=True,
        ordinary_target_failure=True,
        notes="Target reverts after entering; isolated state rolls back, nonce remains consumed, no policy strike/record.")

    args.output_prefix.parent.mkdir(parents=True, exist_ok=True)
    csv_path = args.output_prefix.with_suffix(".csv")
    json_path = args.output_prefix.with_suffix(".json")
    with csv_path.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    commit = subprocess.run(["git", "rev-parse", "HEAD"], check=False, capture_output=True, text=True).stdout.strip()
    source_paths = [
        "contracts/research/ContractGuardComparativeAccount.sol",
        "contracts/test/research/ContractGuardComparative.t.sol",
        "contracts/src/CresnexIntentLockAccountV2.sol",
        "contracts/src/policies/Phase4PolicyValidator.sol",
        "contracts/src/mocks/MockUniswapV3Router.sol",
        "scripts/contractguard/collect_phase1.py",
    ]
    source_hashes = {name: hashlib.sha256(Path(name).read_bytes()).hexdigest() for name in source_paths}
    forge_version = subprocess.run(["forge", "--version"], check=False, capture_output=True, text=True).stdout.strip()
    under_delivery = {r["arm"]: r["execution_gas"] for r in rows if r["scenario_id"] == "same_path_under_delivery"}
    baseline_gas = under_delivery.get("A")
    summary = {
        "experiment_id": "contractguard-inspired-phase1",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "commit": commit,
        "source_sha256": source_hashes,
        "host_platform": platform.platform(),
        "foundry_version": forge_version,
        "solc_version": "0.8.26",
        "optimizer": {"enabled": True, "runs": 200, "via_ir": True},
        "chain_id": 31337,
        "nonce_policy": "same nonce within each matched scenario across arms",
        "methodology": "adapted ContractGuard-inspired path profiling; not a faithful reproduction",
        "source_input": str(args.input),
        "forge_suites": test_rows,
        "row_count": len(rows),
        "rows": rows,
        "metrics": {
            "financial_violation_cases": sum(r["scenario_class"] == "financial_policy_violation" for r in rows),
            "financial_violation_detections": sum(r["scenario_class"] == "financial_policy_violation" and r["violation_detected"] is True for r in rows),
            "compliant_successes": sum(r["scenario_class"] == "benign_control" and r["compliant_success"] is True for r in rows),
            "abnormal_path_false_positives": sum(r["scenario_class"] == "abnormal_path_control" and r["false_positive"] is True for r in rows),
            "evidence_persisted_financial_violations": sum(r["scenario_class"] == "financial_policy_violation" and r["evidence_persisted"] is True for r in rows),
            "per_arm": {
                arm: {
                    "financial_violation_detection_recall": sum(r["arm"] == arm and r["scenario_id"] == "same_path_under_delivery" and r["violation_detected"] is True for r in rows) / max(1, sum(r["arm"] == arm and r["scenario_id"] == "same_path_under_delivery" for r in rows)),
                    "path_anomaly_detection_rate": sum(r["arm"] == arm and r["scenario_class"] == "abnormal_path_control" and r["detection_type"] == "path_anomaly" for r in rows) / max(1, sum(r["arm"] == arm and r["scenario_class"] == "abnormal_path_control" for r in rows)),
                    "compliant_success_rate": sum(r["arm"] == arm and r["scenario_class"] == "benign_control" and r["compliant_success"] is True for r in rows) / max(1, sum(r["arm"] == arm and r["scenario_class"] == "benign_control" for r in rows)),
                    "held_out_path_false_positive_rate": sum(r["arm"] == arm and r["scenario_class"] == "abnormal_path_control" and r["false_positive"] is True for r in rows) / max(1, sum(r["arm"] == arm and r["scenario_class"] == "abnormal_path_control" for r in rows)),
                    "under_delivery_gas": under_delivery.get(arm),
                    "under_delivery_gas_overhead_vs_A": (under_delivery[arm] / baseline_gas - 1) if baseline_gas and under_delivery.get(arm) else None,
                } for arm in "ABCD"
            },
        },
        "limitations": ["Single deterministic workload; no statistical inference.", "Test suite assertions establish the scenario outcomes; collector does not independently decode EVM state.", "Path representation is a local context-tagged call-path hash, not ContractGuard's full published instrumentation."],
    }
    json_path.write_text(json.dumps(summary, indent=2) + "\n")
    print(f"wrote {csv_path} ({len(rows)} rows)")
    print(f"wrote {json_path}")


if __name__ == "__main__":
    main()
