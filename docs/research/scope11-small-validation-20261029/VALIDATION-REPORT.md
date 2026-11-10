# Blocks 1 and 11: six-pair /12-action validation report

**COMPLETE: all 12 planned dispositions verified, no N/A/failure slot.** Eight legitimate successes and four expected structural rejections. Exactly 84 setup transactions plus 12 selected transactions; zero resubmissions, retries or omissions. No remaining study pairs, extra security cohort or corpus was executed.

Execution freeze: `fc19631a3ef342d46c9634c2c08f54f338d551d0df57e846b0b65164a8fc5658`.
Candidate: `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`; setup correction: `7e4e2f220e32b668b9afbf67cb2b443b15b27ea5cbae311720f35fb8241ae3c5`.
Reviewed protocol seal: `0627ad44b254d18bda0da9c32e2e01f99635beb7dddb836ad13389cad1a787ff`.

## Gates, activation and test outcome

Branch research/scope. Exact reviewed source slots **1–6 and 61–66** were copied into validation-prefixed IDs, preserving blocks 1 and 11, scenario inputs and orders. These are study/time-block identifiers; each actual selected transaction still mines at the frozen **EVM block 8**. Each context has one AB and one BA pair (A=V2/B=V1.1). Scenario positions remain incomplete/imbalanced: k2 positions 2/1, k8 positions 3/2, rejection positions 1/3. This is not a balanced factorial design.

A new mode-specific gate restricts selection to 12 actions and 84 setup transactions, rejects main-study/other-block/old grants and mismatched packets, and advances only after one selected action plus verified reset/shutdown. Pre-setup pair/trial records and pre-timing selected-enrolment records preserve IDs/expected hashes. Exclusive output creation prevents a process restart from silently reusing the grant; no auto-resume/retry exists. Records were written before timing, but power-loss/fsync durability and a full crash-recovery system were not independently certified by this batch.

Setup/state functions and selected timing body were compared byte-for-byte to the accepted six-action runner; no production, V2/V1.1 algorithm, selected fee/input, timing or outcome guard changed. New paths/metadata/selection/enrolment surround the unchanged execution path. Review diff and source snapshots are preserved.

Preflight: **551 Foundry tests passed /one optional recorder skipped; 227 Node tests passed**; format/lint/typecheck/build passed. All were sequential under 4 GiB/no-swap with one Foundry worker. An initial negative-test fixture set fee cap below tip and viem rejected signing before the approval guard; it was corrected to a valid but unapproved cap. Initial/corrected logs are retained; no guard was bypassed and no live execution began until all checks passed.

Full candidate/correction/review/journal source identities and immutable evidence passed verification. Tools/dependencies/ABI/build/runtime hashes matched accepted pins: Solidity 0.8.26+commit.8a97fa7a, optimizer 200/viaIR/Cancun; Foundry/Anvil 1.7.1 commit 4072e48705af9d93e3c0f6e29e93b5e9a40caed8; Node 22.22.2, viem 2.55.8. The freeze captures actual OS/kernel/CPU/memory/load/governor availability and declared limits. It is a point-in-time host record, not a continuous load/thermal history or a retrospective match to earlier latency sessions.

## All 12 trial dispositions and local timings

| Slot | Study block | Scenario | Arm | Disposition | Receipt gas | Submission ms | Receipt observation ms | Total processing ms |
|---:|---:|---|---|---|---:|---:|---:|---:|
| 1 | 1 | reject-missing-input-k8 | V2 | Expected InvalidPolicy revert | 80,878 | 11.771350 | 35.408848 | 556.567118 |
| 2 | 1 | reject-missing-input-k8 | V1.1 | Expected InvalidPolicy revert | 77,806 | 14.123688 | 34.229309 | 671.147040 |
| 3 | 1 | swap-k2-early | V2 | Success | 222,366 | 10.068537 | 41.861579 | 510.742349 |
| 4 | 1 | swap-k2-early | V1.1 | Success | 221,195 | 12.104971 | 42.647756 | 546.697505 |
| 5 | 1 | swap-k8-late | V1.1 | Success | 292,883 | 22.208856 | 82.078077 | 616.276847 |
| 6 | 1 | swap-k8-late | V2 | Success | 300,276 | 11.413898 | 49.096965 | 502.542600 |
| 7 | 11 | swap-k2-early | V1.1 | Success | 221,195 | 10.733260 | 39.394977 | 516.786437 |
| 8 | 11 | swap-k2-early | V2 | Success | 222,366 | 12.397477 | 40.933065 | 462.199104 |
| 9 | 11 | swap-k8-late | V2 | Success | 300,276 | 12.603429 | 53.447960 | 526.041911 |
| 10 | 11 | swap-k8-late | V1.1 | Success | 292,883 | 10.401975 | 50.597598 | 501.234560 |
| 11 | 11 | reject-missing-input-k8 | V1.1 | Expected InvalidPolicy revert | 77,806 | 15.661136 | 34.077038 | 458.661663 |
| 12 | 11 | reject-missing-input-k8 | V2 | Expected InvalidPolicy revert | 80,878 | 14.484636 | 34.764529 | 504.333652 |

