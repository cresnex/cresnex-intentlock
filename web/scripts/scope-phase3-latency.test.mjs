import test from 'node:test';
import assert from 'node:assert/strict';
import {Timeline,BufferedJournal,LATENCY_PROFILE,observeReceipt,summarizeTimeline,validateTiming} from './scope-phase3-latency.mjs';
import {syntheticTiming} from './scope-phase3-latency-fixtures.mjs';
const hash='0x'+'11'.repeat(32);
test('controlled mining/visibility delays change observation without a hidden 4000-ms wait',async()=>{
 const a=await syntheticTiming(hash,{mining_ms:0,visibility_ms:0}),b=await syntheticTiming(hash,{mining_ms:10,visibility_ms:20}),c=await syntheticTiming(hash,{mining_ms:50,visibility_ms:80});
 for(const x of [a,b,c])assert.equal(validateTiming(x,hash),true);
 assert.equal(a.summary.receipt_observation_ms,1);assert.equal(b.summary.receipt_observation_ms,27);assert.equal(c.summary.receipt_observation_ms,105);
 assert.equal(c.summary.mining_latency_ns,null);assert.equal(b.summary.submission_ms,2);
 assert.ok(c.summary.total_processing_ms>b.summary.total_processing_ms);
});
test('submission RPC duration is separate from subsequent receipt-observation waiting',async()=>{
 const a=await syntheticTiming(hash,{submission_ms:2}),b=await syntheticTiming(hash,{submission_ms:17});
 assert.equal(b.summary.submission_ms-a.summary.submission_ms,15);assert.equal(a.summary.receipt_observation_ms,b.summary.receipt_observation_ms);
});
test('buffered rows and child logs are immutable and cannot write during timing',()=>{
 const writes=[],j=new BufferedJournal({record:r=>writes.push(r),log:(p,b)=>writes.push([p,b.toString()])});const row={value:1};j.begin();j.record(row);row.value=2;j.log('anvil.log',Buffer.from('diagnostic'));
 assert.equal(writes.length,0);const done=j.finish();assert.equal(done.status,'PASS');assert.equal(done.after_timing,true);assert.equal(writes[0].value,1);assert.equal(writes.length,2);assert.throws(()=>j.finish(),/retry/);
});
test('flush failure retains pending evidence, rejects success and never retries',()=>{
 let calls=0;const j=new BufferedJournal({record(){calls++;if(calls===2)throw Error('disk full');}});j.begin();j.record({n:1});j.record({n:2});j.record({n:3});
 assert.throws(()=>j.finish(),e=>{assert.equal(e.pendingEntries.length,2);return /incomplete/.test(e.message);});assert.equal(j.state,'FAILED');assert.equal(j.flushed,1);assert.throws(()=>j.finish());assert.equal(calls,2);
});
test('child-log persistence failure is also fatal after timing',()=>{const j=new BufferedJournal({record(){},log(){throw Error('read only');}});j.begin();j.log('path',Buffer.from('data'));assert.throws(()=>j.finish(),/flush/);assert.equal(j.entries.length,1);});
test('configured intervals and malformed receipt identities are rejected',async()=>{
 const timeline=new Timeline(()=>0n);
 await assert.rejects(observeReceipt({hash,timeline,profile:{...LATENCY_PROFILE,poll_interval_ms:4000},query:async()=>null}),/profile/);
 await assert.rejects(observeReceipt({hash,timeline,query:async()=>({transactionHash:'wrong'})}),/identity/);
});
test('RPC failures are retained and never converted to missing receipts or retried',async()=>{
 let n=0;const t=new Timeline(()=>0n);await assert.rejects(observeReceipt({hash,timeline:t,query:async()=>{n++;throw Error('RPC rejected');}}),/RPC rejected/);assert.equal(n,1);assert.equal(t.polls[0].error,'RPC rejected');
});
test('missing receipts stop on timeout and preserve every failed observation',async()=>{
 let now=0n;const t=new Timeline(()=>now);await assert.rejects(observeReceipt({hash,timeline:t,query:async()=>null,sleep:async ms=>{now+=BigInt(ms)*1000000n;}}),/timeout/);assert.equal(t.polls.length,400);assert.ok(t.polls.every(p=>p.available===false));
});
test('hung receipt RPC is aborted by an explicit deadline',async t=>{
 t.mock.timers.enable({apis:['setTimeout']});let aborted=false;const timeline=new Timeline(()=>0n);
 const promise=observeReceipt({hash,timeline,query:signal=>{signal.addEventListener('abort',()=>{aborted=true;});return new Promise(()=>{});}});
 const assertion=assert.rejects(promise,/RPC timeout/);t.mock.timers.tick(1000);await assertion;assert.equal(aborted,true);t.mock.timers.reset();
});
test('nonmonotonic and invalid clocks are rejected',()=>{let n=2n;const t=new Timeline(()=>n);t.mark('a');n=1n;assert.throws(()=>t.mark('b'),/nonmonotonic/);assert.throws(()=>new Timeline(()=>1).mark('a'),/timestamp/);});
test('incomplete and corrupted timestamp, wait and persistence evidence is rejected',async()=>{
 const good=await syntheticTiming(hash);
 for(const alter of [x=>delete x.timeline.phases.signing_start,x=>x.timeline.phases.preparation_end='0',x=>x.timeline.waits=[],
  x=>x.timeline.polls[0].end_ns='999999999999',x=>x.persistence.status='FAILED',x=>x.summary.total_processing_ms=0,
  x=>x.timeline.phases.receipt_observed='-1']){const copy=structuredClone(good);alter(copy);assert.throws(()=>validateTiming(copy,hash));}
 assert.throws(()=>summarizeTimeline({profile:LATENCY_PROFILE,phases:{},polls:[],waits:[],rpc:[]}),/missing|incomplete/);
});
