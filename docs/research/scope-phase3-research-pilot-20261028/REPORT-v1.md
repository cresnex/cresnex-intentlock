# First controlled Phase 3 A/D research pilot — report v1

Executed on 2026-10-28 on `research/scope`. All four selected research actions passed in the frozen order, with no retries, exclusions or failed selected trials. This is the first controlled research pilot; prior conformance diagnostics remain separate evidence.

## Activation and immutable freeze

Research request hash: `6dd5ce1655e1a608da41dbfc6399a3a7266ea30cbe724666ef8eb5f596f450c6`. The byte hashes of all freeze files are in `freeze-integrity.json`; complete input, source, environment, compiler-artifact/runtime and deployment hashes are in `freeze-001/request.json`. The accepted parent request remains `3cdc5e3399eee08a5094885eba36c9bde0f075d27d308a48a23eb670a849c1b6` and its actual four-action conformance evidence is hash-bound to this successor.

Only four existing files changed: `web/scripts/scope-phase3-comparative-bridge.mjs`, `web/scripts/scope-phase3-comparative-runtime.mjs`, `scripts/paper/comparative_bridge.py`, and `scripts/paper/scope3_comparative.py`. `activation.patch` gives the exact diff. A new 20-case activation test file was added. Changes permit an explicit `paired-pilot` authorization only for the frozen four actions, pass the accepted conformance proof into the runtime, prepare the versioned pilot freeze, and classify results as research. General collection flags remain false. No driver, latency observer, fee signer, adapter, production contract, transaction semantics, measurement definition or security validator changed.

The gate rebuilds and compares the entire request; validates exact ordered selections, approval purpose/hash/trials/pairs, accepted actual conformance proof and its files; rejects changed source/input/environment hashes; and keeps existing chain, signed-fee, code-hash, state and reset checks. The approved receipt is in `research-approval.json`. It records the user authorization as an operational attestation, not a cryptographic human signature. This report provides no authorization to reuse it for another run.

## Four selected research observations

All values below are observed. Gas is whole-transaction receipt gas. Latencies are milliseconds. Fee is gas used × effective gas price in disposable-chain ETH.

| Order / action | Receipt gas | Submission ms | Receipt observation ms | Total processing ms | Fee ETH |
|---|---:|---:|---:|---:|---:|
| 1. legitimate/c0/AD/A | 86,721 | 2.374738 | 1.015326 | 89.821540 | 0.000173442000 |
| 2. legitimate/c0/AD/D | 139,080 | 2.644762 | 35.618374 | 147.766496 | 0.000278160000 |
| 3. legitimate/c1/AD/D | 139,080 | 3.419670 | 35.237038 | 114.582444 | 0.000278160000 |
| 4. legitimate/c1/AD/A | 86,709 | 2.230593 | 28.448301 | 94.897714 | 0.000173418000 |

Exact transaction hashes (deterministic chain resets can reproduce prior diagnostic hashes; these are new recorded executions):

- `legitimate/c0/AD/A`: `0x836d593a7c26264faab80471ee2969b76a9c3c37e48b6e7ead5cb7a9c7894c93`
- `legitimate/c0/AD/D`: `0xd0fb75c420fb2f921b2a627307d61e56c75b0f1c73617b096e1b106010550f3d`
- `legitimate/c1/AD/D`: `0x231803d79af5bac233d9791ac98408b656a7bc840c1a237dc1dda1837ac18754`
- `legitimate/c1/AD/A`: `0x6d2c6035e9ff8f80b34c495dbb10649dc1182d4a647c99b1b861b5efa834825f`

Every selected signed transaction was type 2, chain ID 31337, agent nonce 0, gas limit 8,000,000, with `maxFeePerGas = maxPriorityFeePerGas = 2,000,000,000 wei`. Signature recovery, submitted raw bytes and receipt fields were checked. Effective gas price was 2 gwei throughout. Observed base fees were 94,659,043 wei for A and 100,299,110 wei for D, compatible with the caps. Different deployment histories produce different headers/base fees; this is an explicit frozen equivalence exclusion. Signed bytes and gas exactly match corresponding accepted diagnostics; all four gas differences versus those diagnostics are zero.

## Paired gas and descriptive aggregates

