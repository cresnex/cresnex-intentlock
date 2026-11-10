"""Independent timeline reader tests using offline logical-clock fixtures only."""
import copy
import json
import subprocess
import unittest
from scope3_common import ROOT
from scope3_latency import validate_latency


class LatencyReaderTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        program = """import {syntheticTiming} from './web/scripts/scope-phase3-latency-fixtures.mjs';
const out=[];for(const ms of [0,20,80])out.push(await syntheticTiming('fixture-hash',{visibility_ms:ms}));console.log(JSON.stringify(out));"""
        cls.rows = json.loads(subprocess.check_output(['node', '--input-type=module', '-e', program], cwd=ROOT, text=True))

    def test_controlled_visibility_and_three_metrics(self):
        reports = [validate_latency(r, 'fixture-hash') for r in self.rows]
        self.assertEqual([r['receipt_observation_ms'] for r in reports], [1, 27, 105])
        self.assertEqual([r['submission_ms'] for r in reports], [2, 2, 2])
        self.assertTrue(all(r['mining_latency_ns'] is None for r in reports))

    def test_reject_incomplete_nonmonotonic_profile_summary_and_flush(self):
        changes = [lambda r: r['timeline']['phases'].pop('signing_end'),
                   lambda r: r['timeline']['phases'].update(signing_start='-1'),
                   lambda r: r['timeline']['phases'].update(broadcast_response='0'),
                   lambda r: r['timeline']['profile'].update(poll_interval_ms=4000),
                   lambda r: r['timeline']['polls'][0].update(error='RPC timeout'),
                   lambda r: r['timeline'].update(waits=[]),
                   lambda r: r['persistence'].update(status='FAILED'),
                   lambda r: r['summary'].update(mining_latency_ns='1'),
                   lambda r: r['timeline']['rpc'][0].update(end_ns='9999999999')]
        for change in changes:
            row = copy.deepcopy(self.rows[1])
            change(row)
            with self.assertRaises((ValueError, KeyError, TypeError)):
                validate_latency(row, 'fixture-hash')


    def test_deadline_wakeup_telemetry_is_independently_checked(self):
        program = """import {syntheticTiming} from './web/scripts/scope-phase3-latency-fixtures.mjs';
console.log(JSON.stringify(await syntheticTiming('fixture-hash',{wake_pattern_ns:['24900000','1000000']})));"""
        row = json.loads(subprocess.check_output(['node', '--input-type=module', '-e', program], cwd=ROOT, text=True))
        validate_latency(row, 'fixture-hash')
        self.assertEqual(len(row['timeline']['waits'][0]['wakeups']), 2)
        for change in [lambda r: r['timeline']['waits'][0].update(status='FAILED'),
                       lambda r: r['timeline']['waits'][0].update(overall_deadline_ns='99999999999'),
                       lambda r: r['timeline']['waits'][0]['wakeups'][0].update(requested_ms=999999),
                       lambda r: r['timeline']['polls'][0].update(rpc_budget_ms=99999),
                       lambda r: r['timeline']['submission'].update(acknowledged=False)]:
            bad = copy.deepcopy(row)
            change(bad)
            with self.assertRaises(ValueError):
                validate_latency(bad, 'fixture-hash')


    def test_historical_profile_is_not_accepted_for_new_request(self):
        old = json.loads((ROOT / 'docs/research/scope-latency-activation-conformance-20261028/live-001/result.json').read_text())['records'][0]
        validate_latency(old['timing'], old['raw']['transaction_hash'])
        with self.assertRaises(ValueError):
            validate_latency(old['timing'], old['raw']['transaction_hash'], self.rows[0]['timeline']['profile'])
