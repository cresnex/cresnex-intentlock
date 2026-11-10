# Reviewed 90-pair repeatability protocol — prospective v2

**OFFLINE REVIEW / NOT AUTHORIZED FOR EXECUTION.** This is a new review addendum; it does not edit or activate the accepted sealed protocol, algorithm, collector or previous experiment. No transactions, signing or Anvil startup occurred. A=Original V2, B=frozen SCOPE V1.1.

## 1. Exact reviewed plan

Source: `docs/research/scope11-journal-package-20261029/repeated-plan.json`, SHA-256 `e12449768218a89646dccda48c0cc7789d6d85f5a999b78cfd3509b490639d8e`. Preserve its seed and all 180 ordered rows. There are 30 time blocks ×3 scenario pairs: **90 pairs / 180 selected actions / 1,260 setup transactions / 180 fresh chains**. Total planned broadcasts: 1,440. No warmups and no retries. These are **three distinct fixed contexts**, not 90 independent workloads or 180 independent samples.

| Exact context | Cohort | n assets / witnesses | Expected outcome | Pairs | AB | BA |
|---|---|---|---|---:|---:|---:|
| scope11/swap-k2-early | Legitimate | 2; input 0, output/recipient 1 | Prescribed Swap succeeds | 30 | 15 | 15 |
| scope11/swap-k8-late | Legitimate | 8; six filler entries, input 6, output/recipient 7 | Same economic Swap succeeds | 30 | 15 | 15 |
| scope11/reject-missing-input-k8 | Structural rejection | 8; position 6 has filler instead of input, output 7 | InvalidPolicy before signature recovery and intent-nonce use | 30 | 15 | 15 |

Every context retains 100,000,000 raw input and 2,000,000,000,000,000,000 raw output in the frozen requested calls. Shape-invalid rejection must not execute these effects. Do not substitute new policy conditions, inputs or cohorts.

The deterministic hash-constrained seed `scope11-repeatability-design-v1-2026-10-29` was selected prospectively for the proposed repetitions after exploratory measurements. It is not a confirmatory holdout or a sampled workload distribution. Pair arms are adjacent; the original seeded scenario ordering is retained.

### Balance finding

A-first/B-first is exactly balanced per scenario. **Scenario position is not exactly balanced**:

| Context | Position 1 | Position 2 | Position 3 |
|---|---:|---:|---:|
| k2 early | 9 | 12 | 9 |
| k8 late | 11 | 12 | 7 |
| missing input | 10 | 6 | 14 |

Do not describe the schedule as a fully balanced factorial/Latin-square design. Retain order/position/block diagnostics. Exact position counterbalancing would require a prospectively approved replacement schedule, not silent reseeding after seeing data. The present schedule is suitable for descriptive fixed-context repeatability with that limitation; it is insufficient on its own for a causal latency/significance claim.

## 2. Primary and secondary outcomes fixed before execution

**This repeatability study’s primary outcome family** is the two separate legitimate-context whole-transaction gas comparisons: per-pair saving `D_cr=G_A,cr−G_B,cr` and scenario reduction `R_c=1−sum_r G_B,cr/sum_r G_A,cr`. Report exact gas repeatability (min/max/distinct values) for each arm/context. Neither a minimum improvement nor significance is an acceptance requirement; negative or zero savings must be retained. These co-primary descriptive outcomes do not replace the paper’s existing Transfer primary endpoint or become a pooled benign-gas average.

Secondary outcomes, always separate:

1. Structural-rejection receipt gas and equivalent rejection/no-surviving-effects behavior.
2. Submission, receipt-observation and total-processing latency for each context/arm, with paired differences.
3. Setup/observation/reset reliability: planned/enrolled/submitted/resolved counts, original hashes, failures and deadline/wakeup diagnostics.
4. Matching economic/observable-security results and relevant protected-state invariants, which are hard gates rather than optional performance trade-offs.

Complete policy-only PEC, whole-program NE and precise mining latency remain **N/A**. Transaction gas/fees, stage/helper/predicate diagnostic counts and polling attempts cannot replace them. PO_inter requires explicit whole-policy condition sets; asset count and within-policy overlap are not its substitutes.

## 3. Comparability and isolation

Bind original research freeze `c8756d258702482b65d30d94ebe8345308e663352d6c6cafe4faf0e21a719590`, candidate `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`, setup correction `7e4e2f220e32b668b9afbf67cb2b443b15b27ea5cbae311720f35fb8241ae3c5` and actual setup-conformance evidence. Freeze prospective orchestration/analysis/environment identities before collecting anything.

