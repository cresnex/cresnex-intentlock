"""Synthetic offline fixtures only; no new research observations."""
import copy
import hashlib
import json
from pathlib import Path
import tempfile
import unittest

import analyze_scope_phase2 as phase2


def record(mode="profile", phase="MEASURED"):
    return {"key": "PILOT-01/D/MEASURED/1", "dataset_role": "PHASE2_MICROBENCH", "phase": phase,
            "mode": mode, "protocolHash": "fixture", "scenario_id": "PILOT-01", "baseline": "D",
            "receipt": {"transactionHash": "0xtest", "gasUsed": "21000", "effectiveGasPrice": "1000000000", "status": "success"},
            "transactionHash": "0xtest", "runtime": "0x00", "pollingInterval": 4000,
            "executionTimeNs": "1230000" if mode == "latency" else None,
            "executionTimeMs": 1.23 if mode == "latency" else None,
            "trace": {"structLogs": [{"op": "STOP"}]} if mode == "profile" else None,
            "predicates": {"status": "INCOMPLETE", "reason": "synthetic fixture"}}


def run_files(directory, row):
    attempt = {"mode": row["mode"], "status": "STARTED_NO_RETRY", "protocolHash": "fixture",
               "plan": {"dataset_role": "PHASE2_MICROBENCH", "measured_trials": 1,
                        "schedule": [{"key": row["key"], "phase": row["phase"],
                                      "row": {"scenario_id": "PILOT-01", "baseline": "D"}}]}}
    (directory / "attempt.json").write_text(json.dumps(attempt))
    (directory / "observations.jsonl").write_text(json.dumps(row) + "\n")
    (directory / "complete.json").write_text(json.dumps({"status": "COMPLETE_SMOKE_ONLY", "trials": 1}))


class Phase2Tests(unittest.TestCase):
    def test_latency_quantiles_use_linear_interpolation(self):
        summary = phase2.latency_summary([1, 2, 3, 4])
        self.assertEqual(summary["iqr"], 1.5)
        self.assertAlmostEqual(summary["p95"], 3.85)
        self.assertEqual(phase2.latency_summary([]), {"n": 0})

    def test_receipt_fee_is_precise_and_pec_not_invented(self):
        result = phase2.aggregate([record()], [record("latency")])
        fee = result["supplementary_total_transaction_fees"][record()["key"]]
        self.assertEqual(fee, {"wei": "21000000000000", "ETH": "0.000021000000000000"})
        self.assertEqual(result["PEC"]["missing_mapping"], 1)
        self.assertEqual(result["PEC"]["mapped"], {})
        self.assertIsNone(result["PO"]["mean"])

    def test_missing_price_remains_missing(self):
        row = record()
        del row["receipt"]["effectiveGasPrice"]
        result = phase2.aggregate([row], [])
        self.assertIsNone(result["supplementary_total_transaction_fees"][row["key"]]["ETH"])

    def test_warmups_excluded(self):
        row = record("latency", "WARMUP")
        result = phase2.aggregate([], [row])
        self.assertEqual(result["warmups_excluded"], 1)
        self.assertEqual(result["EL_ms_by_scenario_baseline_receipt"], {})

    def test_bytecode_or_outcome_mismatch_refused(self):
        for field in ["runtime", "status"]:
            row = record("latency")
            if field == "runtime":
                row["runtime"] = "0x01"
            else:
                row["receipt"]["status"] = "reverted"
            with self.assertRaises(ValueError):
                phase2.aggregate([record()], [row])

    def test_trace_result_must_match_raw_trace_and_receipt(self):
        row = record()
        analysis = {"key": row["key"], "transactionHash": row["transactionHash"],
                    "traceSha256": hashlib.sha256(json.dumps(row["trace"]["structLogs"], separators=(",", ":")).encode()).hexdigest(),
                    "receiptTransactionGas": "21000", "totalTransactionFeeWei": "21000000000000",
                    "PEC": {"policyGas": None}, "NE": {"total": None}, "internalPredicateChecks": {"total": None}}
        self.assertEqual(phase2.aggregate([row], [], [analysis])["PEC"]["missing_mapping"], 0)
        for field in ["traceSha256", "transactionHash", "receiptTransactionGas", "totalTransactionFeeWei"]:
            bad = copy.deepcopy(analysis)
            bad[field] = "0"
            with self.subTest(field=field), self.assertRaises(ValueError):
                phase2.aggregate([row], [], [bad])

    def test_run_validation(self):
        with tempfile.TemporaryDirectory() as path:
            root = Path(path)
            run_files(root, record("latency"))
            _, rows, status = phase2.validate_run(root, "latency")
            self.assertTrue(status["complete"])
            self.assertEqual(len(rows), 1)

    def test_duplicate_rows_and_incomplete_completion_refused(self):
        with tempfile.TemporaryDirectory() as path:
            root = Path(path)
            run_files(root, record())
            p = root / "observations.jsonl"
            p.write_text(p.read_text() * 2)
            with self.assertRaisesRegex(ValueError, "duplicate"):
                phase2.validate_run(root, "profile")
            p.write_text("")
            with self.assertRaisesRegex(ValueError, "incomplete"):
                phase2.validate_run(root, "profile")

    def test_partial_attempt_is_visible(self):
        with tempfile.TemporaryDirectory() as path:
            root = Path(path)
            run_files(root, record())
            (root / "complete.json").unlink()
            (root / "observations.jsonl").write_text("")
            self.assertEqual(phase2.validate_run(root, "profile")[2],
                             {"complete": False, "enrolled": 1, "observed": 0, "missing": 1})

    def test_profile_cannot_be_used_for_latency(self):
        with tempfile.TemporaryDirectory() as path:
            root = Path(path)
            row = record("latency")
            row["trace"] = {"structLogs": []}
            run_files(root, row)
            with self.assertRaisesRegex(ValueError, "tracing inside EL"):
                phase2.validate_run(root, "latency")

    def test_timing_and_protocol_mismatches(self):
        for field, value in [("executionTimeMs", 999), ("protocolHash", "other"), ("pollingInterval", 0)]:
            with tempfile.TemporaryDirectory() as path:
                root = Path(path)
                row = record("latency")
                run_files(root, row)
                row[field] = value
                (root / "observations.jsonl").write_text(json.dumps(row) + "\n")
                with self.subTest(field=field), self.assertRaises(ValueError):
                    phase2.validate_run(root, "latency")


if __name__ == "__main__":
    unittest.main()
