# SCOPE V1.1 exploratory Swap receipt-gas experiment

**COMPLETE: all six approved selected actions observed and validated.** Four legitimate actions succeeded and two prescribed missing-input policies reverted with the expected structural error. No trial was retried, replaced, excluded or left N/A.

Research freeze: `c8756d258702482b65d30d94ebe8345308e663352d6c6cafe4faf0e21a719590`.
Accepted SCOPE V1.1 candidate: `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`.
Accepted setup correction: `7e4e2f220e32b668b9afbf67cb2b443b15b27ea5cbae311720f35fb8241ae3c5`.
Prior setup conformance seal: `f49a9e2dd6cec6eb17fda39acfed41a9f8e2158d2f80d431519b1d11ab5e4a4a`.

The earlier partial 222,366-gas V2 observation remains in its original immutable package. It was not overwritten or pooled. Slot 1 below independently measured the same value on a new owned chain under this new freeze. The Transfer primary endpoint remains separate; these are exploratory Swap contrasts selected from prior development cases.

## Reviewed activation and preflight

The activation diff was produced and inspected before applying it to a new successor file. It changes approval/freeze dispatch, exact signed-packet and six-action sequencing controls, fresh output paths, and reset/shutdown completion guards. The corrected setup/state functions and complete selected-action measurement block are byte-identical to the accepted frozen successor, as checked by regression tests. No production contract, V1.1 algorithm, fee configuration, economic input, policy scenario or timing boundary changed. Existing runner/freezes remain unchanged.

`activation-reviewed.patch` and `activation-review.json` record the review. `experiment-freeze-003/MANIFEST.json` contains source/configuration hashes, full six signed transaction packets, owner-signed intent/call/policy inputs, exact IDs/order, deployment plan, environment/toolchain identities and conformance linkage. Read-only snapshots and an explicit six-only approval are included. The fixed output directory is created exclusively, preventing another invocation from reusing this grant to silently start another run.

Preflight passed **551 Foundry tests with one optional recorder skipped**, **220 Node tests**, contract formatting and frontend lint/typecheck/build. Tests cover activation rejection, exact inputs, malformed ABI, witness ordering, repeated stricter financial constraints, fallback, differential/security regressions, fees, deadlines, resets, adapter integrity and bridge guards. All checks ran sequentially under a temporary 4 GiB memory cap / zero swap, with one Foundry worker and the frozen fuzz seed.

Compiler: Solidity 0.8.26+commit.8a97fa7a, optimizer 200, viaIR, Cancun. Foundry/Anvil 1.7.1 commit 4072e48705af9d93e3c0f6e29e93b5e9a40caed8; Node 22.22.2; viem 2.55.8. Tool binary hashes, compiler/artifact settings and pinned clean OpenZeppelin/forge-std commits match the accepted environment. The complete candidate and setup freeze/source identities passed verification before collection.

## Six planned slots — actual results

| Slot | Scenario / implementation | Outcome | Receipt gas | Submission ms | Receipt observation ms | Total processing ms |
|---:|---|---|---:|---:|---:|---:|
| 1 | swap-k2-early/V2 | Legitimate success | 222,366 | 8.363430 | 40.213587 | 462.309975 |
| 2 | swap-k2-early/V1.1 | Legitimate success | 221,195 | 7.921477 | 39.478771 | 387.223135 |
| 3 | swap-k8-late/V1.1 | Legitimate success | 292,883 | 8.555656 | 46.620076 | 523.720917 |
| 4 | swap-k8-late/V2 | Legitimate success | 300,276 | 8.620590 | 43.881596 | 378.222899 |
| 5 | reject-missing-input-k8/V2 | Expected InvalidPolicy revert | 80,878 | 8.161439 | 34.154413 | 397.602005 |
| 6 | reject-missing-input-k8/V1.1 | Expected InvalidPolicy revert | 77,806 | 8.167789 | 33.037232 | 436.821769 |

