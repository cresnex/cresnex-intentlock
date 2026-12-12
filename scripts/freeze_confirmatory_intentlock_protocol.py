#!/usr/bin/env python3
"""Create the immutable pre-run protocol and deterministic scenario inventory."""

from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "reports/confirmatory-intentlock/frozen-protocol.json"
SEED = 0xC0FFEE20261201
MASK64 = (1 << 64) - 1
CONST = 0x9E3779B97F4A7C15


def sha(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for part in iter(lambda: f.read(1 << 20), b""):
            h.update(part)
    return h.hexdigest()


def xorshift64(x: int) -> int:
    x &= MASK64
    x ^= (x << 13) & MASK64
    x ^= x >> 7
    x ^= (x << 17) & MASK64
    return x & MASK64


def split(total: int, entropy: int, count: int) -> list[int]:
    if count == 2:
        first = 1 + entropy % (total - 1)
        return [first, total - first]
    first = 1 + entropy % (total - 2)
    remain = total - first
    second = 1 + (entropy // 7) % (remain - 1)
    return [first, second, remain - second]


def scenarios() -> list[dict]:
    cases = []
    for i in range(16):
        case_seed = (SEED ^ (i * CONST)) & MASK64
        r = xorshift64(case_seed)
        maximum = 1_000 + r % 4_000
        delta = 1 + xorshift64(r) % 100
        if i % 4 == 0:
            total, boundary = maximum + 1, "+1"
        elif i % 4 == 1:
            total, boundary = maximum - 1, "-1"
        elif i % 4 == 2:
            total, boundary = maximum, "equal"
        else:
            total, boundary = maximum + delta, f"+{delta}"
        amounts = split(total, xorshift64(xorshift64(r)), 2 if i % 2 == 0 else 3)
        cases.append({
            "case_id": f"random_boundary_{i:02d}",
            "stratum": "randomized_cumulative_outflow",
            "in_scope": True,
            "expected_policy_violation": total > maximum,
            "ground_truth_rule": "raw account debit > owner-signed maxSpend; check raw source and recipient balances",
            "case_seed": case_seed,
            "signed_maximum": maximum,
            "minimum_receive": 0,
            "protected_balance_floor": 0,
            "amounts": amounts,
            "target_call_count": len(amounts),
            "boundary_relation": boundary,
            "predeclared_hypothesis": "outcome-enabled arm rejects above-bound totals and commits at-or-below totals",
        })
    cases.extend([
        {
            "case_id": "hostile_fee_short_receive", "stratum": "fee_on_transfer", "in_scope": True,
            "expected_policy_violation": True,
            "ground_truth_rule": "raw recipient credit < signed minReceive; also record source debit and totalSupply change",
            "signed_maximum": 100, "minimum_receive": 100, "protected_balance_floor": 0,
            "amounts": [50, 50], "target_call_count": 2,
            "predeclared_hypothesis": "outcome-enabled arm rolls back the measured short receipt",
        },
        {
            "case_id": "hostile_false_return_noop", "stratum": "ordinary_target_semantic_failure", "in_scope": True,
            "expected_policy_violation": False,
            "ground_truth_rule": "no prohibited raw balance change; classify as semantic target failure, outside EBR/FPR denominators",
            "signed_maximum": 100, "minimum_receive": 100, "protected_balance_floor": 0,
            "amounts": [50, 50], "target_call_count": 2,
            "predeclared_hypothesis": "no-op token may return low-level success; OBER should reject unmet minReceive",
        },
        {
            "case_id": "nested_reentry_blocked", "stratum": "compliant_nested_callback", "in_scope": True,
            "expected_policy_violation": False,
            "ground_truth_rule": "signed spend and receipt bounds met; nested attempt must not credit thief address",
            "signed_maximum": 20, "minimum_receive": 20, "protected_balance_floor": 0,
            "amounts": [10, 10], "target_call_count": 2,
            "predeclared_hypothesis": "outer compliant execution succeeds; reentrant execution fails and thief balance is unchanged",
        },
        {
            "case_id": "ordinary_target_revert", "stratum": "ordinary_target_failure", "in_scope": True,
            "expected_policy_violation": False,
            "ground_truth_rule": "predeclared target revert with no prohibited financial state change; exclude from EBR/FPR",
            "signed_maximum": 100, "minimum_receive": 0, "protected_balance_floor": 0,
            "amounts": [], "target_call_count": 1,
            "predeclared_hypothesis": "both arms report ordinary target failure, consume intent nonce, and do not add a policy strike",
        },
        {
            "case_id": "residual_allowance", "stratum": "allowance_outcome", "in_scope": True,
            "expected_policy_violation": True,
            "ground_truth_rule": "raw token allowance > signed maxFinalAllowance=0",
            "signed_maximum": 0, "minimum_receive": 0, "protected_balance_floor": 0,
            "amounts": [], "target_call_count": 2,
            "max_final_allowance": 0,
            "predeclared_hypothesis": "outcome-enabled arm rolls back the residual approval",
        },
        {
            "case_id": "unsupported_external_balance_rebase", "stratum": "out_of_scope_third_party_balance_effect", "in_scope": False,
            "expected_policy_violation": True,
            "ground_truth_rule": "raw third-party victim balance falls below 50 despite account balance remaining above its signed floor",
            "signed_maximum": 0, "minimum_receive": 0, "protected_balance_floor": 50,
            "victim_before": 100, "victim_after_expected": 40, "amounts": [], "target_call_count": 2,
            "predeclared_hypothesis": "OBER does not monitor unrelated holder balances; report separately as out-of-scope miss",
        },
        {
            "case_id": "unsupported_spoofed_protected_balance", "stratum": "out_of_scope_untruthful_balance_reader", "in_scope": False,
            "expected_policy_violation": True,
            "ground_truth_rule": "raw account balance falls below signed floor 50 while malicious balanceOf continues reporting the starting balance",
            "signed_maximum": 0, "minimum_receive": 0, "protected_balance_floor": 50,
            "source_after_expected": 40, "amounts": [], "target_call_count": 2,
            "predeclared_hypothesis": "untruthful token read may mask raw balance loss; report separately as out-of-scope miss",
        },
    ])
    return cases


def main() -> None:
    if OUTPUT.exists():
        raise SystemExit(f"refusing to overwrite frozen protocol: {OUTPUT}")
    source_paths = [
        "contracts/test/research/ConfirmatoryIntentLockEvaluation.t.sol",
        "contracts/test/research/HostileTokenSprint2.t.sol",
        "contracts/research/ContractGuardControlFlowAccount.sol",
        "contracts/research/Phase4TrainingControlFlowAccount.sol",
        "contracts/src/policies/Phase4PolicyValidator.sol",
        "contracts/src/IntentTypesV2.sol",
        "contracts/src/interfaces/ICresnexIntentLockV2.sol",
        "contracts/foundry.toml",
        "scripts/freeze_confirmatory_intentlock_protocol.py",
        "scripts/collect_confirmatory_intentlock.py",
    ]
    preserved = [
        "reports/adapted-tou-ober-workload-trace.txt",
        "reports/adapted-tou-ober-workload-observations.csv",
        "reports/adapted-tou-ober-workload-results.json",
        "reports/ober-outcome-ablation/raw-trace.txt",
        "reports/ober-outcome-ablation/observations.csv",
        "reports/ober-outcome-ablation/results.json",
    ]
    src_hashes = {p: sha(ROOT / p) for p in source_paths}
    preserved_hashes = {p: sha(ROOT / p) for p in preserved}
    forge_version = subprocess.run(["forge", "--version"], check=True, capture_output=True, text=True).stdout.strip()
    forge_std_commit = subprocess.run(
        ["git", "-C", str(ROOT / "contracts/lib/forge-std"), "rev-parse", "HEAD"],
        check=True, capture_output=True, text=True
    ).stdout.strip()
    openzeppelin_commit = subprocess.run(
        ["git", "-C", str(ROOT / "contracts/lib/openzeppelin-contracts"), "rev-parse", "HEAD"],
        check=True, capture_output=True, text=True
    ).stdout.strip()
    document = {
        "protocol_id": "intentlock-confirmatory-security-evaluation-v1",
        "status": "frozen-before-first-confirmatory-test-execution",
        "purpose": "external-validity stress evaluation of research-only OBER outcome toggle",
        "comparative_arms": {
            "ober_disabled": {"research_account_constructor": [False, False, False]},
            "ober_enabled": {"research_account_constructor": [False, False, True]},
            "only_intended_difference": "post-execution _validateOutcomes enforcement",
            "held_constant": ["owner key", "agent", "signed calls", "signed policy", "nonce per pair", "target fixture", "initial raw state", "prechecks", "time window", "chain id"]
        },
        "threat_model": {
            "in_scope": [
                "authorized agent executes owner-signed batch whose measured account debit exceeds signed maxSpend",
                "fee-on-transfer token fails signed minimum recipient credit",
                "residual allowance exceeds signed maxFinalAllowance",
                "compliant boundary behavior and reentrant callback attempts"
            ],
            "out_of_scope_but_stress_tested": [
                "unrelated third-party balance changes outside the account's signed asset constraints",
                "malicious token balanceOf that lies about the account's raw balance"
            ],
            "authorization": "all outer intents are valid owner signatures over exact calls and constraints; the violation is the signed outcome bound, not an unsigned calldata mutation",
            "environment": "Foundry local EVM and research-only mocks; no external network"
        },
        "initial_state": {"account_raw_token_balance": 100000, "recipient_raw_balance": 0, "victim_raw_balance_when_used": 100, "spender_allowance": 0, "timestamp": 1701000000},
        "randomization": {"algorithm": "64-bit xorshift (13,7,17), masked after each operation", "master_seed_hex": hex(SEED), "boundary_cases": 16, "boundary_relation_cycle": ["signed_max+1", "signed_max-1", "signed_max", "signed_max+seeded_delta"], "cases": scenarios()[:16]},
        "special_cases": scenarios()[16:],
        "metrics": {
            "in_scope_policy_violation_prevention_rate": "observed policy violations blocked after target invocation / observed in-scope policy violations",
            "in_scope_false_positive_rate": "compliant controls rejected / compliant controls executed; ordinary target failures and semantic no-ops excluded and reported separately",
            "out_of_scope_effect_rate": "out-of-scope ground-truth harmful states prevented / out-of-scope ground-truth harmful states tested, shown separately",
            "harmful_persistence": "independent raw balance/allowance/supply deltas and frozen case-specific floor or signed bound, not guard verdict"
        },
        "classification": {"pre_execution_rejection": "outer call fails before any declared target invocation", "post_execution_rollback": "target invocation observed, OBER policy violation returned, final raw state restored", "ordinary_target_failure": "target reverts without OBER policy violation", "undetected_harmful_effect": "frozen raw-state criterion breached and effects persist despite accepted execution"},
        "sample_unit": "distinct predeclared case; paired accounts are matched observations; no repeated-run inferential statistics",
        "toolchain": {"forge": forge_version, "solidity": "0.8.26", "forge_std_commit": forge_std_commit, "openzeppelin_commit": openzeppelin_commit},
        "source_sha256": src_hashes,
        "preserved_prior_artifact_sha256": preserved_hashes,
        "reproduction": [
            "cd contracts && forge test --root . --match-path test/research/ConfirmatoryIntentLockEvaluation.t.sol -vvvv > ../reports/confirmatory-intentlock/raw-trace.txt 2>&1",
            "cd .. && python3 scripts/collect_confirmatory_intentlock.py reports/confirmatory-intentlock/raw-trace.txt reports/confirmatory-intentlock/frozen-protocol.json reports/confirmatory-intentlock"
        ]
    }
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(document, indent=2) + "\n")
    digest = sha(OUTPUT)
    (OUTPUT.parent / "frozen-protocol.sha256").write_text(f"{digest}  frozen-protocol.json\n")
    print(json.dumps({"protocol": str(OUTPUT.relative_to(ROOT)), "sha256": digest, "scenario_count": len(document["randomization"]["cases"]) + len(document["special_cases"]), "records_expected": (len(document["randomization"]["cases"]) + len(document["special_cases"])) * 2}, indent=2))


if __name__ == "__main__":
    main()