| Pair | A gas | D gas | D − A gas | D − A as % of A |
|---|---:|---:|---:|---:|
| legitimate/c0/AD | 86,721 | 139,080 | +52,359 | +60.3764% |
| legitimate/c1/AD | 86,709 | 139,080 | +52,371 | +60.3986% |

Mean paired D − A difference: **52,365 gas**. These two contexts are descriptive observations of different protection mechanisms. They do not estimate an optimization effect, certify security equivalence or test the V2/SCOPE 10% target. No statistical confidence bound is claimed from this pilot. Prior diagnostic observations were not pooled with research results.

## Timing boundaries and observer audit

- Submission: monotonic broadcast dispatch start → broadcast RPC acknowledgement.
- Receipt observation: acknowledgement → first successful receipt observation. The first query is immediate; subsequent queries start no earlier than 25 ms after the preceding query response.
- Total processing: transaction preparation start → adapter post-state validation end. It includes signing, client/RPC work and state verification; setup/deployment, reset and journal persistence are excluded.
- Preparation, signing, fee-validation, broadcast, receipt and post-state phase timestamps, all RPC durations, wait/wakeup/deadline telemetry are preserved in each record. These phase categories can be nested and should not be summed as independent components.
- Precise mining/inclusion latency remains N/A. Receipt availability is affected by RPC response timing, mining visibility and scheduler delays; the RPC availability bracket cannot isolate these effects.

| Action | Preparation ms | Signing ms (within preparation) | Post-state validation ms | Receipt RPC ms | Response → next query ms |
|---|---:|---:|---:|---|---|
| legitimate/c0/AD/A | 8.771211 | 0.584117 | 76.119598 | 0.869569 | N/A: receipt on first query |
| legitimate/c0/AD/D | 8.200405 | 0.867164 | 92.322378 | 0.672831, 8.880607 | 26.024252 |
| legitimate/c1/AD/D | 6.087883 | 0.801095 | 60.282681 | 0.519299, 8.582676 | 26.103340 |
| legitimate/c1/AD/A | 5.571097 | 0.506046 | 54.811095 | 0.225137, 1.996980 | 26.190113 |

c0/A found its receipt on the first query. The other three actions each required one 25 ms not-before wait. c1/A woke early after 24.754245 ms; the observer requested one additional 1 ms sleep and reached the next query after 26.190113 ms from the preceding response. All three query gaps exceeded 25 ms. No selected-action RPC failure, observation timeout or deadline extension occurred. The 32-wakeup limit, 1-second RPC cap and 10-second acknowledgement-anchored budget stayed active; fault/exhaustion paths were validated offline, not deliberately triggered in these four research actions.

Journal exclusion was independently checked using the actual RPC recorder and a test sink asserting that no persistence occurs before `post_state_validation_end`. The unchanged runtime closes timing and clears the timing controller before flushing records and child logs. Live buffered/flushed counts were 430/430, 407/407, 407/407 and 434/434, all `after_timing: true`. This establishes the intended application journal path; no per-syscall OS trace or physical-disk completion timing was collected.

## Exact inputs, protected state and isolation

For each context A and D used the same applicable inner ERC20 transfer bytes, sender, recipient, token, amount, initial financial projection and mock environment. c0 transferred 1,000,000 raw token units; c1 transferred 1,001,000. The protected account started with 1,000,000,000,000 raw units and the recipient with zero, ending at 999,999,000,000 / 1,000,000 and 999,998,999,000 / 1,001,000 respectively. All other protected token balances and the declared allowances remained unchanged.

Owner signatures recovered correctly. A has signature/agent/nonce/expiry authentication but does not bind target/calldata/outcome in its authorization. D additionally binds calls and policy and verifies its registered agent and outcome bounds. D authorization, validator, owner, paused/containment/evidence state remained correct. Agent outer nonce moved 0 → 1 and the selected replay nonce false → true, returning to the exact pre-state after reset. A raw storage and D protected storage/configuration checks passed; security evidence was based on storage/balances/allowances and nonce reads as well as receipts.

Action equivalence holds for these legitimate effects. Full outer transaction, authorization scope, contract code/layout/CREATE nonce, complete state roots and prior-header fees are intentionally unequal. **Security equivalence is false**; no security-regression inference can be drawn from these legitimate actions alone.

