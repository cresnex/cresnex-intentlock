# Repeated paired Swap experiment — design only

Protocol `scope11-repeatability-design-v1`, prepared 29 October 2026. **NOT AUTHORIZED FOR EXECUTION.** No live command, collector activation, signing operation or transaction is performed by this package. Existing accepted freezes remain unchanged.

## Question and scope

Assess repeatability of whole-transaction gas and local latency for the same three accepted Swap contexts under Original V2 and frozen SCOPE V1.1. Keep two legitimate contexts separate from structural rejection. This is a replication/stability study over **three distinct contexts**, not 90 distinct workloads, a representative corpus or the paper’s Transfer primary endpoint. Thirty repetitions are an explicit practical design choice, **not a power calculation**.

Proposed budget: 30 adjacent arm pairs per scenario, 90 pairs, 180 selected transactions, 180 fresh chains and 1,260 setup transactions (seven per chain); total 1,440 broadcasts. Zero warmups. Zero retries. No security-cohort transactions are included in this budget. A smaller or larger budget requires review before collection, not outcome-driven extension.

## Frozen identities and exact inputs

Inherit research freeze `c8756d258702482b65d30d94ebe8345308e663352d6c6cafe4faf0e21a719590`, candidate `9cf8cdbfe0389bcd26dd596f4acd1393c444a81f0eb30a93afe3503a8b5b1bc8`, corrected setup observer and actual accepted conformance proof. Freeze the future protocol, complete planned schedule, software/test/analysis hashes and environment manifest before executing anything. New user approval and a new fail-closed activation are mandatory; this protocol does not reuse an old execution grant.

`repeated-plan.json` and `repeated-schedule.csv` specify all 180 planned slots, unique trial/pair IDs, original scenario/packet references and expected classifications. The source manifest SHA-256 is recorded. The original frozen signed packets may recur only on distinct verified fresh chains; never replay/resubmit because a receipt is missing. No new signed economic input is introduced by schedule generation. All actual submitted packets must match the approved source bytes before submission.

## Ordering and pairing

A=Original V2; B=SCOPE V1.1. There are 30 time blocks; each contains one pair from each scenario, with the two arms of each pair adjacent. Within each scenario, exactly 15 blocks use AB and 15 use BA.

Seed: `scope11-repeatability-design-v1-2026-10-29`. Hash compact UTF-8 JSON `[seed, namespace, ...indices]` using SHA-256. For each scenario, rank block indices 0..29 by `(H("arm-balance",scenario,b), b)`; the first 15 receive AB, the rest BA. Within each block, rank the three scenario IDs by `(H("scenario-order",b,scenario), scenario)`. This is deterministic hash-based constrained ordering, not a claim of independently sampled random workloads. Ties use the literal secondary key. Re-running `design-schedule.py` in a fresh output directory must reproduce the same plan.

No pairing by transaction hash alone: hashes repeat across isolated chains. Pair by the prospective pair ID, scenario, input hash, initial-state equivalence and both completed implementation records. Do not resample arms independently.

## Environment, warmups and measurement

- Preserve pinned compiler, optimizer/viaIR/Cancun, dependencies, binary/runtime hashes, exact two implementations, fee configuration and transaction semantics. No V1.2 or optimization tuning against repeated results.
- Use a quiet dedicated Fedora host and record contemporaneous OS/kernel/CPU/memory/governor/power mode, background load, available memory, process limits, Node/viem/tool binaries and collection start/end times. Do not infer missing historical values from the current host. Record deviations before collection; reject mismatched environments.
- Use one coordinator and one disposable Anvil chain at a time under the accepted 4 GiB/no-swap, single-job workflow. Fresh chain per selected action; no fork, public endpoint or real asset.
- Retain genesis timestamp 1700000000, selected block 8/timestamp 1700000100, chain 31337/Cancun, zero base fee, 30M block gas limit, type 2, 8M selected/setup gas limits and both 2 gwei caps. Setup blocks 1..7 use the declared timestamps, nonces and calldata; verify actual fees/base fees and runtimes.
- Explicit warmups: **zero** on-chain and zero discarded selected measurements. Setup is prerequisite work, not an unreported warmup cohort. Preserve the accepted cold-fixture method. Coordinator JIT/process/order drift remains a measured limitation; do not drop the first trials to improve latency. A steady-state latency study would require its own preregistered warmup protocol.
- Verify owner/agent/pause/quarantine, contract and EOA nonces, protected native/token balances, allowances, unused intent nonce and complete runtime bindings before every action. Same scenario must begin in equivalent protected state in both arms; normalize native fixtures as specified and retain raw fee balances.
- Preserve the existing 25 ms response-to-next-query rule, acknowledgement-anchored 10-second receipt deadline, per-RPC limits and bounded wakeups. Setup observation uses its separate diagnostic timeline. Observe original hashes only; never resubmit.
- Measure actual receipt gas and effective fee. Keep separate submission, receipt-observation and total-processing monotonic timings; retain phases/signing/validation. Buffer output writes outside selected timing. Do not label receipt visibility as mining time. Snapshot/restore and verify complete declared state after each action; close the owned chain before advancing.

