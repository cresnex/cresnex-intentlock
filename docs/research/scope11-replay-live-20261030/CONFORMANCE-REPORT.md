# Limited real-Anvil replay conformance — completed

**PASS: four selected diagnostics and 14 setup transactions, exactly as approved.** Execution used the unchanged freeze `4e79d109186294e027ee992bfb99d1baf9ad89822fc5379d0281a7f2bc2285cd`, on research/scope. No successor freeze was needed: activation used only a separate exact-scope grant; no frozen implementation/configuration file changed.

Order was V1.1 first, then Original V2; each had its own disposable loopback-only Anvil process. Both performed legitimate-first then the same signed intent with the next EOA nonce. There were no failed diagnostics, retries, resubmissions, exclusions, RPC errors or extra cohorts. The status-0 replay receipts are expected successful conformance outcomes.

## Actual selected transaction diagnostics

| Arm / action | Receipt | Whole-transaction gas | Submission ms | Receipt-observation ms | Total processing ms |
|---|---|---:|---:|---:|---:|
| V1.1 / legitimate | success | 292883 | 4.457 | 36.064 | 519.097 |
| V1.1 / replay rejected | reverted | 58466 | 4.635 | 0.732 | 418.802 |
| V2 / legitimate | success | 300276 | 4.417 | 37.669 | 354.982 |
| V2 / replay rejected | reverted | 58466 | 4.017 | 0.689 | 323.066 |

These are **integration diagnostics**, not certified policy-only PEC or repeated research estimates. The legitimate Swap used 7,393 less receipt gas with V1.1 (2.4621% of V2); replay rejection used identical gas. One observation per arm/action does not establish general superiority, significance or a manuscript performance endpoint.

Both submitted type-2 transactions used gas limit 8M, maxFeePerGas=maxPriorityFeePerGas=2 gwei, zero value and empty access list. Actual base fee was zero and effective price 2 gwei. Actual test-ETH fees: V1.1 legitimate 0.000585766, V2 legitimate 0.000600552, each replay 0.000116932. These charges were independently reconciled with the submitting agent’s native balance; they are not token losses or rolled-back effects.

| Action | Signed transaction hash (same exact bytes on each isolated chain) |
|---|---|
| Legitimate | `0xc6e37571068a8fa6c76370c66b777053677d5e0adcb085386b48c3eb791c34ea` |
| Replay | `0x4fc5db19e1e658f71820098b54decea5632df0f2448315035c8621dab7d82931` |

Identical hashes across implementations are intentional: accounts have the same deterministic address, chain ID, nonce, inputs and signing keys on separate chains. Evidence is indexed by arm, process, endpoint and receipt block; cross-chain hash equality is not a duplicate submission or one observation counted twice.

## Actual protected-state and nonce verification

For each arm, EOA nonce advanced 0→1→2. Signed intent nonce 42001 changed unused→used on the first successful transaction and remained used during replay. Replay reverted with exact NonceAlreadyUsed selector `0x1fb09b80`; it did not enter the isolated mutation frame or emit successful/violation events. The included replay still consumed the EOA nonce and gas fee as expected.

The first Swap moved 100,000,000 raw input units from account to router: account input 1,000,000,000,000→999,900,000,000 and router input 0→100,000,000. It minted exactly 2,000,000,000,000,000,000 output units to the intended recipient. Final input→router allowance was zero. Replay left all protected token balances, supplies, allowances and monitored storage unchanged. No extra intent nonce, evidence record, strike, quarantine or authorization state changed. Agent remained registered, strikes 0, quarantine false and stored evidence empty.

Every monitored non-agent native balance stayed unchanged, including recipient native balance 10^22 wei (10,000 disposable test ETH). Token receipt and native transaction fees were checked separately. Raw compiler-layout storage and getter projections agreed; exact-input, owner EIP-712 signature, ordered calls, policy commitments, runtime hashes and chain bindings passed for both implementations.

## Observation method and limitations

Timing uses the frozen monotonic boundaries: submission is broadcast start→acknowledgement; receipt observation is acknowledgement→first observed receipt; total processing is preparation start→post-state validation end, including signing, fee checks and extensive readbacks. Tracing and journal persistence occur after the measured interval. No file writes were admitted inside timing.