Four owned Anvil processes were verified listening only on 127.0.0.1, chain ID 31337, Cancun, no fork URL, mock assets and disposable actors. All required runtime hashes and deployment addresses matched. Each action used a fresh chain, one verified snapshot/revert and a final reset matching its pre-state. All four processes exited cleanly. There were 72 deterministic owner setup transactions (18 per chain), recorded but excluded from selected observations. Exactly four agent research submissions occurred. Four startup `eth_chainId` connection failures occurred before listeners became ready; they are retained as readiness-probe evidence, not selected-action failures or trial retries.

## Validation and preservation

Passed: 193 Node tests (including 20 new activation cases and timing, polling, persistence, bridge and adapter regressions); 101 Python tests; 391 Foundry tests; two SDK test files; Forge formatting/build; frontend lint, typecheck and build. Offline replay independently passed for all four fixture observations and was labeled synthetic. After execution the Python report analyzer passed all four actual records; the saved-evidence audit passed 25 additional checks. See test logs, `pilot-001/validation.json` and `live-audit.json`.

Preservation verified: 881 pre-existing protected artifact/source files and 333 original baseline files are byte-identical; Git refs, the research freeze and hash-bound sources remain unchanged. No push, merge, historical-branch changes, dependency upgrade, full corpus run or SCOPE implementation occurred. Existing Foundry timestamp lint warnings/read-only signature-cache warning and Node module-type warning did not fail checks; they were not addressed by changing dependencies or sources.

## Parameter coverage and remaining certification

| Parameter | This pilot | Remaining requirement |
|---|---|---|
| PEC | Complete policy-only gas/ETH N/A. Receipt gas and fees measured. Partial policy attribution N/A in these records. | Independently certify compiler-backed policy attribution, nested-call exclusion and unattributed gas accounting. |
| NE | Whole-program policy/predicate counts N/A; external/helper/comparison counts N/A here. Four transactions are not four policy evaluations. | Independently certify invocation and predicate counting with coverage of the full executed paths. |
| PO | Not measured by this legitimate A/D pilot. | Explicit declared inter-policy predicate sets, extraction fidelity and Jaccard tests; keep within-policy group overlap distinct. |
| EL | Submission, receipt-observation and total processing measured with monotonic timestamps. Precise mining N/A. | Repeated controlled observations and prespecified statistical analysis for environment-dependent latency. |
| ARR | N/A; zero applicable attack trials. | Separately approved attack cohorts, applicable denominators and proof unsafe inner effects are contained. |
| LCR | Observed legitimate completion A 2/2 and D 2/2 (100% each in this selected pilot only). | Representative repeated legitimate cohorts; no population-rate certification from these four actions. |
| RC | N/A; zero applicable rollback trials. | Separately approved postcondition failures, exact protected-state rollback and retained violation/evidence/quarantine checks. |

## Readiness and next approval boundary

The four-call pilot establishes technical feasibility for a separately approved repeated A/D legitimate experiment under this frozen method. It is insufficient for general performance, security equivalence or SCOPE claims. Before expanding: freeze the next bounded selection and sample sizes/order; predefine paired-context statistics; specify allowed baseline/security comparisons and exclusions; preserve the same fee, environment/reset and provenance gates; and obtain separate measurement approval. To claim the V2/SCOPE ≥10% endpoint requires a separately implemented and approved SCOPE candidate, 200 distinct controlled high-overlap paired contexts and the predefined one-sided 95% paired-context confidence procedure, with all security gates satisfied.

The next engineering priority is a reviewable repeated-experiment manifest and analysis plan, with security-cohort eligibility/expected invariants kept explicit. Complete PEC and whole-program NE certification remain separate blockers. **Execution stopped after the fourth approved selected transaction. No additional measurement is authorized by this report.**

Raw evidence: `pilot-001/raw-journal.jsonl`, `pilot-001/result.json`, `pilot-001/environment.json`, per-chain logs, `selected-research-observations.csv`, `aggregate-results.json`, `live-audit.json`, approval receipt and freeze integrity manifest. All prior conformance and failed-run evidence remains unchanged.
