"""Saved-evidence reporting only: no RPC or transaction execution."""
import json, hashlib, subprocess
from pathlib import Path
from statistics import mean
D = Path(__file__).resolve().parent
ROOT = D.parents[2]
load = lambda p: json.loads(Path(p).read_text())
sha = lambda p: hashlib.sha256(Path(p).read_bytes()).hexdigest()
r = load(D/'pilot-001/result.json'); q = load(D/'freeze-001/request.json'); a = load(D/'live-audit.json')
assert r['status'] == 'PASS' and len(r['records']) == 4 and not r['excluded']
assert a['status'] == 'PASS_FOUR_RESEARCH_PILOT_ACTIONS'
pairs = []
for context in ['legitimate/c0', 'legitimate/c1']:
    rows = {x['trial_id'].split('/')[-1]: x for x in a['selected'] if x['trial_id'].startswith(context+'/')}
    ga, gd = int(rows['A']['new_receipt_gas']), int(rows['D']['new_receipt_gas'])
    pairs.append({'context':context,'A_receipt_gas':ga,'D_receipt_gas':gd,'D_minus_A_gas':gd-ga,
                  'D_minus_A_percent_of_A':100*(gd-ga)/ga,
                  'D_minus_A_submission_ms':rows['D']['submission_ms']-rows['A']['submission_ms'],
                  'D_minus_A_receipt_observation_ms':rows['D']['receipt_observation_ms']-rows['A']['receipt_observation_ms'],
                  'D_minus_A_total_processing_ms':rows['D']['total_processing_ms']-rows['A']['total_processing_ms']})
protected = load(D/'protected-before.json'); baseline = load(ROOT.parent/'scope-baseline-hashes.json')
for collection in [protected, baseline]:
    assert all(sha(ROOT/p) == h for p,h in collection.items())
assert subprocess.check_output(['git','branch','--show-current'], cwd=ROOT,text=True).strip()=='research/scope'
assert subprocess.check_output(['git','for-each-ref','--format=%(refname) %(objectname)'],cwd=ROOT,text=True)==(D/'refs-before.txt').read_text()
assert all(sha(ROOT/p)==h for p,h in q['execution_sources'].items())
assert all(sha(ROOT/p)==h for p,h in load(D/'freeze-integrity.json')['files_sha256'].items())
preservation={'status':'PASS','protected_preexisting_files':len(protected),'original_baseline_files':len(baseline),'all_unchanged':True,'refs_unchanged':True,'freeze_and_execution_hashes_unchanged':True,'branch':'research/scope'}
(D/'preservation.json').write_text(json.dumps(preservation,indent=2)+'\n')
aggregates={'schema':'first-controlled-ad-pilot-report-v1','status':'PASS','request_hash':q['request_hash'],
 'selected_transactions':4,'valid_observations':4,'pairs':pairs,'excluded':r['excluded'],'failures':0,'retries':0,
 'setup_transactions_excluded':72,'mean_paired_D_minus_A_gas':mean(p['D_minus_A_gas'] for p in pairs),
 'inference':'Descriptive only; two controlled contexts, one observation per arm per context; no population confidence interval or performance claim.',
 'legitimate_completions':{'A':{'observed':2,'applicable':2},'D':{'observed':2,'applicable':2}},
 'ARR':{'value':None,'applicable_attack_trials':0},'RC':{'value':None,'applicable_rollback_trials':0},
 'complete_PEC':None,'whole_program_NE':None,'precise_mining_latency':None,'security_equivalence':False}
