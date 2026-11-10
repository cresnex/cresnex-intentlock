"""Synthetic and saved-data harness tests; no EVM/RPC or SCOPE execution."""
import copy
from fractions import Fraction
from pathlib import Path
import tempfile
import unittest

from scope3_common import CONFIG, ROOT, SYNTHETIC, canonical, digest, load, manifest_check, new_directory, jaccard
from scope3_workloads import generate
from scope3_harness import PairedHarness, SyntheticAdapter, initial_state, validate_security
from scope3_analysis import primary_analysis, quantile_exact, cluster_draws, replay_saved_v2


def address(n):
    return "0x" + format(n, "040x")


def fixture():
    body = {"origin": "PREDICTED_FIXTURE_NOT_DEPLOYED", "owner": address(20), "agent": address(21), "account": address(22),
            "tokens": [address(i) for i in range(1, 9)], "chainId": 31337, "tokenDecimals": 6}
    return {**body, "fixture_hash": digest(body)}


def test_bindings(manifest):
    bindings = []
    for c in manifest["cases"] + manifest["warmups"]:
        packet = {"to": manifest["fixture"]["account"], "value": "0", "data": "SYNTHETIC_PACKET_ONLY:" + c["semantics_hash"]}
        bindings.append({"case_id": c["id"], "semantics_hash": c["semantics_hash"], "packet": packet, "packet_hash": digest(packet)})
    return {"origin": "SYNTHETIC_PACKET_FIXTURES", "workload_hash": manifest["manifest_hash"], "cases": bindings}


