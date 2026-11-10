"""Offline sequence-result bridge to the existing paired coordinator conventions.

The Node adapter validates receipts/traces/readbacks. This layer verifies grouping,
continuity, paired projections and applicability; it does not certify live evidence
or enable the existing per-transaction PairedHarness for multi-step workloads.
"""
from scope3_common import ROOT, digest, load, require

ORIGIN = 'SYNTHETIC_SECURITY_SEQUENCE_NOT_MEASURED'
PLAN = ROOT / 'docs/research/scope11-security-readiness-20261029/security-fixtures.json'


def validate_security_sequence_results(envelope):
    plan = load(PLAN)
    require(envelope.get('schema') == 'scope3-security-sequences-offline-v1'
            and envelope.get('origin') == ORIGIN and envelope.get('live_enabled') is False
            and envelope.get('actual_broadcasts') == 0, 'live/unsupported security coordinator mode')
    require(envelope.get('fixture_hash') == digest(plan), 'security plan hash mismatch')
    for metric in ['complete_PEC', 'whole_program_NE', 'precise_mining_latency']:
        require(metric in envelope and envelope[metric] is None, 'uncertified metric promotion')
    rows = envelope.get('rows', [])
    require(len(rows) == 14 and envelope.get('resets_verified') == 6, 'incomplete sequence budget/reset')
    paired_pre, paired_post, previous = {}, {}, {}
    for row, slot in zip(rows, plan['slots']):
        require((row['cohort'], row['arm'], row['id'], row['expected_transaction_hash']) ==
                (slot['cohort'], slot['implementation'], slot['step_id'], slot['transaction_hash']),
                'unsupported/out-of-order action')
        require(row['pre_hash'] == digest(row['pre']) and row['post_semantics_hash'] == digest(row['post']),
                'protected state hash mismatch')
        key = (row['cohort'], row['arm'])
        if key in previous:
            require(row['pre_hash'] == previous[key], 'state reset/loss within sequence')
        else:
            paired_pre.setdefault(row['cohort'], row['pre_hash'])
            require(paired_pre[row['cohort']] == row['pre_hash'], 'unequal isolated initial state')
        previous[key] = row['post_semantics_hash']
        paired_post.setdefault(row['id'], row['post_semantics_hash'])
        require(paired_post[row['id']] == row['post_semantics_hash'], 'paired protected outcomes differ')
        expected = slot['expected']
        require(row['result']['origin'] == ORIGIN and row['result']['protected_state'] == 'PASS'
                and row['result']['classification'] == expected['classification'], 'unverified/inconsistent outcome')
        require(row['post']['nonces'][plan['roles']['agent']] == expected['submitting_eoa_nonce_after']
                and row['post']['strikes'] == expected['strikes']
                and row['post']['quarantined'] == expected['quarantined'], 'sequence containment/nonce mismatch')
    return {'status': 'PASS', 'origin': ORIGIN, 'selected_fixture_slots': 14, 'sequence_resets': 6,
            'live_enabled': False, 'actual_broadcasts': 0, 'complete_PEC': None,
            'whole_program_NE': None, 'precise_mining_latency': None}