(D/'aggregate-results.json').write_text(json.dumps(aggregates,indent=2)+'\n')
lines=['# First controlled Phase 3 A/D research pilot — report v1','',
'Executed on 2026-10-28 on `research/scope`. All four selected research actions passed in the frozen order, with no retries, exclusions or failed selected trials. This is the first controlled research pilot; prior conformance diagnostics remain separate evidence.', '',
'## Activation and immutable freeze','',f"Research request hash: `{q['request_hash']}`. The byte hashes of all freeze files are in `freeze-integrity.json`; complete input, source, environment, compiler-artifact/runtime and deployment hashes are in `freeze-001/request.json`. The accepted parent request remains `3cdc5e3399eee08a5094885eba36c9bde0f075d27d308a48a23eb670a849c1b6` and its actual four-action conformance evidence is hash-bound to this successor.", '',
'Only four existing files changed: `web/scripts/scope-phase3-comparative-bridge.mjs`, `web/scripts/scope-phase3-comparative-runtime.mjs`, `scripts/paper/comparative_bridge.py`, and `scripts/paper/scope3_comparative.py`. `activation.patch` gives the exact diff. A new 20-case activation test file was added. Changes permit an explicit `paired-pilot` authorization only for the frozen four actions, pass the accepted conformance proof into the runtime, prepare the versioned pilot freeze, and classify results as research. General collection flags remain false. No driver, latency observer, fee signer, adapter, production contract, transaction semantics, measurement definition or security validator changed.', '',
'The gate rebuilds and compares the entire request; validates exact ordered selections, approval purpose/hash/trials/pairs, accepted actual conformance proof and its files; rejects changed source/input/environment hashes; and keeps existing chain, signed-fee, code-hash, state and reset checks. The approved receipt is in `research-approval.json`. It records the user authorization as an operational attestation, not a cryptographic human signature. This report provides no authorization to reuse it for another run.', '',
'## Four selected research observations','',
'All values below are observed. Gas is whole-transaction receipt gas. Latencies are milliseconds. Fee is gas used × effective gas price in disposable-chain ETH.', '',
'| Order / action | Receipt gas | Submission ms | Receipt observation ms | Total processing ms | Fee ETH |',
'|---|---:|---:|---:|---:|---:|']
for i,x in enumerate(a['selected'],1):
    lines.append(f"| {i}. {x['trial_id']} | {int(x['new_receipt_gas']):,} | {x['submission_ms']:.6f} | {x['receipt_observation_ms']:.6f} | {x['total_processing_ms']:.6f} | {int(x['actual_transaction_fee_wei'])/1e18:.12f} |")
lines += ['', 'Exact transaction hashes (deterministic chain resets can reproduce prior diagnostic hashes; these are new recorded executions):','']
for x in a['selected']: lines.append(f"- `{x['trial_id']}`: `{x['transaction_hash']}`")
lines += ['', 'Every selected signed transaction was type 2, chain ID 31337, agent nonce 0, gas limit 8,000,000, with `maxFeePerGas = maxPriorityFeePerGas = 2,000,000,000 wei`. Signature recovery, submitted raw bytes and receipt fields were checked. Effective gas price was 2 gwei throughout. Observed base fees were 94,659,043 wei for A and 100,299,110 wei for D, compatible with the caps. Different deployment histories produce different headers/base fees; this is an explicit frozen equivalence exclusion. Signed bytes and gas exactly match corresponding accepted diagnostics; all four gas differences versus those diagnostics are zero.', '',
'## Paired gas and descriptive aggregates','',
'| Pair | A gas | D gas | D − A gas | D − A as % of A |','|---|---:|---:|---:|---:|']
for p in pairs: lines.append(f"| {p['context']}/AD | {p['A_receipt_gas']:,} | {p['D_receipt_gas']:,} | +{p['D_minus_A_gas']:,} | +{p['D_minus_A_percent_of_A']:.4f}% |")
lines += ['',f"Mean paired D − A difference: **{aggregates['mean_paired_D_minus_A_gas']:,.0f} gas**. These two contexts are descriptive observations of different protection mechanisms. They do not estimate an optimization effect, certify security equivalence or test the V2/SCOPE 10% target. No statistical confidence bound is claimed from this pilot. Prior diagnostic observations were not pooled with research results.", '',
'## Timing boundaries and observer audit','',
'- Submission: monotonic broadcast dispatch start → broadcast RPC acknowledgement.',
'- Receipt observation: acknowledgement → first successful receipt observation. The first query is immediate; subsequent queries start no earlier than 25 ms after the preceding query response.',
'- Total processing: transaction preparation start → adapter post-state validation end. It includes signing, client/RPC work and state verification; setup/deployment, reset and journal persistence are excluded.',
'- Preparation, signing, fee-validation, broadcast, receipt and post-state phase timestamps, all RPC durations, wait/wakeup/deadline telemetry are preserved in each record. These phase categories can be nested and should not be summed as independent components.',
'- Precise mining/inclusion latency remains N/A. Receipt availability is affected by RPC response timing, mining visibility and scheduler delays; the RPC availability bracket cannot isolate these effects.', '',
'| Action | Preparation ms | Signing ms (within preparation) | Post-state validation ms | Receipt RPC ms | Response → next query ms |',
'|---|---:|---:|---:|---|---|']
for x in a['selected']:
    lines.append(f"| {x['trial_id']} | {x['preparation_ms']:.6f} | {x['signing_ms']:.6f} | {x['post_state_validation_ms']:.6f} | {', '.join(f'{v:.6f}' for v in x['receipt_rpc_ms'])} | {', '.join(f'{p['response_to_next_query_ms']:.6f}' for p in x['polling']) or 'N/A: receipt on first query'} |")
