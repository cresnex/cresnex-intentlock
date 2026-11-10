// Independent deterministic state-machine fixture. Values are synthetic, never observations.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { Timeline, observeReceipt } from './scope-phase3-latency.mjs';
import { syntheticTiming } from './scope-phase3-latency-fixtures.mjs';
import { fixtureRoles } from './scope-phase3-v2-adapter.mjs';
import { prepareFrozenEIP1559, validateFeeObservation } from './scope-phase3-fixed-fees.mjs';
import { digest } from './scope-phase3-bind.mjs';
import { SYNTHETIC } from './scope-phase3-comparative-bridge.mjs';
const clone = structuredClone;
export function createFixtureFactory({ fault = null } = {}) {
  const counters = { prepared: 0, executed: 0, restored: 0, closed: 0 };
  return { origin: SYNTHETIC, counters, async prepare(trial, request) {
    counters.prepared++;
    const plan = JSON.parse(readFileSync(fileURLToPath(new URL('../../docs/research/scope-baseline-preparation/plan.json', import.meta.url))));
    const context = plan.contexts.find(c => c.id === trial.context_id), step = context.arms[trial.arm].steps[0], f = request.fixtures[trial.arm];
    const recipients = request.exact_d_inputs.flatMap(d => d.caseData.calls.map(c => c.recipient));
    const holders = [...new Set([f.account, f.owner, f.agent, ...recipients])];
    let state = { account: f.account, owner: f.owner, agent: f.agent, chain: clone(f.chain), codeHashes: clone(f.runtimeHashes),
      balances: Object.fromEntries(f.tokens.flatMap(t => holders.map(h => [`${t}|${h}`, h === f.account ? f.initial_token_balance : '0']))),
      allowances: Object.fromEntries(f.tokens.flatMap(t => holders.filter(h => h !== f.account).map(h => [`${t}|${h}`, '0']))),
      used_nonces: Object.fromEntries(request.exact_d_inputs.map(d => [d.caseData.nonce, false])), native: clone(f.native),
      agent_outer_nonce: 0, owner_outer_nonce: 18, block: { number: 18, timestamp: 1700000018, hash: request.headers[trial.arm].initial.hash },
      containment: trial.arm === 'D' ? { registered: true, quarantined: false, strikes: 0, threshold: 3 } : null,
      evidence: trial.arm === 'D' ? {} : null,
      ...(trial.arm === 'D' ? request.d_authorization_configuration : {}) };
    let env = clone(request.headers[trial.arm].initial), saved, savedEnv;
    if (fault === 'stale') state.used_nonces[step.nonce] = true;
    if (fault === 'hash') state.codeHashes[f.account] = '0x' + '00'.repeat(32);
    if (fault === 'config' && trial.arm === 'D') state.paused = true;
    if (fault === 'chain') state.chain.id = 1;
    return { read_state: async () => clone(state), read_environment: async () => clone(env),
      async snapshot() { saved = clone(state); savedEnv = clone(env); return 'fixture-snapshot'; },
      async restore() { counters.restored++; if (fault === 'reset') throw Error('fixture reset failure'); state = clone(saved); env = clone(savedEnv); return clone(state); },
      async close() { counters.closed++; },
      async execute() {
        counters.executed++;
        const blockHash = '0x' + digest([trial.trial_id, 'synthetic-block']);
        const baseFee=BigInt(request.headers[trial.arm].measurement.baseFeePerGas), parent=state.block.hash;
        const prepared=await prepareFrozenEIP1559({account:fixtureRoles().agent,transaction:{to:step.packet.to,calldata:step.packet.data},
          config:request.selected_transaction_fees,expectedBaseFee:String(baseFee),publicClient:{
            getTransactionCount:async()=>0,getBlock:async({blockTag})=>blockTag==='latest'?{number:18n,hash:parent}:{number:19n,parentHash:parent,baseFeePerGas:baseFee},
            getGasPrice:()=>{throw Error('fixture recommendation must not be read');} }});
        const hash=prepared.fee_preflight.signed.transaction_hash;
        const gas = '100000'; // Deliberate synthetic constant; never estimate or compare costs.
        state.agent_outer_nonce = 1; state.used_nonces[step.nonce] = true;
        state.native.agent = String(BigInt(state.native.agent) - BigInt(gas) * BigInt(request.selected_transaction_fees.maxFeePerGas));
        const e = step.effect;
        state.balances[`${e.token}|${f.account}`] = String(BigInt(state.balances[`${e.token}|${f.account}`]) - BigInt(e.amount));
        state.balances[`${e.token}|${e.recipient}`] = e.amount;
        state.block = { number: 19, timestamp: step.timestamp, hash: blockHash };
        env = { ...request.headers[trial.arm].measurement, timestamp: step.timestamp, hash: blockHash };
        const raw = { origin: SYNTHETIC, packet_hash: step.packet_hash, transaction_hash: hash,
          transaction: { from: f.agent, to: f.account, data: step.packet.data, nonce: 0, value: '0', chainId: 31337 },
          receipt: { type:'eip1559', transactionHash: hash, status: 'success', gasUsed: gas, effectiveGasPrice: request.selected_transaction_fees.maxFeePerGas,
            blockNumber: '19', blockHash, chainId: 31337, timestamp: step.timestamp },
          elapsed_ns: null, elapsed_ms: null, trace: null,
          target_events: [{ token: e.token, from: f.account, to: e.recipient, amount: e.amount }],
          account_events: trial.arm === 'D' ? [{ name: 'IntentExecuted', intentDigest: step.authorization_digest, agent: f.agent, callsHash: step.calls_hash }] : [],
          error_name: null, revert_data: null, stored_violation: null, rollback_proof: null,
          provenance: { plan_context_hash: context.context_hash, fixture_hash: f.fixture_hash, baseline: trial.arm, packet_hash: step.packet_hash, inner_hash: step.inner_hash },
          PEC_complete: null, NE_whole_program_predicates: null };
        const mined={type:'eip1559',gas:8000000n,chainId:31337,maxFeePerGas:2000000000n,maxPriorityFeePerGas:2000000000n,
          accessList:[],nonce:0,to:f.account,from:f.agent,input:step.packet.data,value:0n,hash,blockHash,blockNumber:19n,gasPrice:2000000000n};
        const observed=validateFeeObservation({config:request.selected_transaction_fees,signed:prepared.fee_preflight.signed,transaction:mined,
          receipt:{...raw.receipt,gasUsed:BigInt(gas),effectiveGasPrice:2000000000n,blockNumber:19n},
          block:{hash:blockHash,number:19n,parentHash:parent,baseFeePerGas:baseFee},
          expected:{nonce:0,to:f.account,data:step.packet.data,from:f.agent,baseFeePerGas:String(baseFee)}});
        const row = { raw, fee_evidence:{...prepared.fee_preflight,observed}, authorization: { on_chain_digest: step.authorization_digest, recovered_signer: f.owner }, classification: 'LEGITIMATE',
          adapter_raw: { origin: SYNTHETIC, synthetic_fixture: true, raw: clone(raw) },
          timing: { transaction_hash: hash, elapsed_ns: '1000000', elapsed_ms: 1, polling_ms: 4000, boundary: 'signed_submit_to_receipt', trace: null } };
        if(fault==='submitted_rpc'){const t=new Timeline(()=>0n);t.beginSubmission(hash);t.acknowledge(hash);t.mark('broadcast_response');await observeReceipt({hash,timeline:t,query:async()=>{throw Error('SYNTHETIC submitted RPC failure');}});}
        if(request.latency_profile)row.timing=await syntheticTiming(hash);
        if (fault === 'input') raw.transaction.data = '0x';
        if (fault === 'receipt') delete raw.receipt.gasUsed;
        if (fault === 'timing') delete row.timing;
        if (fault === 'outcome') state.allowances[Object.keys(state.allowances)[0]] = '1';
        if (fault === 'authorization') row.authorization.recovered_signer = f.agent;
        if (fault === 'events') raw.account_events = [{ name: 'Invented' }];
        if (fault === 'provenance') raw.provenance.inner_hash = 'wrong';
        return row;
      } };
  } };
}