Both legitimate receipts were initially absent and appeared on the second query. Subsequent query gaps were 25.641 ms (V1.1) and 25.364 ms (V2), satisfying the prior-response-plus-25-ms rule. Actual deadline waits were 25.629 ms and 25.351 ms, one wakeup each. The receipt-present RPCs took about 9.777 ms and 11.825 ms respectively. Replay receipts were visible on the first query. No scheduler fault, RPC failure, timeout-budget extension or wakeup-limit breach occurred.

Total processing was higher for V1.1 in both action slots. Post-state verification alone was approximately 412.685/354.882 ms for V1.1 versus 251.645/261.280 ms for V2. These RPC/readback-heavy diagnostics have fixed V1.1-first ordering and no repetitions; they cannot isolate algorithm execution latency or justify a latency-improvement claim. Receipt visibility is not precise mining time.

## Setup, isolation and cleanup

All 14 setup receipts confirmed successfully with their original transaction hashes and validated deployment addresses/runtime hashes. V2’s first deployment receipt was initially null and confirmed on its second query using the corrected bounded observer; that deployment was submitted only once. Every other setup receipt was observed on its first query. Setup gas/timing is recorded separately in setup-diagnostics.csv and the raw results.

Exactly two owned Anvil chains ran on 127.0.0.1, chain ID 31337/Cancun, genesis timestamp 1700000000, base fee zero and gas limit 30M. No public fork/network or real assets were used. Recorded PIDs 38945 and 38969 and listener ownership matched their respective endpoints. Both complete sequences were restored to their exact initial fixture, then genesis; latest/pending nonce, balances, code and block checks passed. Both processes/listeners were absent at shutdown and the independent saved-evidence audit confirmed both PIDs remained absent.

## Validation, preservation and remaining blockers

Fresh preflight: all 20 driver tests passed. Candidate, accepted adapter and driver package integrity checks passed; compiler settings, executable hashes, pinned dependency commits and clean submodules matched. Previously accepted broader contract/Node/Python regressions remain preserved; they were not represented as newly rerun contract tests in this execution task. Independent audit bound actual signed packets, receipts, traces and raw storage reads to per-arm RPC records. All 2,964 preexisting monitored files and Git refs remained unchanged; no push or merge occurred.

A post-run read-only audit initially used an overly broad substring test that mistook --hardfork for a public --fork option. Only the new auditor was corrected, and saved evidence was rechecked successfully. The original auditor and failed audit log remain preserved. No driver, freeze, research observation, transaction or chain was rerun or modified.

Replay conformance is now demonstrated only for this exact deterministic legitimate/replay cohort. Authentication-failure, overspend/wrong-recipient, postcondition rollback, evidence persistence, strike progression and quarantine cohorts have not been run here. They require separately scoped drivers/grants, exact expected transitions and real provisional-write/restoration/record readbacks. The older full-cohort adapter’s zero-native-recipient assumption still needs a separately reviewed successor correction before live activation; this replay successor used the preserved real-Anvil funding map without changing accepted code.

Complete PEC, whole-program NE and precise mining latency remain N/A. No ARR/LCR/RC population certification, additional security execution, repeated comparison or full corpus is authorized or implied. This grant has been consumed by run-001. Stop and obtain separate approval for any next execution.

## Evidence index

- `four-diagnostic-results.csv`: receipt gas, fees, latency and nonce dispositions.
- `setup-diagnostics.csv`: all 14 setup hashes, receipts and observation attempts.
- `RUNTIME-EVIDENCE.json` / `POLLING-TELEMETRY.json`: expected/actual hashes, resets and deadline telemetry.
- `INDEPENDENT-AUDIT.json` / `FINAL-VALIDATION.json`: independent result/provenance and preservation checks.
- `../scope11-replay-conformance-runs/run-001/RESULTS.json` and `raw-journal.jsonl`: original actual observations and full request/response provenance.
- `APPROVAL.json` / `ACTIVATION-REVIEW.json`: separate grant and no-source-change gate review.
