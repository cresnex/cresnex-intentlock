"""Validation and evidence-negative tests using copies of the recorded pilot."""
import copy
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

import analyze_scope_baseline as audit


class BaselineTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = audit.jsonl(audit.ROOT / audit.RUN / "executions.jsonl")
        cls.journal = audit.jsonl(audit.ROOT / audit.RUN / "observations.journal.jsonl")
        cls.pilot = audit.load(audit.ROOT / "paper-artifacts/reproducibility/pilot-scenarios.json")
        cls.schema = audit.load(audit.ROOT / "paper-artifacts/system/execution-row.schema.json")
        cls.sentinel = audit.load(audit.ROOT / "paper-artifacts/runs/.measured-pilot-attempt.json")

    def validate(self, rows=None, journal=None):
        return audit.validate_records(rows if rows is not None else self.rows,
                                      journal if journal is not None else self.journal,
                                      self.pilot, self.schema, self.sentinel)

    def row(self, scenario, baseline):
        return copy.deepcopy(next(r for r in self.rows if r["scenario_id"] == scenario and r["baseline"] == baseline))

    def observation(self, scenario, baseline):
        return copy.deepcopy(self.validate()[(scenario, baseline, 1)])

    def test_frozen_counts_and_eligible_rates(self):
        observations = self.validate()
        metrics = audit.metrics(self.rows, observations)
        self.assertEqual(len(observations), 27)
        self.assertEqual(sum(b["NE"]["measured_outer_transactions"] for b in metrics.values()), 27)
        self.assertEqual(metrics["D"]["ARR"], audit.rate(9, 9))
        self.assertEqual(metrics["D"]["RC"], {
            **audit.rate(2, 2), "scope": "Traced postcondition-failure subset; observed STATE fields only. Pre-execution policy/authentication rejections excluded."})
        self.assertEqual(metrics["A"]["ARR"], audit.rate(1, 6))
        self.assertIsNone(metrics["B"]["ARR"]["percent"])
        self.assertEqual(metrics["B"]["ARR"]["unresolved"], 1)
        for value in metrics.values():
            self.assertEqual(value["LCR"]["applicable_denominator"], 1)
            self.assertEqual(value["LCR"]["percent"], 100)

    def test_duplicate_execution(self):
        rows = copy.deepcopy(self.rows)
        rows[1] = rows[0]
        with self.assertRaisesRegex(ValueError, "duplicate execution"):
            self.validate(rows)

    def test_missing_journal(self):
        with self.assertRaisesRegex(ValueError, "journal count"):
            self.validate(journal=self.journal[:-1])

    def test_duplicate_journal(self):
        journal = copy.deepcopy(self.journal)
        journal[1].update({k: journal[0][k] for k in ("scenario_id", "baseline", "repetition")})
        with self.assertRaisesRegex(ValueError, "duplicate journal"):
            self.validate(journal=journal)

    def test_invalid_schema_fields_types_and_units(self):
        mutations = [lambda r: r.pop("gas_used"), lambda r: r.update(gas_used=True),
                     lambda r: r.update(gas_used=-1), lambda r: r.update(transaction_hash="garbage"),
                     lambda r: r.update(execution_time_ms=float("nan")),
                     lambda r: r.update(execution_time_ns="123")]
        for mutate in mutations:
            with self.subTest(mutate=mutate):
                rows = copy.deepcopy(self.rows)
                mutate(rows[0])
                with self.assertRaises(ValueError):
                    self.validate(rows)

    def test_na_has_no_synthetic_measurement(self):
        rows = copy.deepcopy(self.rows)
        next(r for r in rows if r["applicability"] == "NOT_APPLICABLE")["gas_used"] = 1
        with self.assertRaisesRegex(ValueError, "N/A measurement"):
            self.validate(rows)

    def test_provenance_and_frozen_labels(self):
        for field, value in [("git_commit", "0" * 40), ("run_id", "other"),
                             ("legitimate_or_attack", "LEGITIMATE"),
                             ("expected_verdict", "REJECT"), ("dataset_role", "FINAL")]:
            rows = copy.deepcopy(self.rows)
            index = 4 if field == "legitimate_or_attack" else 0
            rows[index][field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                self.validate(rows)

    def test_receipt_and_timing_pairing(self):
        for field in ("gas_used", "block_number", "execution_time_ms"):
            rows = copy.deepcopy(self.rows)
            rows[0][field] += 1
            with self.subTest(field=field), self.assertRaises(ValueError):
                self.validate(rows)

    def test_classification_cannot_change_silently(self):
        rows = copy.deepcopy(self.rows)
        rows[0]["actual_verdict"] = "REJECT"
        with self.assertRaisesRegex(ValueError, "classification mismatch"):
            self.validate(rows)

    def test_rejection_flag_without_containment_is_insufficient(self):
        row, obs = self.row("PILOT-02", "D"), self.observation("PILOT-02", "D")
        for mutate in [lambda o: o["post"].update(thiefUsdc="1"),
                       lambda o: o.update(rollbackVerified=False),
                       lambda o: o.update(storedViolationResult=None),
                       lambda o: o["dSignals"].update(intentViolation=False)]:
            damaged = copy.deepcopy(obs)
            mutate(damaged)
            self.assertFalse(audit.rejection_evidence(row, damaged))

    def test_unknown_guard_stays_unresolved(self):
        row, obs = self.row("PILOT-03", "B"), self.observation("PILOT-03", "B")
        self.assertEqual(row["actual_verdict"], "REJECT")
        self.assertFalse(audit.rejection_evidence(row, obs))

    def test_rc_requires_postcondition_trace(self):
        self.assertFalse(audit.rollback_trial(self.observation("PILOT-02", "D")))
        obs = self.observation("PILOT-05", "D")
        self.assertTrue(audit.rollback_trial(obs))
        obs["traceEvidence"] = None
        self.assertFalse(audit.rollback_trial(obs))

    def test_stored_record_must_match_event(self):
        row, obs = self.row("PILOT-02", "D"), self.observation("PILOT-02", "D")
        obs["storedViolationResult"]["violationRecord"]["code"] = 999
        self.assertFalse(audit.rejection_evidence(row, obs))

    def test_replay_requires_observed_prestate(self):
        row, obs = self.row("PILOT-07", "A"), self.observation("PILOT-07", "A")
        obs["pre"]["nonceUsed"] = False
        self.assertFalse(audit.rejection_evidence(row, obs))

    def test_quarantine_requires_observed_prestate(self):
        row, obs = self.row("PILOT-10", "D"), self.observation("PILOT-10", "D")
        obs["pre"]["dAgent"]["quarantined"] = False
        self.assertFalse(audit.rejection_evidence(row, obs))

    def test_success_receipt_alone_is_insufficient(self):
        row, obs = self.row("PILOT-01", "D"), self.observation("PILOT-01", "D")
        obs["dSignals"]["intentExecuted"] = False
        self.assertFalse(audit.completion_evidence(row, obs))
        obs["finalStateOk"] = False
        self.assertFalse(audit.completion_evidence(row, obs))

    def test_zero_denominator_and_unknown_rates(self):
        self.assertIsNone(audit.rate(0, 0)["percent"])
        self.assertIsNone(audit.rate(1, 3, 1)["percent"])

    def test_duplicate_json_keys_and_nonfinite_are_rejected(self):
        for text in ['{"gas":1,"gas":2}', '{"gas":NaN}', '{"gas":Infinity}']:
            with self.assertRaises(ValueError):
                audit.decode(text)

    def test_existing_and_frozen_outputs_refused(self):
        with tempfile.TemporaryDirectory() as directory:
            for target in (Path(directory), audit.ROOT / "paper-artifacts/new-analysis"):
                with patch.object(sys, "argv", ["analyzer", "--output", str(target)]):
                    with self.assertRaises(ValueError), patch.object(audit, "build_report") as build:
                        audit.main()
                    build.assert_not_called()

    def test_full_provenance_and_deterministic_report(self):
        report = audit.build_report()
        self.assertEqual(set(report["primary_parameters"]), {"PEC", "NE", "PO", "EL", "ARR", "LCR", "RC"})
        self.assertEqual(report["counts"]["measured_final_corpus_executions"], 0)
        self.assertIn("MISSING", report["coverage"]["PO"])
        self.assertIn("MISSING", report["coverage"]["PEC"])
        self.assertEqual(audit.markdown(report), audit.markdown(copy.deepcopy(report)))
        self.assertEqual(report["provenance"]["measured_commit"], self.sentinel["git_commit"])

    def test_wrong_branch_refused(self):
        with patch.object(audit, "git", return_value=b"main\n"):
            with self.assertRaisesRegex(ValueError, "research/scope"):
                audit.verify_provenance()

    def test_altered_frozen_bytes_refused(self):
        real_git = audit.git

        def altered(*args):
            data = real_git(*args)
            return data + b"tampered" if args[0] == "show" else data

        with patch.object(audit, "git", side_effect=altered):
            with self.assertRaisesRegex(ValueError, "frozen baseline modified"):
                audit.verify_provenance()


if __name__ == "__main__":
    unittest.main()
