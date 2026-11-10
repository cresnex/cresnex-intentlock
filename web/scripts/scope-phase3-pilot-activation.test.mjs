// Scoped authorization/linkage tests only; never prepares a live backend.
import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {digest} from './scope-phase3-bind.mjs';
import {buildPilotRequest,buildRequest,runBridge,approvalTemplate,ACTUAL,PILOT_SCHEMA,PARENT_RESULT_PATH} from './scope-phase3-comparative-bridge.mjs';
import {createApprovedRuntime} from './scope-phase3-comparative-runtime.mjs';
const load=p=>JSON.parse(readFileSync(new URL('../../'+p,import.meta.url),'utf8'));
const environment=load('docs/research/scope-phase3-research-pilot-20261028/current-environment.json'),request=await buildPilotRequest(environment),conformance=load(PARENT_RESULT_PATH);
const grant=(r=request)=>({...approvalTemplate(r,'paired-pilot'),approved:true,approved_by:'human-user',approval_id:'UNIT_TEST_ONLY_NOT_A_MEASUREMENT'});
const rehash=r=>{const x=structuredClone(r);delete x.request_hash;return {...x,request_hash:digest(x)};};
test('pilot is exactly four actions linked to accepted actual conformance with unchanged method',()=>{
 assert.equal(request.schema,PILOT_SCHEMA);assert.equal(request.execution_enabled_by_default,false);assert.equal(request.candidate_research_enabled,false);
 assert.equal(request.pilot_activation.selected_transaction_limit,4);assert.equal(request.pilot_activation.no_retries,true);assert.equal(request.pilot_activation.requires_explicit_approval,true);
 assert.equal(request.pilot_activation.parent_request_hash,'3cdc5e3399eee08a5094885eba36c9bde0f075d27d308a48a23eb670a849c1b6');
 assert.equal(createApprovedRuntime({request,grant:grant(),mode:'paired-pilot',conformance,logDirectory:'/unused'}).origin,ACTUAL);
});
test('approved pilot reaches only an offline sentinel, never a real chain in tests',async()=>{
 let calls=0;const result=await runBridge({request,environment,mode:'paired-pilot',grant:grant(),conformance,
  factory:{origin:ACTUAL,prepare(){calls++;throw Error('OFFLINE_SENTINEL');}}});
 assert.equal(calls,1);assert.equal(result.status,'FAILED_OR_EXCLUDED');assert.equal(result.records.length,0);assert.equal(result.enrolled_trials,4);
});
for(const [name,alter]of Object.entries({missing:()=>null,unapproved:g=>({...g,approved:false}),wrongHash:g=>({...g,request_hash:'wrong'}),wrongPurpose:g=>({...g,purpose:'selected-input-conformance'}),wrongPairs:g=>({...g,pair_ids:['legitimate/c0/AB']}),wrongTrials:g=>({...g,trial_ids:g.trial_ids.slice(1)})})){
 test(`reject pilot approval ${name}`,async()=>{const g=alter(grant());let prepared=0;
  await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant:g,conformance,factory:{origin:ACTUAL,prepare(){prepared++;}}}),/approval/);
  assert.throws(()=>createApprovedRuntime({request,grant:g,mode:'paired-pilot',conformance}),/approval/);assert.equal(prepared,0);
 });
}
for(const [name,alter]of Object.entries({extraPair:r=>r.selected_pairs.push('legitimate/c2/AD'),extraAction:r=>r.trials.push(r.trials[0]),order:r=>r.trials.reverse(),baseline:r=>r.trials[0].arm='B',publicHost:r=>r.chain.host='0.0.0.0',fork:r=>r.chain.fork='https://example.invalid',fee:r=>r.selected_transaction_fees.maxFeePerGas='2100000000',polling:r=>r.latency_profile.poll_interval_ms=10,source:r=>r.execution_sources['web/scripts/scope-phase3-latency.mjs']='wrong',parent:r=>r.pilot_activation.parent_result_sha256='wrong'})){
 test(`rehashed modified ${name} cannot expand approved experiment`,async()=>{
  const copy=structuredClone(request);alter(copy);const changed=rehash(copy);let prepared=0;
  await assert.rejects(runBridge({request:changed,environment,mode:'paired-pilot',grant:grant(changed),conformance,factory:{origin:ACTUAL,prepare(){prepared++;}}}),/mismatch|differs|changes/);assert.equal(prepared,0);
 });
}
test('incomplete, synthetic or modified parent proof cannot activate pilot',async()=>{
 for(const alter of [r=>r.records.pop(),r=>r.origin='SYNTHETIC_TEST_NOT_MEASURED',r=>r.records[0].raw.receipt.gasUsed='1']){
  const proof=structuredClone(conformance);alter(proof);
  await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant:grant(),conformance:proof,factory:{origin:ACTUAL}}),/conformance/);
  assert.throws(()=>createApprovedRuntime({request,grant:grant(),mode:'paired-pilot',conformance:proof}),/conformance/);
 }
});
test('a conformance-only freeze remains unable to run research and pilot freeze cannot run another mode',async()=>{
 const candidate=await buildRequest(environment);
 await assert.rejects(runBridge({request:candidate,environment,mode:'paired-pilot',grant:grant(candidate),conformance,factory:{origin:ACTUAL}}),/research execution remains disabled/);
 await assert.rejects(runBridge({request,environment,mode:'selected-input-conformance',grant:{...grant(),purpose:'selected-input-conformance'},factory:{origin:ACTUAL}}),/another execution mode/);
});
