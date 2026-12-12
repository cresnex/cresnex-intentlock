#!/usr/bin/env python3
"""Create the pre-execution Phase 4 manifest and its independent checksum."""
from __future__ import annotations

import hashlib
import json
import platform
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def output(*args: str) -> str:
    try:
        return subprocess.run(args, cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()
    except Exception as error:
        return f"unavailable: {error.__class__.__name__}"


def tree_sha(path: Path) -> dict:
    files = sorted(p for p in path.rglob("*") if p.is_file() and ".git" not in p.parts)
    h = hashlib.sha256()
    for item in files:
        rel = item.relative_to(path).as_posix()
        digest = sha(item)
        h.update(rel.encode() + b"\0" + digest.encode() + b"\n")
    return {"sha256": h.hexdigest(), "file_count": len(files)}


def main() -> None:
    report = ROOT / "reports/contractguard-phase4"
    workload = report / "workload.json"
    protocol = report / "PROTOCOL.md"
    if not workload.exists() or not protocol.exists():
        raise SystemExit("Phase 4 protocol/workload must exist before freezing")
    src_solidity = sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / "contracts/src").rglob("*.sol"))
    required = [
        "contracts/test/research/ContractGuardPhase4.t.sol",
        "contracts/test/unit/CresnexIntentLockAccountV2.t.sol",
        "contracts/research/ContractGuardControlFlowAccount.sol",
        "contracts/research/ContractGuardComparativeAccount.sol",
        "contracts/research/InstrumentedUniswapV3Router.sol",
        "contracts/research/InstrumentedPathERC4626Vault.sol",
        "contracts/research/Phase3InstrumentedPathERC20.sol",
        "contracts/research/Phase4TrainingControlFlowAccount.sol",
        "contracts/research/Phase4ReceiptToken.sol",
        "contracts/foundry.toml",
        "contracts/remappings.txt",
        "scripts/contractguard/collect_phase4.py",
        "scripts/contractguard/freeze_phase4.py",
        "scripts/contractguard/run_phase4_anvil_gas.py",
        "sdk/tools/phase4_anvil_gas.mjs",
        "sdk/node_modules/viem/package.json",
    ]
    files = sorted(set(required + src_solidity))
    missing = [p for p in files if not (ROOT / p).is_file()]
    if missing:
        raise SystemExit(f"missing required frozen inputs: {missing}")
    src = {p: sha(ROOT / p) for p in files}
    prior_dirs = [ROOT / "reports/contractguard-phase1", ROOT / "reports/contractguard-phase2", ROOT / "reports/contractguard-phase3"]
    prior_files = sorted(
        p for directory in prior_dirs for p in directory.rglob("*") if p.is_file()
    ) + [ROOT / "contracts/snapshots" / f"ContractGuard{name}.json" for name in ("Comparative", "Phase2", "Phase3")]
    missing_prior = [str(p.relative_to(ROOT)) for p in prior_files if not p.is_file()]
    if missing_prior:
        raise SystemExit(f"missing Phase 1-3 artifacts: {missing_prior}")
    prior_hashes = {p.relative_to(ROOT).as_posix(): sha(p) for p in prior_files}
    prior_source_checks = {}
    for phase in ("phase1", "phase2", "phase3"):
        results = ROOT / f"reports/contractguard-{phase}/results.json"
        recorded = json.loads(results.read_text()).get("source_sha256", {})
        mismatches = [p for p, digest in recorded.items() if not (ROOT / p).is_file() or sha(ROOT / p) != digest]
        if mismatches:
            raise SystemExit(f"{phase} source hashes changed since its collected artifact: {mismatches}")
        prior_source_checks[phase] = {"source_file_count": len(recorded), "all_hashes_match": True}
    manifest = {
        "protocol_id": "intentlock-contractguard-phase4-v1",
        "frozen_at_utc": datetime.now(timezone.utc).isoformat(),
        "protocol_sha256": sha(protocol),
        "workload_sha256": sha(workload),
        "source_sha256": src,
        "collector_sha256": src["scripts/contractguard/collect_phase4.py"],
        "preserved_phase1_to_phase3_artifact_sha256": prior_hashes,
        "prior_source_integrity_checks": prior_source_checks,
        "dependency_versions": {
            "openzeppelin_contracts": json.loads((ROOT / "contracts/lib/openzeppelin-contracts/contracts/package.json").read_text())["version"],
            "openzeppelin_source_tree": tree_sha(ROOT / "contracts/lib/openzeppelin-contracts/contracts"),
            "forge_std_source_tree": tree_sha(ROOT / "contracts/lib/forge-std/src"),
            "forge_std_git_metadata": "vendored source; no independent repository metadata",
            "viem": json.loads((ROOT / "sdk/node_modules/viem/package.json").read_text())["version"],
            "remappings": output("forge", "remappings"),
        },
        "tool_versions": {
            "forge": output("forge", "--version"),
            "solc_configured": "0.8.26",
            "anvil": output("anvil", "--version"),
            "host_platform": platform.platform(),
        },
        "repository": {
            "head": output("git", "rev-parse", "HEAD"),
            "dirty_before_final_run": bool(output("git", "status", "--porcelain")),
            "public_network_used": False,
        },
        "observation_protocol": {
            "test_count": 30,
            "scenario_count": 16,
            "arm_count": 6,
            "case_arm_observation_count": 96,
            "profile_digest_event_count": 44,
            "foundry_gas_comparative": False,
            "anvil_receipt_trials": 6,
        },
        "commands": [
            "cd contracts && forge fmt --check research/Phase4TrainingControlFlowAccount.sol research/Phase4ReceiptToken.sol test/research/ContractGuardPhase4.t.sol",
            "cd contracts && forge build --force",
            "cd contracts && forge test --match-contract ContractGuardPhase4Test --summary",
            "python3 scripts/contractguard/freeze_phase4.py",
            "cd contracts && forge test --json -vvvv --match-contract ContractGuardPhase4Test > ../reports/contractguard-phase4/raw-forge.json",
            "python3 scripts/contractguard/run_phase4_anvil_gas.py --out reports/contractguard-phase4/anvil-gas.json",
            "python3 scripts/contractguard/collect_phase4.py --raw reports/contractguard-phase4/raw-forge.json --manifest reports/contractguard-phase4/workload.json --freeze reports/contractguard-phase4/run-manifest.json --anvil-gas reports/contractguard-phase4/anvil-gas.json --out-dir reports/contractguard-phase4",
            "forge test --root contracts --summary",
            "make web-check",
        ],
    }
    out = report / "run-manifest.json"
    out.write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    digest = sha(out)
    (report / "run-manifest.sha256").write_text(f"{digest}  run-manifest.json\n", encoding="utf-8")
    print(f"frozen Phase 4 run manifest sha256={digest}")


if __name__ == "__main__":
    main()
