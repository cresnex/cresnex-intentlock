"""Offline audit of matched security-driver fixtures; no RPC or collection."""
from scope3_common import digest, require


def audit_security(result, freeze):
    require(result['status'] == 'PASS' and result['freeze_id'] == freeze['freeze_id'], 'wrong/incomplete result')
    require(result['research_measurements'] == 0 and result['diagnostic_only'] is True, 'research substituted')
    require([r['id'] for r in result['rows']] == [a['id'] for a in freeze['actions']], 'wrong sequence/action order')
    require(len(result['arms']) == freeze['max_chains'], 'incomplete sequences')
    require(sum(len(a['setups']) for a in result['arms']) == freeze['max_setup'], 'wrong setup count')
    action = {a['id']: a for a in freeze['actions']}
    paired = {}
    for sequence in result['arms']:
        require(sequence['reset'] == {'fixture': True, 'genesis': True, 'shutdown': True}, 'incomplete reset')
        previous = sequence['initial']
        require(previous['native'] == freeze['initial_native_balances'], 'incorrect native initial state')
        for row in sequence['observations']:
            o = row['observation']
            require(o['pre'] == previous, 'reset/lost state inside sequence')
            e = action[row['id']]['row']['expected']
            post = o['post']['protected']
            require(post['threshold'] == 3 and post['strikes'] == e['strikes']
                    and post['quarantined'] == e['quarantined'], 'incorrect containment transition')
            nonce = str(action[row['id']]['row']['manifest']['nonce'])
            require(post['used'][nonce] == e['intent_nonce_used']
                    and post['nonces'][freeze['roles']['agent']] == e['submitting_eoa_nonce_after'], 'nonce mismatch')
            require(post['tokens'] == previous['protected']['tokens'], 'protected economic effects survived')
            require(all(post['evidence'].get(k) == v for k, v in previous['protected']['evidence'].items()),
                    'evidence disappeared')
            require(len(post['evidence']) == len(previous['protected']['evidence']) + e['new_violation_records'],
                    'incorrect evidence accumulation')
            require(row['result']['classification'] == e['classification'], 'wrong security classification')
            fee = int(o['receipt']['gasUsed']) * int(o['receipt']['effectiveGasPrice'])
            for address, before in previous['native'].items():
                require(int(o['post']['native'][address]) == int(before) -
                        (fee if address == freeze['roles']['agent'] else 0), 'incorrect native fee accounting')
            key = row['id'].split('/', 1)[1]
            paired.setdefault(key, digest(post))
            require(paired[key] == digest(post), 'paired protected outcomes differ')
            previous = o['post']
    for metric in ['complete_PEC', 'whole_program_NE', 'precise_mining_latency']:
        require(result[metric] is None, 'uncertified metric substituted')
    return {'status': 'PASS', 'profile': freeze['profile'], 'fixture_selected_slots': len(result['rows']),
            'actual_transactions': 0, 'live_certification': False}
