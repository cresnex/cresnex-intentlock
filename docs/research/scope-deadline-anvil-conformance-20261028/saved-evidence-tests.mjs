// In-memory corruption and authorization tests only; no transport or live factory.
import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {validateResult,runBridge,ACTUAL} from '../../../web/scripts/scope-phase3-comparative-bridge.mjs';
import {createApprovedRuntime} from '../../../web/scripts/scope-phase3-comparative-runtime.mjs';
const load=p=>JSON.parse(readFileSync(new URL(p,import.meta.url),'utf8'));
const request=load('../scope-deadline-wait-candidate-20261028/freeze-002/request.json'),result=load('./live-001/result.json'),environment=load('./live-001/environment.json');
test('saved four-record suite validates in full',()=>{assert.equal(validateResult(request,result,ACTUAL),true);});
for(const [name,change] of Object.entries({
 earlyQuery:r=>r.records[0].timing.timeline.polls[1].start_ns=String(BigInt(r.records[0].timing.timeline.polls[0].end_ns)+24000000n),
 extendedDeadline:r=>r.records[0].timing.timeline.waits[0].overall_deadline_ns='999999999999999',
 wakeLimit:r=>r.records[0].timing.timeline.profile.max_wakeups_per_wait=33,
 inWindowPersistence:r=>r.records[0].timing.persistence.after_timing=false,
 wrongCaps:r=>r.records[0].fee_evidence.signed.fields.maxFeePerGas='1',
 unexpectedAllowance:r=>r.records[0].post.allowances[Object.keys(r.records[0].post.allowances)[0]]='1',
 badGas:r=>r.records[0].raw.receipt.gasUsed='1',
 missingReceipt:r=>delete r.records[0].raw.receipt,
 failedReset:r=>r.records[0].reset_verified=false,
 droppedSlot:r=>r.records.pop()})){
 test(`reject saved evidence corruption: ${name}`,()=>{const copy=structuredClone(result);change(copy);assert.throws(()=>validateResult(request,copy,ACTUAL));});
}
test('conformance approval cannot authorize research; even a unit purpose override cannot release the independent hold',async()=>{
 let prepared=0;const factory={origin:ACTUAL,prepare(){prepared++;throw Error('must not run');}};
 await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant:result.approval,conformance:result,factory}),/approval/);
 const unitOnly={...result.approval,purpose:'paired-pilot',approval_id:'UNIT_TEST_ONLY_NOT_REAL_APPROVAL'};
 await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant:unitOnly,conformance:result,factory}),/research execution remains disabled/);
 assert.throws(()=>createApprovedRuntime({request,grant:unitOnly,mode:'paired-pilot'}),/research execution remains disabled/);assert.equal(prepared,0);
});
