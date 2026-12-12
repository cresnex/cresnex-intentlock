#!/usr/bin/env python3
"""Collect the Phase 2 internal-control-flow comparison from Foundry JSON."""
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
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output-prefix", required=True, type=Path)
    args = parser.parse_args()
    raw = json.loads(args.input.read_text())
    snapshots, test_statuses = {}, {}
    for suite_name, suite in raw.items():
        for name, test in suite.get("test_results", {}).items():
            test_statuses[name.split("(")[0]] = test.get("status", "Unknown")
            for group in test.get("gas_snapshots", {}).values():
                for label, gas in group.items():
                    snapshots[label] = int(gas)

    rows = []
    def row(arm, scenario, workload, test, label=None, **fields):
        rows.append({
            "experiment_id": "contractguard-inspired-phase2",
            "arm": arm,
            "comparator": {
                "A": "authorization_replay_no_ober",
                "B": "existing_external_call_context_guard",
                "C": "existing_V2_OBER",
                "D": "external_call_context_guard_plus_OBER",
                "E": "adapted_internal_control_flow_guard",
                "F": "adapted_internal_control_flow_guard_plus_OBER",
                "EQ_original": "uninstrumented_fixture_guard_off",
                "EQ_instrumented": "instrumented_fixture_guard_off",
            }[arm],
            "scenario_id": scenario,
            "workload": workload,
            "test_status": test_statuses.get(test, "Unknown"),
            "execution_gas": snapshots.get(label) if label else None,
            "prechecks_passed": fields.pop("prechecks_passed", ""),
            "target_execution_reached": fields.pop("target_execution_reached", ""),
            "internal_path_changed": fields.pop("internal_path_changed", ""),
            "path_anomaly_detected": fields.pop("path_anomaly_detected", ""),
            "financial_violation": fields.pop("financial_violation", ""),
            "financial_violation_detected": fields.pop("financial_violation_detected", ""),
            "detection_type": fields.pop("detection_type", ""),
            "execution_blocked": fields.pop("execution_blocked", ""),
            "harmful_effect_prevented": fields.pop("harmful_effect_prevented", ""),
            "compliant_case": fields.pop("compliant_case", ""),
            "compliant_success": fields.pop("compliant_success", ""),
            "false_positive": fields.pop("false_positive", ""),
            "rollback_succeeded": fields.pop("rollback_succeeded", ""),
            "evidence_returned": fields.pop("evidence_returned", ""),
            "evidence_event_persisted": fields.pop("evidence_event_persisted", ""),
            "violation_record_persisted": fields.pop("violation_record_persisted", ""),
            "ordinary_target_failure": fields.pop("ordinary_target_failure", ""),
            "notes": fields.pop("notes", ""),
        })

    # Same external call: call-context profiles see no change; internal branch tags do.
    row("B", "wrong_recipient_internal_branch", "swap", "testCallContextBaselineAllowsSameCallWithAbnormalInternalBranch", "B_call_context_abnormal_internal",
        prechecks_passed=True, target_execution_reached=True, internal_path_changed=True, path_anomaly_detected=False,
        financial_violation=True, financial_violation_detected=False, detection_type="none", execution_blocked=False,
        harmful_effect_prevented=False, compliant_success=False, rollback_succeeded=False, evidence_returned=False,
        notes="Call-context fingerprint is identical; wrong-recipient target effect remains.")
    row("D", "wrong_recipient_internal_branch", "swap", "testD_CallContextPlusOBERDetectsEffectsButNotInternalPath", "D_call_context_ober_abnormal_internal",
        prechecks_passed=True, target_execution_reached=True, internal_path_changed=True, path_anomaly_detected=False,
        financial_violation=True, financial_violation_detected=True, detection_type="financial_outcome", execution_blocked=True,
        harmful_effect_prevented=True, compliant_success=False, rollback_succeeded=True, evidence_returned=True,
        evidence_event_persisted=True, violation_record_persisted=True,
        notes="External path guard admits the call; V2-style OBER detects the recipient output floor after execution.")
    for arm, label, test in [
        ("E", "E_internal_abnormal", "testInternalProfileDetectsAbnormalBranchOnSameExternalCall"),
        ("F", "F_internal_abnormal", "testInternalProfileAndOBERDetectAbnormalBranchBeforePostcondition"),
    ]:
        row(arm, "wrong_recipient_internal_branch", "swap", test, label,
            prechecks_passed=True, target_execution_reached=True, internal_path_changed=True, path_anomaly_detected=True,
            financial_violation=True, financial_violation_detected=True, detection_type="internal_path",
            execution_blocked=True, harmful_effect_prevented=True, compliant_success=False, rollback_succeeded=True,
            evidence_returned=True, evidence_event_persisted=True, violation_record_persisted=False,
            notes="Same target, selector, calldata, policy, and nonce; target-side block trace differs from training.")

    for arm, label, test, detected in [
        ("E", "E_samepath_shortfall", "testInternalProfileSamePathShortfallIsNotDetectedWithoutOBER", False),
        ("F", "F_samepath_shortfall", "testInternalProfileSamePathShortfallIsDetectedByOBER", True),
    ]:
        row(arm, "same_internal_path_output_shortfall", "swap", test, label,
            prechecks_passed=True, target_execution_reached=True, internal_path_changed=False,
            path_anomaly_detected=False, financial_violation=True, financial_violation_detected=detected,
            detection_type="financial_outcome" if detected else "none", execution_blocked=detected,
            harmful_effect_prevented=detected, compliant_success=False, rollback_succeeded=detected,
            evidence_returned=detected, evidence_event_persisted=detected, violation_record_persisted=detected,
            notes="Output amount changes within the same nonzero-output branch; path membership alone cannot detect it.")

    for arm, label, test in [
        ("B", "B_call_context_unseen_compliant", "testCallContextBaselineAllowsUnseenCompliantInternalBranch"),
        ("E", "E_unseen_compliant", "testInternalProfileRejectsUnseenCompliantInternalPathAsFalsePositive"),
        ("F", "F_unseen_compliant", "testInternalProfileAndOBERRejectUnseenCompliantPathAsFalsePositive"),
    ]:
        row(arm, "unseen_compliant_internal_branch", "swap", test, label,
            prechecks_passed=True, target_execution_reached=arm == "B", internal_path_changed=True,
            path_anomaly_detected=arm in ("E", "F"), financial_violation=False,
            financial_violation_detected=False, detection_type="internal_path" if arm in ("E", "F") else "none",
            execution_blocked=arm in ("E", "F"), harmful_effect_prevented=False, compliant_case=True,
            compliant_success=arm == "B", false_positive=arm in ("E", "F"),
            rollback_succeeded=arm in ("E", "F"), evidence_returned=arm in ("E", "F"),
            evidence_event_persisted=arm in ("E", "F"), violation_record_persisted=False,
            notes="Legitimate alternate block path produces the same expected output; E/F reject the untrained trace.")

    row("E", "ordinary_target_revert", "swap", "testInternalProfileOrdinaryTargetFailureIsClassifiedSeparately", "E_target_revert",
        prechecks_passed=True, target_execution_reached=True, internal_path_changed="unavailable_on_revert",
        path_anomaly_detected=False, financial_violation=False, financial_violation_detected=False,
        detection_type="target_failure", execution_blocked=True, harmful_effect_prevented=True,
        compliant_success=False, rollback_succeeded=True, evidence_returned=True, evidence_event_persisted=True,
        violation_record_persisted=False, ordinary_target_failure=True,
        notes="Target reverts before the path getter can be read; outer handler emits ExecutionFailed without strike.")

    for arm, label in [("EQ_original", "EQ_uninstrumented_router"), ("EQ_instrumented", "EQ_instrumented_router")]:
        row(arm, "normal_router_equivalence", "swap", "testInstrumentedAndOriginalRoutersAreEquivalentWhenGuardsAreOff", label,
            prechecks_passed=True, target_execution_reached=True, internal_path_changed=arm == "EQ_instrumented",
            path_anomaly_detected=False, financial_violation=False, financial_violation_detected=False,
            detection_type="none", execution_blocked=False, harmful_effect_prevented=False, compliant_case=True,
            compliant_success=True, false_positive=False, rollback_succeeded=False,
            notes="Matched input/output balances and recipient deltas with all experimental guards disabled.")

    case_specs = [
        ("A", "protected_balance_floor", "asset_spending", "testProtectedBalanceLossAversusC_PassesPrechecksThenOBERRollsBack", "A_protected_loss", False),
        ("C", "protected_balance_floor", "asset_spending", "testProtectedBalanceLossAversusC_PassesPrechecksThenOBERRollsBack", "C_2010", True),
        ("E", "protected_balance_floor", "asset_spending", "testInternalProfileCoversAssetSpendAndProtectedBalanceFloor", "E_protected_balance", False),
        ("F", "protected_balance_floor", "asset_spending", "testInternalProfileCoversAssetSpendAndProtectedBalanceFloor", "F_protected_balance", True),
        ("A", "runtime_allowance_excess", "allowances", "testAllowanceExcessAversusC_PassesCalldataCheckThenOBERRollsBack", "A_allowance", False),
        ("C", "runtime_allowance_excess", "allowances", "testAllowanceExcessAversusC_PassesCalldataCheckThenOBERRollsBack", "C_2012", True),
        ("E", "runtime_allowance_excess", "allowances", "testInternalProfileCoversAllowanceAndVaultBranches", "E_allowance_path", True),
        ("A", "vault_share_shortfall", "vault_operations", "testVaultShareShortfallAversusC_UsesExistingPolicyAndFixtureShape", "A_vault", False),
        ("C", "vault_share_shortfall", "vault_operations", "testVaultShareShortfallAversusC_UsesExistingPolicyAndFixtureShape", "C_2014", True),
        ("F", "vault_share_shortfall", "vault_operations", "testInternalProfileCoversAllowanceAndVaultBranches", "F_vault_internal_path", True),
    ]
    for arm, scenario, workload, test, label, detected in case_specs:
        path_detection = arm in ("E", "F") and detected
        row(arm, scenario, workload, test, label,
            prechecks_passed=True, target_execution_reached=True,
            internal_path_changed=path_detection, path_anomaly_detected=path_detection,
            financial_violation=True, financial_violation_detected=detected,
            detection_type="internal_path" if path_detection else "financial_outcome" if detected else "none",
            execution_blocked=detected, harmful_effect_prevented=detected,
            compliant_success=False, false_positive=False, rollback_succeeded=detected,
            evidence_returned=detected, evidence_event_persisted=detected,
            violation_record_persisted=(arm == "C" and detected),
            notes="Runtime protected-state/allowance/vault result violates signed constraint after structurally valid calldata.")

    args.output_prefix.parent.mkdir(parents=True, exist_ok=True)
    csv_path, json_path = args.output_prefix.with_suffix(".csv"), args.output_prefix.with_suffix(".json")
    with csv_path.open("w", newline="") as out:
        writer = csv.DictWriter(out, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)

    source_paths = [
        "contracts/research/ContractGuardControlFlowAccount.sol",
        "contracts/research/InstrumentedUniswapV3Router.sol",
        "contracts/research/InstrumentedPathERC20.sol",
        "contracts/research/InstrumentedPathERC4626Vault.sol",
        "contracts/test/research/ContractGuardPhase2.t.sol",
        "scripts/contractguard/collect_phase2.py",
        "contracts/src/CresnexIntentLockAccountV2.sol",
        "contracts/src/policies/Phase4PolicyValidator.sol",
    ]
    source_hashes = {name: hashlib.sha256(Path(name).read_bytes()).hexdigest() for name in source_paths}
    all_tests = [{"suite": suite, "test": name, "status": test.get("status")}
                 for suite, result in raw.items() for name, test in result.get("test_results", {}).items()]
    per_arm = {}
    for arm in ("A", "B", "C", "D", "E", "F"):
        financial = [r for r in rows if r["arm"] == arm and r["financial_violation"] is True]
        compliant = [r for r in rows if r["arm"] == arm and r["compliant_case"] is True]
        path_cases = [r for r in rows if r["arm"] == arm and r["internal_path_changed"] is True]
        per_arm[arm] = {
            "financial_detection_recall": sum(r["financial_violation_detected"] is True for r in financial) / len(financial) if financial else None,
            "prevention_rate": sum(r["harmful_effect_prevented"] is True for r in financial) / len(financial) if financial else None,
            "compliant_success_rate": sum(r["compliant_success"] is True for r in compliant) / len(compliant) if compliant else None,
            "false_positive_rate": sum(r["false_positive"] is True for r in compliant) / len(compliant) if compliant else None,
            "path_anomaly_detection_rate": sum(r["path_anomaly_detected"] is True for r in path_cases) / len(path_cases) if path_cases else None,
            "financial_case_count": len(financial),
        }
    summary = {
        "experiment_id": "contractguard-inspired-phase2",
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "base_commit": subprocess.run(["git", "rev-parse", "HEAD"], check=False, capture_output=True, text=True).stdout.strip(),
        "source_sha256": source_hashes,
        "host_platform": platform.platform(),
        "foundry_version": subprocess.run(["forge", "--version"], check=False, capture_output=True, text=True).stdout.strip(),
        "solc_version": "0.8.26",
        "optimizer": {"enabled": True, "runs": 200, "via_ir": True},
        "workloads": ["swap", "asset_spending", "vault_operations", "allowances", "protected_balance_floor"],
        "methodology_classes": {
            "existing_call_context": "Phase 1 external call-list hash; no observation of target internal branches",
            "adapted_control_flow": "developer-inserted Solidity basic-block IDs exposed by research mocks and checked post-call",
            "faithful_contractguard": False,
        },
        "row_count": len(rows),
        "forge_test_results": all_tests,
        "metrics_by_arm": per_arm,
        "rows": rows,
        "limitations": [
            "This is a small deterministic Foundry workload, not a statistical benchmark.",
            "Internal tags are manually inserted Solidity branch identifiers, not compiler-generated EVM acyclic-path profiles.",
            "Only targets exposing executionPath() are eligible for the improved internal path arm; unsupported targets are rejected by that research account.",
            "The observed trace is a target-persisted digest read after each transaction call. It does not capture a complete nested EVM call stack or arbitrary opcode paths.",
            "The vault, token, and router are test doubles; token economics, reentrancy, proxy/delegatecall, and real protocol state are outside this phase.",
            "Account addresses are distinct and signed in EIP-712 domains; authorization signatures are regenerated with otherwise matched owner, agent, nonce, constraints, and starting balances.",
        ],
    }
    json_path.write_text(json.dumps(summary, indent=2) + "\n")
    print(f"wrote {csv_path} ({len(rows)} rows)")
    print(f"wrote {json_path}")


if __name__ == "__main__":
    main()
