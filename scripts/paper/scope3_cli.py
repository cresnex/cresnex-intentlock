#!/usr/bin/env python3
"""Phase 3 offline preparation/validation. No live benchmark action exists."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import io
from contextlib import redirect_stdout

from scope3_common import ROOT, CONFIG, SYNTHETIC, load, digest, file_hash, manifest_check, new_directory, write_json, require
from scope3_workloads import generate
from scope3_harness import PairedHarness, SyntheticAdapter
from scope3_analysis import primary_analysis, summarize_collectors, replay_saved_v2, overlap_descriptors


def environment_manifest(config):
    require(subprocess.check_output(["git", "-C", str(ROOT), "branch", "--show-current"], text=True).strip() == "research/scope", "research/scope required")
    lock = load(ROOT / "scripts/paper/toolchain-lock.json")
    versions = {}
    for tool, expected in lock["tools"].items():
        text = subprocess.check_output([tool, "--version"], text=True).strip()
        require(text.splitlines()[0] == expected, f"tool version mismatch: {tool}")
        if tool in ["forge", "cast", "anvil"]:
            require(lock["foundry_commit"] in text, "Foundry commit mismatch")
        versions[tool] = text
    for name, commit in lock["dependencies"].items():
        require(subprocess.check_output(["git", "-C", str(ROOT / "contracts/lib" / name), "rev-parse", "HEAD"], text=True).strip() == commit, f"submodule mismatch: {name}")
    require(file_hash(ROOT / "web/package-lock.json") == lock["web_package_lock_sha256"], "dependency lock changed")
    artifact = load(ROOT / "contracts/out/CresnexIntentLockAccountV2.sol/CresnexIntentLockAccountV2.json")
    require(artifact["metadata"]["compiler"]["version"] == lock["solc_metadata_version"], "compiler mismatch")
    sources = sorted((ROOT / "contracts/src").rglob("*.sol"))
    baseline = load(ROOT / config["base_matrix"])["v2_baseline_commit"]
    for source in sources:
        relative = str(source.relative_to(ROOT))
        expected = subprocess.check_output(["git", "-C", str(ROOT), "show", f"{baseline}:{relative}"])
        require(source.read_bytes() == expected, f"unchanged enforcement baseline required: {relative}")
    from generate_corpus import validate_existing
    with redirect_stdout(io.StringIO()):
        validate_existing(ROOT / "paper-artifacts/corpus")
    scripts = sorted((ROOT / "scripts/paper").glob("scope3*.py")) + [ROOT / "web/scripts/scope-phase3-bind.mjs"]
    result = {"origin": "OFFLINE_ENVIRONMENT_INSPECTION_ONLY", "config_hash": digest(config), "versions": versions,
              "toolchain_lock_hash": file_hash(ROOT / "scripts/paper/toolchain-lock.json"),
              "foundry_config_hash": file_hash(ROOT / "contracts/foundry.toml"),
              "enforcement_sources": {str(p.relative_to(ROOT)): file_hash(p) for p in sources},
              "harness_sources": {str(p.relative_to(ROOT)): file_hash(p) for p in scripts},
              "frozen_security_inputs": {str(p.relative_to(ROOT)): file_hash(p) for p in sorted((ROOT / "paper-artifacts/corpus").iterdir()) if p.is_file()},
              "baseline_commit": subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True).strip(),
              "candidate_commit": None, "measurement_authorized": False,
              "os": os.uname().sysname, "kernel": os.uname().release, "runtime_artifact_hash": file_hash(ROOT / "contracts/out/CresnexIntentLockAccountV2.sol/CresnexIntentLockAccountV2.json")}
    result["environment_hash"] = digest(result)
    return result


def saved_rows(path):
    from analyze_scope_baseline import decode
    return [decode(line) for line in Path(path).read_text().splitlines()]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    prepare = sub.add_parser("prepare")
    prepare.add_argument("--fixture", type=Path, required=True)
    prepare.add_argument("--output", type=Path, required=True)
    validate = sub.add_parser("validate-offline")
    validate.add_argument("--manifest", type=Path, required=True)
    validate.add_argument("--bindings", type=Path, required=True)
    validate.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    config = load(CONFIG)
    require(config["measurement_authorized"] is False and config["candidate_commit"] is None, "offline mode required")
    environment = environment_manifest(config)
    if args.action == "prepare":
        fixture = load(args.fixture)
        require(fixture["fixture_hash"] == digest({k: v for k, v in fixture.items() if k != "fixture_hash"}), "fixture integrity mismatch")
        manifest = generate(fixture, config)
        manifest_check(manifest)
        out = new_directory(args.output)
        write_json(out / "workloads.json", manifest)
        write_json(out / "environment.json", environment)
        print(f"Generated 3600 unexecuted contexts and 2700 warmup definitions at {out}; no deployment or measurement.")
    else:
        manifest = manifest_check(load(args.manifest))
        bindings = load(args.bindings)
        require(bindings["origin"] == "GENERATED_UNEXECUTED_SIGNED_INPUTS", "CLI requires actual offline ABI-bound local test signatures")
        require(manifest == generate(manifest["fixture"], config), "manifest differs from deterministic approved generator")
        out = new_directory(args.output)
        subprocess.run(["node", "--experimental-strip-types", str(ROOT / "web/scripts/scope-phase3-bind.mjs"),
                        "--manifest", str(args.manifest.resolve()), "--verify-bindings", str(args.bindings.resolve()),
                        "--output", str(out / "signature-verification.json")], check=True, cwd=ROOT)
        write_json(out / "attempt.json", {"status": "OFFLINE_SIMULATION_STARTED_NO_RETRY", "origin": SYNTHETIC,
                   "workload_hash": manifest["manifest_hash"], "bindings_hash": file_hash(args.bindings), "environment": environment})
        journal_path = out / "SYNTHETIC-rows.jsonl"
        with journal_path.open("x"):
            pass

        def journal(row):
            with journal_path.open("a") as dest:
                dest.write(json.dumps(row, separators=(",", ":"), allow_nan=False) + "\n")
                dest.flush()
                os.fsync(dest.fileno())

        harness = PairedHarness(manifest, bindings, SyntheticAdapter(), journal)
        gas_rows = harness.run(config["primary_cell"], "gas")
        latency_rows = harness.run(config["primary_cell"], "latency")
        result = primary_analysis(manifest, gas_rows, config)
        write_json(out / "SYNTHETIC-statistical-procedure.json", result)
        write_json(out / "SYNTHETIC-collector-checks.json", summarize_collectors(gas_rows + latency_rows))
        write_json(out / "generated-overlap-descriptors.json", overlap_descriptors(manifest, bindings))
        base = ROOT / "docs/research/scope-smoke-validation"
        write_json(out / "saved-v2-compatibility.json", replay_saved_v2(saved_rows(base / "raw-profile/observations.jsonl"), saved_rows(base / "raw-latency/observations.jsonl")))
        write_json(out / "complete.json", {"origin": SYNTHETIC, "offline_validation_complete": True,
                   "rpc_calls": 0, "research_measurements": 0, "synthetic_rows": len(gas_rows) + len(latency_rows),
                   "SCOPE_implementation_present": False, "scientific_endpoint_accepted": False})
        print(f"Offline synthetic validation complete at {out}; no RPC or research measurements; no SCOPE claim.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError, subprocess.CalledProcessError) as error:
        raise SystemExit(f"Offline validation failed: {error}")
