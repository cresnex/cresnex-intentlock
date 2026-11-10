// Authorization tests only. No prepare() call on a real transport is permitted here.
import test from 'node:test';
import assert from 'node:assert/strict';
import {buildRequest,runBridge,approvalTemplate,ACTUAL} from './scope-phase3-comparative-bridge.mjs';
import {createApprovedRuntime} from './scope-phase3-comparative-runtime.mjs';
import {digest} from './scope-phase3-bind.mjs';
const environment={origin:'OFFLINE_AUTHORIZATION_UNIT_TEST'},request=await buildRequest(environment);
const grant=()=>({...approvalTemplate(request,'selected-input-conformance'),approved:true,approved_by:'human-user',approval_id:'UNIT_TEST_NOT_LIVE'});
const rehash=x=>{const r=structuredClone(x);delete r.request_hash;return {...r,request_hash:digest(r)};};
test('approved conformance crosses authorization gate only to an offline sentinel factory',async()=>{
 let calls=0;const result=await runBridge({request,environment,mode:'selected-input-conformance',grant:grant(),factory:{origin:ACTUAL,prepare(){calls++;throw Error('OFFLINE_SENTINEL_NOT_A_CHAIN');}}});
 assert.equal(calls,1);assert.equal(result.status,'FAILED_OR_EXCLUDED');assert.equal(result.error,'OFFLINE_SENTINEL_NOT_A_CHAIN');assert.equal(result.records.length,0);
 const factory=createApprovedRuntime({request,grant:grant(),mode:'selected-input-conformance',logDirectory:'/unused'});assert.equal(factory.origin,ACTUAL);
});
for(const [name,alter] of Object.entries({missing:()=>null,unapproved:g=>({...g,approved:false}),hash:g=>({...g,request_hash:'wrong'}),purpose:g=>({...g,purpose:'paired-pilot'}),actions:g=>({...g,trial_ids:g.trial_ids.slice(1)}),pairs:g=>({...g,pair_ids:['legitimate/c0/AB']})})){
 test(`reject ${name} approval before any preparation`,async()=>{let calls=0;const g=alter(grant());
  await assert.rejects(runBridge({request,environment,mode:'selected-input-conformance',grant:g,factory:{origin:ACTUAL,prepare(){calls++;}}}),/approval/);
  assert.throws(()=>createApprovedRuntime({request,grant:g,mode:'selected-input-conformance'}),/approval/);assert.equal(calls,0);
 });
}
test('research remains disabled even with a matching purpose-specific unit approval',async()=>{
 let calls=0;const g={...grant(),purpose:'paired-pilot'};
 await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant:g,factory:{origin:ACTUAL,prepare(){calls++;}}}),/research execution remains disabled/);
 assert.throws(()=>createApprovedRuntime({request,grant:g,mode:'paired-pilot'}),/research execution remains disabled/);assert.equal(calls,0);assert.equal(request.candidate_research_enabled,false);
});
test('unknown mode, unsupported baseline and altered source-bound configuration fail closed',async()=>{
 await assert.rejects(runBridge({request,environment,mode:'research',grant:grant(),factory:{origin:ACTUAL}}),/unknown/);
 const changed=structuredClone(request);changed.trials[0].arm='B';
 await assert.rejects(runBridge({request:rehash(changed),environment,mode:'selected-input-conformance',grant:grant(),factory:{origin:ACTUAL}}),/mismatch/);
 const factory=createApprovedRuntime({request,grant:grant(),mode:'selected-input-conformance'});
 await assert.rejects(factory.prepare({...request.trials[0],arm:'B'},request,()=>{}),/unapproved/);
});