Each selected action gets a fresh owned loopback chain and exactly the seven deterministic setup transactions. Verify code hashes, owner/agent/pause/quarantine, all relevant balances/supplies/allowances, EOA/account CREATE nonces and unused intent nonce. Same context receives byte-identical signed inputs in both arms; deterministic same-address deployment preserves EIP-712/domain bindings while runtime hashes intentionally differ. Do not compare by transaction hash alone: the same signed packet/hash recurs across chains and repetitions. Unique prospective trial/pair IDs plus chain-instance provenance identify observations.

Receipt block 8, fixed timestamp 1700000100, chain 31337/Cancun, zero base fee, 30M block gas limit, type 2, both fee caps 2 gwei, 8M gas limit and empty access list stay unchanged. Observe original hashes only using the corrected setup observer and unchanged selected observer. No fork/public assets. Retain raw/native fee-balance differences, but exclude only declared fee/metadata fields from semantic state equality; do not omit protected token, storage, allowance or nonce differences.

Keep the verified receipt observer: immediate first query, then not-before previous response+25 ms, acknowledgement-anchored 10-second observation deadline, per-RPC ≤1 second, at most 32 wakeups per wait. Separate setup diagnostics from selected timings, buffer output writes until timing ends and capture any approved traces afterward. Keep all three measured boundaries unchanged, including guard/verification overhead included by definition.

Snapshot before selected execution; verify prescribed outcomes; revert and verify complete declared pre-state, nonces and runtime map. Close and confirm clean process exit before the next action. Partial reset, missing evidence or incorrect runtime makes the observation incomplete and stops subsequent selected actions.

## 4. Deterministic versus variable observations

With identical code/build, signed inputs, relevant EVM pre-state and declared EVM inputs, gas consumption and semantic effects should be deterministic for these mocks. Receipt gas, prescribed token effects and classifications are repeatability targets. A fresh process is a repeat, not a new policy/workload draw. Unexpected gas variation requires evidence-level investigation, not selective averaging or replacement.

RPC/scheduler/GC/JIT/load-driven timing, poll count and receipt visibility can vary. Fixed effective fees make paid fee proportional to receipt gas in this controlled setup, not to mainnet prices. Process IDs/ports and block/code-history identities are provenance or implementation controls, not independent samples or algorithm improvements. See `STATISTICAL-PLAN.md` for reporting and uncertainty restrictions.

## 5. Denominators, completeness and stops

Record pair enrolment before its first setup broadcast. Record selected-attempt enrolment before its sole broadcast attempt; retain expected hash on uncertain acknowledgement. Report all 90 planned pairs and 180 planned selected slots, with enrolled, not-started, submitted, observed, verified, incomplete and failed counts separately. A setup failure leaves an enrolled incomplete pair and a reason; it does not disappear.

There are 60 planned legitimate pairs /120 legitimate selected actions and 30 rejection pairs /60 rejection selected actions. Never include rejection slots in LCR or benign-gas denominators. None of these three performance contexts exercises rollback, so RC is N/A; they are not an authenticated attack population for ARR. N/A/inapplicable cases are excluded from the applicable denominator, but an applicable unresolved attempt stays enrolled. Empty applicable denominators are N/A. Do not count the earlier partial run, accepted six-action pilot, validation batch or generated 1,000 scenarios as repetitions here.

Stop on identity/authorization/input/state, receipt deadline, security, persistence, reset or shutdown failure. Preserve original observations and do not retry/substitute. Report valid unfavorable gas/latency outcomes. A reproducibility anomaly must be investigated and retained; do not tune the algorithm or endpoint against it. A completed-study claim requires all 90 pairs resolved and gates passed. Conditional summaries of complete pairs in an incomplete run must display the full missingness ledger and cannot pass the study gate.

## 6. Readiness decision

**Protocol/schedule reviewed; execution NOT READY/NOT AUTHORIZED.** The existing ResearchSequence/ORDER gate accepts exactly six actions; it must not be relaxed or looped to smuggle in 180. A separately approved, fixture-tested repeated orchestrator must bind the full schedule, unique IDs, budgets, durable enrolment/crash recovery and no-resubmission behavior, then pass a fresh scoped validation batch. No such implementation was made in this review.

Other gates: complete prospective host/measurement manifest; explicit descriptive analysis mode; independently reviewed security-cohort bindings; conformance/evidence checks; new freeze and human approval. The proposed smallest validation batch is documented separately. The full repeated protocol does not authorize new security cohorts, V1.2 or broad corpus execution.
