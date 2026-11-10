"""Read-only regression checks on preserved actual loopback integration evidence."""
import copy
import unittest
from scope3_common import ROOT, CONFIG, load
from scope3_v2_integration import validate_integration_success, ORIGIN


class V2IntegrationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.base = ROOT / "docs/research/scope-v2-anvil-integration-20261027/attempt-003"
        cls.envelope = load(cls.base / "coordinator-success-envelope.json")

    def test_actual_success_passes_existing_coordinator_checks(self):
        report = validate_integration_success(self.envelope)
        self.assertEqual(report["origin"], ORIGIN)
        self.assertTrue(report["security"]["verified"])
        self.assertFalse(report["research_collection_enabled"])

    def test_bad_receipt_state_reset_or_origin_rejected(self):
        for issue in ["receipt", "state", "reset", "origin"]:
            e = copy.deepcopy(self.envelope)
            if issue == "receipt":
                e["observation"]["receipt"]["gasUsed"] = "0"
            elif issue == "state":
                e["row"]["post"]["strikes"] = 2
            elif issue == "reset":
                e["row"]["reset"]["registered"] = False
            else:
                e["origin"] = "SCOPE_RESEARCH"
            with self.assertRaises(ValueError):
                validate_integration_success(e)

    def test_fixed_denominators_and_research_guards(self):
        result = load(self.base / "complete.json")
        self.assertEqual(result["observedTransactions"], 9)
        self.assertEqual(len(result["groups"]), 5)
        self.assertTrue(all(x["passed"] for x in result["groups"]))
        config = load(CONFIG)
        self.assertFalse(config["measurement_authorized"])
        self.assertFalse(config["live_collection_supported"])
        self.assertIsNone(config["candidate_commit"])
        initial = load(self.base / "verified-initial-state.json")
        self.assertEqual(initial["block"]["number"], 18)
        self.assertEqual(initial["block"]["timestamp"], 1700000018)


if __name__ == "__main__":
    unittest.main()
