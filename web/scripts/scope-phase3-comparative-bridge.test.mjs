import test from 'node:test';
import assert from 'node:assert/strict';
import { buildRequest, runBridge, validateResult, assertTrial, approvalTemplate, requireApproval, SYNTHETIC, ACTUAL } from './scope-phase3-comparative-bridge.mjs';
import { createFixtureFactory } from './scope-phase3-comparative-fixtures.mjs';
import { digest } from './scope-phase3-bind.mjs';
import { createApprovedRuntime } from './scope-phase3-comparative-runtime.mjs';
const environment = { origin: 'UNIT_TEST_ENVIRONMENT_NOT_MEASURED' };
const request = await buildRequest(environment);
const run = factory => runBridge({ request, environment, factory });
const rehash = x => { const b = structuredClone(x); delete b.request_hash; return { ...b, request_hash: digest(b) }; };
test('exact selected D bytes and schema-specific hashes; counterbalanced distinct contexts', () => {
  assert.deepEqual(request.trials.map(t => t.trial_id), ['legitimate/c0/AD/A','legitimate/c0/AD/D','legitimate/c1/AD/D','legitimate/c1/AD/A']);
  assert.notEqual(request.trials[0].inner_hash, request.trials[2].inner_hash);
  for (const d of request.exact_d_inputs) { assert.equal(d.calldata_identical, true); assert.equal(d.actual_selected_input_conformance, 'NOT_RUN'); assert.notEqual(d.parent_packet_hash, d.v2_packet_hash); }
  assert.equal(request.equivalence.security, false); assert.equal(request.equivalence.full_transaction, false);
});
test('offline four-trial execution reproducible with isolated resets and complete provenance', async () => {
  const factory = createFixtureFactory(), result = await run(factory);
  assert.equal(result.status, 'PASS'); assert.deepEqual(factory.counters, { prepared:4, executed:4, restored:4, closed:4 });
  assert.equal(validateResult(request, result, SYNTHETIC), true);
  assert.deepEqual(result, await run(createFixtureFactory()));
  assert.equal(result.PEC_complete, null); assert.equal(result.NE_whole_program_predicates, null);
});
for (const [name, alter] of Object.entries({ baseline: r => r.trials[0].arm='B', pair: r => r.selected_pairs.push('legitimate/c0/AB'),
  scenario: r => r.trials[0].context_id='quarantine/c0', inputs: r => r.exact_d_inputs[0].binding.packet.data='0x',
  compiler: r => r.artifacts.MockERC20.compiler='wrong', feeCap: r=>r.selected_transaction_fees.maxFeePerGas='2100000000', feeType:r=>r.selected_transaction_fees.type='legacy', deployment: r => r.fixtures.D.runtimeHashes={},
  environment: r => r.environment.origin='changed', definitions: r => r.measurements.PEC_complete=1 })) {
  test(`rehashed ${name} change rejected before backend preparation`, async () => {
    const altered=structuredClone(request); alter(altered); const factory=createFixtureFactory();
    await assert.rejects(runBridge({ request:rehash(altered), environment, factory }), /mismatch/);
    assert.equal(factory.counters.prepared,0);
  });
}
test('unapproved selector rejected directly', () => { assert.throws(()=>assertTrial(request,{...request.trials[0],arm:'C'}), /unapproved/); });
test('default and narrowed/widened approvals cannot construct live backend', async () => {
  const grant=approvalTemplate(request,'paired-pilot');
  assert.throws(()=>createApprovedRuntime({ request, grant, mode:'paired-pilot' }), /approval/);
  await assert.rejects(runBridge({ request, environment, mode:'paired-pilot', grant, factory:{origin:ACTUAL} }), /approval/);
  const unitOnly={...grant,approved:true,approved_by:'human-user',approval_id:'UNIT_TEST_ONLY'};
  for (const mutation of [g=>g.trial_ids.pop(),g=>g.pair_ids.push('legitimate/c0/AB'),g=>g.request_hash='wrong',g=>g.purpose='selected-input-conformance']) {
    const g=structuredClone(unitOnly); mutation(g); assert.throws(()=>requireApproval(request,g,'paired-pilot'), /scope|approval/);
  }
});
test('valid unit attestation cannot replace actual selected-input conformance', async () => {
  const grant={...approvalTemplate(request,'paired-pilot'),approved:true,approved_by:'human-user',approval_id:'UNIT_TEST_ONLY'};
  let prepared=0; const factory={origin:ACTUAL,prepare(){prepared++;throw Error('must not run');}};
  await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant,factory}), /disabled|conformance/);
  const fake=await run(createFixtureFactory()); fake.mode='selected-input-conformance';
  fake.approval={...grant,purpose:'selected-input-conformance'};
  await assert.rejects(runBridge({request,environment,mode:'paired-pilot',grant,factory,conformance:fake}), /disabled|evidence/);
  assert.equal(prepared,0);
});
for (const fault of ['stale','hash','chain','input','receipt','timing','outcome','authorization','events','provenance','reset']) {
 test(`fault ${fault}: retained failure, fixed enrollment, no replacement or retry`, async () => {
  const factory=createFixtureFactory({fault}), journal=[];
  const result=await runBridge({request,environment,factory,journal:r=>journal.push(r)});
  assert.equal(result.status,'FAILED_OR_EXCLUDED'); assert.equal(result.enrolled_trials,4);
  assert.equal(result.records.length+result.excluded.length,4); assert.ok(result.excluded.every(r=>r.reason));
  assert.ok(factory.counters.executed<=1); assert.ok(factory.counters.restored<=1);
  assert.equal(factory.counters.closed,factory.counters.prepared);
  assert.ok(journal.some(r=>r.status==='FAILED_NOT_RETRIED'));
  if (!['stale','hash','chain'].includes(fault)) assert.ok(journal.some(r=>r.status==='OBSERVED_PENDING_VALIDATION'));
 });
}
test('offline cannot invoke an actual-origin backend', async()=>{
 await assert.rejects(runBridge({request,environment,factory:{origin:ACTUAL}}), /backend origin/);
});

test('submitted-but-incomplete offline failure remains classified and never becomes an unsent success',async()=>{
 const factory=createFixtureFactory({fault:'submitted_rpc'});
 const result=await run(factory);
 assert.equal(result.status,'FAILED_OR_EXCLUDED');assert.equal(result.enrolled_trials,4);assert.equal(result.records.length,0);assert.equal(result.excluded.length,4);
 assert.equal(result.failures[0].classification,'SUBMITTED_BUT_INCOMPLETELY_OBSERVED');assert.ok(result.failures[0].transaction_hash.startsWith('0x'));
 assert.equal(factory.counters.executed,1);assert.equal(factory.counters.restored,1);
});
