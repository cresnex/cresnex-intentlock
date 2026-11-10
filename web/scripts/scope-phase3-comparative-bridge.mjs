// Approval-scoped secondary A/D pilot. Default/offline path has no transport.
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";
import { LATENCY_PROFILE, validateTiming } from "./scope-phase3-latency.mjs";
import { SELECTED_FEES, validateFeeEvidence } from "./scope-phase3-fixed-fees.mjs";
import { decodeFunctionData } from "viem";
import { digest, bindCase } from "./scope-phase3-bind.mjs";
import { checkBaselinePlan, verifyBaselineBindings } from "./scope-phase3-baseline-plan.mjs";
import { v2FixturePlan } from "./scope-phase3-v2-adapter.mjs";

const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const eq = (a, b) => digest(a) === digest(b);
const load = p => JSON.parse(readFileSync(resolve(ROOT, p), "utf8"));
const sha = p => createHash("sha256").update(readFileSync(resolve(ROOT, p))).digest("hex");
const normalize = x => JSON.parse(JSON.stringify(x, (_, v) => typeof v === "bigint" ? String(v) : v));
export const SYNTHETIC = "SYNTHETIC_TEST_NOT_MEASURED";
export const ACTUAL = "APPROVAL_SCOPED_LOCAL_PILOT_OBSERVATION";
export const SELECTED_PAIRS = ["legitimate/c0/AD", "legitimate/c1/AD"];
export const EXECUTION_SOURCES = ["web/scripts/scope-phase3-comparative-bridge.mjs", "web/scripts/scope-phase3-comparative-runtime.mjs", "web/scripts/scope-phase3-fixed-fees.mjs", "web/scripts/scope-phase3-latency.mjs", "web/scripts/scope-phase3-latency-fixtures.mjs", "web/scripts/scope-phase3-comparative-fixtures.mjs", "scripts/paper/scope3_latency.py",
  "web/scripts/scope-phase3-abc-adapter.mjs", "web/scripts/scope-phase3-v2-adapter.mjs", "web/scripts/scope-phase3-v2-driver.mjs",
  "web/scripts/scope-phase3-owned-anvil.mjs", "web/scripts/scope-phase3-integration-capability.mjs", "web/scripts/scope-phase3-baseline-plan.mjs",
  "web/scripts/scope-phase3-bind.mjs", "web/scripts/paper-measured-transaction-executor.mjs", "web/lib/intentV2.ts",
  "web/scripts/paper-evidence.mjs", "web/scripts/paper-fixture-preflight.mjs", "scripts/paper/scope3_baselines.py", "scripts/paper/scope3_harness.py",
  "scripts/paper/comparative_bridge.py", "scripts/paper/scope3_comparative.py"];
const PLAN_PATH = "docs/research/scope-baseline-preparation/plan.json";