Every slot retained its actual receipt, signed input/mined fee fields, full phase/poll observations, protected pre/post state and reset/lifecycle evidence. All observations, including slower V1.1 cases, are included. No failure was replaced or assigned zero.

## Six paired gas comparisons

Positive saving = V2−V1.1; percentage denominator is that pair’s V2 receipt gas.

| Study block | Scenario | Order | V2 receipt gas | V1.1 receipt gas | Saving gas | Saving % |
|---:|---|---|---:|---:|---:|---:|
| 1 | reject-missing-input-k8 | AB | 80,878 | 77,806 | +3,072 | +3.7983% |
| 1 | swap-k2-early | AB | 222,366 | 221,195 | +1,171 | +0.5266% |
| 1 | swap-k8-late | BA | 300,276 | 292,883 | +7,393 | +2.4621% |
| 11 | swap-k2-early | BA | 222,366 | 221,195 | +1,171 | +0.5266% |
| 11 | swap-k8-late | AB | 300,276 | 292,883 | +7,393 | +2.4621% |
| 11 | reject-missing-input-k8 | BA | 80,878 | 77,806 | +3,072 | +3.7983% |

Legitimate results: k2 **222,366→221,195 (−1,171 /0.5266%)** and k8 **300,276→292,883 (−7,393 /2.4621%)** in both orientations. Separate rejection: **80,878→77,806 (−3,072 /3.7983%)**. No receipt-gas regression occurred in this batch. Gas values were identical across the two fresh repetitions of each implementation/context, and consistent with earlier exploratory values; earlier observations remain separate and were not pooled. Three contexts/two pairs each do not create six independent workloads or establish general/statistical superiority.

## Latency regressions and observer telemetry

Submission = broadcast_start→ack; receipt observation = ack→receipt_observed; total = preparation_start→post_state_validation_end, including signing, guards, fees and many state reads. All original boundaries remain intact, writes were buffered outside selected timing, and four rejection traces were post-timing. Setup timelines are separate diagnostics.

| Study block | Scenario | V1.1 minus V2 total ms | Observation |
|---:|---|---:|---|
| 1 | reject-missing-input-k8 | +114.579922 | V1.1 slower |
| 1 | swap-k2-early | +35.955156 | V1.1 slower |
| 1 | swap-k8-late | +113.734247 | V1.1 slower |
| 11 | swap-k2-early | +54.587333 | V1.1 slower |
| 11 | swap-k8-late | -24.807351 | V1.1 faster |
| 11 | reject-missing-input-k8 | -45.671989 | V1.1 faster |

V1.1 total time was higher in **four of six pairs**. These are observed local regressions, not suppressed outliers; they do not isolate algorithm execution time or establish a causal general slowdown. No confidence interval/p-value is reported. Host/RPC/scheduler/JIT/GC and order effects remain; setup validation is not a powered latency experiment.

Selected observer: **25 receipt queries, 13 initially-null responses, 13 waits**, minimum response-to-next-query gap **25.272151 ms**; no timeout or RPC transport failure. Slot 5 (k8/V1.1) required three queries/two nulls and had 82.078077 ms receipt observation, retained as measured. The final present-receipt RPC lasted about 26.418 ms; the method does not establish whether mining, visibility or scheduling caused the elapsed difference. Deadlines stayed acknowledgement-anchored at 10 s, query budgets ≤1 s and waits ≤32 wakeups. Setup observer confirmed 84 transactions in 94 queries (10 nulls) without resubmission.

Four read-only preflight eth_call simulations intentionally returned InvalidPolicy before their corresponding actual structural reverts. These raw error responses are recorded separately; no unexpected RPC error occurred. Precise mining latency remains N/A.

## Protected-state and observable-outcome comparisons