All six slots are VERIFIED, including paired pre/post protected-state comparison, transaction/receipt/runtime checks, reset acknowledgement and clean shutdown. Status-0 receipts in slots 5–6 are retained expected observations, not failed infrastructure trials. Exclusions, incomplete observations, unexpected failures and retries: **zero**.

## Paired actual receipt-gas comparisons

Saving = Original V2 receipt gas − SCOPE V1.1 receipt gas. Percentage denominator is the Original V2 receipt gas for that same scenario. Positive means lower gas.

| Matched scenario | Original V2 | SCOPE V1.1 | Saving gas | Saving % |
|---|---:|---:|---:|---:|
| swap-k2-early | 222,366 | 221,195 | +1,171 | +0.5266% |
| swap-k8-late | 300,276 | 292,883 | +7,393 | +2.4621% |
| reject-missing-input-k8 | 80,878 | 77,806 | +3,072 | +3.7983% |

V1.1 lowered receipt gas in each of these three selected contexts; no receipt-gas regression occurred in this run. The rejection row is not a benign completion endpoint. Do not pool the rows into a general average or claim universal superiority, statistical significance, or a 10% reduction. Each context has only one matched pair.

## Signed inputs, fees and local provenance

All selected transactions have byte-identical signed raw inputs within each pair: owner authorization signature, manifest, calls, policy, verifying account address, chain ID, caller, nonce, recipient, amount, fee fields and gas limit. Deterministic CREATE deployment uses the same addresses across isolated chains. Owner/agent identity and authorization configuration passed checks; differing account/validator runtime hashes were explicitly bound to the correct implementation. No authorization binding was silently changed to accommodate different addresses.

Every selected transaction is type 2, chain ID 31337, agent EOA nonce 0, value zero, gas limit 8,000,000, empty access list, maxFeePerGas = maxPriorityFeePerGas = **2 gwei**. Actual base fee is zero and effective price is **2 gwei**. Signed bytes are in the freeze and each observation; mined transaction fields and effective fees were independently revalidated from raw RPC records.

| Slot | Transaction hash | Local owned PID | Paid fee, test ETH |
|---:|---|---:|---:|
| 1 | `0x9b9494a73e5129bb0c534dcc76c6d425b8084d6434047ff94717a11973e839e3` | 11417 | 0.000444732 |
| 2 | `0x9b9494a73e5129bb0c534dcc76c6d425b8084d6434047ff94717a11973e839e3` | 11439 | 0.000442390 |
| 3 | `0xb90c3e3c9b078226c0b507770e2e8cd4fee9f17cec3fe7fd481ee2def1c47397` | 11460 | 0.000585766 |
| 4 | `0xb90c3e3c9b078226c0b507770e2e8cd4fee9f17cec3fe7fd481ee2def1c47397` | 11482 | 0.000600552 |
| 5 | `0x67b27a01e0dbab84c739cfe74aea494f8c3123c78508e29eb97cf33db0560c46` | 11507 | 0.000161756 |
| 6 | `0x67b27a01e0dbab84c739cfe74aea494f8c3123c78508e29eb97cf33db0560c46` | 11590 | 0.000155612 |

Only three unique selected transaction hashes occur because identical signed packets are intentionally executed on two separate chains per pair. Six distinct owned process/endpoint instances, implementation-specific runtime maps, receipts and block/state identities identify the six actual observations. Repeated hashes across disposable chains are not rebroadcasts within a trial.

Six fresh processes were used sequentially, each listener verified at 127.0.0.1 with its owned PID. Chain ID 31337, Cancun, genesis timestamp 1700000000, 30M block gas limit and no fork were verified. Assets and accounts are disposable mocks/test roles only. Each selected block is block 8 at timestamp 1700000100; each fixture uses seven deterministic setup transactions at blocks 1–7, followed by native-balance normalization. All 42 setup receipts succeeded and are recorded separately from selected gas and latency. Total broadcasts were 48: 42 setup + 6 selected.

