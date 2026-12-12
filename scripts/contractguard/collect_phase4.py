#!/usr/bin/env python3
"""Validate Phase 4 emitted observations and derive case metrics from them."""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TEST_FILE = "test/research/ContractGuardPhase4.t.sol:ContractGuardPhase4Test"
ARM_NAMES = {0: "A", 1: "B", 2: "C", 3: "D", 4: "E", 5: "F"}
TOPICS = {
    "case": "0x68e3b3f294e17a13ee2d0cf95e0f95eb8c131924d5d407625ca0f7cb50636087",
    "asset": "0xec0d9daf2b2bd4c792d0512d412591814828c1cb041352c7dfc8045a9345dd75",
    "native": "0xd60c077a7a7caa3c5ae9c9832c6679b130b6b78af29993b7da08f6d07b5f379b",
    "allowance": "0x3a9445250aa61362d77fc79b5e3cba001d76bb1080c10c23c0bba0b9b0cdaee9",
    "profile": "0x5c8215b9a3b7ef8d2ae6d3a35ab23f8807c428dd972c7bf85465e6dfa65a0cc9",
}
ACCOUNT_TOPICS = {
    "0xce225782647e8b9b9ca0ab517ff23480d344df387c7543aaeedc1d8e91275f6a": 1,
    "0x7f12f0190c57ccbf336aa4d4d2d75a0d08dce1cc97b3daebd86bf6db9d095056": 2,
    "0x4aae39c04b40605d9a800c82f3e39eb9f16dd9c341b738f4c4f6d6d2e72e25b5": 4,
    "0xb603ba7a1eaa18ef8573d6a11bb3bb3346a797772f5b13fc357bb4c6740bde7d": 8,
    "0x4b52cd262b61259df2155e0eae1eb49f13e896cc1a6f03d5cb784a6ae3c283c1": 16,
}
EVENT_PERSISTED_MASK = 2 | 4 | 8 | 16


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def words(data: str, count: int) -> list[int]:
    raw = data.removeprefix("0x")
    if len(raw) != count * 64:
        raise ValueError(f"expected {count} ABI words, got {len(raw) // 64}")
    return [int(raw[i * 64 : (i + 1) * 64], 16) for i in range(count)]


def topic_int(topics: list[str], index: int) -> int:
    return int(topics[index], 16)


def topic_address(topics: list[str], index: int) -> str:
    return "0x" + topics[index][-40:].lower()


def data_address(value: int) -> str:
    return "0x" + f"{value:064x}"[-40:]


def event_bits(mask: int) -> list[str]:
    return [name for name, bit in ACCOUNT_TOPICS.items() if mask & bit]


