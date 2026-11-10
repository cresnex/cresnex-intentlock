// Transport is constructed only by prepare(), after bridge approval validation.
import { BufferedJournal, Timeline, summarizeTimeline } from './scope-phase3-latency.mjs';
import { appendFileSync } from 'node:fs';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { ABCConformanceAdapter } from './scope-phase3-abc-adapter.mjs';
import { V2LocalAdapter, v2FixturePlan } from './scope-phase3-v2-adapter.mjs';
import { createV2AdapterDriver } from './scope-phase3-v2-driver.mjs';
import { registerOwnedIntegrationDriver } from './scope-phase3-integration-capability.mjs';
import { startOwnedIntegrationAnvil } from './scope-phase3-owned-anvil.mjs';
import { extractDReceiptSignals } from './paper-evidence.mjs';
import { ACTUAL, assertTrial, requireApproval } from './scope-phase3-comparative-bridge.mjs';
const check = (ok, msg) => { if (!ok) throw new Error(msg); };
const plain = x => JSON.parse(JSON.stringify(x, (_, v) => typeof v === 'bigint' ? String(v) : v));
const plan = () => JSON.parse(readFileSync(fileURLToPath(new URL('../../docs/research/scope-baseline-preparation/plan.json', import.meta.url))));
export function createApprovedRuntime({ request, grant, mode, logDirectory }) {
  // Defense in depth: merely importing this module never launches a process.
  requireApproval(request, grant, mode);
  check(!request.latency_profile || mode === "selected-input-conformance", "candidate research execution remains disabled");
  return { origin: ACTUAL, async prepare(trial, frozen, journal) {
    assertTrial(frozen, trial);
    check(frozen.request_hash === request.request_hash, 'runtime request mismatch');
    let owned;
    const sink=journal, recording=new BufferedJournal({record:sink,log:appendFileSync}), timingController={current:null};
    journal=row=>recording.record(row);
    const append = row => journal({ trial_id: trial.trial_id, transport: plain(row) });
    try {
      owned = await startOwnedIntegrationAnvil({ append, recording, timingController, logPath: `${logDirectory}/${trial.trial_id.replaceAll('/', '-')}.anvil.log` });
      const base = createV2AdapterDriver(owned.io, {config:frozen.selected_transaction_fees,
        expectedBaseFee:frozen.headers[trial.arm].measurement.baseFeePerGas,...(frozen.latency_profile?{observation:frozen.latency_profile,timeline:()=>timingController.current}:{}),journal:row=>journal({trial_id:trial.trial_id,...plain(row)})}), client = base.publicClient;
      let sent;
      const driver = registerOwnedIntegrationDriver({ ...base, async sendPreparedFixture(input) {
        sent = await base.sendPreparedFixture(input);
        journal({ status: 'ORIGINAL_RECEIPT_AND_TIMING', trial_id: trial.trial_id, input: plain(input), result: plain(sent) });
        return sent;
      } });
      const p = plan(), context = p.contexts.find(c => c.id === trial.context_id), step = context.arms[trial.arm].steps[0];
      let adapter, selected;
      if (trial.arm === 'A') {
        adapter = new ABCConformanceAdapter({ arm: 'A', plan: p, driver, journal: append });
        adapter.contexts = p.contexts.filter(c => frozen.trials.some(t => t.context_id === c.id));
        adapter.nonces = frozen.exact_d_inputs.map(d => d.caseData.nonce).sort();
        adapter.recipients = [...new Set(adapter.contexts.map(c => c.arms.A.steps[0].effect.recipient))].sort();
        await adapter.setup();
      } else {
        const blueprint = v2FixturePlan();
        selected = frozen.exact_d_inputs.find(d => d.context_id === trial.context_id);
        check(selected?.binding.packet.data === step.packet.data && selected.calldata_identical, 'D exact-input mismatch');
        adapter = new V2LocalAdapter({ driver, plan: blueprint, journal: append });
        await adapter.setup(selected.caseData, blueprint.fixture);
        adapter.configureIntegrationCases(frozen.exact_d_inputs.map(d => d.caseData));
        adapter.selectIntegrationCase(selected.caseData);
      }
      const readState = async () => {
        const s = await adapter.read_state();
        if (trial.arm === 'A') return plain(s);
        const { registered, quarantined, strikes, threshold, ...rest } = s;
        return plain({ ...rest, chain: frozen.fixtures.D.chain, containment: { registered, quarantined, strikes, threshold } });
      };
      const environment = async () => {
        const b = await client.getBlock({ blockTag: 'latest' });
        return { number: Number(b.number), timestamp: Number(b.timestamp), hash: b.hash, gasLimit: String(b.gasLimit),
          baseFeePerGas: String(b.baseFeePerGas), miner: b.miner.toLowerCase(), mixHash: b.mixHash };
      };
      return { read_state: readState, read_environment: environment, snapshot: () => adapter.snapshot(),
        async restore(id) { await adapter.restore(id); return readState(); }, close: () => owned.close(),
        async execute() {
          const candidate=!!frozen.latency_profile;
          if(candidate){recording.begin();timingController.current=new Timeline(owned.io.clock);}
          try {
          const original = trial.arm === 'A' ? await adapter.observe(context, 0)
            : await adapter.measure(selected.caseData, 'v2', 'latency', selected.binding);
          // Keep the complete original adapter observation, including its original packet-hash schema.
          journal({ status: 'ORIGINAL_ADAPTER_OBSERVATION', trial_id: trial.trial_id, original: plain(original) });
          let raw, authorization;
          if (trial.arm === 'A') { raw = { ...plain(original.raw), origin: ACTUAL }; authorization = original.authorization; }
          else {
            const receipt = original.receipt, signals = extractDReceiptSignals({ receipt, account: adapter.plan.fixture.account, abi: adapter.plan.abi });
            const tx = await client.getTransaction({ hash: receipt.transactionHash });
            const digest = await client.readContract({ address: adapter.plan.fixture.account, abi: adapter.plan.abi,
              functionName: 'hashIntent', args: [selected.binding.manifest], blockNumber: receipt.blockNumber });
            raw = { origin: ACTUAL, packet_hash: step.packet_hash, transaction_hash: receipt.transactionHash,
              receipt: { ...plain(receipt), chainId: 31337, timestamp: step.timestamp },
              transaction: { from: tx.from.toLowerCase(), to: tx.to.toLowerCase(), data: tx.input, nonce: tx.nonce, value: String(tx.value), chainId: tx.chainId },
              elapsed_ns: null, elapsed_ms: null, trace: null, target_events: original.target_events,
              account_events: signals.intentExecuted ? [{ name: 'IntentExecuted', intentDigest: signals.intentExecutedEvent.intentDigest,
                agent: signals.intentExecutedEvent.agent.toLowerCase(), callsHash: signals.intentExecutedEvent.callsHash }] : [],
              error_name: null, revert_data: original.revert_data, stored_violation: null, rollback_proof: null,
              provenance: { plan_context_hash: context.context_hash, fixture_hash: frozen.fixtures.D.fixture_hash,
                baseline: 'D', packet_hash: step.packet_hash, inner_hash: step.inner_hash }, PEC_complete: null, NE_whole_program_predicates: null };
            // V2 measure independently recovers the owner and verifies this digest/event identity.
            authorization = { on_chain_digest: digest, recovered_signer: original.pre.owner, owner: original.pre.owner, agent_registration: original.pre.registered };
          }
          const row=plain({ raw, authorization, adapter_raw: original, classification: 'LEGITIMATE', fee_evidence:sent.feeEvidence,
            timing: { transaction_hash: sent.transactionHash, elapsed_ns: String(sent.executionTimeNs), elapsed_ms: sent.executionTimeMs,
              polling_ms: sent.pollingInterval, boundary: sent.timerBoundary, trace: sent.trace } });
          if(candidate){
            timingController.current.mark('post_state_validation_end');
            const timeline=timingController.current.data(),summary=summarizeTimeline(timeline);
            timingController.current=null;
            const persistence=recording.finish();
            row.timing={...row.timing,timeline,summary,persistence};
          }
          return row;
          } catch(error){
            if(candidate){
              const incomplete=timingController.current?.data();timingController.current=null;
              if(recording.state==='MEASURING'){
                recording.record({status:'INCOMPLETE_LATENCY_NOT_RETRIED',trial_id:trial.trial_id,error:error.message,timeline:incomplete});
                recording.finish();
              }
            }
            throw error;
          }
        } };
    } catch (error) { if (owned) await owned.close(); throw error; }
  } };
}