function savedHeader(arm, number) {
  const path = arm === "A" ? "docs/research/scope-abc-anvil-conformance-20261027/attempt-002/A/rpc.jsonl"
    : "docs/research/scope-v2-anvil-integration-20261027/attempt-004/rpc.jsonl";
  const row = readFileSync(resolve(ROOT, path), "utf8").split("\n").filter(Boolean).map(JSON.parse)
    .find(r => r.method === "eth_getBlockByNumber" && r.result?.number === `0x${number.toString(16)}`);
  check(row, "saved deterministic header unavailable");
  const b = row.result;
  return { number, timestamp: Number(BigInt(b.timestamp)), hash: b.hash, gasLimit: String(BigInt(b.gasLimit)),
    baseFeePerGas: String(BigInt(b.baseFeePerGas)), miner: b.miner.toLowerCase(), mixHash: b.mixHash };
}
export async function exactDCase(context) {
  check(context.cohort === "legitimate" && context.arms.D.steps.length === 1, "selected D Transfer success only");
  const p = v2FixturePlan(), step = context.arms.D.steps[0];
  const decoded = decodeFunctionData({ abi: p.abi, data: step.packet.data });
  const policy = decoded.args[2];
  const body = { id: context.id, fixture_id: p.fixture.fixture_hash, nonce: step.nonce, timestamp: step.timestamp,
    module: "Transfer", module_maximum: context.inputs[0].maximum, initial_token_balance: "1000000000000",
    assets: policy.assets.map(a => ({ token: a.token.toLowerCase(), recipient: a.recipient.toLowerCase(),
      maxSpend: String(a.maxSpend), minReceive: String(a.minReceive), minFinalBalance: String(a.minFinalBalance) })),
    calls: [{ token: step.effect.token, recipient: step.effect.recipient, amount: step.effect.amount, value: "0", operation: 0 }] };
  const caseData = { ...body, semantics_hash: digest(body) };
  const binding = await bindCase(caseData, p.fixture, p.abi);
  check(binding.packet.to === step.packet.to && binding.packet.data === step.packet.data, "exact D bytes differ from selected baseline input");
  return normalize({ context_id: context.id, caseData, binding, parent_packet_hash: step.packet_hash,
    v2_packet_hash: binding.packet_hash, calldata_identical: true, actual_selected_input_conformance: "NOT_RUN" });
}
export async function buildRequest(environment) {
  const plan = checkBaselinePlan(load(PLAN_PATH));
  await verifyBaselineBindings(plan);
  const pairs = SELECTED_PAIRS.map(id => plan.pairs.find(p => p.id === id));
  check(pairs.every(p => p?.status === "PLANNED_CONDITIONAL_ACTION_PAIR"), "selected pair unsupported");
  const trials = pairs.flatMap(pair => pair.order.map(arm => {
    const c = plan.contexts.find(c => c.id === pair.context_id), step = c.arms[arm].steps[0];
    return { trial_id: `${pair.id}/${arm}`, pair_id: pair.id, context_id: c.id, arm, step_index: 0,
      packet_hash: step.packet_hash, inner_hash: step.inner_hash, authorization_digest: step.authorization_digest };
  }));
  for (const pair of pairs) {
    const c = plan.contexts.find(c => c.id === pair.context_id), a = c.arms.A.steps[0], d = c.arms.D.steps[0];
    check(eq(a.inner, d.inner) && a.inner_hash === d.inner_hash && eq(a.effect, d.effect)
      && a.nonce === d.nonce && a.timestamp === d.timestamp, "action inputs not equivalent");
  }
  const d = await Promise.all(pairs.map(p => exactDCase(plan.contexts.find(c => c.id === p.context_id))));
  const artifacts = {};
  for (const name of ["SignatureOnlyAccount", "CresnexIntentLockAccountV2", "Phase4PolicyValidator", "MockERC20"]) {
    const path = `contracts/out/${name}.sol/${name}.json`, a = load(path);
    check(a.metadata.compiler.version === "0.8.26+commit.8a97fa7a" && a.metadata.settings.optimizer.enabled
      && a.metadata.settings.optimizer.runs === 200 && a.metadata.settings.viaIR === true, "compiler settings mismatch");
    artifacts[name] = { path, sha256: sha(path), compiler: a.metadata.compiler.version, settings: a.metadata.settings };
  }
  const feeReviewPath = "docs/research/scope-ad-eip1559-conformance-20261028/fee-sensitivity.json", feeReview = load(feeReviewPath);
  check(feeReview.source_fee_input_matches.length === 0 && Object.entries(artifacts).every(([name,a]) =>
    feeReview.contracts[name].artifact_sha256 === a.sha256 && feeReview.contracts[name].fee_related_opcode_matches.length === 0), "fee sensitivity review/artifact mismatch");
  const body = normalize({ schema: "approval-scoped-ad-candidate-v4-deadline-waits", status: "PROPOSED_SEPARATE_APPROVAL_REQUIRED", execution_enabled_by_default: false,
    plan_hash: plan.plan_hash, plan_sha256: sha(PLAN_PATH), selected_pairs: SELECTED_PAIRS, trials,
    environment, toolchain_lock: load("scripts/paper/toolchain-lock.json"), foundry_config_sha256: sha("contracts/foundry.toml"), artifacts,
    execution_sources: Object.fromEntries(EXECUTION_SOURCES.map(p => [p, sha(p)])),
    chain: { id: 31337, host: "127.0.0.1", fork: null, hardfork: "cancun", genesis_timestamp: 1700000000,
      block_gas_limit: "30000000", transaction_gas_limit: "8000000", setup_receipt_polling_ms: 4000, selected_receipt_polling_ms: 25, client_cache_time: 0, server_steps_tracing: true, rpc_trace_during_timing: false },
    latency_profile:LATENCY_PROFILE, candidate_conformance_requires_approval:true, candidate_research_enabled:false, selected_transaction_fees: SELECTED_FEES, fee_sensitivity_review: { path:feeReviewPath, sha256:sha(feeReviewPath) },
    fee_methodology: { setup: "unchanged legacy setup; excluded from selected-action observations", selected: "explicit type 2, empty access list, equal fee/tip caps; no RPC fee recommendation", effective: "baseFee + min(maxPriorityFeePerGas, maxFeePerGas - baseFee); both caps 2 gwei preserve identical effective price", reference: "https://eips.ethereum.org/EIPS/eip-1559" },
    fixtures: { A: plan.fixtures.A, D: plan.fixtures.D }, d_authorization_configuration: { validator: v2FixturePlan().validator, pendingOwner: "0x0000000000000000000000000000000000000000", paused: false }, exact_d_inputs: d,
    headers: Object.fromEntries(["A", "D"].map(arm => {
      const initial = savedHeader(arm, 18), after = savedHeader(arm, 19);
      return [arm, { initial, measurement: { number: 19, gasLimit: after.gasLimit, baseFeePerGas: after.baseFeePerGas, miner: after.miner, mixHash: after.mixHash } }];
    })),
    measurements: { receipt_gas: "net transaction receipt gasUsed; never test-function or complete policy gas",
      latency: "candidate client processing: preparation to adapter post-state validation; separate submission and acknowledgment-to-receipt observation; monotonic ns/ms",
      timing_exclusions: ["deployment", "setup", "snapshots and resets", "independent coordinator acceptance", "tracing", "file writes"],
      journal_method:"all timed RPC records and child logs buffered until post_state_validation_end; failure flush preserves incomplete evidence",
      timing_definitions: { submission:"broadcast_start to broadcast_response; includes guarded client dispatch and HTTP/RPC processing", receipt_observation:"broadcast_response to receipt_observed; includes explicit poll waits and RPC processing", total_processing:"preparation_start to adapter post_state_validation_end; includes signing, fee verification and adapter validation", mining_latency:null, flush:"after post_state_validation_end; never a measured duration" },
      mode: "offline-only candidate; new real-Anvil conformance approval required", warmups: 0, contexts: 2, enrolled_calls: 4,
      statistical_claim: null, PEC_complete: null, NE_whole_program_predicates: null },
    equivalence: { action: "exact inner transfer bytes and declared initial financial projection", full_transaction: false, security: false,
      excluded: ["outer ABI/authorization scope", "code/storage/contract CREATE nonce", "full state roots", "prior-header fee differences"],
      protections: { A: "signature/nonce/expiry only", D: "signed calls/policy, registered agent, bounds/outcomes, evidence and quarantine" },
      primary_scope_endpoint_eligible: false }, selected_input_conformance_required: true });
  return { ...body, request_hash: digest(body) };
}
// Activation-only successor to the accepted four-action deadline conformance.
export const PILOT_SCHEMA = "approval-scoped-ad-research-pilot-v1";
export const PARENT_REQUEST_PATH = "docs/research/scope-deadline-wait-candidate-20261028/freeze-002/request.json";
export const PARENT_RESULT_PATH = "docs/research/scope-deadline-anvil-conformance-20261028/live-001/result.json";
const PARENT_VALIDATION_PATH = "docs/research/scope-deadline-anvil-conformance-20261028/live-001/validation.json";
const PARENT_JOURNAL_PATH = "docs/research/scope-deadline-anvil-conformance-20261028/live-001/raw-journal.jsonl";
export const PILOT_ACTIVATION_SOURCES = ["web/scripts/scope-phase3-comparative-bridge.mjs", "web/scripts/scope-phase3-comparative-runtime.mjs", "scripts/paper/comparative_bridge.py", "scripts/paper/scope3_comparative.py"];
const PARENT_HASH = "3cdc5e3399eee08a5094885eba36c9bde0f075d27d308a48a23eb670a849c1b6";
function parentEvidence(base){
  const parent=load(PARENT_REQUEST_PATH),result=load(PARENT_RESULT_PATH);
  check(parent.request_hash===PARENT_HASH && parent.request_hash===digest(Object.fromEntries(Object.entries(parent).filter(([k])=>k!=="request_hash"))),"parent conformance freeze integrity mismatch");
  requireApproval(parent,result.approval,"selected-input-conformance");
  check(result.mode==="selected-input-conformance","actual conformance proof required");validateResult(parent,result,ACTUAL);
  const validation=load(PARENT_VALIDATION_PATH);check(validation.status==="PASS" && validation.verified_trials.length===4,"independent conformance proof incomplete");
  const fields=["selected_pairs","trials","plan_hash","plan_sha256","fixtures","exact_d_inputs","headers","artifacts","selected_transaction_fees","latency_profile","chain","measurements","equivalence","d_authorization_configuration","toolchain_lock","foundry_config_sha256","fee_sensitivity_review"];
  for(const key of fields)check(eq(base[key],parent[key]),`pilot changes validated inputs/method: ${key}`);
  check(eq(Object.keys(base.execution_sources).sort(),Object.keys(parent.execution_sources).sort()),"execution source set changed");
  const changes=[];for(const [path,hash]of Object.entries(parent.execution_sources))if(base.execution_sources[path]!==hash){check(PILOT_ACTIVATION_SOURCES.includes(path),`unapproved measurement/security source change: ${path}`);changes.push(path);}
  const a={...base.environment},b={...parent.environment};delete a.environment_hash;delete b.environment_hash;
  const ah=a.harness_sources,bh=b.harness_sources;delete a.harness_sources;delete b.harness_sources;
  check(eq(a,b),"pilot environment differs from conformance");check(eq(Object.keys(ah).sort(),Object.keys(bh).sort()),"environment source set changed");
  for(const path of Object.keys(ah))if(ah[path]!==bh[path])check(PILOT_ACTIVATION_SOURCES.includes(path),`unapproved analyzer source change: ${path}`);
  return {schema:"four-action-pilot-activation-v1",scope:"selected-pairs-only",requires_explicit_approval:true,selected_transaction_limit:4,no_retries:true,additional_cohorts:false,
    parent_request_hash:PARENT_HASH,parent_request_sha256:sha(PARENT_REQUEST_PATH),parent_result_sha256:sha(PARENT_RESULT_PATH),
    parent_validation_sha256:sha(PARENT_VALIDATION_PATH),parent_raw_journal_sha256:sha(PARENT_JOURNAL_PATH),activation_only_source_changes:changes};
}
export async function buildPilotRequest(environment){
  const base=await buildRequest(environment),activation=parentEvidence(base);
  const body={...base,schema:PILOT_SCHEMA,status:"SCOPED_PILOT_REQUIRES_EXPLICIT_APPROVAL",pilot_activation:activation};delete body.request_hash;
  return {...body,request_hash:digest(body)};
}
export function assertLiveMode(request,mode){
  if(request.schema===PILOT_SCHEMA){
    check(mode==="paired-pilot","research-pilot freeze cannot authorize another execution mode");
    check(request.pilot_activation?.schema==="four-action-pilot-activation-v1" && request.pilot_activation.requires_explicit_approval===true && request.pilot_activation.selected_transaction_limit===4
      && request.pilot_activation.no_retries===true && request.pilot_activation.additional_cohorts===false && request.pilot_activation.parent_request_hash===PARENT_HASH,"invalid scoped pilot activation");
    check(eq(request.selected_pairs,SELECTED_PAIRS) && request.trials.length===4 && eq(request.trials.map(t=>t.trial_id),["legitimate/c0/AD/A","legitimate/c0/AD/D","legitimate/c1/AD/D","legitimate/c1/AD/A"]),"pilot selection exceeds approval");
    for(const trial of request.trials)assertTrial(request,trial);
  }else check(!request.latency_profile || mode==="selected-input-conformance","candidate research execution remains disabled");
}
export function requirePilotConformance(request,conformance){
  const parent=load(PARENT_REQUEST_PATH),saved=load(PARENT_RESULT_PATH);
  check(eq(conformance,saved),"pilot requires exact frozen conformance evidence");
  check(request.pilot_activation?.parent_request_hash===parent.request_hash && request.pilot_activation.parent_result_sha256===sha(PARENT_RESULT_PATH)
    && request.pilot_activation.parent_request_sha256===sha(PARENT_REQUEST_PATH) && request.pilot_activation.parent_validation_sha256===sha(PARENT_VALIDATION_PATH)
    && request.pilot_activation.parent_raw_journal_sha256===sha(PARENT_JOURNAL_PATH),"parent conformance linkage mismatch");
  requireApproval(parent,conformance.approval,"selected-input-conformance");validateResult(parent,conformance,ACTUAL);
}
export async function validateRequest(request, environment) {
  check(request.request_hash === digest(Object.fromEntries(Object.entries(request).filter(([k]) => k !== "request_hash"))), "request integrity mismatch");
  check(eq(request, await (request.schema===PILOT_SCHEMA ? buildPilotRequest(environment) : buildRequest(environment))), "request selection, environment or frozen source/input mismatch");
  for (const path of ["docs/research/scope-phase3/offline-config.json", "docs/research/scope-baseline-preparation/config.json"]) {
    const c = load(path); check(c.measurement_authorized === false && c.live_collection_supported === false && c.candidate_commit === null, "general research collection must remain disabled");
  }
  return request;
}
export function approvalTemplate(request, purpose) {
  return { schema: "human-approval-attestation-v1", approved: false, approval_id: null, approved_by: null,
    purpose, request_hash: request.request_hash, trial_ids: request.trials.map(t => t.trial_id), pair_ids: request.selected_pairs,
    note: "Operational attestation only; create an approved receipt only after separate explicit human approval." };
}
export function requireApproval(request, grant, purpose) {
  check(grant?.schema === "human-approval-attestation-v1" && grant.approved === true && typeof grant.approval_id === "string"
    && grant.approval_id.length >= 8 && grant.approved_by === "human-user" && grant.purpose === purpose, "separate explicit human approval receipt required");
  check(grant.request_hash === request.request_hash && eq(grant.trial_ids, request.trials.map(t => t.trial_id))
    && eq(grant.pair_ids, SELECTED_PAIRS), "approval scope/hash mismatch");
}
export function assertTrial(request, trial) {
  check(request.trials.some(t => eq(t, trial)) && ["A", "D"].includes(trial.arm)
    && SELECTED_PAIRS.includes(trial.pair_id) && ["legitimate/c0", "legitimate/c1"].includes(trial.context_id), "unapproved trial/scenario/baseline/pair");
}
export function projection(state) {
  return Object.fromEntries(["account", "owner", "agent", "balances", "allowances", "used_nonces", "native", "agent_outer_nonce", "owner_outer_nonce", "chain"]
    .map(k => [k, state[k]]).concat([["block", { number: state.block.number, timestamp: state.block.timestamp }]]));
}
export function validatePre(request, trial, state, env) {
  assertTrial(request, trial);
  const f = request.fixtures[trial.arm];
  check(eq(state.codeHashes, f.runtimeHashes) && eq(state.chain, f.chain), "initial chain/code mismatch");
  check(state.account === f.account && state.owner === f.owner && state.agent === f.agent, "initial authorization mismatch");
  check(state.agent_outer_nonce === 0 && state.owner_outer_nonce === 18 && state.block.number === 18 && state.block.timestamp === 1700000018, "stale initial epoch");
  check(eq(state.native, f.native) && eq(state.used_nonces, Object.fromEntries(request.exact_d_inputs.map(d => [d.caseData.nonce, false]))), "stale initial state/nonce");
  const plan = load(PLAN_PATH), recipients = new Set(request.trials.map(t => plan.contexts.find(c => c.id === t.context_id).arms[t.arm].steps[0].effect.recipient));
  const holders = [...new Set([f.account, f.owner, f.agent, ...recipients])];
  const balances = Object.fromEntries(f.tokens.flatMap(t => holders.map(h => [`${t}|${h}`, h === f.account ? f.initial_token_balance : "0"])));
  const allowances = Object.fromEntries(f.tokens.flatMap(t => holders.filter(h => h !== f.account).map(h => [`${t}|${h}`, "0"])));
  check(eq(state.balances, balances) && eq(state.allowances, allowances), "protected initial financial footprint mismatch");
  check(eq(state.containment, trial.arm === "D" ? { registered: true, quarantined: false, strikes: 0, threshold: 3 } : null)
    && eq(state.evidence, trial.arm === "D" ? {} : null), "initial protection state mismatch");
  if (trial.arm === "D") check(state.paused === false
    && state.pendingOwner === request.d_authorization_configuration.pendingOwner
    && state.validator === request.d_authorization_configuration.validator, "D authorization configuration mismatch");
  check(eq(env, request.headers[trial.arm].initial) && state.block.hash === env.hash, "frozen initial block environment mismatch");
}
export function validateRecord(request, record, origin) {
  const trial = request.trials.find(t => t.trial_id === record.trial_id); assertTrial(request, trial ?? {});
  check(record.origin === origin && record.request_hash === request.request_hash && record.plan_hash === request.plan_hash, "record provenance mismatch");
  validatePre(request, trial, record.pre, record.pre_environment);
  const plan = load(PLAN_PATH), c = plan.contexts.find(c => c.id === trial.context_id), step = c.arms[trial.arm].steps[0];
  check(record.pair_id === trial.pair_id && record.context_id === trial.context_id, "record selection mismatch");
  const raw = record.raw, r = raw.receipt, post = record.post;
  check(eq(raw.provenance, { plan_context_hash: c.context_hash, fixture_hash: request.fixtures[trial.arm].fixture_hash,
    baseline: trial.arm, packet_hash: step.packet_hash, inner_hash: step.inner_hash }), "raw provenance mismatch");
  check(record.adapter_raw?.origin === (origin === SYNTHETIC ? SYNTHETIC : "LOCAL_ANVIL_INTEGRATION_DIAGNOSTIC_NOT_RESEARCH"), "original adapter evidence missing");
  check(raw.PEC_complete === null && raw.NE_whole_program_predicates === null && raw.elapsed_ns === null
    && raw.elapsed_ms === null && raw.trace === null && raw.error_name === null && raw.revert_data === null
    && raw.stored_violation === null && raw.rollback_proof === null, "incomplete or contradictory raw evidence");
  check(eq(raw.account_events, trial.arm === "D" ? [{ name: "IntentExecuted", intentDigest: step.authorization_digest,
    agent: request.fixtures.D.agent, callsHash: step.calls_hash }] : []), "account outcome evidence mismatch");
  check(raw.origin === origin && raw.packet_hash === step.packet_hash && raw.transaction_hash === r.transactionHash
    && r.chainId === 31337 && r.timestamp === step.timestamp && r.status === "success" && BigInt(r.gasUsed) > 0n && String(r.effectiveGasPrice) === request.selected_transaction_fees.maxFeePerGas, "receipt/input/fee mismatch");
  check(eq(raw.transaction, { from: request.fixtures[trial.arm].agent, to: request.fixtures[trial.arm].account,
    data: step.packet.data, nonce: 0, value: "0", chainId: 31337 }), "mined transaction mismatch");
  validateFeeEvidence(record.fee_evidence,request.selected_transaction_fees,{transaction:raw.transaction,receipt:r,preEnvironment:record.pre_environment,postEnvironment:record.post_environment});
  const expected = structuredClone(record.pre); expected.agent_outer_nonce = 1; expected.used_nonces[step.nonce] = true;
  const e = step.effect, a = `${e.token}|${expected.account}`, b = `${e.token}|${e.recipient}`;
  expected.balances[a] = String(BigInt(expected.balances[a]) - BigInt(e.amount)); expected.balances[b] = String(BigInt(expected.balances[b]) + BigInt(e.amount));
  expected.native.agent = String(BigInt(expected.native.agent) - BigInt(r.gasUsed) * BigInt(r.effectiveGasPrice)); expected.block = post.block;
  check(eq(post, expected) && post.block.number === 19 && post.block.timestamp === step.timestamp && String(r.blockNumber) === "19"
    && r.blockHash === post.block.hash, "protected post-state/nonce/outcome mismatch");
  check(eq(raw.target_events, [{ token: e.token, from: expected.account, to: e.recipient, amount: e.amount }]), "target effect evidence mismatch");
  const measuredEnv = { ...record.post_environment }; delete measuredEnv.timestamp; delete measuredEnv.hash;
  check(eq(measuredEnv, request.headers[trial.arm].measurement) && record.post_environment.timestamp === step.timestamp
    && record.post_environment.hash === post.block.hash, "measurement block environment mismatch");
  if(request.latency_profile) validateTiming(record.timing,raw.transaction_hash,request.latency_profile);
  else check(record.timing.transaction_hash === raw.transaction_hash && BigInt(record.timing.elapsed_ns) > 0n
    && record.timing.elapsed_ms === Number(BigInt(record.timing.elapsed_ns)) / 1e6 && record.timing.polling_ms === 4000
    && record.timing.boundary === "signed_submit_to_receipt" && record.timing.trace === null, "incomplete/inconsistent timing evidence");
  check(record.reset_verified === true && eq(record.reset, record.pre), "incomplete reset evidence");
  check(record.PEC_complete === null && record.NE_whole_program_predicates === null && record.classification === "LEGITIMATE", "uncertified metrics/outcome");
  check(record.authorization.on_chain_digest === step.authorization_digest && record.authorization.recovered_signer === expected.owner,
    "applicable authorization evidence mismatch");
  return true;
}
export function validateResult(request, result, expectedOrigin) {
  check(result.request_hash === request.request_hash && result.origin === expectedOrigin && result.records.length === 4
    && result.excluded.length === 0 && result.status === "PASS", "incomplete/excluded comparison evidence");
  check(eq(result.records.map(r => r.trial_id), request.trials.map(t => t.trial_id)), "missing/duplicate/out-of-order trial evidence");
  for (const record of result.records) validateRecord(request, record, expectedOrigin);
  for (const id of SELECTED_PAIRS) {
    const pair = result.records.filter(r => r.pair_id === id);
    check(pair.length === 2 && eq(projection(pair[0].pre), projection(pair[1].pre)), "pair initial projection mismatch");
    const posts = pair.map(r => { const s = projection(r.post); delete s.native; return s; });
    check(eq(posts[0], posts[1]), "pair financial action result mismatch");
  }
  return true;
}
export async function runBridge({ request, environment, mode = "offline", grant = null, conformance = null, factory, journal = () => {} }) {
  await validateRequest(request, environment);
  check(["offline", "selected-input-conformance", "paired-pilot"].includes(mode), "unknown execution purpose");
  const origin = mode === "offline" ? SYNTHETIC : ACTUAL;
  if (mode !== "offline") {
    requireApproval(request, grant, mode);
    assertLiveMode(request,mode);
    if (mode === "paired-pilot") {
      if(request.schema===PILOT_SCHEMA)requirePilotConformance(request,conformance);
      else {check(conformance?.mode === "selected-input-conformance", "exact selected-input conformance required before pilot");
        requireApproval(request, conformance.approval, "selected-input-conformance");validateResult(request,conformance,ACTUAL);}
    }
  }
  check(factory && factory.origin === origin, "backend origin mismatch; offline cannot run a live adapter");
  const result = { schema: "scoped-comparative-result-v1", origin, request_hash: request.request_hash, mode, approval: grant,
    records: [], excluded: [], status: "RUNNING", PEC_complete: null, NE_whole_program_predicates: null, scientific_endpoint_accepted: false };
  let failure = null;
  for (const pairId of SELECTED_PAIRS) {
    const trials = request.trials.filter(t => t.pair_id === pairId), actors = [];
    try {
      for (const trial of trials) {
        assertTrial(request, trial);
        const actor = await factory.prepare(trial, request, journal); actors.push({ actor, trial, snapshot: null });
        const pre = await actor.read_state(), env = await actor.read_environment();
        validatePre(request, trial, pre, env);
        actors.at(-1).pre = pre; actors.at(-1).env = env;
      }
      check(eq(projection(actors[0].pre), projection(actors[1].pre)), "non-equivalent initial states before comparison");
      for (const entry of actors) {
        validatePre(request, entry.trial, await entry.actor.read_state(), await entry.actor.read_environment());
        entry.snapshot = await entry.actor.snapshot();
        let row;
        try {
          const observed = await entry.actor.execute(entry.trial, request, journal);
          journal({ status: "OBSERVED_PENDING_VALIDATION", trial_id: entry.trial.trial_id, observation: observed });
          row = { ...observed, origin, trial_id: entry.trial.trial_id, pair_id: pairId, context_id: entry.trial.context_id,
            request_hash: request.request_hash, plan_hash: request.plan_hash, pre: entry.pre, pre_environment: entry.env,
            post: await entry.actor.read_state(), post_environment: await entry.actor.read_environment(), PEC_complete: null, NE_whole_program_predicates: null };
          journal({ status: "COMPLETE_OBSERVATION_BEFORE_RESET", record: row });
        } finally {
          const snapshot = entry.snapshot; entry.snapshot = null;
          const reset = await entry.actor.restore(snapshot);
          check(eq(reset, entry.pre), "reset failed; comparison session must stop");
          if (row) { row.reset = reset; row.reset_verified = true; }
        }
        validateRecord(request, row, origin);
        result.records.push(row); journal({ status: "VALIDATED_TRIAL", record: row });
      }
    } catch (error) {
      failure = error;
      result.failures??=[];result.failures.push({pair_id:pairId,error:error.message,classification:error.latencyFailure?.classification??"NOT_ESTABLISHED",transaction_hash:error.latencyFailure?.transaction_hash??null,telemetry:error.latencyFailure??null});
      journal({ status: "FAILED_NOT_RETRIED", pair_id: pairId, error: error.message });
    } finally {
      for (const entry of actors) {
        try { if (entry.snapshot !== null) await entry.actor.restore(entry.snapshot); }
        catch (error) { failure ??= error; journal({ status: "RESET_FAILED", trial_id: entry.trial.trial_id, error: error.message }); }
        try { await entry.actor.close(); }
        catch (error) { failure ??= error; journal({ status: "CLOSE_FAILED", trial_id: entry.trial.trial_id, error: error.message }); }
      }
    }
    if (failure) break;
  }
  if (failure) {
    result.status = "FAILED_OR_EXCLUDED";
    for (const trial of request.trials.filter(t => !result.records.some(r => r.trial_id === t.trial_id))) result.excluded.push({ trial_id: trial.trial_id, reason: failure.message });
    result.error = failure.message;
  } else { result.status = "PASS"; validateResult(request, result, origin); }
  result.enrolled_trials = 4; result.observed_valid_trials = result.records.length;
  return result;
}