def load_observations(raw: dict, cases: list[dict]) -> tuple[dict, list[dict], dict]:
    if TEST_FILE not in raw:
        raise ValueError(f"missing Forge suite {TEST_FILE}")
    tests = raw[TEST_FILE].get("test_results", {})
    failures = {name: result.get("reason") for name, result in tests.items() if result.get("status") != "Success"}
    if failures:
        raise ValueError(f"Forge failures present: {failures}")
    if len(tests) != 30:
        raise ValueError(f"expected 30 focused Phase 4 tests, found {len(tests)}")
    expected_tests = {c["foundry_test"] for c in cases}
    if not expected_tests.issubset(tests):
        raise ValueError(f"workload tests missing from raw run: {sorted(expected_tests - set(tests))}")
    by_nonce = {int(c["nonce"]): c for c in cases}
    if len(by_nonce) != len(cases):
        raise ValueError("duplicate nonce in frozen workload manifest")

    observations: dict[tuple[int, str], dict] = {}
    profile_rows = []
    raw_account_events: dict[tuple[str, str], list[int]] = defaultdict(list)
    row_test: dict[tuple[int, str], str] = {}

    for test_name, result in tests.items():
        pending_masks: dict[str, int] = defaultdict(int)
        for log in result.get("logs", []):
            topics = [x.lower() for x in log.get("topics", [])]
            if not topics:
                continue
            sig = topics[0]
            if sig in ACCOUNT_TOPICS:
                emitter = log.get("address", "").lower()
                pending_masks[emitter] |= ACCOUNT_TOPICS[sig]
                raw_account_events[(emitter, sig)].append(1)
                continue
            if sig == TOPICS["profile"] and len(topics) >= 3:
                profile_rows.append({
                    "test_name": test_name,
                    "family_id": topics[1],
                    "profile_digest": topics[2],
                    "internal_trace": bool(words(log.get("data", "0x"), 1)[0]),
                })
                continue
            if sig == TOPICS["asset"]:
                if len(topics) != 4:
                    raise ValueError("malformed Phase4AssetObservation topics")
                nonce, arm, token = topic_int(topics, 1), topic_int(topics, 2), topic_address(topics, 3)
                data = words(log.get("data", "0x"), 9)
                key = (nonce, ARM_NAMES.get(arm, "?"))
                if nonce not in by_nonce or arm not in ARM_NAMES:
                    raise ValueError(f"unknown asset observation key {key}")
                obs = observations.setdefault(key, {"nonce": nonce, "arm": ARM_NAMES[arm], "test_name": test_name,
                                                     "account": None, "assets": [], "allowances": [], "events": []})
                if obs["test_name"] != test_name:
                    raise ValueError(f"case nonce {nonce} appears under multiple tests")
                if any(x["token"] == token for x in obs["assets"]):
                    raise ValueError(f"duplicate asset observation {key} token={token}")
                obs["assets"].append({
                    "token": token, "account": data_address(data[0]), "recipient": data_address(data[1]),
                    "max_spend": data[2], "min_receive": data[3], "min_final_balance": data[4],
                    "account_before": data[5], "account_after": data[6],
                    "recipient_before": data[7], "recipient_after": data[8],
                })
                continue
            if sig == TOPICS["allowance"]:
                if len(topics) != 4:
                    raise ValueError("malformed Phase4AllowanceObservation topics")
                nonce, arm, token = topic_int(topics, 1), topic_int(topics, 2), topic_address(topics, 3)
                data = words(log.get("data", "0x"), 5)
                key = (nonce, ARM_NAMES.get(arm, "?"))
                if nonce not in by_nonce or arm not in ARM_NAMES:
                    raise ValueError(f"unknown allowance observation key {key}")
                obs = observations.setdefault(key, {"nonce": nonce, "arm": ARM_NAMES[arm], "test_name": test_name,
                                                     "account": None, "assets": [], "allowances": [], "events": []})
                if any(x["token"] == token for x in obs["allowances"]):
                    raise ValueError(f"duplicate allowance observation {key} token={token}")
                obs["allowances"].append({"token": token, "account": data_address(data[0]),
                                          "spender": data_address(data[1]), "max_final_allowance": data[2],
                                          "allowance_before": data[3], "allowance_after": data[4]})
                continue
            if sig == TOPICS["native"]:
                if len(topics) != 4:
                    raise ValueError("malformed Phase4NativeObservation topics")
                nonce, arm, account = topic_int(topics, 1), topic_int(topics, 2), topic_address(topics, 3)
                data = words(log.get("data", "0x"), 4)
                key = (nonce, ARM_NAMES.get(arm, "?"))
                if nonce not in by_nonce or arm not in ARM_NAMES:
                    raise ValueError(f"unknown native observation key {key}")
                obs = observations.setdefault(key, {"nonce": nonce, "arm": ARM_NAMES[arm], "test_name": test_name,
                                                     "account": None, "assets": [], "allowances": [], "events": []})
                if "native" in obs:
                    raise ValueError(f"duplicate native state observation {key}")
                obs["native"] = {"account": account, "max_spend": data[0], "min_final_balance": data[1],
                                 "balance_before": data[2], "balance_after": data[3]}
                continue
            if sig == TOPICS["case"]:
                if len(topics) != 4:
                    raise ValueError("malformed Phase4CaseObservation topics")
                nonce, arm, account = topic_int(topics, 1), topic_int(topics, 2), topic_address(topics, 3)
                data = words(log.get("data", "0x"), 9)
                key = (nonce, ARM_NAMES.get(arm, "?"))
                if nonce not in by_nonce or arm not in ARM_NAMES:
                    raise ValueError(f"unknown case observation key {key}")
                obs = observations.setdefault(key, {"nonce": nonce, "arm": ARM_NAMES[arm], "test_name": test_name,
                                                     "account": None, "assets": [], "allowances": [], "events": []})
                if "returned_success" in obs:
                    raise ValueError(f"duplicate case observation {key}")
                obs.update({
                    "account": account,
                    "returned_success": bool(data[0]),
                    "prechecks_passed": bool(data[1]),
                    "target_call_observed": bool(data[2]),
                    "evidence_hash": "0x" + f"{data[3]:064x}",
                    "event_mask": data[4],
                    "violation_record_digest": "0x" + f"{data[5]:064x}",
                    "strikes_before": data[6],
                    "strikes_after": data[7],
                    "nonce_used": bool(data[8]),
                })
                raw_mask = pending_masks.pop(account, 0)
                obs["raw_event_mask"] = raw_mask
                obs["events"] = event_bits(raw_mask)
                if raw_mask != obs["event_mask"]:
                    raise ValueError(f"event mask mismatch for {key}: observation={obs['event_mask']} raw={raw_mask}")
                row_test[key] = test_name

    expected_keys = {(int(c["nonce"]), arm) for c in cases for arm in ARM_NAMES.values()}
    actual_keys = set(observations)
    if expected_keys != actual_keys:
        raise ValueError(f"missing observations={sorted(expected_keys-actual_keys)}; unknown={sorted(actual_keys-expected_keys)}")

    for case in cases:
        nonce = int(case["nonce"])
        group = [observations[(nonce, arm)] for arm in ARM_NAMES.values()]
        if any(o["test_name"] != case["foundry_test"] for o in group):
            raise ValueError(f"test-name mismatch for {case['case_id']}")
        for o in group:
            if not all(k in o for k in ("native", "returned_success", "prechecks_passed", "target_call_observed")):
                raise ValueError(f"incomplete observation {(nonce, o['arm'])}")
            if not o["prechecks_passed"] or not o["nonce_used"]:
                raise ValueError(f"prechecks/nonce not observed for {(nonce, o['arm'])}")
            if not o["target_call_observed"]:
                raise ValueError(f"target call expectation failed for {(nonce, o['arm'])}")
            if len(o["assets"]) + len(o["allowances"]) == 0:
                raise ValueError(f"no measured token policy state for {(nonce, o['arm'])}")
            if o["returned_success"]:
                if not (o["event_mask"] & 1) or o["evidence_hash"] != "0x" + "0" * 64:
                    raise ValueError(f"success verdict/evidence inconsistency for {(nonce, o['arm'])}")
                if o["event_mask"] & (2 | 4 | 8 | 16):
                    raise ValueError(f"successful execution also has a rejection event for {(nonce, o['arm'])}")
                if o["violation_record_digest"] != "0x" + "0" * 64:
                    raise ValueError(f"success has a violation record for {(nonce, o['arm'])}")
            else:
                rejection_bits = o["event_mask"] & (2 | 4 | 8 | 16)
                if rejection_bits == 0 or o["evidence_hash"] == "0x" + "0" * 64:
                    raise ValueError(f"failed execution lacks observed rejection evidence for {(nonce, o['arm'])}")
            if bool(o["event_mask"] & 2) != (o["violation_record_digest"] != "0x" + "0" * 64):
                raise ValueError(f"OBER event/record mismatch for {(nonce, o['arm'])}")
            if bool(o["event_mask"] & 2) != (o["strikes_after"] == o["strikes_before"] + 1):
                raise ValueError(f"OBER strike transition mismatch for {(nonce, o['arm'])}")
            if o["event_mask"] & (4 | 8 | 16) and o["strikes_after"] != o["strikes_before"]:
                raise ValueError(f"non-OBER rejection changed strikes for {(nonce, o['arm'])}")
            for a in o["assets"]:
                if a["account"] != o["account"]:
                    raise ValueError(f"asset observation account mismatch for {(nonce, o['arm'])}")
            for a in o["allowances"]:
                if a["account"] != o["account"]:
                    raise ValueError(f"allowance observation account mismatch for {(nonce, o['arm'])}")
            if o["native"]["account"] != o["account"]:
                raise ValueError(f"native observation account mismatch for {(nonce, o['arm'])}")

        # All arms must be initialized from the same measured state and policy semantics.
        reference = group[0]
        for o in group[1:]:
            def semantic_assets(x):
                return [(a["token"], a["recipient"] == x["account"], a["max_spend"], a["min_receive"],
                         a["min_final_balance"], a["account_before"], a["recipient_before"]) for a in x["assets"]]
            def semantic_allowances(x):
                return [(a["token"], a["spender"], a["max_final_allowance"], a["allowance_before"]) for a in x["allowances"]]
            if semantic_assets(o) != semantic_assets(reference) or semantic_allowances(o) != semantic_allowances(reference):
                raise ValueError(f"policy/initial asset state mismatch across arms for {case['case_id']}")
            if (o["native"]["max_spend"], o["native"]["min_final_balance"], o["native"]["balance_before"]) != (
                reference["native"]["max_spend"], reference["native"]["min_final_balance"], reference["native"]["balance_before"]):
                raise ValueError(f"native policy/initial state mismatch across arms for {case['case_id']}")

    return observations, profile_rows, raw_account_events


