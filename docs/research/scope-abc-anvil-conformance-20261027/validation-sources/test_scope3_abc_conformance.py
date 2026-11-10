"""Corruption/incompleteness tests on preserved actual ABC evidence, read-only."""
import json
from pathlib import Path
import shutil
import tempfile
import unittest
from scope3_common import ROOT, load
from scope3_abc_conformance import validate_conformance, ORIGIN
from scope3_abc_report import eligibility_overlay


class ABCConformanceTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.base = ROOT / "docs/research/scope-abc-anvil-conformance-20261027/attempt-001"
        cls.plan = load(ROOT / "docs/research/scope-baseline-preparation/plan.json")

    def fixture_copy(self, directory):
        path = Path(directory)
        for n in ["complete.json", "observations.jsonl", "resets.jsonl", "na-slots.jsonl"]:
            shutil.copyfile(self.base / n, path / n)
        for arm in ["A", "B", "C"]:
            (path / arm).mkdir()
            shutil.copyfile(self.base / arm / "verified-initial-state.json", path / arm / "verified-initial-state.json")
        return path

    def test_all_three_actual_baselines_conform_with_na_explicit(self):
        result = validate_conformance(self.plan, self.base)
        self.assertEqual(result["origin"], ORIGIN)
        self.assertEqual(result["per_baseline"], {"A": 5, "B": 6, "C": 6})
        self.assertEqual(result["verified_cohort_resets"], 14)
        self.assertFalse(result["comparative_collection_enabled"])
        self.assertIsNone(result["PEC_complete"])
        self.assertIsNone(result["NE_whole_program_predicates"])

    def test_false_verified_labels_cannot_hide_modified_state_or_provenance(self):
        for fault in ["balance", "allowance", "code", "owner", "chain", "nonce", "classification", "packet", "authorization", "metric", "storage"]:
            with self.subTest(fault=fault), tempfile.TemporaryDirectory() as d:
                p = self.fixture_copy(d)
                rows = [json.loads(x) for x in (p / "observations.jsonl").read_text().splitlines()]
                r = rows[0]
                if fault == "balance":
                    r["post"]["balances"][next(iter(r["post"]["balances"]))] = "1"
                elif fault == "allowance":
                    r["post"]["allowances"][next(iter(r["post"]["allowances"]))] = "1"
                elif fault == "code":
                    r["post"]["codeHashes"][next(iter(r["post"]["codeHashes"]))] = "0x00"
                elif fault == "owner":
                    r["post"]["owner"] = r["post"]["agent"]
                elif fault == "chain":
                    r["raw"]["receipt"]["chainId"] = 1
                elif fault == "nonce":
                    r["post"]["agent_outer_nonce"] = 99
                elif fault == "classification":
                    r["classification"] = "POLICY_VIOLATION"
                elif fault == "packet":
                    r["raw"]["transaction"]["data"] = "0x"
                elif fault == "authorization":
                    r["authorization"]["recovered_signer"] = r["pre"]["agent"]
                elif fault == "metric":
                    r["raw"]["PEC_complete"] = "100"
                else:
                    r["post"]["raw_storage"]["0"] = "0x00"
                (p / "observations.jsonl").write_text("\n".join(json.dumps(x) for x in rows) + "\n")
                with self.assertRaises(ValueError):
                    validate_conformance(self.plan, p)

    def test_missing_duplicate_or_posthoc_na_cannot_shrink_denominators(self):
        for fault in ["missing", "duplicate", "na"]:
            with self.subTest(fault=fault), tempfile.TemporaryDirectory() as d:
                p = self.fixture_copy(d)
                lines = (p / "observations.jsonl").read_text().splitlines()
                if fault == "missing":
                    lines.pop()
                elif fault == "duplicate":
                    lines.append(lines[0])
                else:
                    (p / "na-slots.jsonl").write_text("")
                (p / "observations.jsonl").write_text("\n".join(lines) + "\n")
                with self.assertRaises(ValueError):
                    validate_conformance(self.plan, p)

    def test_failed_reset_and_broken_sequence_are_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            p = self.fixture_copy(d)
            resets = [json.loads(x) for x in (p / "resets.jsonl").read_text().splitlines()]
            resets[0]["verified"] = False
            (p / "resets.jsonl").write_text("\n".join(json.dumps(x) for x in resets) + "\n")
            with self.assertRaisesRegex(ValueError, "reset mismatch"):
                validate_conformance(self.plan, p)
        with tempfile.TemporaryDirectory() as d:
            p = self.fixture_copy(d)
            rows = [json.loads(x) for x in (p / "observations.jsonl").read_text().splitlines()]
            replay = next(x for x in rows if x["arm"] == "A" and x["context_id"] == "replay/c0" and x["index"] == 1)
            replay["pre"]["used_nonces"] = {k: False for k in replay["pre"]["used_nonces"]}
            (p / "observations.jsonl").write_text("\n".join(json.dumps(x) for x in rows) + "\n")
            with self.assertRaises(ValueError):
                validate_conformance(self.plan, p)

    def test_saved_plan_and_primary_guards_remain_unchanged(self):
        self.assertFalse(self.plan["measurement_authorized"])
        self.assertFalse(self.plan["live_collection_supported"])
        config = load(ROOT / "docs/research/scope-phase3/offline-config.json")
        self.assertFalse(config["measurement_authorized"])
        self.assertFalse(config["live_collection_supported"])

    def test_repeat_is_exact_and_eligibility_never_fabricates_paired_results(self):
        other = self.base.parent / "attempt-002"
        validate_conformance(self.plan, other)
        self.assertEqual((self.base / "observations.jsonl").read_bytes(), (other / "observations.jsonl").read_bytes())
        matrix = eligibility_overlay(self.plan, other)
        self.assertEqual(matrix["counts"], {"N/A_UNSUPPORTED_OR_NON_EQUIVALENT": 104, "OBSERVED_COMMON_ACTION_C0_ONLY": 13,
                                           "PENDING_D_EXACT_PREPARED_INPUTS": 36, "PREPARED_INPUT_NOT_EXECUTED": 39})
        self.assertTrue(all(r["performance_result"] is None for r in matrix["pairs"]))
        self.assertFalse(matrix["ready_for_measurement"])


if __name__ == "__main__":
    unittest.main()
