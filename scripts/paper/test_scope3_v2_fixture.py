"""Replay the saved synthetic adapter envelope with existing coordinator checks."""
import copy
import unittest
from scope3_common import ROOT, load, CONFIG
from scope3_v2_fixture import validate_v2_fixture, ORIGIN
from scope3_harness import PairedHarness


class V2FixtureBridgeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.record = load(ROOT / "docs/research/scope-v2-adapter-validation/transfer-fixture.json")

    def test_existing_coordinator_validators_accept_fixture_success(self):
        report = validate_v2_fixture(self.record)
        self.assertTrue(report["security"]["verified"])
        self.assertFalse(report["scientific_endpoint_accepted"])

    def test_bad_reset_state_receipt_and_protected_effects_refused(self):
        for mutation in ["reset", "post", "receipt", "origin", "metric"]:
            value = copy.deepcopy(self.record)
            if mutation == "reset":
                value["row"]["reset"]["strikes"] = 1
            elif mutation == "post":
                value["row"]["post"]["registered"] = False
            elif mutation == "receipt":
                value["observation"]["receipt"]["gasUsed"] = "1"
            elif mutation == "origin":
                value["origin"] = "MEASURED"
            else:
                value["row"]["PEC_complete"] = 1
            with self.assertRaises(ValueError):
                validate_v2_fixture(value)

    def test_live_guards_unchanged(self):
        config = load(CONFIG)
        self.assertIs(config["live_collection_supported"], False)
        self.assertIs(config["measurement_authorized"], False)
        self.assertIsNone(config["candidate_commit"])
        # Origin is deliberately not SYNTHETIC_TEST_NOT_MEASURED; adapter records
        # cannot accidentally enter the existing paired SCOPE fixture analyzer.
        class Adapter:
            origin = ORIGIN
        from scope3_workloads import generate
        from test_scope3 import fixture
        manifest = generate(fixture(), config)
        with self.assertRaisesRegex(ValueError, "live collection"):
            PairedHarness(manifest, {}, Adapter())


if __name__ == "__main__":
    unittest.main()
