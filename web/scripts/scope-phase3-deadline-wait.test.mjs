import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {Timeline,BufferedJournal,waitForPollDeadline,observeReceipt,persistFailureAfterStop,validateTiming,LATENCY_PROFILE} from './scope-phase3-latency.mjs';
const hash='0x'+'33'.repeat(32);
function fixture(){let ns=0n;const timeline=new Timeline(()=>ns);timeline.beginSubmission(hash);timeline.acknowledge(hash);timeline.mark('broadcast_response');return {timeline,advance:n=>{ns+=BigInt(n);},set:n=>{ns=BigInt(n);},now:()=>ns};}
for(const [name,increments] of [['early',[24900000n,1000000n]],['late',[27000000n]],['multiple partial',[10000000n,8000000n,7000000n]]]){
 test(`${name} wakeups satisfy a single monotonic poll deadline without another transaction/query`,async()=>{
  const f=fixture(),requests=[],deltas=[...increments];
  const r=await waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:10000000000n,hash,sleep:async ms=>{requests.push(ms);f.advance(deltas.shift());}});
  assert.equal(r.status,'SATISFIED');assert.ok(BigInt(r.end_ns)>=25000000n);assert.equal(r.deadline_ns,'25000000');assert.equal(r.wakeups.length,increments.length);
  assert.ok(r.wakeups.every(w=>w.elapsed_ns!==null&&w.end_ns!==null));assert.equal(r.transaction_hash,hash);assert.equal(requests[0],25);
 });
}
test('no-progress scheduler is bounded and preserves all 32 wake records before throwing',async()=>{
 const f=fixture();await assert.rejects(waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:10000000000n,hash,sleep:async()=>{}}),/wakeup limit/);
 const w=f.timeline.waits[0];assert.equal(w.wakeups.length,32);assert.equal(w.status,'FAILED');assert.equal(w.elapsed_ns,'0');assert.match(w.error,/limit/);
 assert.equal(f.timeline.failures.at(-1).classification,'SUBMITTED_BUT_INCOMPLETELY_OBSERVED');
});
test('overall budget is never extended to satisfy a later 25-ms poll deadline',async()=>{
 const f=fixture(),requests=[];await assert.rejects(waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:10000000n,hash,sleep:async ms=>{requests.push(ms);f.advance(BigInt(ms)*1000000n);}}),/observation timeout/);
 assert.deepEqual(requests,[10]);assert.equal(f.timeline.waits[0].overall_deadline_ns,'10000000');assert.equal(f.timeline.waits[0].end_ns,'10000000');
});
test('late scheduler wake beyond observation budget fails with requested and observed durations',async()=>{
 const f=fixture();await assert.rejects(waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:30000000n,hash,sleep:async()=>f.advance(31000000n)}),/timeout/);
 const w=f.timeline.waits[0];assert.equal(w.status,'FAILED');assert.equal(w.elapsed_ns,'31000000');assert.equal(w.wakeups[0].requested_ms,25);
});
test('receipt deadline is anchored to acknowledgement, not reset on observer entry',async()=>{
 const f=fixture();f.advance(9999000000n);let queries=0;
 await assert.rejects(observeReceipt({hash,timeline:f.timeline,query:async()=>{queries++;return null;},sleep:async ms=>f.advance(BigInt(ms)*1000000n)}),/timeout/);
 assert.equal(queries,1);assert.equal(f.timeline.polls[0].rpc_budget_ms,1);assert.equal(f.timeline.polls[0].overall_deadline_ns,'10000000000');
});
test('post-submission RPC failure is persisted only after timing stops and is never classified unsent',async()=>{
 const f=fixture();let active=true,error;const saved=[];const buffer=new BufferedJournal({record:r=>{assert.equal(active,false);saved.push(r);}});buffer.begin();
 try{await observeReceipt({hash,timeline:f.timeline,query:async()=>{throw Error('controlled RPC failure');}});}catch(e){error=e;}
 assert.ok(error);assert.equal(saved.length,0);
 persistFailureAfterStop({timeline:f.timeline,recording:buffer,error,trialId:'fixture',stop:()=>{active=false;}});
 assert.equal(saved[0].classification,'SUBMITTED_BUT_INCOMPLETELY_OBSERVED');assert.equal(saved[0].transaction_hash,hash);assert.equal(saved[0].timeline.polls[0].error,'controlled RPC failure');
 assert.equal(saved[0].measurement_stopped_before_persistence,true);assert.equal(buffer.state,'PERSISTED');
});
test('persistence failure retains original timing failure and pending records without retry',async()=>{
 const f=fixture();let active=true,calls=0,error;const buffer=new BufferedJournal({record(){assert.equal(active,false);calls++;throw Error('disk failure');}});buffer.begin();
 try{await observeReceipt({hash,timeline:f.timeline,query:async()=>{throw Error('RPC failure');}});}catch(e){error=e;}
 assert.throws(()=>persistFailureAfterStop({timeline:f.timeline,recording:buffer,error,trialId:'fixture',stop:()=>{active=false;}}),e=>{
  assert.equal(e.failureEvidence.original_error,'RPC failure');assert.equal(e.latencyFailure.classification,'SUBMITTED_BUT_INCOMPLETELY_OBSERVED');assert.equal(e.pendingEntries.length,1);return true;});
 assert.equal(calls,1);assert.equal(buffer.state,'FAILED');assert.throws(()=>buffer.finish());assert.equal(calls,1);
});
test('clock regression retains offending sample and partial wake before propagating',async()=>{
 const f=fixture();await assert.rejects(waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:10000000000n,hash,sleep:async()=>f.set(-1n)}),/nonmonotonic/);
 const w=f.timeline.waits[0];assert.equal(w.status,'FAILED');assert.equal(w.wakeups.length,1);assert.equal(w.wakeups[0].end_ns,null);
 assert.ok(f.timeline.failures.some(e=>e.stage==='clock'&&e.sampled_ns==='-1'));
});
test('unacknowledged broadcast failure remains outcome-unknown, not incorrectly unsent',()=>{
 const t=new Timeline(()=>0n);t.beginSubmission(hash);const e=Error('connection lost');t.failure(e,{stage:'broadcast'});
 assert.equal(e.latencyFailure.classification,'BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN');assert.equal(e.latencyFailure.transaction_hash,hash);
});
test('wrong or missing receipt identity retains submitted state and failure evidence',async()=>{
 for(const receipt of [undefined,{}, {transactionHash:'wrong'}]){const f=fixture();await assert.rejects(observeReceipt({hash,timeline:f.timeline,query:async()=>receipt}),/identity/);
  assert.equal(f.timeline.failures.at(-1).classification,'SUBMITTED_BUT_INCOMPLETELY_OBSERVED');assert.match(f.timeline.polls[0].error,/identity/);}
});
test('multiple early wakes do not issue another receipt query before response+25 ms',async()=>{
 const f=fixture(),calls=[],parts=[10000000n,8000000n,7000000n];
 const receipt=await observeReceipt({hash,timeline:f.timeline,query:async()=>{calls.push(f.now());return calls.length===1?null:{transactionHash:hash};},sleep:async()=>f.advance(parts.shift())});
 assert.equal(receipt.transactionHash,hash);assert.deepEqual(calls,[0n,25000000n]);assert.equal(f.timeline.waits[0].wakeups.length,3);
});
test('late RPC cannot silently extend the final observation budget',async()=>{
 const f=fixture();f.advance(9999000000n);
 await assert.rejects(observeReceipt({hash,timeline:f.timeline,query:async()=>{f.advance(2000000n);return {transactionHash:hash};}}),/timeout/);
 assert.equal(f.timeline.polls[0].rpc_budget_ms,1);assert.equal(f.timeline.phases.receipt_observed,undefined);assert.equal(f.timeline.polls[0].end_ns,'10001000000');
});
test('hung poll sleep has a hard abort and retained failure telemetry',async t=>{
 t.mock.timers.enable({apis:['setTimeout']});const f=fixture();let aborted=false;
 const promise=waitForPollDeadline({timeline:f.timeline,responseEnd:0n,overallDeadline:30000000n,hash,
  sleep:async(_ms,signal)=>{signal.addEventListener('abort',()=>{aborted=true;});return new Promise(()=>{});}});
 const assertion=assert.rejects(promise,/timeout/);t.mock.timers.tick(30);await assertion;
 assert.equal(aborted,true);assert.equal(f.timeline.waits[0].status,'FAILED');assert.match(f.timeline.waits[0].wakeups[0].error,/timeout/);t.mock.timers.reset();
});

test('historical timing remains readable but cannot satisfy the new frozen profile',()=>{
 const previous=JSON.parse(readFileSync(new URL('../../docs/research/scope-latency-activation-conformance-20261028/live-001/result.json',import.meta.url),'utf8')).records[0];
 assert.equal(validateTiming(previous.timing,previous.raw.transaction_hash),true);
 assert.throws(()=>validateTiming(previous.timing,previous.raw.transaction_hash,LATENCY_PROFILE),/profile differs/);
});
