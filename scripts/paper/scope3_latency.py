"""Independent candidate timeline validator; no RPC, clocks or measurement collection."""
from scope3_common import require

PHASES = ['preparation_start', 'signing_start', 'signing_end', 'preparation_end', 'broadcast_start',
          'broadcast_response', 'receipt_observed', 'fee_validation_start', 'fee_validation_end',
          'post_state_validation_start', 'post_state_validation_end']


def validate_latency(timing, transaction_hash, expected_profile=None):
    require(timing['transaction_hash'] == transaction_hash and timing['trace'] is None, 'timing identity mismatch')
    data = timing['timeline']
    profile = data['profile']
    if expected_profile is not None:
        require(profile == expected_profile, 'timing profile differs from frozen request')
    legacy = {'schema': 'scope-latency-v1', 'method': 'serial-direct-receipt-rpc', 'poll_interval_ms': 25,
              'timeout_ms': 10000, 'rpc_timeout_ms': 1000, 'max_attempts': 401,
              'schedule': 'immediate first query; subsequent query after prior completion + interval', 'retry_rpc_errors': False}
    current = {**legacy, 'schema': 'scope-latency-v2-deadline-wait', 'max_wakeups_per_wait': 32,
               'wait_algorithm': 'monotonic-not-before-deadline-with-bounded-resleep'}
    require(profile in [legacy, current], 'candidate profile mismatch')
    deadline_wait = profile == current
    if deadline_wait:
        require(data.get('failures') == [] and data['submission']['acknowledged'] is True
                and data['submission']['state'] == 'RECEIPT_OBSERVED', 'incomplete submission or failure evidence')
    p = data['phases']
    require(all(isinstance(p.get(k), str) and p[k].isdigit() and str(int(p[k])) == p[k] for k in PHASES), 'missing/noncanonical timestamps')
    v = [int(p[k]) for k in PHASES]
    require(v == sorted(v), 'nonmonotonic phases')
    polls, waits = data['polls'], data['waits']
    require(0 < len(polls) <= 401 and len(waits) == len(polls)-1, 'incomplete observations')
    last = int(p['broadcast_response'])
    for i, q in enumerate(polls):
        a, b = int(q['start_ns']), int(q['end_ns'])
        require(a >= last and b >= a and b-a <= 1000000000 and q['error'] is None, 'invalid RPC timestamps')
        if deadline_wait:
            budget = q['rpc_budget_ms']
            require(isinstance(budget, int) and not isinstance(budget, bool) and 0 < budget <= 1000
                    and budget*1000000 <= int(p['broadcast_response'])+10000000000-a
                    and b-a <= budget*1000000 and q['elapsed_ns'] == str(b-a) and q['transaction_hash'] == transaction_hash, 'extended RPC budget or wrong identity')
        require(q['available'] is (i == len(polls)-1), 'invalid receipt sequence')
        if i:
            w = waits[i-1]
            if deadline_wait:
                _validate_deadline_wait(w, last, int(p['broadcast_response'])+10000000000, transaction_hash)
            require(w['requested_ms'] == 25 and int(w['start_ns']) >= last
                    and int(w['end_ns'])-int(w['start_ns']) >= 25000000 and a >= int(w['end_ns']), 'invalid polling wait')
        last = b
    require(last <= int(p['receipt_observed']) and int(p['receipt_observed'])-int(p['broadcast_response']) <= 10000000000, 'receipt timeout')
    for rpc in data['rpc']:
        require(all(isinstance(rpc.get(k), str) and rpc[k].isdigit() and str(int(rpc[k])) == rpc[k] for k in ['start_ns', 'validation_end_ns', 'request_start_ns', 'end_ns']), 'invalid RPC timestamp')
        t = [int(rpc[k]) for k in ['start_ns', 'validation_end_ns', 'request_start_ns', 'end_ns']]
        require(t == sorted(t) and t[-1] <= int(p['post_state_validation_end']), 'nonmonotonic transport RPC timestamps')
    broadcasts = [r for r in data['rpc'] if r['method'] == 'eth_sendRawTransaction']
    require(len(broadcasts) == 1 and int(broadcasts[0]['start_ns']) >= int(p['broadcast_start']) and int(broadcasts[0]['end_ns']) <= int(p['broadcast_response']), 'missing broadcast RPC')
    require(len([r for r in data['rpc'] if r['method'] == 'eth_getTransactionReceipt']) == len(polls), 'missing receipt RPC timestamps')
    delta = lambda a, b: str(int(p[b])-int(p[a]))
    metrics = {'schema': 'scope-latency-summary-v1', 'submission_ns': delta('broadcast_start', 'broadcast_response'),
               'receipt_observation_ns': delta('broadcast_response', 'receipt_observed'),
               'broadcast_to_receipt_ns': delta('broadcast_start', 'receipt_observed'),
               'total_processing_ns': delta('preparation_start', 'post_state_validation_end'),
               'preparation_ns': delta('preparation_start', 'preparation_end'), 'signing_ns': delta('signing_start', 'signing_end'),
               'post_state_validation_ns': delta('post_state_validation_start', 'post_state_validation_end'), 'mining_latency_ns': None}
    metrics.update(submission_ms=int(metrics['submission_ns'])/1e6, receipt_observation_ms=int(metrics['receipt_observation_ns'])/1e6,
                   total_processing_ms=int(metrics['total_processing_ns'])/1e6,
                   availability_bracket={'last_absent_query_start_ns': polls[-2]['start_ns'] if len(polls)>1 else None,
                                         'first_present_response_end_ns': polls[-1]['end_ns'],
                                         'interpretation': 'RPC receipt availability only; not exact mining/inclusion time'})
    require(timing['summary'] == metrics, 'incorrect latency metrics')
    persist = timing['persistence']
    require(persist['status'] == 'PASS' and persist['after_timing'] is True
            and persist['buffered_entries'] == persist['flushed_entries'], 'incomplete flush')
    require(timing['boundary'] == 'candidate_broadcast_to_receipt' and timing['polling_ms'] == 25
            and timing['elapsed_ns'] == metrics['broadcast_to_receipt_ns']
            and timing['elapsed_ms'] == int(timing['elapsed_ns'])/1e6, 'latency metadata mismatch')
    return metrics


def _validate_deadline_wait(w, response_end, overall, transaction_hash):
    require(w['status'] == 'SATISFIED' and w['error'] is None and w['transaction_hash'] == transaction_hash, 'failed wait')
    require(int(w['start_ns']) == response_end and int(w['deadline_ns']) == response_end+25000000
            and w['requested_duration_ns'] == '25000000' and w['elapsed_ns'] == str(int(w['end_ns'])-response_end)
            and int(w['overall_deadline_ns']) == overall and int(w['end_ns']) < overall, 'wait deadline mismatch')
    wakes = w['wakeups']
    require(len(wakes) <= 32, 'unbounded wakeups')
    last = int(w['entered_ns'])
    require(last >= response_end, 'invalid wait entry')
    for wake in wakes:
        start, end = int(wake['start_ns']), int(wake['end_ns'])
        require(start >= last and start < int(w['deadline_ns']) and end >= start
                and wake['elapsed_ns'] == str(end-start) and wake['error'] is None, 'wake chronology mismatch')
        ms = wake['requested_ms']
        require(isinstance(ms, int) and not isinstance(ms, bool) and 0 < ms <= (overall-start)//1000000, 'extended wake budget')
        last = end
    require(last == int(w['end_ns']) and last >= int(w['deadline_ns']), 'wait completed before deadline')
