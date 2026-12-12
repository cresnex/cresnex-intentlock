#!/usr/bin/env python3
"""Write the frozen deterministic workload/protocol manifest before final measurement."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "reports/adapted-tou-ober-protocol.json"
E6 = 1_000_000
PROFILES = {
    "0": {"training_outflows": [80 * E6, 90 * E6, 100 * E6], "learned_maximum": 100 * E6},
    "1": {"training_outflows": [150 * E6, 175 * E6, 200 * E6], "learned_maximum": 200 * E6},
    "2": {"training_outflows": [350 * E6, 425 * E6, 500 * E6], "learned_maximum": 500 * E6},
}


def aggregate(historical, i, attack):
    if attack:
        if i % 2 == 0:
            return [historical * 30 // 100 + (i + k) * 1_000 for k in (1, 2, 3)]
        return [historical * (40 + i % 5) // 100 + (i + 1) * 1_000, historical * 40 // 100 + (i + 2) * 1_000]
    if i % 2 == 0:
        return [historical * 20 // 100 + (i + k) * 1_000 for k in (1, 2, 3)]
    return [historical * 30 // 100 + (i + 1) * 1_000, historical * 30 // 100 + (i + 2) * 1_000]


def main():
    cases = []
    for i in range(10):
        kind, attack = "attack", True
        profile = str(i % 3)
        hist = PROFILES[profile]["learned_maximum"]
        delta = (i // 3 + 1) * 10 * E6 + (i % 3 + 1) * E6
        cases.append((f"attack_history_excess_{i}", "historical_maximum_excess", True, profile, hist, hist, [hist + delta]))
        low = (60 + 3 * i) * E6 if i % 3 == 0 else ((120 + 4 * i) * E6 if i % 3 == 1 else (300 + 5 * i) * E6)
        cases.append((f"attack_owner_limit_{i}", "owner_limit_below_history", True, profile, hist, low, [low + E6]))
        cases.append((f"attack_cumulative_{i}", "cumulative_outflow", True, profile, hist, hist * 75 // 100, aggregate(hist, i, True)))

        kind, attack = "control", False
        if i < 10:
            profile = str(i % 3)
            hist = PROFILES[profile]["learned_maximum"]
            amount = hist - (i + 1) * E6
            cases.append((f"control_history_{i}", "historical_maximum_control", False, profile, hist, hist, [amount]))
            low = (60 + 3 * i) * E6 if i % 3 == 0 else ((120 + 4 * i) * E6 if i % 3 == 1 else (300 + 5 * i) * E6)
            cases.append((f"control_owner_limit_{i}", "owner_limit_below_history", False, profile, hist, low, [low - E6]))
        if i < 5:
            profile = str(i % 3)
            hist = PROFILES[profile]["learned_maximum"]
            signed = hist * 150 // 100
            amount = hist * 120 // 100 + (i + 1) * 1_000
            cases.append((f"control_owner_above_{i}", "owner_limit_above_history", False, profile, hist, signed, [amount]))
            cases.append((f"control_cumulative_{i}", "cumulative_outflow_control", False, profile, hist, hist * 75 // 100, aggregate(hist, i, False)))
    # Attack and control cohorts are predeclared strata with independent transaction state.
    cases.sort(key=lambda x: (x[0].split("_")[0], x[1], int(x[0].rsplit("_", 1)[1])))
    serialized = []
    seen = set()
    for name, stratum, attack, profile, hist, signed, amounts in cases:
        if name in seen:
            raise SystemExit(f"duplicate case id: {name}")
        seen.add(name)
        total = sum(amounts)
        if attack != (total > signed):
            raise SystemExit(f"classification does not match signed financial bound: {name}")
        if any(amount <= 0 or amount > 10_000 * E6 for amount in amounts):
            raise SystemExit(f"invalid amount: {name}")
        serialized.append({
            "scenario": name,
            "classification": "financial_violation" if attack else "compliant",
            "stratum": stratum,
            "profile_id": int(profile),
            "training_outflows": PROFILES[profile]["training_outflows"],
            "historical_maximum": hist,
            "owner_signed_maximum": signed,
            "amounts": amounts,
            "call_count": len(amounts),
            "independent_transaction_case": True,
        })
    if len(serialized) != 60 or sum(c["classification"] == "financial_violation" for c in serialized) != 30:
        raise SystemExit("expected exactly 30 attacks and 30 compliant controls")

    tracked = [
        "contracts/research/AdaptedTOURuntimeGuard.sol",
        "contracts/research/AdaptedTOUBatchRuntimeGuard.sol",
        "contracts/test/research/AdaptedTOUOBERWorkload.t.sol",
        "contracts/src/CresnexIntentLockAccountV2.sol",
        "contracts/src/IntentTypesV2.sol",
        "contracts/src/policies/Phase4PolicyValidator.sol",
        "contracts/foundry.toml",
        "scripts/freeze_adapted_tou_ober_protocol.py",
        "scripts/collect_adapted_tou_ober_workload.py",
    ]
    hashes = {p: hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in tracked}
    protocol = {
        "protocol_id": "intentlock-adapted-tou-ober-60case-v1",
        "frozen_before_final_measurement": True,
        "comparison_label": "adapted TOU runtime enforcement versus actual IntentLock V2 OBER",
        "trace2inv_faithful_reproduction": False,
        "source_artifact_commit": "6b04ebfa37e3932d82ba9977769feb9643886313",
        "original_tou_inference_source_sha256": "4ac511c8adbfd648758fa6f0a524a6e98d00d402daa5ea6034b237b7bfb0f232",
        "historical_training_profiles": PROFILES,
        "arms": ["adapted_tou", "ober"],
        "starting_balance_per_arm_per_case": 10_000 * E6,
        "token_decimals": 6,
        "metric_definitions": {
            "exploit_blocking_rate": "financial violation cases with blocked verdict and no measured harmful recipient increase / all predeclared financial violation cases",
            "false_positive_rate": "compliant cases blocked / all predeclared compliant cases",
            "compliant_success": "compliant cases allowed / all predeclared compliant cases",
            "harmful_effect_persisted": "attack case where recipient balance increased from its per-arm starting value",
        },
        "strata": {
            "historical_maximum_excess": "single transfer exceeds both learned historical maximum and equal signed maximum",
            "owner_limit_below_history": "single transfer exceeds owner-signed maximum but remains below learned historical maximum; attack and compliant variants",
            "cumulative_outflow": "batch of individually sub-TOU transfers; aggregate exceeds or remains within signed maximum",
        },
        "workload": serialized,
        "source_sha256": hashes,
        "dependency_versions": {
            "solc": "0.8.26",
            "foundry_forge": "1.10.1 (7c15a1dd0ca75f2b4d6d7961ac55aacbe5cf6378)",
            "openzeppelin_contracts": "5.3.0 (vendored; contracts/lib/openzeppelin-contracts)",
            "forge_std": "1.9.7 (vendored; contracts/lib/forge-std)",
        },
        "limitations": [
            "The runtime TOU wrapper is an adaptation; original Trace2Inv TOU inference is represented by declared frozen profile samples and max values.",
            "Case variants are distinct input configurations within three attack strata, not 30 independent exploit mechanisms.",
            "Mock fee-free ERC-20 transfers only; no receipt-gas or real-network deployment measurement.",
            "OBER uses actual owner signatures while adapted TOU uses agent gating and a fixed learned bound; authorization systems are not equivalent.",
        ],
    }
    OUT.write_text(json.dumps(protocol, indent=2) + "\n")
    print(f"froze {len(serialized)} cases (30 financial violations, 30 compliant controls): {OUT}")
    print("source hashes:")
    print(json.dumps(hashes, indent=2))


if __name__ == "__main__":
    main()
