import copy
import unittest
from scope3_common import ROOT, load, digest
from scope3_security_sequence import validate_security_sequence_results


class SecuritySequenceCoordinatorTest(unittest.TestCase):
    def setUp(self):
        self.envelope = load(ROOT / 'docs/research/scope11-sequence-adapter-20261029/coordinator-envelope.json')

    def test_complete_offline_bridge(self):
        self.assertEqual(validate_security_sequence_results(self.envelope)['selected_fixture_slots'], 14)

    def test_rejects_wrong_modes_budget_metrics_and_order(self):
        for mutate in [lambda d: d.update(live_enabled=True), lambda d: d.update(actual_broadcasts=1),
                       lambda d: d.update(complete_PEC=0), lambda d: d.update(resets_verified=5),
                       lambda d: d['rows'].reverse(), lambda d: d['rows'].pop(),
                       lambda d: d.update(fixture_hash='bad')]:
            d = copy.deepcopy(self.envelope)
            mutate(d)
            with self.assertRaises(ValueError):
                validate_security_sequence_results(d)

    def test_missing_state_and_inconsistent_security_result(self):
        for mutate in [lambda d: d['rows'][0].update(pre_hash='bad'),
                       lambda d: d['rows'][0]['result'].update(classification='LEGITIMATE_SUCCESS'),
                       lambda d: d['rows'][0]['result'].update(protected_state='INCOMPLETE')]:
            d = copy.deepcopy(self.envelope)
            mutate(d)
            with self.assertRaises(ValueError):
                validate_security_sequence_results(d)

    def test_rehashed_reset_within_sequence_is_rejected(self):
        d = copy.deepcopy(self.envelope)
        d['rows'][5]['pre']['strikes'] = 2
        d['rows'][5]['pre_hash'] = digest(d['rows'][5]['pre'])
        with self.assertRaises(ValueError):
            validate_security_sequence_results(d)

    def test_rehashed_unequal_pair_initial_state_is_rejected(self):
        d = copy.deepcopy(self.envelope)
        d['rows'][1]['pre']['threshold'] = 4
        d['rows'][1]['pre_hash'] = digest(d['rows'][1]['pre'])
        with self.assertRaises(ValueError):
            validate_security_sequence_results(d)


if __name__ == '__main__':
    unittest.main()
