"""Independent read-only check using the existing Phase 3 security validators."""
from copy import deepcopy
from scope3_common import ROOT, load, digest, require
from scope3_baselines import validate_plan, _validate_transition
from scope3_harness import check_receipt


def validate_comparative(request, result):
    require(request['request_hash'] == digest({k: v for k, v in request.items() if k != 'request_hash'}), 'request integrity')
    require(request['selected_pairs'] == ['legitimate/c0/AD', 'legitimate/c1/AD'], 'selection mismatch')
    require(result['origin'] in ['SYNTHETIC_TEST_NOT_MEASURED', 'APPROVAL_SCOPED_LOCAL_PILOT_OBSERVATION'], 'unknown origin')
    require(result['status'] == 'PASS' and not result['excluded'] and result['enrolled_trials'] == 4
            and result['observed_valid_trials'] == 4, 'incomplete comparison evidence')
    require(result['request_hash'] == request['request_hash'] and result['scientific_endpoint_accepted'] is False, 'endpoint/provenance mismatch')
    require(result['PEC_complete'] is None and result['NE_whole_program_predicates'] is None, 'uncertified metrics')
    require([r['trial_id'] for r in result['records']] == [t['trial_id'] for t in request['trials']], 'trial order/membership mismatch')
    plan = validate_plan(load(ROOT / 'docs/research/scope-baseline-preparation/plan.json'))
    verified = []
    for trial, row in zip(request['trials'], result['records'], strict=True):
        context = next(c for c in plan['contexts'] if c['id'] == trial['context_id'])
        require(row['reset_verified'] is True and row['reset'] == row['pre'], 'reset evidence mismatch')
        require(row['origin'] == result['origin'] and row['plan_hash'] == plan['plan_hash'], 'row provenance mismatch')
        evidence = _validate_transition(context, trial['arm'], 0, plan['fixtures'][trial['arm']],
                                        row['pre'], row['post'], row['raw'], result['origin'])
        timed = deepcopy(row['raw'])
        timed.update(elapsed_ns=row['timing']['elapsed_ns'], elapsed_ms=row['timing']['elapsed_ms'],
                     polling_interval_ms=row['timing']['polling_ms'], timer_boundary=row['timing']['boundary'])
        require(row['timing']['transaction_hash'] == timed['transaction_hash'] and row['timing']['trace'] is None, 'timing receipt binding')
        if request.get('latency_profile'):
            from scope3_latency import validate_latency
            validate_latency(row['timing'], timed['transaction_hash'], request['latency_profile'])
        else:
            check_receipt(timed, trial['packet_hash'], 'latency', context['arms'][trial['arm']]['steps'][0]['timestamp'])
        if request['schema'] in ['approval-scoped-ad-pilot-v2-eip1559', 'approval-scoped-ad-candidate-v3-latency', 'approval-scoped-ad-candidate-v4-deadline-waits', 'approval-scoped-ad-research-pilot-v1']:
            validate_eip1559_evidence(request, row)
        verified.append({'trial_id': row['trial_id'], 'security': evidence, 'origin': row['origin']})
    return {'status': 'PASS', 'verified_trials': verified, 'research_measurements_collected': 4 if result['mode'] == 'paired-pilot' else 0,
            'complete_PEC': None, 'whole_program_NE': None, 'security_equivalence': False, 'action_equivalence_only': True}


def eligibility_matrix(request):
    """Overlay approval scope; never promote offline proof to live conformance."""
    prior = load(ROOT / 'docs/research/scope-abc-anvil-conformance-20261027/pair-eligibility.json')
    rows = deepcopy(prior['pairs'])
    for row in rows:
        selected = row['pair_id'] in request['selected_pairs']
        row['bridge_selection'] = 'PROPOSED_ONLY_NOT_APPROVED' if selected else 'EXCLUDED_FROM_BRIDGE'
        row['bridge_reason'] = ('Exact D bytes verified offline; selected-input live conformance and separate approvals missing'
                                if selected else row.get('reason') if row['design_eligibility'] == 'N/A'
                                else 'Outside the exact two-pair allowlist; prior conformance does not authorize research')
        row['exact_selected_D_live_conformance'] = 'NOT_RUN' if selected else None
        row['comparative_collection_enabled'] = False
    require(len(rows) == 192, 'pair denominator changed')
    return {'schema': 'approval-scoped-eligibility-v1', 'request_hash': request['request_hash'],
            'total_pair_slots': 192, 'design_NA': 104, 'conditional_pairs': 88,
            'proposed_selected_pairs': 2, 'other_conditional_pairs_excluded_from_bridge': 86,
            'live_research_eligible_now': 0, 'pairs': rows, 'performance_result': None}


def validate_eip1559_evidence(request, row):
    """Independent numeric/type checks; JS separately decodes and hashes the signed RLP."""
    config = request['selected_transaction_fees']
    require(config == {'type': 'eip1559', 'maxFeePerGas': '2000000000', 'maxPriorityFeePerGas': '2000000000',
                       'gas': '8000000', 'chainId': 31337, 'accessList': []}, 'frozen type-2 configuration mismatch')
    e = row['fee_evidence']
    tx, receipt = row['raw']['transaction'], row['raw']['receipt']
    expected = {**config, 'nonce': tx['nonce'], 'to': tx['to'], 'data': tx['data'], 'value': '0'}
    require(e['configuration'] == config and e['signed']['fields'] == expected and e['observed']['mined_fields'] == expected,
            'submitted/mined fee fields mismatch')
    require(e['signed']['serialized'].startswith('0x02') and e['signed']['transaction_hash'] == receipt['transactionHash']
            and e['observed']['transaction_hash'] == receipt['transactionHash'], 'signed typed envelope identity mismatch')
    require(e['signer'] == tx['from'] and e['observed']['mined_from'] == tx['from'], 'fee evidence signer mismatch')
    pre, post, observed = row['pre_environment'], row['post_environment'], e['observed']
    require(e['parent_hash'] == pre['hash'] and observed['block']['parentHash'] == pre['hash']
            and observed['block']['hash'] == post['hash'] and observed['block']['number'] == str(post['number'])
            and e['pending_number'] == str(post['number']), 'fee evidence block mismatch')
    base = int(post['baseFeePerGas'])
    require(observed['block']['baseFeePerGas'] == str(base) and e['pending_base_fee_wei'] == str(base), 'base fee observation mismatch')
    require(0 <= base <= int(config['maxFeePerGas']), 'incompatible base fee')
    price = min(int(config['maxFeePerGas']), base + int(config['maxPriorityFeePerGas']))
    require(int(receipt['effectiveGasPrice']) == price and observed['effective_gas_price_wei'] == str(price)
            and observed['realized_priority_fee_wei'] == str(price-base), 'actual EIP-1559 arithmetic mismatch')
    require(receipt['type'] == 'eip1559' and observed['receipt_type'] == 'eip1559', 'receipt transaction type mismatch')
    return True
