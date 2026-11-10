import copy
import unittest
from scope3_common import ROOT, load
from scope3_security_diagnostics import audit_security


class SecurityDiagnosticsAudit(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.path = ROOT / 'docs/research/scope11-security-driver-20261030'
        cls.freeze = load(cls.path / 'auth-containment-freeze-002/MANIFEST.json')
        cls.result = load(cls.path / 'OFFLINE-PRIMARY-002.json')

    def test_primary_and_separate_target_profiles(self):
        self.assertEqual(audit_security(self.result, self.freeze)['fixture_selected_slots'], 10)
        f = load(self.path / 'target-failure-freeze-002/MANIFEST.json')
        d = load(self.path / 'OFFLINE-TARGET-002.json')
        self.assertEqual(audit_security(d, f)['fixture_selected_slots'], 2)

    def test_rejects_bad_state_evidence_native_and_reset(self):
        for edit in [lambda d: d['rows'].reverse(),
                     lambda d: d['arms'][0]['reset'].update(fixture=False),
                     lambda d: d['arms'][2]['observations'][0]['observation']['post']['protected'].update(strikes=0),
                     lambda d: d['arms'][2]['observations'][1]['observation']['post']['protected'].update(evidence={}),
                     lambda d: d['arms'][0]['observations'][0]['observation']['post']['native'].update({self.freeze['roles']['recipient']: '0'}),
                     lambda d: d['arms'][2]['observations'][3]['observation']['post']['protected']['used'].update({'51004': True})]:
            d = copy.deepcopy(self.result)
            edit(d)
            with self.assertRaises(ValueError):
                audit_security(d, self.freeze)


if __name__ == '__main__':
    unittest.main()
