import copy
import unittest
from scope3_common import ROOT, load
from scope3_replay_conformance import audit_replay


class ReplayConformanceAudit(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        path = ROOT / 'docs/research/scope11-replay-driver-20261029'
        cls.result = load(path / 'OFFLINE-RESULTS.json')
        cls.freeze = load(path / 'experiment-freeze-001/MANIFEST.json')

    def test_exact_four_dispositions(self):
        self.assertEqual(audit_replay(self.result, self.freeze)['diagnostic_actions'], 4)

    def test_order_budget_reset_and_state_mismatch(self):
        for edit in [lambda r: r['rows'].reverse(), lambda r: r['arms'][0]['setups'].pop(),
                     lambda r: r['arms'][0]['reset'].update(fixture=False),
                     lambda r: r['arms'][0]['observations'][1]['observation']['post']['protected'].update(strikes=1),
                     lambda r: r.update(complete_PEC=0)]:
            r = copy.deepcopy(self.result)
            edit(r)
            with self.assertRaises(ValueError):
                audit_replay(r, self.freeze)

    def test_replay_nonce_consumption_and_contradictory_outcome(self):
        for edit in [lambda r: r['arms'][0]['observations'][1]['observation']['post']['protected']['nonces'].update({self.freeze['roles']['agent']: 3}),
                     lambda r: r['arms'][0]['observations'][1]['result'].update(classification='LEGITIMATE_SUCCESS')]:
            r = copy.deepcopy(self.result)
            edit(r)
            with self.assertRaises(ValueError):
                audit_replay(r, self.freeze)


if __name__ == '__main__':
    unittest.main()
