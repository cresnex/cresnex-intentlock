"""Offline validation only; no transport, child Anvil, or measured samples."""
from copy import deepcopy
import unittest
from scope3_common import ROOT, load
from scope3_comparative import validate_comparative

BASE = ROOT / 'docs/research/scope-comparative-bridge-20261028'


class ComparativeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Immutable saved synthetic observations exercise the independent reader.
        cls.request = load(BASE / 'freeze-001/request.json')
        cls.result = load(BASE / 'offline-001/result.json')

    def test_four_synthetic_trials_independently_verified(self):
        report = validate_comparative(self.request, self.result)
        self.assertEqual(len(report['verified_trials']), 4)
        self.assertEqual(report['research_measurements_collected'], 0)
        self.assertFalse(report['security_equivalence'])

    def test_missing_denominators_and_duplicate_selection(self):
        for corrupt in [lambda r: r['records'].pop(), lambda r: r.update(enrolled_trials=3),
                        lambda r: r['records'].__setitem__(1, r['records'][0]),
                        lambda r: r['excluded'].append({'trial_id': 'missing', 'reason': 'missing receipt'})]:
            result = deepcopy(self.result)
            corrupt(result)
            with self.assertRaises((ValueError, KeyError, AssertionError)):
                validate_comparative(self.request, result)

    def test_protected_state_evidence_and_methodology_corruption(self):
        def state(r):
            r['records'][0]['post']['allowances'][next(iter(r['records'][0]['post']['allowances']))] = '1'
        changes = [state, lambda r: r['records'][1]['raw'].update(account_events=[]),
                   lambda r: r['records'][0]['raw']['provenance'].update(inner_hash='wrong'),
                   lambda r: r['records'][0]['timing'].update(elapsed_ms=99),
                   lambda r: r['records'][0].update(reset_verified=False),
                   lambda r: r.update(PEC_complete=1),
                   lambda r: r['records'][0]['raw']['receipt'].update(chainId=1)]
        for corrupt in changes:
            result = deepcopy(self.result)
            corrupt(result)
            with self.assertRaises((ValueError, KeyError, AssertionError)):
                validate_comparative(self.request, result)


if __name__ == '__main__':
    unittest.main()