## Enrolment, denominators and stop rules

Before the first setup broadcast for a pair, append a durable pair-enrolment record containing the planned IDs/order and input hashes. Setup failure leaves an enrolled incomplete pair; it does not disappear from accounting. Register a selected attempt immediately before its first broadcast attempt; uncertain submission remains an attempt with retained expected hash. Report planned, enrolled, submitted, receipt-observed, fully verified, incomplete and not-started counts separately.

Any authorization, input/state/runtime, receipt deadline, postcondition, persistence, reset or shutdown guard failure stops subsequent selected actions. Preserve partial observations, exact hashes and reasons; do not retry, substitute a fresh success or silently continue the schedule. Negative gas savings or slower latency alone are not reasons to stop or exclude a valid observation.

Performance estimates may be computed on explicitly complete pairs, with full accounting of missing pairs, but the study-completion gate requires all 90 planned pairs resolved and all safety/reliability gates passed. An incomplete run cannot be presented as a successful 90-pair evaluation. Structural-rejection trials are N/A for legitimate completion and exercised rollback. They are never pooled into benign-gas or LCR denominators. Unresolved applicable observations remain in enrolled denominators; do not turn them into inapplicable exclusions. Empty applicable denominators are N/A.

## Analysis specified before collection

Report all three contexts separately. For scenario c with its n complete pairs, define `D_cr = G_V2,cr − G_V11,cr` and `R_c = 1 − sum_r G_V11,cr / sum_r G_V2,cr`. Do not replace the ratio of sums with an average of row percentages. Show all per-pair values, sign/regressions, median/min/max and distinct gas values. If gas varies despite identical approved context, investigate input/state/runtime/environment evidence; do not average away an unexplained reproducibility anomaly.

For each latency boundary separately, report per-arm median/IQR, all paired differences `L_V2−L_V11`, their median and time/order plots. Label positive differences as lower V1.1 latency. Do not merge boundaries or treat signing/state verification as EVM time. Analyze AB/BA and block positions as descriptive order diagnostics; do not select a favorable subgroup after the fact.

For prospective descriptive uncertainty, use 10,000 paired block-bootstrap resamples of the 30 time blocks, retaining each block’s three scenario pairs and both arms. For each scenario compute R_c and the median paired latency difference within each resample. Resample indices are generated by SHA-256 of compact JSON `["scope11-repeatability-stats-v1",str(counter)]`, counter starting at 0; reject values ≥`2^256−(2^256 mod 30)`, then take modulo 30. Consume 30 accepted indices per resample and preserve every index. Percentile endpoints use sorted statistics with linear interpolation at zero-based `(B−1)*q`, q=0.025/0.975. Gas ratios should retain rational arithmetic before display rounding.

These are **nominal descriptive intervals**, not evidence of exact coverage, generality or power. Serially correlated host drift can violate bootstrap assumptions; show time-order diagnostics and disclose it. A degenerate interval for deterministic repeated gas is a repeatability observation, not confidence over new workloads. No intervals are calculated from the current one-pair-per-context evidence and no missing spread is fabricated.

## Relationship to the paper’s primary endpoint

Do not replace `transfer-high-k8` or its 200 distinct controlled contexts with these repetitions. The active historical methodology amendment specifies 20 paired clusters ×10 contexts, 10,000 cluster resamples, ratio-of-sums reduction and the linearly interpolated fifth-percentile one-sided nominal 95% lower bound. Both R and that lower bound must meet 1/10 with security gates intact. This repeated Swap design does not test that endpoint or use its threshold to declare success. Any future endpoint amendment requires explicit prospective review.

## Acceptance and outputs

Acceptance here means complete reproducible execution and honest reporting, not a predetermined amount of savings. Preserve raw signed packets/receipts, setups, all timelines/errors, protected pre/post states, runtime maps, reset/shutdown evidence, environment and full pair IDs. Require matching prescribed economic and observable outcomes. Publish all valid positive/zero/negative gas differences and all slower latency observations.

Complete PEC and whole-program NE remain N/A until independently certified. Do not infer PO_inter from 30 repetitions of a policy, mask bits, asset count or pair labels. Repeated timing samples do not add distinct policies/contexts. Additional security cohorts below are a separate proposed validation budget and cannot execute under this design without approval.