lines += ['',
'c0/A found its receipt on the first query. The other three actions each required one 25 ms not-before wait. c1/A woke early after 24.754245 ms; the observer requested one additional 1 ms sleep and reached the next query after 26.190113 ms from the preceding response. All three query gaps exceeded 25 ms. No selected-action RPC failure, observation timeout or deadline extension occurred. The 32-wakeup limit, 1-second RPC cap and 10-second acknowledgement-anchored budget stayed active; fault/exhaustion paths were validated offline, not deliberately triggered in these four research actions.', '',
'Journal exclusion was independently checked using the actual RPC recorder and a test sink asserting that no persistence occurs before `post_state_validation_end`. The unchanged runtime closes timing and clears the timing controller before flushing records and child logs. Live buffered/flushed counts were 430/430, 407/407, 407/407 and 434/434, all `after_timing: true`. This establishes the intended application journal path; no per-syscall OS trace or physical-disk completion timing was collected.', '',
'## Exact inputs, protected state and isolation','',
'For each context A and D used the same applicable inner ERC20 transfer bytes, sender, recipient, token, amount, initial financial projection and mock environment. c0 transferred 1,000,000 raw token units; c1 transferred 1,001,000. The protected account started with 1,000,000,000,000 raw units and the recipient with zero, ending at 999,999,000,000 / 1,000,000 and 999,998,999,000 / 1,001,000 respectively. All other protected token balances and the declared allowances remained unchanged.', '',
'Owner signatures recovered correctly. A has signature/agent/nonce/expiry authentication but does not bind target/calldata/outcome in its authorization. D additionally binds calls and policy and verifies its registered agent and outcome bounds. D authorization, validator, owner, paused/containment/evidence state remained correct. Agent outer nonce moved 0 → 1 and the selected replay nonce false → true, returning to the exact pre-state after reset. A raw storage and D protected storage/configuration checks passed; security evidence was based on storage/balances/allowances and nonce reads as well as receipts.', '',
'Action equivalence holds for these legitimate effects. Full outer transaction, authorization scope, contract code/layout/CREATE nonce, complete state roots and prior-header fees are intentionally unequal. **Security equivalence is false**; no security-regression inference can be drawn from these legitimate actions alone.', '',
'Four owned Anvil processes were verified listening only on 127.0.0.1, chain ID 31337, Cancun, no fork URL, mock assets and disposable actors. All required runtime hashes and deployment addresses matched. Each action used a fresh chain, one verified snapshot/revert and a final reset matching its pre-state. All four processes exited cleanly. There were 72 deterministic owner setup transactions (18 per chain), recorded but excluded from selected observations. Exactly four agent research submissions occurred. Four startup `eth_chainId` connection failures occurred before listeners became ready; they are retained as readiness-probe evidence, not selected-action failures or trial retries.', '',
'## Validation and preservation','',
'Passed: 193 Node tests (including 20 new activation cases and timing, polling, persistence, bridge and adapter regressions); 101 Python tests; 391 Foundry tests; two SDK test files; Forge formatting/build; frontend lint, typecheck and build. Offline replay independently passed for all four fixture observations and was labeled synthetic. After execution the Python report analyzer passed all four actual records; the saved-evidence audit passed 25 additional checks. See test logs, `pilot-001/validation.json` and `live-audit.json`.', '',
f"Preservation verified: {len(protected)} pre-existing protected artifact/source files and {len(baseline)} original baseline files are byte-identical; Git refs, the research freeze and hash-bound sources remain unchanged. No push, merge, historical-branch changes, dependency upgrade, full corpus run or SCOPE implementation occurred. Existing Foundry timestamp lint warnings/read-only signature-cache warning and Node module-type warning did not fail checks; they were not addressed by changing dependencies or sources.", '',
'## Parameter coverage and remaining certification','',
'| Parameter | This pilot | Remaining requirement |','|---|---|---|',
'| PEC | Complete policy-only gas/ETH N/A. Receipt gas and fees measured. Partial policy attribution N/A in these records. | Independently certify compiler-backed policy attribution, nested-call exclusion and unattributed gas accounting. |',
'| NE | Whole-program policy/predicate counts N/A; external/helper/comparison counts N/A here. Four transactions are not four policy evaluations. | Independently certify invocation and predicate counting with coverage of the full executed paths. |',
'| PO | Not measured by this legitimate A/D pilot. | Explicit declared inter-policy predicate sets, extraction fidelity and Jaccard tests; keep within-policy group overlap distinct. |',
'| EL | Submission, receipt-observation and total processing measured with monotonic timestamps. Precise mining N/A. | Repeated controlled observations and prespecified statistical analysis for environment-dependent latency. |',
'| ARR | N/A; zero applicable attack trials. | Separately approved attack cohorts, applicable denominators and proof unsafe inner effects are contained. |',
'| LCR | Observed legitimate completion A 2/2 and D 2/2 (100% each in this selected pilot only). | Representative repeated legitimate cohorts; no population-rate certification from these four actions. |',
'| RC | N/A; zero applicable rollback trials. | Separately approved postcondition failures, exact protected-state rollback and retained violation/evidence/quarantine checks. |', '',
'## Readiness and next approval boundary','',
'The four-call pilot establishes technical feasibility for a separately approved repeated A/D legitimate experiment under this frozen method. It is insufficient for general performance, security equivalence or SCOPE claims. Before expanding: freeze the next bounded selection and sample sizes/order; predefine paired-context statistics; specify allowed baseline/security comparisons and exclusions; preserve the same fee, environment/reset and provenance gates; and obtain separate measurement approval. To claim the V2/SCOPE ≥10% endpoint requires a separately implemented and approved SCOPE candidate, 200 distinct controlled high-overlap paired contexts and the predefined one-sided 95% paired-context confidence procedure, with all security gates satisfied.', '',
'The next engineering priority is a reviewable repeated-experiment manifest and analysis plan, with security-cohort eligibility/expected invariants kept explicit. Complete PEC and whole-program NE certification remain separate blockers. **Execution stopped after the fourth approved selected transaction. No additional measurement is authorized by this report.**', '',
'Raw evidence: `pilot-001/raw-journal.jsonl`, `pilot-001/result.json`, `pilot-001/environment.json`, per-chain logs, `selected-research-observations.csv`, `aggregate-results.json`, `live-audit.json`, approval receipt and freeze integrity manifest. All prior conformance and failed-run evidence remains unchanged.']
(D/'REPORT-v1.md').write_text('\n'.join(lines)+'\n')
print('Report generated from saved evidence only; preservation verified.')
