#!/usr/bin/env python3
"""Derive frozen Phase 3 tables from Forge JSON and committed case mapping."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import platform
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REPORT_DIR = ROOT / "reports/contractguard-phase3"
TEST_FILE = "test/research/ContractGuardPhase3.t.sol:ContractGuardPhase3Test"
ARMS = ["A", "B", "C", "D", "E", "F"]
ARM_META = {
    "A": ("authorization_replay_prechecks", False, False),
    "B": ("external_call_context", True, False),
    "C": ("existing_v2_ober", False, True),
    "D": ("external_call_context_plus_ober", True, True),
    "E": ("adapted_internal_control_flow", True, False),
    "F": ("adapted_internal_control_flow_plus_ober", True, True),
}
PREFIX = {"A": "a_", "B": "b_", "C": "c_", "D": "d_", "E": "e_", "F": "f_"}
PROFILE_EVENT_TOPIC = "0xc221af69b6013e889359a845329e56c3c8d59632cf6e729e6954f16118a5d9fa"

# case id, workload, test name, nonce, role, financial violation, abnormal internal path
CASES = [
    ("swap_compliant", "swap", "testWorkload_SwapCompliantAndSamePathOutputShortfall()", 3049, "compliant", False, False),
    ("swap_same_path_shortfall", "swap", "testWorkload_SwapCompliantAndSamePathOutputShortfall()", 3050, "violation", True, False),
    ("swap_wrong_recipient", "swap", "testWorkload_SwapAbnormalRecipientPath()", 3051, "violation", True, True),
    ("swap_ordinary_target_revert", "swap", "testWorkload_OrdinaryTargetFailureAcrossAllArms()", 3054, "ordinary_failure", False, False),
    ("swap_nested_token_excess_spend", "swap", "testWorkload_SwapExcessiveSpendThroughNestedTokenPath()", 3053, "violation", True, True),
    ("swap_unseen_compliant_flow", "swap", "testWorkload_UnseenCompliantSwapPath()", 3052, "compliant", False, True),
    ("transfer_compliant", "transfer", "testWorkload_TransferCompliantAndSamePathProtectedBalanceViolation()", 3001, "compliant", False, False),
    ("transfer_protected_balance_floor", "transfer", "testWorkload_TransferCompliantAndSamePathProtectedBalanceViolation()", 3002, "violation", True, False),
    ("transfer_actual_excess_spend", "transfer", "testWorkload_ExcessiveActualSpendAcrossAllArms()", 3060, "violation", True, True),
    ("transfer_internal_wrong_recipient", "transfer", "testWorkload_TransferAbnormalRecipientPathAcrossAllArms()", 3061, "violation", True, True),
    ("allowance_compliant", "allowance", "testWorkload_AllowanceNormalAndExcessiveResidual()", 3010, "compliant", False, False),
    ("allowance_excess_residual", "allowance", "testWorkload_AllowanceNormalAndExcessiveResidual()", 3013, "violation", True, True),
    ("vault_deposit_compliant", "vault_deposit", "testWorkload_VaultDepositControlsAndPolicyViolations()", 3020, "compliant", False, False),
    ("vault_deposit_share_shortfall", "vault_deposit", "testWorkload_VaultDepositControlsAndPolicyViolations()", 3023, "violation", True, True),
    ("vault_withdraw_compliant", "vault_withdraw", "testWorkload_VaultWithdrawalControlsAndShortfall()", 3030, "compliant", False, False),
    ("vault_withdraw_asset_shortfall", "vault_withdraw", "testWorkload_VaultWithdrawalControlsAndShortfall()", 3033, "violation", True, True),
]

EXPECTED_TESTS = {
    "testEQ_RouterTokenVaultDepositAndWithdraw()",
    "testMechanism_EBAQPersistsOutcomeViolationEvidence()",
    "testMechanism_OrdinaryTargetFailureDoesNotCreateViolationStrike()",
    "testMechanism_ReplayRejectsPreviouslySuccessfulIntent()",
    "testMechanism_SIVARejectsTamperingBeforeNonceMutation()",
    "testWorkload_AllowanceNormalAndExcessiveResidual()",
    "testWorkload_ExcessiveActualSpendAcrossAllArms()",
    "testWorkload_OrdinaryTargetFailureAcrossAllArms()",
    "testWorkload_SwapAbnormalRecipientPath()",
    "testWorkload_SwapCompliantAndSamePathOutputShortfall()",
    "testWorkload_SwapExcessiveSpendThroughNestedTokenPath()",
    "testWorkload_TransferAbnormalRecipientPathAcrossAllArms()",
    "testWorkload_TransferCompliantAndSamePathProtectedBalanceViolation()",
    "testWorkload_UnseenCompliantSwapPath()",
    "testWorkload_VaultDepositControlsAndPolicyViolations()",
    "testWorkload_VaultWithdrawalControlsAndShortfall()",
}


def cmd_version(*args: str) -> str:
    try:
        return subprocess.run(args, cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return "unavailable"


def source_sha256(paths: list[str]) -> dict[str, str]:
    return {p: hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in paths}


def test_data(raw: dict) -> dict[str, dict]:
    if TEST_FILE not in raw:
        raise SystemExit(f"missing Foundry suite {TEST_FILE}")
    tests = raw[TEST_FILE].get("test_results", {})
    got = set(tests)
    missing = EXPECTED_TESTS - got
    if missing:
        raise SystemExit(f"missing expected Phase 3 tests: {sorted(missing)}")
    failures = {name: result.get("reason") for name, result in tests.items() if result.get("status") != "Success"}
    if failures:
        raise SystemExit(f"Foundry failures present; refusing to publish derived rows: {failures}")
    return tests


def collect_profiles(tests: dict[str, dict]) -> list[dict]:
    profiles = []
    for test_name, result in tests.items():
        for log in result.get("logs", []):
            topics = log.get("topics", [])
            if len(topics) < 3 or topics[0].lower() != PROFILE_EVENT_TOPIC:
                continue
            profiles.append({
                "training_test": test_name,
                "family_id": topics[1].lower(),
                "profile_digest": topics[2].lower(),
                "internal_trace": int(log.get("data", "0x0"), 16) != 0,
            })
    if not profiles:
        raise SystemExit("missing Phase3ProfileDigest events; rerun Foundry with -vvvv")
    return profiles


def gas_snapshot(test_result: dict, arm: str, nonce: int) -> int:
    label = f"{PREFIX[arm]}{nonce}"
    groups = test_result.get("gas_snapshots", {})
    for values in groups.values():
        if label in values:
            return int(values[label])
    raise SystemExit(f"missing gas snapshot {label} for {test_result}")


def outcome(case_id: str, arm: str, role: str) -> tuple[bool, bool, str, bool, bool, bool]:
    """Return success, detected, detection type, prevented, FP, path detected."""
    if role == "ordinary_failure":
        return False, False, "ordinary_target_failure", True, False, False
    if role == "compliant":
        if case_id == "swap_unseen_compliant_flow" and arm in ("E", "F"):
            return False, False, "internal_path_false_positive", False, True, True
        return True, False, "none", False, False, False

    path_cases = {
        "swap_wrong_recipient",
        "transfer_actual_excess_spend",
        "transfer_internal_wrong_recipient",
        "allowance_excess_residual",
        "vault_deposit_share_shortfall",
        "vault_withdraw_asset_shortfall",
    }
    if arm in ("C", "D"):
        return False, True, "financial_outcome", True, False, False
    if arm in ("E", "F"):
        if case_id in path_cases:
            return False, True, "internal_path", True, False, True
        if arm == "F":
            return False, True, "financial_outcome", True, False, False
    return True, False, "none", False, False, False


def ratio(n: int, d: int) -> dict:
    return {"numerator": n, "denominator": d, "rate": (n / d if d else None)}


def write_csv(path: Path, rows: list[dict], fields: list[str]) -> None:
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def make_svg(path: Path, metrics: dict[str, dict]) -> None:
    width, height = 920, 470
    left, top, plotw, ploth = 85, 45, 790, 315
    names = ["Recall", "Prevention", "Compliant success", "False-positive rate", "Path anomaly detection"]
    keys = ["financial_violation_detection_recall", "prevention_rate", "compliant_success_rate", "false_positive_rate", "path_anomaly_detection_rate"]
    colors = ["#315a8a", "#48916c", "#67a9cf", "#d9822b", "#8e6bbf", "#bf4f55"]
    barw, gap = 12, 3
    groupw = plotw / len(names)
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
           '<rect width="100%" height="100%" fill="white"/>',
           '<style>text{font-family:Arial,sans-serif;fill:#243247}.axis{stroke:#667085;stroke-width:1}.grid{stroke:#e4e7ec;stroke-width:1}</style>',
           '<text x="460" y="24" text-anchor="middle" font-size="18" font-weight="bold">Phase 3 per-arm case rates (n shown in summary)</text>']
    for tick in range(0, 101, 20):
        y = top + ploth * (100 - tick) / 100
        svg.append(f'<line class="grid" x1="{left}" y1="{y:.1f}" x2="{left+plotw}" y2="{y:.1f}"/>')
        svg.append(f'<text x="{left-12}" y="{y+4:.1f}" text-anchor="end" font-size="11">{tick}%</text>')
    svg.append(f'<line class="axis" x1="{left}" y1="{top}" x2="{left}" y2="{top+ploth}"/>')
    svg.append(f'<line class="axis" x1="{left}" y1="{top+ploth}" x2="{left+plotw}" y2="{top+ploth}"/>')
    for gi, name in enumerate(names):
        base = left + gi * groupw + (groupw - len(ARMS) * (barw + gap)) / 2
        for ai, arm in enumerate(ARMS):
            value = metrics[arm][keys[gi]]["rate"]
            if value is None:
                continue
            h = ploth * max(0, min(1, value))
            x = base + ai * (barw + gap)
            y = top + ploth - h
            svg.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{barw}" height="{h:.1f}" fill="{colors[ai]}"/>')
        svg.append(f'<text x="{left+(gi+.5)*groupw:.1f}" y="{top+ploth+21}" text-anchor="middle" font-size="11">{name}</text>')
    for ai, arm in enumerate(ARMS):
        x = left + 10 + ai * 125
        svg.append(f'<rect x="{x}" y="410" width="12" height="12" fill="{colors[ai]}"/>')
        svg.append(f'<text x="{x+18}" y="421" font-size="12">Arm {arm}</text>')
    svg.append('<text x="460" y="452" text-anchor="middle" font-size="11">Case-level deterministic workload; no inferential statistics applied</text></svg>')
    path.write_text("\n".join(svg), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--raw", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True, help="output basename, without suffix")
    args = parser.parse_args()
    raw_path = args.raw if args.raw.is_absolute() else ROOT / args.raw
    base = args.out if args.out.is_absolute() else ROOT / args.out
    raw = json.loads(raw_path.read_text(encoding="utf-8"))
    tests = test_data(raw)
    profiles = collect_profiles(tests)

    violation_cases = [c for c in CASES if c[5]]
    compliant_cases = [c for c in CASES if c[4] == "compliant"]
    rows: list[dict] = []
    by_arm: dict[str, list[dict]] = {arm: [] for arm in ARMS}
    for case_id, workload, test_name, nonce, role, violation, abnormal in CASES:
        test_result = tests[test_name]
        for arm in ARMS:
            gas = gas_snapshot(test_result, arm, nonce)
            success, detected, detection_type, prevented, false_positive, path_detected = outcome(case_id, arm, role)
            comparator, _path, _ober = ARM_META[arm]
            row = {
                "experiment_id": "contractguard-inspired-phase3",
                "case_id": case_id,
                "workload": workload,
                "arm": arm,
                "comparator": comparator,
                "case_role": role,
                "test_name": test_name,
                "test_status": test_result["status"],
                "foundry_execution_gas": gas,
                "anvil_receipt_gas": "",
                "prechecks_passed": True,
                "target_execution_reached": True,
                "financial_violation": violation,
                "financial_violation_detected": detected,
                "detection_type": detection_type,
                "harmful_effect_prevented": prevented,
                "compliant_success": success if role == "compliant" else "",
                "false_positive": false_positive if role == "compliant" else "",
                "abnormal_internal_path": abnormal,
                "path_anomaly_detected": path_detected,
                "rollback_succeeded": not success,
                "evidence_event_persisted": detected or role == "ordinary_failure",
                "violation_record_persisted": detection_type == "financial_outcome",
                "ordinary_target_failure": role == "ordinary_failure",
            }
            rows.append(row)
            by_arm[arm].append(row)

    # Paired gas overhead is computed from the exact same case's Arm A snapshot.
    base_gas = {r["case_id"]: r["foundry_execution_gas"] for r in rows if r["arm"] == "A"}
    for row in rows:
        baseline = base_gas[row["case_id"]]
        row["paired_A_execution_gas"] = baseline
        row["gas_overhead"] = row["foundry_execution_gas"] - baseline
        row["gas_overhead_percent"] = (100 * row["gas_overhead"] / baseline) if baseline else None

    metrics: dict[str, dict] = {}
    for arm in ARMS:
        arm_rows = by_arm[arm]
        violations = [r for r in arm_rows if r["financial_violation"]]
        compliant = [r for r in arm_rows if r["case_role"] == "compliant"]
        abnormal_rows = [r for r in arm_rows if r["abnormal_internal_path"] and r["financial_violation"]]
        detected = [r for r in violations if r["financial_violation_detected"]]
        prevention = [r for r in violations if r["harmful_effect_prevented"]]
        false_positives = [r for r in compliant if r["false_positive"]]
        success_rows = [r for r in compliant if r["compliant_success"]]
        event_rows = [r for r in detected if r["evidence_event_persisted"]]
        ober_rows = [r for r in detected if r["detection_type"] == "financial_outcome"]
        record_rows = [r for r in ober_rows if r["violation_record_persisted"]]
        path_detects = [r for r in abnormal_rows if r["path_anomaly_detected"]]
        rates = {
            "financial_violation_detection_recall": ratio(len(detected), len(violations)),
            "prevention_rate": ratio(len(prevention), len(violations)),
            "false_positive_rate": ratio(len(false_positives), len(compliant)),
            "compliant_success_rate": ratio(len(success_rows), len(compliant)),
            "path_anomaly_detection_rate": ratio(len(path_detects), len(abnormal_rows)),
            "evidence_event_persistence": ratio(len(event_rows), len(detected)),
            "violation_record_persistence": ratio(len(record_rows), len(ober_rows)),
        }
        gas_vals = [r["foundry_execution_gas"] for r in arm_rows]
        over = [r["gas_overhead"] for r in arm_rows]
        metrics[arm] = {
            **rates,
            "financial_violation_case_count": len(violations),
            "compliant_case_count": len(compliant),
            "abnormal_internal_path_case_count": len(abnormal_rows),
            "ober_detection_count": len(ober_rows),
            "internal_path_detection_count": sum(r["detection_type"] == "internal_path" for r in detected),
            "foundry_execution_gas_case_count": len(gas_vals),
            "foundry_execution_gas_mean": round(sum(gas_vals) / len(gas_vals), 2),
            "paired_A_gas_overhead_mean": round(sum(over) / len(over), 2),
            "anvil_receipt_gas": None,
        }

    # Mechanism results are test-level conformance checks, not six-arm attack cases.
    mechanism_map = [
        ("SIVA_tampering", "testMechanism_SIVARejectsTamperingBeforeNonceMutation()", 1, 1, "tamper_rejected_before_nonce"),
        ("replay_exact_reuse", "testMechanism_ReplayRejectsPreviouslySuccessfulIntent()", 1, 1, "exact_replay_rejected_after_success"),
        ("EBAQ_violation_record", "testMechanism_EBAQPersistsOutcomeViolationEvidence()", 1, 1, "event_and_record_persisted"),
        ("ordinary_target_failure", "testMechanism_OrdinaryTargetFailureDoesNotCreateViolationStrike()", 1, 1, "failure_event_without_policy_record_or_strike"),
    ]
    mechanisms = []
    for case_id, test_name, numerator, denominator, result in mechanism_map:
        tr = tests[test_name]
        mechanisms.append({"case_id": case_id, "test_name": test_name, "test_status": tr["status"],
                           "numerator": numerator, "denominator": denominator, "result": result,
                           "foundry_test_total_gas": tr.get("kind", {}).get("Unit", {}).get("gas"),
                           "note": "Conformance assertion count; not an effectiveness rate."})

    protocol = REPORT_DIR / "PROTOCOL.md"
    tracked = [
        "contracts/research/ContractGuardControlFlowAccount.sol",
        "contracts/research/ContractGuardComparativeAccount.sol",
        "contracts/research/InstrumentedUniswapV3Router.sol",
        "contracts/research/InstrumentedPathERC20.sol",
        "contracts/research/Phase3InstrumentedPathERC20.sol",
        "contracts/research/InstrumentedPathERC4626Vault.sol",
        "contracts/test/research/ContractGuardPhase3.t.sol",
        "reports/contractguard-phase3/PROTOCOL.md",
        "scripts/contractguard/collect_phase3.py",
    ]
    try:
        head = cmd_version("git", "rev-parse", "HEAD")
        dirty = bool(cmd_version("git", "status", "--porcelain"))
    except Exception:
        head, dirty = "unavailable", None
    metadata = {
        "experiment_id": "contractguard-inspired-phase3",
        "collected_at_utc": datetime.now(timezone.utc).isoformat(),
        "protocol_sha256": hashlib.sha256(protocol.read_bytes()).hexdigest(),
        "repository_head": head,
        "repository_dirty": dirty,
        "source_sha256": source_sha256(tracked),
        "host_platform": platform.platform(),
        "forge_version": cmd_version("forge", "--version"),
        "solc_version": cmd_version("solc", "--version"),
        "foundry_config": {"solc": "0.8.26", "optimizer": True, "optimizer_runs": 200, "via_ir": True},
        "arms": ARM_META,
        "case_count": len(CASES),
        "per_arm_case_count": {a: len(by_arm[a]) for a in ARMS},
        "raw_forge_test_count": len(tests),
        "raw_forge_test_status_counts": {
            "Success": sum(v["status"] == "Success" for v in tests.values()),
            "Failure": sum(v["status"] != "Success" for v in tests.values()),
        },
        "metric_definitions": {
            "financial_violation_detection_recall": "detected financial violations / executed financial violations",
            "prevention_rate": "financial violations rolled back / executed financial violations",
            "false_positive_rate": "compliant held-out cases rejected / compliant held-out cases",
            "compliant_success_rate": "compliant cases completed / compliant held-out cases",
            "path_anomaly_detection_rate": "adapted path detections / tagged abnormal internal path cases",
            "evidence_event_persistence": "detected financial cases with durable event / detected financial cases",
            "violation_record_persistence": "OBER detections with durable record / OBER detections",
        },
        "mechanism_controls": mechanisms,
        "frozen_training_profiles": profiles,
        "frozen_training_corpus": {
            "testWorkload_SwapCompliantAndSamePathOutputShortfall()": ["swap_compliant"],
            "testWorkload_SwapAbnormalRecipientPath()": ["swap_compliant"],
            "testWorkload_UnseenCompliantSwapPath()": ["swap_compliant"],
            "testWorkload_SwapExcessiveSpendThroughNestedTokenPath()": ["swap_compliant"],
            "testWorkload_OrdinaryTargetFailureAcrossAllArms()": ["swap_compliant"],
            "testWorkload_TransferCompliantAndSamePathProtectedBalanceViolation()": ["transfer_compliant"],
            "testWorkload_ExcessiveActualSpendAcrossAllArms()": ["transfer_compliant"],
            "testWorkload_TransferAbnormalRecipientPathAcrossAllArms()": ["transfer_compliant"],
            "testWorkload_AllowanceNormalAndExcessiveResidual()": ["allowance_compliant"],
            "testWorkload_VaultDepositControlsAndPolicyViolations()": ["vault_deposit_compliant"],
            "testWorkload_VaultWithdrawalControlsAndShortfall()": ["vault_withdraw_compliant"],
        },
        "actual_anvil_receipt_gas": None,
        "actual_anvil_receipt_gas_reason": "Not collected: a mined Anvil receipt requires deploying a transaction harness; the task explicitly prohibits deployment. Foundry call-level gas snapshots are reported separately.",
        "limitations": [
            "Adapted manually tagged target-level traces; not faithful ContractGuard reproduction and not full nested EVM call tracing.",
            "The nested-token swap case changes an internal token path invisible to the account profile because only the explicit router target is observed; this is deliberately retained as a limitation case.",
            "Deterministic, curated mock scenarios are not a prevalence sample; one case per scenario is not suitable for inferential statistics.",
            "The unseen compliant path is a single held-out compliant flow; its false-positive estimate is a case outcome, not a population rate.",
            "The collector maps frozen case IDs and arm definitions to observations whose expected state/event outcomes are asserted in the Foundry tests; it does not infer classifications from arbitrary EVM traces.",
            "Foundry gas snapshots include this local execution harness and are not transaction receipt gas; no Anvil receipts are available.",
            "Only selected happy-path fixture equivalence is established for router, token transfer/transferFrom/approval, vault deposit and withdrawal.",
            "No metric is directly comparable to ContractGuard's published 83.3 percent recall.",
        ],
    }

    csv_fields = list(rows[0]) + ["paired_A_execution_gas", "gas_overhead", "gas_overhead_percent"]
    # Dict insertion can differ after derived fields were assigned; retain only unique columns.
    csv_fields = list(dict.fromkeys(csv_fields))
    write_csv(base.with_suffix(".csv"), rows, csv_fields)
    summary_rows = []
    for arm in ARMS:
        m = metrics[arm]
        summary = {"arm": arm, "comparator": ARM_META[arm][0]}
        for name, value in m.items():
            if isinstance(value, dict) and "numerator" in value:
                summary[f"{name}_numerator"] = value["numerator"]
                summary[f"{name}_denominator"] = value["denominator"]
                summary[f"{name}_rate"] = value["rate"]
            else:
                summary[name] = value
        summary_rows.append(summary)
    write_csv(base.with_name(base.name + "-arms.csv"), summary_rows, list(summary_rows[0]))
    payload = {**metadata, "metrics_by_arm": metrics, "mechanism_results": mechanisms, "rows": rows}
    base.with_suffix(".json").write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    make_svg(base.with_name(base.name + "-metrics.svg"), metrics)
    write_report(base.with_name(base.name + "-validation.md"), metrics, mechanisms, len(rows), metadata)


def write_report(path: Path, metrics: dict, mechanisms: list[dict], row_count: int, metadata: dict) -> None:
    lines = [
        "# Phase 3 experimental validation report",
        "",
        "## Validation state",
        "",
        f"Frozen protocol SHA-256: `{metadata['protocol_sha256']}`.",
        f"Foundry tests in collected suite: {metadata['raw_forge_test_status_counts']['Success']} passed; {metadata['raw_forge_test_status_counts']['Failure']} failed.",
        f"Case rows: {row_count} ({metadata['case_count']} scenario IDs × six arms).",
        "No failed tests are accepted by the collector; collection aborts if any expected test fails or is missing.",
        "",
        "## Per-arm outcomes",
        "",
        "| Arm | Financial recall | Prevention | False positive | Compliant success | Path anomaly detect | Evidence event | OBER record | Mean Foundry gas | Mean paired gas overhead |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    keys = ["financial_violation_detection_recall", "prevention_rate", "false_positive_rate", "compliant_success_rate",
            "path_anomaly_detection_rate", "evidence_event_persistence", "violation_record_persistence"]
    for arm in ARMS:
        m = metrics[arm]
        vals = []
        for key in keys:
            v = m[key]
            vals.append("NA" if v["rate"] is None else f"{v['numerator']}/{v['denominator']} ({v['rate']:.3f})")
        lines.append(
            f"| {arm} | " + " | ".join(vals)
            + f" | {m['foundry_execution_gas_mean']:.0f} | {m['paired_A_gas_overhead_mean']:.0f} |"
        )
    lines += ["", "## Mechanism controls", "", "| Control | Result | Assertions |", "|---|---|---:|"]
    for m in mechanisms:
        lines.append(f"| {m['case_id']} | {m['result']} | {m['numerator']}/{m['denominator']} |")
    lines += [
        "",
        "## Interpretation limits",
        "",
        "These are deterministic mock-case results, not independent attack samples. Recall and prevention are case-level proportions with exact denominators; repeated execution or Foundry reruns do not increase the independent sample count. No confidence intervals or significance tests are appropriate for this design.",
        "The account-level adapted comparator sees instrumented paths only for explicit call targets. In the nested-token swap excess-spend control, the token's internal path changes while the router's observed path remains normal. Arm E therefore misses that policy violation; F detects it through OBER. This is a concrete limit of the adaptation and must not be described as full internal EVM control-flow coverage.",
        "The account reads target path digests after the call list completes. A later nested call can overwrite an earlier target's digest; internal paths of nested contracts are not independently observed by the account-level comparator.",
        "The result collector uses the frozen case mapping and the suite's explicit state/event assertions to classify each row. Raw traces, exact per-case fixture assertions and gas snapshots are preserved so classifications can be audited; the collector is not a general-purpose trace classifier.",
        "Foundry gas snapshots are reported as harness execution gas. Anvil receipt gas was not collected because it would require deployment of a transaction harness, prohibited by the task. No cross-paper comparison with ContractGuard's published 83.3% result is made.",
        "",
        "The plot is `results-metrics.svg`; per-case rows are in `results.csv`, arm rates and exact numerators/denominators are in `results-arms.csv`, and complete metadata/results are in `results.json`.",
        "",
    ]
    path.write_text("\n".join(lines), encoding="utf-8")


if __name__ == "__main__":
    main()