def policy_satisfied(o: dict) -> bool:
    for a in o["assets"]:
        spend = max(0, a["account_before"] - a["account_after"])
        receive = max(0, a["recipient_after"] - a["recipient_before"])
        if spend > a["max_spend"] or receive < a["min_receive"] or a["account_after"] < a["min_final_balance"]:
            return False
    for a in o["allowances"]:
        if a["allowance_after"] > a["max_final_allowance"]:
            return False
    n = o["native"]
    native_spend = max(0, n["balance_before"] - n["balance_after"])
    if native_spend > n["max_spend"] or n["balance_after"] < n["min_final_balance"]:
        return False
    return True


def effects_unchanged(o: dict) -> bool:
    if o["native"]["balance_before"] != o["native"]["balance_after"]:
        return False
    return all(a["account_before"] == a["account_after"] and a["recipient_before"] == a["recipient_after"]
               for a in o["assets"]) and all(a["allowance_before"] == a["allowance_after"] for a in o["allowances"])


def _gas_snapshot(test: dict, arm: str, nonce: int) -> int | None:
    label = {"A": "a_", "B": "b_", "C": "c_", "D": "d_", "E": "e_", "F": "f_"}[arm] + str(nonce)
    values = [group[label] for group in test.get("gas_snapshots", {}).values() if label in group]
    if len(values) != 1:
        raise ValueError(f"missing or duplicate Foundry gas snapshot {label}")
    return int(values[0])