Actual runtime hashes for every account, validator, mock asset and router matched the frozen predictions before/after selected execution and after reset. Full maps, block identities, signed packets, compiler identity, endpoint/PID/listener and launch arguments are preserved in the freeze, preflight and per-action observation records.

## Economic and observable-security equivalence

Protected pre-state projections matched within every pair, with identical policy configurations and economic inputs. Full state-root equivalence is not claimed: contract code, block history and gas-payer fee balances can differ.

- Slots 1–4: account input fell from 1,000,000,000,000 to 999,900,000,000 raw mock units; router input rose to 100,000,000; recipient output and output supply rose to exactly 2,000,000,000,000,000,000. Final allowance was zero; other monitored balances/allowances retained their required values.
- Legitimate intent nonce 11001 or 11002 became used as prescribed, other declared intent nonces remained unused, and the agent EOA nonce advanced 0 → 1. All agents remained registered, unquarantined and at zero strikes; no violation record was added. The expected account success event accompanied independently verified state effects.
- Slots 5–6: actual transaction-bound post-timing call traces both returned **0xd06b96b1 (InvalidPolicy)**. Policy shape rejection occurred before owner recovery and intent-nonce consumption. Token balances/supplies, all monitored allowances, declared storage, evidence and strikes remained unchanged. Agent EOA nonce still advanced 0 → 1 and the transaction fee was paid.
- The structural rejection is not an authenticated postcondition violation and did not exercise isolated-call rollback, evidence retention under attack or quarantine transitions. It provides no attack-containment/ARR or rollback-correctness population estimate. No security claim is inferred from the rejection flag alone.
- Post-state projections were equal between arms for every pair after excluding intentionally different block metadata and native fee balances. Each native gas-payer balance change was separately checked against its actual receipt fee.
- Each snapshot reset returned true and restored the complete declared pre-state, including protected balances/allowances, replay and EOA nonces, runtime maps and block state. All six processes exited cleanly with code 0. No dirty fixture was reused.

Broader authorization, replay, target failure, financial postconditions, rollback/evidence/quarantine security gates remain covered by the preserved contract/differential regressions; those additional live cohorts were not executed under this six-action approval.

## Latency method and limitations

Submission = broadcast_start → broadcast_response. Receipt observation = acknowledgement → receipt_observed. Total processing = preparation_start → post_state_validation_end; it includes preparation/signing, guards, fee validation and many state-verification RPCs. Signing and all individual phase timestamps are retained in the raw timeline.

The unchanged direct observer used 25 ms response-to-next-query deadlines, a 10-second acknowledgement-anchored observation deadline, RPC budgets ≤1,000 ms and at most 32 bounded wakeups per wait. Each selected action returned one initially null receipt and one observed receipt: **12 selected queries, six waits**, no RPC error or timeout. The minimum observed response-to-next-query spacing was **25.159270 ms**; every gap met the 25 ms rule. Two preflight read-only `eth_call` simulations intentionally returned the expected InvalidPolicy error before slots 5–6; both raw error responses are retained and classified in `RPC-CLASSIFICATION.json`. They are not transaction failures, transport errors or retries. The audit’s zero-RPC-error field refers to unexpected setup/selected-observer failures. Four of the 42 setup receipts also initially returned null; the setup observer confirmed the same hashes without resubmission (46 setup queries total).

All timed RPC/child-output records were buffered. Journal sinks reject writes while the selected timeline is attached; each retained persistence record confirms flush after timing ended. The two structural-revert diagnostic traces were captured after all selected timing ended. Setup has its own diagnostic timelines and is excluded from selected measurements.