All six pairs passed byte-identical applicable signed packets, same policy/calldata/owner signature, same deterministic actor/account/mock/router addresses, fixed chain/fee/block configuration and equivalent protected initial state. Each arm has the correct implementation-specific account/validator runtime hashes; all mock/router hashes match. Full raw maps and immutable/compiler binding provenance are retained.

All selected transactions: type 2, chain ID 31337, agent nonce 0, gas limit 8M, value 0, empty access list, both fee caps 2 gwei, actual base fee 0/effective price 2 gwei. No eth_gasPrice recommendation substitutes for signed fields. Twelve fresh owned processes were bound to 127.0.0.1, with no public fork or real asset. Exactly seven owner setup transactions ran per chain; no setup expansion occurred.

- Eight legitimate successes: account input 1,000,000,000,000→999,900,000,000; router input 0→100,000,000; intended recipient output/supply 0→2,000,000,000,000,000,000. All monitored allowances and other protected balances retained prescribed values, with final account/router allowance 0.
- Legitimate intent nonce 11001 or 11002 was consumed; other declared intent nonces stayed unused. Agent EOA nonce advanced 0→1; owner nonce stayed 7; account CREATE nonce stayed 2. All agents remained registered/unquarantined/zero strikes.
- Four structural reverts: actual transaction-bound traces returned 0xd06b96b1. Input membership shape failure occurred before owner recovery/intent nonce use. Token balances/supplies, allowances, declared storage, intent nonces, evidence and strikes remained unchanged. EOA nonce/fee still advanced normally.
- Protected pre/post projections matched within each pair after explicitly excluding block metadata and native fee differences; those native fees were independently checked against actual gas×effective price. No unknown protected field was silently excluded.
- Every snapshot reset restored the complete declared pre-state/runtime map; all 12 owned processes exited code 0. No dirty reset or chain reuse.

This batch does not add authentication-attack, postcondition-rollback, retained-violation or quarantine-transition live cohorts. No actual unsafe inner effects were expected. Structural rejection is not RC evidence or a population ARR measurement. Existing differential/contract regressions remain evidence of bounded tested security behavior, not a new universal security certificate.

## Provenance and protocol conformance

Execution freeze contains the exact 12 slot/packet/order bindings and host/tool metadata. `trial-results.csv`, `paired-results.csv`, `paired-latency-arithmetic.csv`, `ANALYSIS.json`, `INDEPENDENT-AUDIT.json`, per-pair/per-slot enrolment files and run-001 raw journals/receipts/states/timelines are retained. Six pair IDs and 12 validation IDs are unique; transaction hashes recur because byte-identical packets intentionally run on separate fresh chains. Pair/hash equality alone is not record identity.

The independent offline audit replayed signed/fee, receipt/timing, protected-outcome, code/reset and lifecycle validators from saved observations; it opened no RPC transport. Exact count: **96 broadcasts (84 setup +12 selected)**, zero extra security actions, remaining 84 planned pairs untouched. No evidence or history was modified or replaced.

## Remaining blockers before a complete repeated study

1. Separate approval and a new narrowly scoped main-study freeze/driver. This implementation authorizes only the selected 12 validation IDs, not the remaining 84 pairs or full 90. Do not broaden it by looping an old grant.
2. Accounting decision: the accepted reviewed validation plan assigns **zero main-experiment credit**. Accordingly these are diagnostics, not silently added to an eventual main dataset. Before claiming a completed 90-pair study from “remaining 84 + these six”, explicitly approve/prospectively resolve that accounting amendment; otherwise retain the earlier reviewed separation.
3. Validate main-run enrolment/budget/crash/failure-persistence behavior at its intended scope. The successful normal run and exclusive-output lock do not certify power-loss durability or arbitrary resume behavior.
4. Complete host/load/timing reproducibility documentation and retain descriptive-only inference: fixed contexts/repeats are not independent workload samples, and scenario-position balance remains limited.
5. Additional matched live security manifests/adapters and observation of provisional writes/evidence/quarantine are still unsupported/N/A. They require separate approval; this batch cannot stand in for them.
6. Independently certify policy-only PEC and whole-program NE if the paper requires those results; keep them N/A now. Precise mining latency is also N/A.
7. Resolve SIVA/OBER/EBAQ authoritative naming/specification and literature/novelty positioning. See separate ALGORITHM-MAPPING.md; no labels were invented as formal definitions.

The deployment/timing/selection methods worked for these six validation pairs. This supports the next approval decision, not automatic 90-pair readiness, statistical significance or general gas/security claims. No V1.2, source-security modification, corpus execution, push or merge occurred. Stopped after validation and offline reporting.