class Scope3Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.config = load(CONFIG)
        cls.manifest = generate(fixture(), cls.config)
        cls.bindings = test_bindings(cls.manifest)
        cls.rows = PairedHarness(cls.manifest, cls.bindings, SyntheticAdapter()).run(cls.config["primary_cell"])

    def test_deterministic_full_matrix_and_distinct_contexts(self):
        self.assertEqual(generate(fixture(), self.config), self.manifest)
        self.assertEqual(len(self.manifest["cases"]), 3600)
        self.assertEqual(len(self.manifest["warmups"]), 2700)
        selected = [c for c in self.manifest["cases"] if c["cell"] == self.config["primary_cell"]]
        self.assertEqual(len({c["amount"] for c in selected}), 200)
        self.assertEqual(len({c["semantics_hash"] for c in selected}), 200)
        self.assertEqual(len({c["nonce"] for c in self.manifest["cases"] + self.manifest["warmups"]}), 6300)

    def test_overlap_positions_and_group_cardinality(self):
        for level, expected in [("low", 0), ("medium", .5), ("high", 1)]:
            for k in [2, 4, 8]:
                c = next(c for c in self.manifest["cases"] if c["cell"] == f"transfer-{level}-k{k}")
                self.assertEqual(len(c["constraint_group_PO"]["pairs"]), k * (k - 1) // 2)
                self.assertEqual(c["constraint_group_PO"]["mean"], expected)

    def test_balanced_order_and_latency_subset(self):
        primary = [c for c in self.manifest["cases"] if c["cell"] == self.config["primary_cell"]]
        for block in range(20):
            rows = [c for c in primary if c["block"] == block]
            self.assertEqual(sum(c["arm_order"][0] == "v2" for c in rows), 5)
        selected = [c for c in primary if c["latency_profile_selected"]]
        self.assertEqual(len(selected), 10)
        self.assertEqual(len({c["block"] for c in selected}), 10)

    def test_semantics_and_manifest_tampering_refused(self):
        manifest = copy.deepcopy(self.manifest)
        manifest["cases"][0]["amount"] = "999"
        with self.assertRaisesRegex(ValueError, "manifest integrity"):
            manifest_check(manifest)
        manifest["manifest_hash"] = digest({k: v for k, v in manifest.items() if k != "manifest_hash"})
        with self.assertRaisesRegex(ValueError, "case integrity"):
            manifest_check(manifest)

    def test_duplicate_ids_nonces_refused(self):
        for field in ["id", "nonce"]:
            manifest = copy.deepcopy(self.manifest)
            manifest["cases"][1][field] = manifest["cases"][0][field]
            manifest["manifest_hash"] = digest({k: v for k, v in manifest.items() if k != "manifest_hash"})
            with self.assertRaises(ValueError):
                manifest_check(manifest)

    def test_pairing_warmups_and_uncertified_metrics(self):
        self.assertEqual(len(self.rows), 600)
        self.assertEqual(sum(r["phase"] == "MEASURED" for r in self.rows), 400)
        self.assertEqual(sum(r["phase"] == "WARMUP" for r in self.rows), 200)
        self.assertTrue(all(r["reset_verified"] for r in self.rows))
        self.assertTrue(all(r["metrics"]["PEC_complete"] is None and r["metrics"]["NE_whole_program_predicates"] is None for r in self.rows))
        self.assertTrue(all(r["origin"] == SYNTHETIC for r in self.rows))

    def test_latency_repetition_pairing_and_counts(self):
        rows = PairedHarness(self.manifest, self.bindings, SyntheticAdapter()).run(self.config["primary_cell"], "latency", repetitions=2)
        self.assertEqual(len(rows), 140)  # 10 contexts * 2 arms * (5 warmups + 2 repeats)
        self.assertTrue(all(r["observation"]["trace"] is None for r in rows))
        measured = [r for r in rows if r["phase"] == "MEASURED"]
        first = measured[0]["case_id"]
        arms = [r["arm"] for r in measured if r["case_id"] == first]
        self.assertEqual(arms[:2], list(reversed(arms[2:])))

    def test_profile_and_live_adapter_fail_closed(self):
        with self.assertRaisesRegex(ValueError, "does not fabricate trace"):
            PairedHarness(self.manifest, self.bindings, SyntheticAdapter()).run(self.config["primary_cell"], "profile")
        adapter = SyntheticAdapter()
        adapter.origin = "MEASURED"
        with self.assertRaisesRegex(ValueError, "live collection"):
            PairedHarness(self.manifest, self.bindings, adapter)

    def test_starting_state_mismatch_stops_pair(self):
        class WrongStart(SyntheticAdapter):
            def setup(self, case, fixture_data, arm):
                super().setup(case, fixture_data, arm)
                if arm == "scope":
                    self.state["strikes"] = 1
        with self.assertRaises(ValueError):
            PairedHarness(self.manifest, self.bindings, WrongStart()).run(self.config["primary_cell"])

    def test_bad_reset_is_recorded_and_not_retried(self):
        journal = []
        class BadReset(SyntheticAdapter):
            def restore(self, snapshot):
                super().restore(snapshot)
                self.state["strikes"] = 1
                return True
        with self.assertRaisesRegex(ValueError, "reset/state"):
            PairedHarness(self.manifest, self.bindings, BadReset(), journal.append).run(self.config["primary_cell"])
        self.assertEqual(journal[-1]["status"], "RESET_FAILED_NOT_RETRIED")
        self.assertIsNotNone(journal[-1]["observation"])

    def test_target_nonce_allowance_and_event_regressions_refused(self):
        for issue in ["target", "nonce", "allowance", "event"]:
            class BadResult(SyntheticAdapter):
                def measure(self, case, arm, mode, binding, repetition):
                    r = super().measure(case, arm, mode, binding, repetition)
                    if issue == "target": r["target_events"] = []
                    if issue == "nonce": self.state["used_nonces"][case["nonce"]] = False
                    if issue == "allowance": self.state["allowances"]["unknown-spender"] = "1"
                    if issue == "event": r["events"]["intent_executed"] = False
                    return r
            with self.subTest(issue=issue), self.assertRaises(ValueError):
                PairedHarness(self.manifest, self.bindings, BadResult()).run(self.config["primary_cell"])

    def test_packet_mutation_refused(self):
        bindings = copy.deepcopy(self.bindings)
        for b in bindings["cases"]:
            b["packet"]["data"] += "changed"
        with self.assertRaisesRegex(ValueError, "packet semantics/integrity"):
            PairedHarness(self.manifest, bindings, SyntheticAdapter()).run(self.config["primary_cell"])

    def test_bootstrap_preserves_pairs_clusters_and_never_claims_success(self):
        result = primary_analysis(self.manifest, self.rows, self.config)
        self.assertEqual(result["point_exact"], "1/5")
        self.assertEqual(result["lower_exact"], "1/5")
        self.assertTrue(result["statistical_threshold_test_met"])
        self.assertFalse(result["scientific_endpoint_accepted"])
        self.assertEqual(result["fixture_clusters"], 20)
        self.assertEqual(len(cluster_draws(self.config["stats_seed"], 20, 10000)), 10000)

    def test_exact_boundary_and_no_rounding_acceptance(self):
        exact = PairedHarness(self.manifest, self.bindings, SyntheticAdapter(9, 10)).run(self.config["primary_cell"], include_warmups=False)
        self.assertTrue(primary_analysis(self.manifest, exact, self.config)["statistical_threshold_test_met"])
        below = PairedHarness(self.manifest, self.bindings, SyntheticAdapter(91, 100)).run(self.config["primary_cell"], include_warmups=False)
        self.assertFalse(primary_analysis(self.manifest, below, self.config)["statistical_threshold_test_met"])

    def test_missing_duplicate_and_unresolved_rows_refused(self):
        measured = [r for r in self.rows if r["phase"] == "MEASURED"]
        for values in [measured[:-1], measured + [measured[0]]]:
            with self.assertRaises(ValueError):
                primary_analysis(self.manifest, values, self.config)
        bad = copy.deepcopy(measured)
        bad[0]["security"]["verified"] = False
        with self.assertRaises(ValueError):
            primary_analysis(self.manifest, bad, self.config)

    def test_mismatched_pairs_and_posthoc_config_refused(self):
        for field in ["packet_hash", "pre_hash", "post_semantics_hash"]:
            rows = copy.deepcopy(self.rows)
            next(r for r in rows if r["phase"] == "MEASURED")[field] = "wrong"
            with self.assertRaises(ValueError):
                primary_analysis(self.manifest, rows, self.config)
        config = copy.deepcopy(self.config)
        config["reduction_target"] = "1/20"
        with self.assertRaisesRegex(ValueError, "post-hoc"):
            primary_analysis(self.manifest, self.rows, config)

    def test_exact_quantile_and_draw_reproducibility(self):
        self.assertEqual(quantile_exact([Fraction(0), Fraction(1)], Fraction(1, 20)), Fraction(1, 20))
        self.assertEqual(cluster_draws("oracle", 3, 10), cluster_draws("oracle", 3, 10))
        self.assertTrue(all(len(r) == 3 for r in cluster_draws("oracle", 3, 10)))

    def test_cross_language_integer_valued_float_hashes(self):
        self.assertEqual(canonical([0.0, .5, 1.0]), "[0,0.5,1]")
        self.assertEqual(digest({"overlap": 1.0}), digest({"overlap": 1}))

    def test_distinct_explicit_predicate_sets(self):
        from scope3_analysis import overlap_descriptors
        atoms = [["a", "b"], ["b", "c"], ["d"]]
        self.assertAlmostEqual(jaccard(atoms[0], atoms[1]), 1 / 3)
        self.assertEqual(jaccard(atoms[0], atoms[2]), 0)
        self.assertIsNone(jaccard([], []))
        cases = copy.deepcopy(self.manifest["cases"][:3])
        for c in cases:
            c["cell"] = "explicit-test"
        bound = {"cases": [{"case_id": c["id"], "PO_inter_policy_set": {
            "unit": "whole_policy_explicit_conditions", "atoms": a}} for c, a in zip(cases, atoms)]}
        result = overlap_descriptors({"cases": cases}, bound)["cells"]["explicit-test"]
        self.assertEqual(result["PO_inter_policy"]["eligible_pairs"], 3)
        self.assertAlmostEqual(result["PO_inter_policy"]["mean"], 1 / 9)

    def test_variable_cluster_bootstrap_matches_independent_sum_oracle(self):
        rows = copy.deepcopy(self.rows)
        totals = {i: [0, 0] for i in range(20)}
        for row in rows:
            if row["phase"] != "MEASURED":
                continue
            b = row["block"]
            gas = 100000 + b * 100 if row["arm"] == "v2" else 70000 + b * 1500
            row["observation"]["receipt"]["gasUsed"] = str(gas)
            totals[b][row["arm"] == "scope"] += gas
        result = primary_analysis(self.manifest, rows, self.config)
        samples = []
        for draw in cluster_draws(self.config["stats_seed"], 20, 10000):
            v = sum(totals[b][0] for b in draw)
            s = sum(totals[b][1] for b in draw)
            samples.append(Fraction(v - s, v))
        ordered = sorted(samples)
        # Type-7 fifth percentile: index 499.95 for 10,000 replicates.
        oracle = ordered[499] / 20 + ordered[500] * 19 / 20
        self.assertEqual(Fraction(result["lower_exact"]), oracle)

    def test_rejection_cannot_change_authorization_configuration(self):
        pre = initial_state(self.manifest["cases"][0], self.manifest["fixture"])
        post = copy.deepcopy(pre)
        post["owner"] = address(999)
        obs = {"receipt": {"status": "reverted"}, "events": {}, "decoded_error": "BadSignature"}
        with self.assertRaisesRegex(ValueError, "authorization configuration"):
            validate_security("AUTH_REJECTION", "unused", pre, post, obs, expected_error="BadSignature")

    def test_security_threshold_evidence_and_denial(self):
        case = self.manifest["cases"][0]
        pre = initial_state(case, self.manifest["fixture"])
        nonce = case["nonce"]
        for i in range(3):
            nonce = str(100 + i)
            pre["used_nonces"][nonce] = False
            post = copy.deepcopy(pre)
            post["used_nonces"][nonce] = True
            post["strikes"] += 1
            post["quarantined"] = post["strikes"] >= 3
            record = {"evidence_hash": f"SYNTHETIC-{i}", "nonce": nonce, "strikes": i + 1,
                      "quarantined": i == 2, "agent": pre["agent"], "code": 1}
            post["evidence"][record["evidence_hash"]] = record
            observation = {"receipt": {"status": "success"}, "events": {"violation": record}}
            self.assertTrue(validate_security("POLICY_REJECTION", nonce, pre, post, observation, expected_code=1)["verified"])
            broken = copy.deepcopy(post)
            broken["evidence"] = {}
            with self.assertRaises(ValueError):
                validate_security("POLICY_REJECTION", nonce, pre, broken, observation, expected_code=1)
            pre = post
        denied = {"receipt": {"status": "reverted"}, "events": {"violation": None}, "decoded_error": "AgentQuarantinedError"}
        self.assertTrue(validate_security("QUARANTINE_DENIAL", nonce, pre, copy.deepcopy(pre), denied)["verified"])
        bad = copy.deepcopy(pre)
        bad["strikes"] = 4
        with self.assertRaises(ValueError):
            validate_security("QUARANTINE_DENIAL", nonce, pre, bad, denied)

    def test_owner_and_nonowner_recovery_gates(self):
        pre = initial_state(self.manifest["cases"][0], self.manifest["fixture"])
        pre.update(strikes=3, quarantined=True)
        denied = {"receipt": {"status": "reverted"}, "events": {}, "decoded_error": "OwnableUnauthorizedAccount", "caller": pre["agent"]}
        self.assertTrue(validate_security("NONOWNER_RECOVERY", "unused", pre, copy.deepcopy(pre), denied)["verified"])
        post = copy.deepcopy(pre)
        post["quarantined"] = False
        owner = {"receipt": {"status": "success"}, "caller": pre["owner"], "events": {}}
        self.assertTrue(validate_security("OWNER_UNQUARANTINE", "unused", pre, post, owner)["verified"])
        after = copy.deepcopy(post)
        after["strikes"] = 0
        self.assertTrue(validate_security("OWNER_RESET", "unused", post, after, owner)["verified"])

    def test_rollback_requires_observed_writes_and_failure_provenance(self):
        pre = initial_state(self.manifest["cases"][0], self.manifest["fixture"])
        nonce = next(iter(pre["used_nonces"]))
        post = copy.deepcopy(pre)
        post["used_nonces"][nonce] = True
        post["strikes"] = 1
        record = {"evidence_hash": "SYNTHETIC-rollback", "nonce": nonce, "strikes": 1, "quarantined": False, "agent": pre["agent"], "code": 2}
        post["evidence"][record["evidence_hash"]] = record
        obs = {"receipt": {"status": "success"}, "events": {"violation": record},
               "rollback_proof": {"structLogs": [{"op": "SSTORE", "depth": 3}, {"op": "REVERT", "depth": 2}], "source_stage": "_validateOutcomes", "violation_code": 2}}
        self.assertTrue(validate_security("ROLLBACK", nonce, pre, post, obs, expected_code=2)["rollback_exercised"])
        obs["rollback_proof"]["structLogs"] = [{"op": "REVERT", "depth": 2}]
        with self.assertRaisesRegex(ValueError, "not exercised"):
            validate_security("ROLLBACK", nonce, pre, post, obs, expected_code=2)

    def test_saved_measurements_are_not_scope_pairs(self):
        def rows(path):
            import json
            return [json.loads(line) for line in Path(path).read_text().splitlines()]
        base = ROOT / "docs/research/scope-smoke-validation"
        result = replay_saved_v2(rows(base / "raw-profile/observations.jsonl"), rows(base / "raw-latency/observations.jsonl"))
        self.assertEqual(result["scope_rows"], 0)
        self.assertIsNone(result["primary_reduction"])
        self.assertFalse(result["scientific_endpoint_accepted"])

    def test_output_safety_and_no_overwrite(self):
        with tempfile.TemporaryDirectory() as directory:
            with self.assertRaises(ValueError):
                new_directory(directory)
        with self.assertRaises(ValueError):
            new_directory(ROOT / "paper-artifacts/forbidden-scope3")


if __name__ == "__main__":
    unittest.main()