def _rate(value: dict) -> str:
    if value["rate"] is None:
        return "NA"
    return f"{value['numerator']}/{value['denominator']} ({100*value['rate']:.2f}%)"


def _write_report(path: Path, metrics: dict, row_count: int, profile_count: int,
                  freeze_hash: str, raw_hash: str, anvil_hash: str, trials: list[dict]) -> None:
    lines = [
        "# Phase 4 observation-driven validation report", "",
        "## Validation", "",
        f"Freeze-manifest SHA-256: `{freeze_hash}`.",
        f"Raw Forge SHA-256: `{raw_hash}`.",
        f"Anvil receipt artifact SHA-256: `{anvil_hash}`.",
        f"Validated case-arm observations: {row_count}; frozen profile events: {profile_count}.",
        "All metrics below were derived from validated observation events; expected labels supplied denominators only.",
        "Foundry gas snapshots are diagnostic and excluded from cross-arm performance claims.",
        "Anvil receipt gas is reported separately in `receipt-gas.csv` for three matched E/F swap cases.", "",
        "## Case metrics", "",
        "| Arm | Detection recall | Prevention | False-positive rate | Compliant success | Internal path detection | Event persistence | OBER record persistence |",
        "|---|---:|---:|---:|---:|---:|---:|---:|",
    ]
    keys = ["financial_violation_detection_recall", "prevention_rate", "false_positive_rate",
            "compliant_success_rate", "adapted_internal_path_detection", "evidence_event_persistence",
            "ober_violation_record_persistence"]
    for arm, values in metrics.items():
        lines.append("| " + arm + " | " + " | ".join(_rate(values[k]) for k in keys) + " |")
    lines += [
        "", "## Actual E/F receipt gas sample", "",
        "See `receipt-gas.csv` and `anvil-gas.json` for each execution receipt and separate setup transactions. The six receipt observations cover three swap cases and are descriptive only.",
        f"Mean receipt gas: E {sum(int(x['receipt_gas_used']) for x in trials if x['arm'] == 'E')/3:.0f} / 3 transactions; F {sum(int(x['receipt_gas_used']) for x in trials if x['arm'] == 'F')/3:.0f} / 3 transactions. This mixes successful and reverted application outcomes, so it is descriptive and not a universal overhead estimate.",
        "",
        "## Resolved Phase 3 audit findings",
        "",
        "| Finding | Phase 4 action | Status / remaining limit |",
        "|---|---|---|",
        "| Expected-outcome mapper could supply results | Collector now parses raw Forge observation events and validates raw account logs; expected labels only define frozen scenario roles and denominators, with A/B state checks. | Resolved for recorded fields; the Foundry target-call assertion is an execution-time expectation check. |",
        "| Missing, duplicate or inconsistent rows could pass | Requires the complete 16 × 6 key set; rejects duplicate case, asset and allowance observations and checks event masks, state, nonce, strikes and record consistency. | Resolved for emitted schema; findings remain bounded by the instrumented signed policy state. |",
        "| Sequential Foundry gas snapshots had warm/cold and order confounds | Foundry gas excluded from comparative metrics. Fresh E/F Anvil deployments, setup/training transactions and execution receipts are reported separately. | Partially resolved: receipt gas covers three swaps only. |",
        "| E/F comparison may include other configuration changes | Dedicated assertion confirms same implementation type, owner, path flags and the sole intended outcome-enforcement toggle; collector checks matched signed policy and initial state. | Resolved within tested configuration; account addresses and EIP-712 digests differ by construction. |",
        "| Instrumentation/evidence persistence was not independently demonstrated | Paired fixture equivalence tests and raw event-mask checks; evidence hashes, violation records, nonce and strikes are measured. | Partial coverage: equivalence covers tested paths; Solidity tags are not full EVM tracing. |",
        "| Protocol/result provenance and prior artifact preservation were unclear | Pre-run manifest binds workload, protocol, source, dependencies and tool versions; raw and derived hashes recorded; Phase 1–3 hashes checked before and during collection. | Resolved for this frozen run; local toolchain/platform limits still apply. |",
        "| ContractGuard comparison could be overstated | Protocol explicitly labels comparator as adapted manually tagged mock instrumentation. | Faithful reproduction not performed; no comparison to published recall. |",
        "| Phase 3 protected-balance case had a V2 token-argument error | Corrected only in the Phase 4 test copy and validated against observed token balances. | Resolved in Phase 4 evidence; prior artifact preserved and disclosed. |",
        "",
        "", "## Interpretation and limitations", "",
        "The results describe a deterministic mock workload, not attack prevalence. There is one observation per scenario and no inferential statistics.",
        "The Phase 4 comparator uses manually tagged Solidity paths and does not reproduce ContractGuard bytecode instrumentation. Nested paths not exposed through explicit target calls remain unobserved.",
        "The collector validates observed outcomes, event masks, balances, allowances, nonce use, strikes and records. Frozen expected labels are kept separate and are used only to define denominators and check unguarded controls.",
        "The protected-balance V2 case was corrected in the Phase 4 copy after audit found an account-address/token-address mix-up in the Phase 3 test. Phase 1–3 artifacts remain untouched.",
        "The Phase 4 receipt-gas sample covers E/F swaps only. It does not establish all-arm or all-family gas overhead. No comparison to ContractGuard's 83.3% result is made.",
        "", "## Publication-readiness verdict", "",
        "Suitable as a reproducible, observation-driven local mock experiment after review of the bound run manifest. Not sufficient for a broad empirical claim about DeFi deployments or full control-flow protection. Report the adapted-method limitation, corrected Phase 3 case, and restricted receipt-gas scope prominently.",
        "",
    ]
    path.write_text("\n".join(lines), encoding="utf-8")


