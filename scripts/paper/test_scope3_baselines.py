"""Deterministic pair/security tests, synthetic data only; no sockets/processes."""
import copy
import unittest
from scope3_common import ROOT, SYNTHETIC, load, digest
from scope3_baselines import BaselineCoordinator, validate_plan, summarize_pair_ledger, common_projection
from scope3_baseline_fixtures import SyntheticBaselineAdapter


class BaselineCoordinatorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.plan = validate_plan(load(ROOT / "docs/research/scope-baseline-preparation/plan.json"))
        cls.contexts = {c["id"]: c for c in cls.plan["contexts"]}
        cls.pairs = BaselineCoordinator(cls.plan, SyntheticBaselineAdapter).run_pairs()

    def coordinator(self, fault=None, arm="D", journal=None):
        return BaselineCoordinator(self.plan, lambda a: SyntheticBaselineAdapter(a, fault if a == arm else None), journal.append if journal is not None else lambda r: None)

    def test_complete_deterministic_ledger_and_na_denominators(self):
        summary = summarize_pair_ledger(self.plan, self.pairs)
        self.assertEqual(summary["fixture_validated_pairs"], 88)
        self.assertEqual(summary["na_pairs"], 104)
        self.assertEqual(summary["planned_slots"], 192)
        self.assertTrue(summary["complete"])
        self.assertFalse(summary["scientific_endpoint_accepted"])

    def test_repeat_produces_identical_fixture_records(self):
        repeated = self.coordinator().run_pairs()
        self.assertEqual(digest(self.pairs), digest(repeated))

    def test_all_cohorts_include_unsupported_arm_slots(self):
        result = self.coordinator().run_cohorts()
        self.assertEqual(len(result), 128)
        self.assertEqual(sum(x["status"] == "N/A" for x in result), 40)
        self.assertEqual(sum(len(x["observations"]) for x in result if x["status"] != "N/A"), 120)

    def test_unsupported_cell_never_constructs_an_adapter(self):
        def forbidden(arm):
            raise AssertionError("N/A adapter should not be constructed")
        c = BaselineCoordinator(self.plan, forbidden)
        result = c.run_arm(self.contexts["postcondition/c0"], "A")
        self.assertEqual(result["status"], "N/A")
        self.assertIsNone(result["observations"])

    def test_replay_preserves_exact_packet_and_consumed_nonce(self):
        c = self.coordinator()
        for arm in ["A", "B", "C", "D"]:
            row = c.run_arm(self.contexts["replay/c0"], arm)
            a, b = row["observations"]
            self.assertEqual(a["raw"]["transaction"]["data"], b["raw"]["transaction"]["data"])
            self.assertEqual(a["post"]["used_nonces"], b["post"]["used_nonces"])
            self.assertEqual(b["raw"]["receipt"]["status"], "reverted")
            self.assertEqual(b["post"]["agent_outer_nonce"], 2)

    def test_precondition_nonce_semantics_are_not_conflated(self):
        c = self.coordinator()
        b = c.run_arm(self.contexts["precondition/c0"], "B")["observations"][0]
        d = c.run_arm(self.contexts["precondition/c0"], "D")["observations"][0]
        self.assertEqual(b["raw"]["receipt"]["status"], "reverted")
        self.assertTrue(all(v is False for v in b["post"]["used_nonces"].values()))
        self.assertEqual(d["raw"]["receipt"]["status"], "success")
        self.assertTrue(all(d["post"]["used_nonces"].values()))

    def test_evidence_is_retained_across_distinct_violations(self):
        result = self.coordinator().run_arm(self.contexts["evidence/c0"], "D")
        self.assertEqual(len(result["post"]["evidence"]), 2)
        first = result["observations"][0]["post"]["evidence"]
        self.assertTrue(all(result["post"]["evidence"][k] == v for k, v in first.items()))

    def test_quarantine_denial_keeps_nonce_and_evidence(self):
        result = self.coordinator().run_arm(self.contexts["quarantine/c0"], "D")
        before, after = result["observations"][-2:]
        self.assertEqual(after["post"]["containment"], {"registered": True, "strikes": 3, "quarantined": True, "threshold": 3})
        self.assertEqual(before["post"]["evidence"], after["post"]["evidence"])
        self.assertEqual(after["pre"]["used_nonces"], after["post"]["used_nonces"])

    def test_ordinary_target_failure_not_counted_as_policy_violation(self):
        result = self.coordinator().run_arm(self.contexts["target_failure/c0"], "D")
        self.assertEqual(result["observations"][0]["validation"]["kind"], "ORDINARY_TARGET_FAILURE")
        self.assertEqual(result["post"]["containment"]["strikes"], 0)
        self.assertEqual(result["post"]["evidence"], {})

    def test_all_primary_pec_ne_fields_remain_na(self):
        for pair in self.pairs:
            if pair["status"] == "N/A":
                continue
            for arm in pair["arms"].values():
                for observation in arm["observations"]:
                    m = observation["validation"]["metrics"]
                    self.assertIsNone(m["PEC_complete"])
                    self.assertIsNone(m["NE_whole_program_predicates"])

    def test_negative_receipt_nonce_code_and_protected_state_cases(self):
        for fault in ["leak_balance", "leak_allowance", "evidence", "no_rollback", "receipt", "chain", "nonce", "code", "missing", "metric", "provenance"]:
            journal = []
            with self.subTest(fault=fault), self.assertRaises((ValueError, KeyError)):
                self.coordinator(fault, journal=journal).run_arm(self.contexts["postcondition/c0"], "D")
            self.assertTrue(any(x["status"] == "INCOMPLETE_OR_FAILED_NOT_RETRIED" for x in journal))
            if fault != "missing":
                pending = next(x for x in journal if x["status"] == "OBSERVED_PENDING_VALIDATION")
                self.assertIn("receipt", pending["raw"])

    def test_failed_reset_stops_without_retry(self):
        journal = []
        with self.assertRaisesRegex(RuntimeError, "reset failed"):
            self.coordinator("reset", journal=journal).run_arm(self.contexts["legitimate/c0"], "D")
        self.assertEqual(sum(x["status"] == "OBSERVED_PENDING_VALIDATION" for x in journal), 1)
        self.assertTrue(any(x["status"] == "RESET_FAILED_NOT_RETRIED" for x in journal))
        self.assertEqual(journal[-1]["status"], "ARM_ABORTED_NOT_RETRIED")

    def test_initial_code_and_balance_mismatch_fail_before_execution(self):
        for fault in ["initial_code", "initial_balance", "initial_owner"]:
            with self.assertRaises(ValueError):
                self.coordinator(fault).run_arm(self.contexts["legitimate/c0"], "D")

    def test_live_adapter_and_research_plan_are_rejected(self):
        class Live(SyntheticBaselineAdapter):
            origin = "LOCAL_ANVIL_INTEGRATION_DIAGNOSTIC_NOT_RESEARCH"
        c = BaselineCoordinator(self.plan, Live)
        with self.assertRaisesRegex(ValueError, "live research collection disabled"):
            c.run_arm(self.contexts["legitimate/c0"], "D")
        p = copy.deepcopy(self.plan); p["measurement_authorized"] = True
        with self.assertRaises(ValueError):
            BaselineCoordinator(p, SyntheticBaselineAdapter)

    def test_missing_duplicate_and_posthoc_na_do_not_shrink_denominators(self):
        short = self.pairs[:-1]
        self.assertFalse(summarize_pair_ledger(self.plan, short)["complete"])
        self.assertEqual(len(summarize_pair_ledger(self.plan, short)["missing_ids"]), 1)
        with self.assertRaisesRegex(ValueError, "duplicate"):
            summarize_pair_ledger(self.plan, [self.pairs[0], self.pairs[0]])
        row = copy.deepcopy(next(p for p in self.pairs if p["status"] != "N/A"))
        row.update(status="N/A", observations=None)
        with self.assertRaisesRegex(ValueError, "post-hoc"):
            summarize_pair_ledger(self.plan, [row])

    def test_tampered_record_cannot_pass_by_verified_flag_alone(self):
        row = copy.deepcopy(next(p for p in self.pairs if p["status"] != "N/A"))
        arm = next(iter(row["arms"].values()))
        arm["observations"][0]["post"]["allowances"][next(iter(arm["pre"]["allowances"]))] = "1"
        with self.assertRaises(ValueError):
            summarize_pair_ledger(self.plan, [row])

    def test_unregistered_context_and_pair_are_rejected(self):
        c = self.coordinator(); altered = copy.deepcopy(self.contexts["legitimate/c0"]); altered["id"] = "unknown"
        with self.assertRaisesRegex(ValueError, "unregistered"):
            c.run_arm(altered, "D")
        with self.assertRaisesRegex(ValueError, "unregistered"):
            c.run_pair({"id": "unknown"})

    def test_full_state_is_preserved_even_where_projection_excludes_code(self):
        pair = next(p for p in self.pairs if p["status"] != "N/A" and "D" in p["arms"])
        left, right = pair["arms"].values()
        self.assertNotEqual(left["pre"]["codeHashes"], right["pre"]["codeHashes"])
        self.assertEqual(common_projection(left["pre"]), common_projection(right["pre"]))
        self.assertEqual(left["pre"], left["reset"])
        self.assertEqual(right["pre"], right["reset"])

    def test_prior_evidence_cannot_be_erased_by_second_violation(self):
        with self.assertRaisesRegex(ValueError, "protected state"):
            self.coordinator("prior_evidence").run_arm(self.contexts["evidence/c0"], "D")

    def test_incomplete_protected_snapshot_fails_before_execution(self):
        class Incomplete(SyntheticBaselineAdapter):
            def setup(self, context, arm, fixture):
                super().setup(context, arm, fixture)
                del self.state["allowances"][next(iter(self.state["allowances"]))]
        with self.assertRaisesRegex(ValueError, "incomplete protected"):
            BaselineCoordinator(self.plan, Incomplete).run_arm(self.contexts["legitimate/c0"], "D")

    def test_failed_pair_keeps_original_planned_denominator(self):
        pair = next(p for p in self.plan["pairs"] if p["status"] != "N/A")
        summary = summarize_pair_ledger(self.plan, [{"pair_id": pair["id"], "status": "INCOMPLETE_OR_FAILED_NOT_RETRIED"}])
        self.assertEqual(summary["planned_conditional_pairs"], 88)
        self.assertEqual(summary["failed_or_incomplete"], 1)
        self.assertEqual(len(summary["missing_ids"]), 191)
        self.assertFalse(summary["complete"])


if __name__ == "__main__":
    unittest.main()
