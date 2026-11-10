// Read-only reproduction of the discovered timer assumption; no network or signing.
import test from 'node:test';
import assert from 'node:assert/strict';
import {Timeline,observeReceipt} from '../../../web/scripts/scope-phase3-latency.mjs';
test('early timer wake reproduces guard failure and reveals missing offending wait telemetry',async()=>{
 let ns=0n,queries=0;const timeline=new Timeline(()=>ns);
 await assert.rejects(observeReceipt({hash:'diagnostic',timeline,query:async()=>{queries++;return null;},sleep:async ms=>{assert.equal(ms,25);ns+=24900000n;}}),/poll wait shorter than declared/);
 assert.equal(queries,1);assert.equal(timeline.polls.length,1);assert.equal(timeline.waits.length,0);assert.equal(timeline.phases.receipt_observed,undefined);
});