Retain the unfavorable latency observations: V1.1 total processing was **523.720917 vs 378.222899 ms** for the late-eight success case and **436.821769 vs 397.602005 ms** for the missing-input rejection. For the two-constraint case it was 387.223135 vs 462.309975 ms. These are one-shot end-to-end observations with substantial post-state RPC/scheduling/JIT/host effects; they do not isolate algorithm execution time or establish a latency improvement/regression. No precise mining latency is inferred from RPC receipt visibility.

## Comparison with preserved Foundry development diagnostics

Historical figures below are external account-call gas under the development harness, not transaction receipts, whole-test gas or complete PEC. They are shown alongside new measurements without pooling them.

| Case | Arm | Historical account-call gas | Actual receipt gas | Receipt − call gas |
|---|---|---:|---:|---:|
| swap-k2-early | V2 | 198,482 | 222,366 | +23,884 |
| swap-k2-early | V1.1 | 197,311 | 221,195 | +23,884 |
| swap-k8-late | V2 | 267,232 | 300,276 | +33,044 |
| swap-k8-late | V1.1 | 259,839 | 292,883 | +33,044 |
| reject-missing-input-k8 | V2 | 35,146 | 80,878 | +45,732 |
| reject-missing-input-k8 | V1.1 | 32,074 | 77,806 | +45,732 |

Absolute paired savings coincide with the corresponding development-call deltas: 1,171; 7,393; 3,072 gas. Percentages differ because receipt gas has a different, larger denominator: Foundry account-call savings were about 0.5900%, 2.7665% and 8.7407%, respectively, compared with 0.5266%, 2.4621% and 3.7983% for these receipts. This empirical agreement does not certify policy-only attribution.

Known Cancun intrinsic transaction charges from the actual signed calldata are 36,584; 43,244; 43,232 gas for the three contexts (empty access lists). Adding those to historical call gas does not reproduce receipt gas: residuals are −12,700; −10,200; +2,500 gas, respectively, in each arm. Transaction warmth, call-envelope and refund accounting, and differing historical fixture contexts have not been independently reconciled. Do not assign these residuals to policy evaluation or label them as measured refunds.

## Preserved evidence, missing measurements and next work

Primary evidence: `run-001/RESULTS.json`, six per-slot `*-observation.json`, `*-preflight.json`, `*-reset.json`, raw RPC journals/process logs, `ANALYSIS.json` and `INDEPENDENT-AUDIT.json`. The independent audit replayed fee/signed-input, timing, outcome, reset/runtime and lifecycle validators from saved raw observations; it made no RPC calls. Each of the six planned slots is represented; no data were dropped.

All **2,251 pre-existing protected files** and Git refs remain unchanged. Original V2, accepted V1/V1.1, previous freezes, frozen pilot/datasets, the Transfer endpoint and the old partial research run were preserved. No V1.2, dependency upgrade, corpus expansion, commit, push or merge occurred. The harmless retained Node module-type warning required no configuration change and was not an execution failure.

**Complete policy-only PEC, whole-program NE and precise mining latency remain N/A.** Whole-transaction gas/fees must not replace PEC; receipt/poll/helper counts must not replace primary NE. No new ARR/LCR/RC population certification is supported by these selected cases.

The results justify proposing a separately approved repeated experiment, not manuscript-level general conclusions. Before more collection: predeclare context/sample selection, pair-preserving analysis and denominator/exclusion rules; counterbalance order, verify fresh resets and repeatability; control/document host conditions for latency; and reconcile gas-boundary/refund effects before any attribution certification. Mere repeats of these hand-picked contexts do not establish generality over distinct workloads.

Keep the paper’s frozen Transfer primary endpoint separate. A future ≥10% benign-gas claim must meet its predefined paired total-transaction-gas endpoint and one-sided 95% confidence-bound procedure with the required distinct controlled contexts and unchanged security gates. This exploratory Swap run demonstrates neither that target nor statistical significance. Additional live security cohorts and compiler-backed PEC/whole-program NE calibration require their own approvals; no follow-on measurements are performed here.

Stopped after the six approved selected actions and offline reporting. Awaiting further approval.
