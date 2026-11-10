"""Read-only replay-diagnostic audit using the existing coordinator conventions."""
from scope3_common import ROOT, digest, load, require


def audit_replay(result, freeze):
    require(result['status'] == 'PASS' and result['diagnostic_only'] is True
            and result['research_measurements'] == 0, 'not complete replay conformance')
    require(result['freeze_id'] == freeze['freeze_id'] and freeze['max_selected'] == 4
            and freeze['max_setup'] == 14 and freeze['research_collection_enabled'] is False,
            'wrong freeze/scope')
    require([r['id'] for r in result['rows']] == [r['id'] for r in freeze['actions']], 'wrong action order')
    require(len(result['arms']) == 2 and len(result['rows']) == 4, 'incomplete dispositions')
    p = load(ROOT / 'docs/research/scope11-security-readiness-20261029/security-fixtures.json')
    paired = {}
    for arm in result['arms']:
        require(arm['reset'] == {'fixture': True, 'genesis': True, 'shutdown': True}, 'reset incomplete')
        require(len(arm['setups']) == 7, 'setup count mismatch')
        previous = arm['initial']
        for i, row in enumerate(arm['observations']):
            obs, state = row['observation'], row['observation']['post']['protected']
            require(obs['pre'] == previous, 'lost sequence continuity')
            require(state['nonces'][p['roles']['agent']] == i + 1 and state['used']['42001'] is True,
                    'incorrect replay nonce state')
            require(state['strikes'] == 0 and state['quarantined'] is False and state['evidence'] == {},
                    'unexpected containment state')
            require(row['result']['classification'] == ['LEGITIMATE_SUCCESS', 'INTENT_REPLAY_REJECTION'][i],
                    'incorrect replay classification')
            paired.setdefault(i, digest(state))
            require(paired[i] == digest(state), 'unequal paired protected outcomes')
            if i == 1:
                expected = dict(previous['protected'])
                expected['nonces'] = dict(expected['nonces'])
                expected['nonces'][p['roles']['agent']] = 2
                require(state == expected, 'replay changed protected state')
            previous = obs['post']
    require(sum(len(a['setups']) for a in result['arms']) == 14, 'setup budget expanded')
    for metric in ['complete_PEC', 'whole_program_NE', 'precise_mining_latency']:
        require(result[metric] is None, 'uncertified metric promotion')
    return {'status': 'PASS', 'origin': result['origin'], 'diagnostic_actions': 4,
            'planned_setup_transactions': 14, 'research_measurements': 0}
