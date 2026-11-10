#!/usr/bin/env python3
"""Offline validation of prepared A/B/C/D plans; no live collection action."""
import argparse
import json
import os
from pathlib import Path
import subprocess

from scope3_common import ROOT, CONFIG, SYNTHETIC, load, new_directory, write_json, file_hash
from scope3_cli import environment_manifest
from scope3_baselines import validate_plan, BaselineCoordinator, summarize_pair_ledger
from scope3_baseline_fixtures import SyntheticBaselineAdapter
from scope3_v2_integration import validate_integration_success


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--validate-offline", required=True, action="store_true")
    parser.add_argument("--plan", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    environment = environment_manifest(load(CONFIG))
    plan = validate_plan(load(args.plan))
    out = new_directory(args.output)
    try:
        write_json(out / "attempt.json", {"origin": SYNTHETIC, "status": "OFFLINE_VALIDATION_STARTED",
                   "plan_sha256": file_hash(args.plan), "plan_hash": plan["plan_hash"], "environment": environment,
                   "new_research_measurements": 0, "live_collection_enabled": False})
        program = "import {readFileSync} from 'node:fs'; import {verifyBaselineBindings} from './web/scripts/scope-phase3-baseline-plan.mjs'; console.log(JSON.stringify(await verifyBaselineBindings(JSON.parse(readFileSync(process.argv[1],'utf8')))));"
        verified = subprocess.run(["node", "--experimental-strip-types", "--input-type=module", "-e", program,
                                   str(args.plan.resolve())], cwd=ROOT, check=True, text=True, capture_output=True)
        write_json(out / "binding-verification.json", json.loads(verified.stdout))
        journal_path = out / "SYNTHETIC-journal.jsonl"
        with journal_path.open("x"):
            pass

        def journal(row):
            with journal_path.open("a") as stream:
                stream.write(json.dumps(row, separators=(",", ":"), allow_nan=False) + "\n")
                stream.flush()
                os.fsync(stream.fileno())

        coordinator = BaselineCoordinator(plan, SyntheticBaselineAdapter, journal)
        cohorts, pairs = coordinator.run_cohorts(), coordinator.run_pairs()
        summary = summarize_pair_ledger(plan, pairs)
        write_json(out / "SYNTHETIC-pair-summary.json", summary)
        write_json(out / "SYNTHETIC-cohort-summary.json", {"origin": SYNTHETIC, "slots": len(cohorts),
                   "fixture_validated": sum(c["status"] != "N/A" for c in cohorts), "na": sum(c["status"] == "N/A" for c in cohorts),
                   "fixture_steps": sum(len(c["observations"]) for c in cohorts if c["status"] != "N/A"), "population_rates": None})
        write_json(out / "cohort-na-slots.json", [c for c in cohorts if c["status"] == "N/A"])
        saved = ROOT / "docs/research/scope-v2-anvil-integration-20261027/attempt-004/coordinator-success-envelope.json"
        saved_record = load(saved)
        if saved_record["row"]["pre"]["codeHashes"] != plan["fixtures"]["D"]["runtimeHashes"]:
            raise ValueError("prepared D fixture no longer matches verified saved V2 runtime hashes")
        saved_validation = validate_integration_success(saved_record)
        write_json(out / "saved-v2-compatibility.json", {"origin": "READ_ONLY_SAVED_V2_DIAGNOSTIC_COMPATIBILITY",
                   "path": str(saved.relative_to(ROOT)), "sha256": file_hash(saved), "validation": saved_validation,
                   "used_as_paired_abc_data": False, "new_transactions": 0})
        write_json(out / "complete.json", {"origin": SYNTHETIC, "status": "OFFLINE_VALIDATION_PASS",
                   "network_transactions": 0, "Anvil_processes_started": 0, "new_research_measurements": 0,
                   "live_collection_enabled": False, "primary_endpoint_eligible": False,
                   "PEC_complete": None, "NE_whole_program_predicates": None, "scientific_endpoint_accepted": False})
        print(f"Offline A/B/C/D preparation validated at {out}; no collection or research result.")
    except Exception as error:
        write_json(out / "failure.json", {"status": "FAILED_NOT_RETRIED", "error": str(error)})
        raise


if __name__ == "__main__":
    main()