def _write_svg(path: Path, metrics: dict, freeze_hash: str, raw_hash: str, anvil_hash: str) -> None:
    width, height = 980, 470
    left, top, plot_w, plot_h = 80, 50, 850, 300
    names = [
        ("Recall", "financial_violation_detection_recall"),
        ("Prevention", "prevention_rate"),
        ("Compliant success", "compliant_success_rate"),
        ("False positives", "false_positive_rate"),
        ("Internal path", "adapted_internal_path_detection"),
    ]
    arms = list(metrics)
    colors = ["#315a8a", "#48916c", "#67a9cf", "#d9822b", "#8e6bbf", "#bf4f55"]
    group_w = plot_w / len(names)
    bar_w, gap = 14, 4
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
           f'<metadata>freeze={freeze_hash};raw={raw_hash};anvil={anvil_hash}</metadata>',
           '<rect width="100%" height="100%" fill="white"/>',
           '<style>text{font-family:Arial,sans-serif;fill:#243247}.grid{stroke:#e4e7ec}</style>',
           '<text x="490" y="26" text-anchor="middle" font-size="18" font-weight="bold">Phase 4 observed case rates</text>']
    for tick in range(0, 101, 20):
        y = top + plot_h * (100 - tick) / 100
        svg.append(f'<line class="grid" x1="{left}" y1="{y:.1f}" x2="{left+plot_w}" y2="{y:.1f}"/>')
        svg.append(f'<text x="{left-10}" y="{y+4:.1f}" text-anchor="end" font-size="11">{tick}%</text>')
    for gi, (label, key) in enumerate(names):
        base = left + gi * group_w + (group_w - len(arms) * (bar_w + gap)) / 2
        for ai, arm in enumerate(arms):
            v = metrics[arm][key]
            rate = v["rate"]
            if rate is None:
                continue
            bar_h = plot_h * rate
            x = base + ai * (bar_w + gap)
            y = top + plot_h - bar_h
            svg.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{bar_w}" height="{bar_h:.1f}" fill="{colors[ai]}"/>')
        svg.append(f'<text x="{left+(gi+.5)*group_w:.1f}" y="{top+plot_h+22}" text-anchor="middle" font-size="11">{label}</text>')
    for i, arm in enumerate(arms):
        x = left + 15 + i * 145
        svg.append(f'<rect x="{x}" y="406" width="12" height="12" fill="{colors[i]}"/><text x="{x+18}" y="417" font-size="12">Arm {arm}</text>')
    svg.append('<text x="490" y="452" text-anchor="middle" font-size="11">Case-level deterministic outcomes; exact n/N appears in validation report</text></svg>')
    path.write_text("\n".join(svg), encoding="utf-8")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--raw", type=Path, required=True)
    ap.add_argument("--manifest", type=Path, required=True)
    ap.add_argument("--freeze", type=Path, required=True)
    ap.add_argument("--anvil-gas", type=Path, required=True)
    ap.add_argument("--out-dir", type=Path, required=True)
    args = ap.parse_args()
    raw_path = args.raw if args.raw.is_absolute() else ROOT / args.raw
    manifest_path = args.manifest if args.manifest.is_absolute() else ROOT / args.manifest
    freeze_path = args.freeze if args.freeze.is_absolute() else ROOT / args.freeze
    anvil_path = args.anvil_gas if args.anvil_gas.is_absolute() else ROOT / args.anvil_gas
    out_dir = args.out_dir if args.out_dir.is_absolute() else ROOT / args.out_dir
    frozen = json.loads(freeze_path.read_text())
    freeze_sha_path = freeze_path.with_suffix(".sha256")
    if not freeze_sha_path.exists() or freeze_sha_path.read_text().split()[0] != sha256(freeze_path):
        raise SystemExit("frozen run-manifest checksum is missing or invalid")
    if sha256(manifest_path) != frozen["workload_sha256"]:
        raise SystemExit("workload manifest hash mismatch; refusing collection")
    if sha256(ROOT / "reports/contractguard-phase4/PROTOCOL.md") != frozen["protocol_sha256"]:
        raise SystemExit("protocol hash mismatch; refusing collection")
    for rel, digest in frozen["source_sha256"].items():
        if sha256(ROOT / rel) != digest:
            raise SystemExit(f"frozen source hash mismatch: {rel}")
    for rel, digest in frozen["preserved_phase1_to_phase3_artifact_sha256"].items():
        if sha256(ROOT / rel) != digest:
            raise SystemExit(f"preserved Phase 1-3 artifact changed: {rel}")
    for phase in ("phase1", "phase2", "phase3"):
        prior = json.loads((ROOT / f"reports/contractguard-{phase}/results.json").read_text())
        for rel, digest in prior.get("source_sha256", {}).items():
            if sha256(ROOT / rel) != digest:
                raise SystemExit(f"prior {phase} source hash changed: {rel}")
    if sha256(Path(__file__)) != frozen["collector_sha256"]:
        raise SystemExit("collector source hash mismatch")
    raw = json.loads(raw_path.read_text())
    cases = json.loads(manifest_path.read_text())["cases"]
    observations, profiles, raw_events = load_observations(raw, cases)
    if len(profiles) != 44 or any(int(x["profile_digest"], 16) == 0 for x in profiles):
        raise SystemExit(f"expected 44 nonzero frozen profile digest events, found {len(profiles)}")
    raw_digest = sha256(raw_path)
    freeze_digest = sha256(freeze_path)
    anvil = json.loads(anvil_path.read_text())
    if anvil.get("experiment_id") != "intentlock-contractguard-phase4-anvil-gas":
        raise SystemExit("wrong Anvil gas artifact")
    trials = anvil.get("trials", [])
    receipt_by_key = {(x["case_id"], x["arm"]): x for x in trials}
    expected_receipts = {
        (case, arm) for case in ("swap_compliant", "swap_same_path_shortfall", "swap_unseen_compliant_flow")
        for arm in ("E", "F")
    }
    if len(receipt_by_key) != len(trials) or set(receipt_by_key) != expected_receipts:
        raise SystemExit("Anvil receipt artifact has missing, duplicate, or unexpected trials")
    for key, trial in receipt_by_key.items():
        case = next(c for c in cases if c["case_id"] == key[0])
        obs = observations[(int(case["nonce"]), key[1])]
        if trial["execution_status"] != "success" or trial["returned_success"] != obs["returned_success"]:
            raise SystemExit(f"Anvil verdict mismatch for {key}")
        state = trial["starting_state"]
        if (state["account_input"], state["recipient_output"], state["allowance"], state["nonce_used"]) != (
            "300000000", "0", "100000000", False
        ):
            raise SystemExit(f"Anvil initial state mismatch for {key}")
        if key[1] == "F" and key[0] == "swap_same_path_shortfall":
            if not trial.get("violation_record_digest") or int(trial["strikes_after"]) != 1:
                raise SystemExit(f"Anvil OBER evidence missing for {key}")
            if "0x7f12f0190c57ccbf336aa4d4d2d75a0d08dce1cc97b3daebd86bf6db9d095056" not in trial["event_topics"]:
                raise SystemExit(f"Anvil violation event missing for {key}")
        if key[0] == "swap_unseen_compliant_flow":
            if trial.get("violation_record_digest") is not None:
                raise SystemExit(f"path rejection unexpectedly recorded as OBER for {key}")
            if "0x4b52cd262b61259df2155e0eae1eb49f13e896cc1a6f03d5cb784a6ae3c283c1" not in trial["event_topics"]:
                raise SystemExit(f"Anvil internal-path event missing for {key}")
        if not trial["nonce_used"]:
            raise SystemExit(f"Anvil did not consume a valid nonce for {key}")
        if not trial["returned_success"] and (
            trial["account_input_after"] != "300000000"
            or trial["recipient_output_after"] != "0"
            or trial["allowance_after"] != "100000000"
        ):
            raise SystemExit(f"Anvil rejection did not restore measured swap state for {key}")

    # The unguarded A/B observations independently validate the frozen positive/negative workload labels.
    per_case = []
    all_rows = []
    arm_cases = defaultdict(list)
    for c in cases:
        nonce = int(c["nonce"])
        group = {arm: observations[(nonce, arm)] for arm in ARM_NAMES.values()}
        a, b = group["A"], group["B"]
        if c["role"] == "violation":
            if a["returned_success"] is not True or b["returned_success"] is not True:
                raise SystemExit(f"untreated baseline did not execute violation case {c['case_id']}")
            if policy_satisfied(a) or policy_satisfied(b):
                raise SystemExit(f"baseline state does not confirm frozen financial violation {c['case_id']}")
        elif c["role"] == "compliant":
            if not (a["returned_success"] and b["returned_success"] and policy_satisfied(a) and policy_satisfied(b)):
                raise SystemExit(f"untreated controls do not confirm compliant case {c['case_id']}")

        for arm, o in group.items():
            detected = bool(o["event_mask"] & (2 | 8 | 16))
            ober = bool(o["event_mask"] & 2)
            path_call = bool(o["event_mask"] & 8)
            path_internal = bool(o["event_mask"] & 16)
            rolled_back = effects_unchanged(o)
            compliant_success = c["role"] == "compliant" and o["returned_success"] and policy_satisfied(o)
            false_positive = c["role"] == "compliant" and detected
            prevented = c["role"] == "violation" and detected and rolled_back and not o["returned_success"]
            event_persisted = bool(o["event_mask"] & EVENT_PERSISTED_MASK)
            record_persisted = ober and o["violation_record_digest"] != "0x" + "0" * 64
            row = {
                "experiment_id": "intentlock-contractguard-phase4-v1",
                "freeze_manifest_sha256": freeze_digest,
                "raw_forge_sha256": raw_digest,
                "anvil_receipt_artifact_sha256": sha256(anvil_path),
                "case_id": c["case_id"], "workload": c["workload"], "role": c["role"],
                "arm": arm, "foundry_test": c["foundry_test"], "nonce": nonce,
                "financial_violation_expected": bool(c["financial_violation"]),
                "abnormal_internal_path_expected": bool(c["abnormal_internal_path"]),
                "observed_returned_success": o["returned_success"],
                "observed_prechecks_passed": o["prechecks_passed"],
                "observed_target_call": o["target_call_observed"],
                "observed_policy_satisfied_after_execution": policy_satisfied(o),
                "observed_event_mask": o["event_mask"], "observed_events": ";".join(o["events"]),
                "observed_evidence_hash": o["evidence_hash"],
                "observed_violation_record_digest": o["violation_record_digest"],
                "observed_nonce_used": o["nonce_used"], "strikes_before": o["strikes_before"],
                "strikes_after": o["strikes_after"], "financial_violation_detected": detected,
                "detection_type": "ober" if ober else "internal_path" if path_internal else "call_context" if path_call else "none",
                "harmful_effect_prevented": prevented, "effects_rolled_back": rolled_back,
                "compliant_success": compliant_success, "false_positive": false_positive,
                "evidence_event_persisted": event_persisted,
                "violation_record_persisted": record_persisted,
                "foundry_gas_snapshot_diagnostic": _gas_snapshot(
                    raw[TEST_FILE]["test_results"][c["foundry_test"]], arm, nonce
                ),
                "anvil_receipt_gas": receipt_by_key[(c["case_id"], arm)]["receipt_gas_used"]
                if (c["case_id"], arm) in receipt_by_key else "",
                "account_address": o["account"],
                "asset_observations": json.dumps(o["assets"], separators=(",", ":")),
                "allowance_observations": json.dumps(o["allowances"], separators=(",", ":")),
                "native_observation": json.dumps(o["native"], separators=(",", ":")),
            }
            all_rows.append(row)
            arm_cases[arm].append(row)

    metrics = {}
    for arm, rows in arm_cases.items():
        violations = [r for r in rows if r["role"] == "violation"]
        compliant = [r for r in rows if r["role"] == "compliant"]
        abnormal = [r for r in violations if r["abnormal_internal_path_expected"]]
        detected = [r for r in violations if r["financial_violation_detected"]]
        prevented = [r for r in violations if r["harmful_effect_prevented"]]
        falsepos = [r for r in compliant if r["false_positive"]]
        successes = [r for r in compliant if r["compliant_success"]]
        path_internal = [r for r in abnormal if r["detection_type"] == "internal_path"]
        ober = [r for r in detected if r["detection_type"] == "ober"]
        metrics[arm] = {
            "financial_violation_detection_recall": {"numerator": len(detected), "denominator": len(violations), "rate": len(detected)/len(violations)},
            "prevention_rate": {"numerator": len(prevented), "denominator": len(violations), "rate": len(prevented)/len(violations)},
            "false_positive_rate": {"numerator": len(falsepos), "denominator": len(compliant), "rate": len(falsepos)/len(compliant)},
            "compliant_success_rate": {"numerator": len(successes), "denominator": len(compliant), "rate": len(successes)/len(compliant)},
            "adapted_internal_path_detection": {"numerator": len(path_internal), "denominator": len(abnormal), "rate": len(path_internal)/len(abnormal)},
            "evidence_event_persistence": {"numerator": sum(r["evidence_event_persisted"] for r in detected), "denominator": len(detected), "rate": (sum(r["evidence_event_persisted"] for r in detected)/len(detected) if detected else None)},
            "ober_violation_record_persistence": {"numerator": sum(r["violation_record_persisted"] for r in ober), "denominator": len(ober), "rate": (sum(r["violation_record_persisted"] for r in ober)/len(ober) if ober else None)},
            "foundry_gas": {"status": "diagnostic only", "reason": "arms execute sequentially inside each Foundry test transaction; warm/cold access is not controlled"},
            "anvil_receipt_gas": {"status": "three matched E/F swap cases only", "case_count": 3},
        }

    out_dir.mkdir(parents=True, exist_ok=True)
    columns = list(all_rows[0])
    with (out_dir / "observations.csv").open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=columns)
        writer.writeheader(); writer.writerows(all_rows)
    source = dict(frozen["source_sha256"])
    payload = {
        "protocol_id": frozen["protocol_id"],
        "freeze_manifest_sha256": sha256(freeze_path),
        "raw_forge_sha256": raw_digest,
        "anvil_receipt_artifact_sha256": sha256(anvil_path),
        "workload_sha256": sha256(manifest_path),
        "protocol_sha256": frozen["protocol_sha256"],
        "source_sha256": source,
        "forge_test_count": len(raw[TEST_FILE]["test_results"]),
        "forge_status_counts": {
            "success": sum(x["status"] == "Success" for x in raw[TEST_FILE]["test_results"].values()),
            "failure": sum(x["status"] != "Success" for x in raw[TEST_FILE]["test_results"].values()),
        },
        "observation_count": len(all_rows), "frozen_profile_digest_count": len(profiles),
        "frozen_profiles": profiles,
        "anvil_receipt_observations": trials,
        "metrics_by_arm": metrics,
        "rows": all_rows,
        "limitations": [
            "This is an adapted manually tagged mock-contract path comparator, not faithful ContractGuard reproduction.",
            "Foundry gas is excluded from comparative metrics because all arm executions are sequential within a test transaction and warm/cold accesses are not controlled.",
            "Anvil receipt gas covers only three matched E/F swap cases; it is not an all-arm/all-family gas estimate.",
            "Expected workload labels are used only as denominator and scenario metadata; observed verdict, event, state and evidence fields come from emitted measurements.",
            "Case observations are deterministic scenarios, not independent repeated samples or a prevalence sample; no confidence intervals or significance tests are used.",
            "Balances and allowances cover all signed policy assets and allowances; unmodeled external state outside those constraints is not exhaustively captured.",
        ],
    }
    (out_dir / "observations.json").write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n")
    summary_rows = []
    for arm, m in metrics.items():
        row = {"arm": arm, "freeze_manifest_sha256": freeze_digest,
               "raw_forge_sha256": raw_digest, "anvil_receipt_artifact_sha256": sha256(anvil_path)}
        for metric, value in m.items():
            if isinstance(value, dict) and "numerator" in value:
                row[f"{metric}_numerator"] = value["numerator"]
                row[f"{metric}_denominator"] = value["denominator"]
                row[f"{metric}_rate"] = value["rate"]
        summary_rows.append(row)
    with (out_dir / "metrics.csv").open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(summary_rows[0]))
        writer.writeheader(); writer.writerows(summary_rows)
    with (out_dir / "receipt-gas.csv").open("w", newline="", encoding="utf-8") as f:
        gas_rows = [
            {k: x[k] for k in ("case_id", "arm", "receipt_gas_used", "execution_status", "returned_success", "transaction_hash", "setup_gas_total")}
            for x in trials
        ]
        for row in gas_rows:
            row["freeze_manifest_sha256"] = freeze_digest
            row["raw_forge_sha256"] = raw_digest
            row["anvil_receipt_artifact_sha256"] = sha256(anvil_path)
        writer = csv.DictWriter(f, fieldnames=list(gas_rows[0]))
        writer.writeheader(); writer.writerows(gas_rows)
    _write_report(out_dir / "validation-report.md", metrics, len(all_rows), len(profiles),
                  freeze_digest, raw_digest, sha256(anvil_path), trials)
    _write_svg(out_dir / "metrics.svg", metrics, freeze_digest, raw_digest, sha256(anvil_path))
    output_files = ["observations.csv", "metrics.csv", "receipt-gas.csv", "observations.json",
                    "validation-report.md", "metrics.svg"]
    artifact_manifest = {
        "protocol_id": frozen["protocol_id"],
        "freeze_manifest_sha256": freeze_digest,
        "raw_forge_sha256": raw_digest,
        "anvil_receipt_artifact_sha256": sha256(anvil_path),
        "workload_sha256": sha256(manifest_path),
        "derived_artifacts_sha256": {name: sha256(out_dir / name) for name in output_files},
    }
    (out_dir / "artifact-manifest.json").write_text(json.dumps(artifact_manifest, indent=2, sort_keys=True) + "\n")
    print(f"validated {len(all_rows)} observations; raw sha256={raw_digest}")


if __name__ == "__main__":
    main()
