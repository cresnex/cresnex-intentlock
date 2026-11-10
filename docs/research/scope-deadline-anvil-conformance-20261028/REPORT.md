# Fresh-chain deadline-observer Anvil conformance

**PASS: all four approved conformance diagnostics completed on fresh disposable local chains. No research pilot was executed or authorized.** No implementation changes were made in this task. Complete policy-only PEC and whole-program predicate NE remain N/A.

## Pre-execution checks

Branch: `research/scope`.

Approved complete request hash:

**`3cdc5e3399eee08a5094885eba36c9bde0f075d27d308a48a23eb670a849c1b6`**

The exact `scope-deadline-wait-candidate-20261028/freeze-002/request.json` passed canonical integrity, source/artifact hash and current environment validation. Toolchain, compiler settings, dependencies, runtime expectations, deployment recipes, actor/recipient/amount/nonce/timestamp bindings, fee configuration and the deadline observer matched the freeze. The recorded human approval covers only `selected-input-conformance` and the ordered four trial identifiers.

The active observer is `scope-latency-v2-deadline-wait`: immediate first receipt query, subsequent query no earlier than prior response +25 ms, bounded remaining sleeps, 32 wakes maximum, 1000 ms RPC cap and 10000 ms acknowledgement-anchored receipt deadline. Research remains independently rejected by the bridge/runtime mode guard; global research collection flags remain false. No pilot approval receipt was created.

Before any selected action, all **51 targeted offline timing/driver/transport/fee regression tests passed**, including limit exhaustion, errors and classified failure persistence.

## Actual scope and provenance

The run used four new PID-owned Anvil chains, each bound to `127.0.0.1`, chain 31337/Cancun, with no public fork, disposable test accounts and mock assets. Each chain ran exactly its frozen 18 owner setup transactions followed by one selected agent action:

1. `legitimate/c0/AD/A`
2. `legitimate/c0/AD/D`
3. `legitimate/c1/AD/D`
4. `legitimate/c1/AD/A`

Totals: **72 excluded setup transactions; four selected diagnostic transactions; zero selected retries; zero exclusions; four snapshot resets; four clean owned-chain shutdowns.** The earlier failed run and its two successful rows were not reused or pooled into this run.

Raw signed sends, RPC responses, receipts, timings, phases, wakeups, code hashes, economic snapshots and provenance are retained in `live-001/raw-journal.jsonl` and `live-001/result.json`. Independent analysis is `live-001/validation.json` (PASS). The read-only saved-evidence audit is `live-audit.json`, and per-trial observations are also in `selected-diagnostic-observations.csv`.

## Receipt gas and signed EIP-1559 fields

| Diagnostic | Amount, mock-token units | Previous accepted receipt gas | New receipt gas | Difference |
|---|---:|---:|---:|---:|
| `legitimate/c0/AD/A` | 1,000,000 | 86,721 | 86,721 | 0 |
| `legitimate/c0/AD/D` | 1,000,000 | 139,080 | 139,080 | 0 |
| `legitimate/c1/AD/D` | 1,001,000 | 139,080 | 139,080 | 0 |
| `legitimate/c1/AD/A` | 1,001,000 | 86,709 | 86,709 | 0 |

All four submitted type-2 byte strings match their corresponding previous conformance envelopes exactly. Recovered signers are the frozen disposable agent. Actual signed/mined fields verify chain 31337, nonce 0, gas limit 8,000,000, zero value, empty access list, exact calldata and destination, and **both fee caps 2,000,000,000 wei**. All actual receipts report effective price 2 gwei. No selected-action fee is inferred from `eth_gasPrice`; its lookups occur only for the 18 legacy setup transactions per chain.

The actual whole-transaction fees are 173,442,000,000,000 wei (c0/A), 278,160,000,000,000 wei (each D action), and 173,418,000,000,000 wei (c1/A), paid in disposable test-chain units. These are **whole-transaction diagnostics**, not complete policy-only PEC or real-asset expenditures. Setup receipts/fees are separately labeled and excluded in `live-audit.json`.

## Corrected latency observations

Actual conformance diagnostics, not research benchmark samples:

| Diagnostic | Submission ms | Receipt observation after ACK ms | Total processing ms | Dispatch-to-receipt span ms |
|---|---:|---:|---:|---:|
| c0/A | 2.160960 | 28.729072 | 147.310433 | 30.890032 |
| c0/D | 2.289741 | 30.067018 | 142.700209 | 32.356759 |
| c1/D | 2.012428 | 30.763922 | 115.608218 | 32.776350 |
| c1/A | 2.089174 | 27.597538 | 122.636174 | 29.686712 |

Submission is guarded dispatch through parsed RPC acknowledgement, including client validation/transport processing. Receipt observation is acknowledgement through receipt visibility, including RPC durations, waits and client overhead. Total processing starts at preparation and ends after adapter post-state/outcome validation. It excludes setup, snapshot/reset, later independent coordinator acceptance and post-timing persistence. These metrics overlap; do not add the dispatch-to-receipt span to total processing.

Nested phase durations:

| Diagnostic | Preparation ms | Signing ms, inside preparation | Adapter post-state validation ms |
|---|---:|---:|---:|
| c0/A | 5.969624 | 0.567784 | 104.245918 |
| c0/D | 6.217354 | 0.501054 | 98.848187 |
| c1/D | 5.141488 | 0.558128 | 71.665345 |
| c1/A | 5.918636 | 0.526637 | 82.673447 |

All original monotonic timestamps and per-RPC guard/dispatch/response-body endpoints are retained. RPC spans include JSON and client processing; these are not pure server execution durations. Prior combined values are included in the audit for traceability, but the observer/logging method changed from older runs, and host scheduling varies. No algorithmic speedup, confidence bound or SCOPE improvement is inferred.

## Polling and early-wakeup evidence

Each action had two direct receipt queries: first null, second available. There was no selected-action block-watcher path or 4-second polling delay.

| Diagnostic | Receipt RPC durations ms | Actual wait from preceding response ms | Response-to-next-query gap ms | Wakes used |
|---|---|---:|---:|---:|
| c0/A | 0.489604, 2.057904 | 25.942284 | 25.967085 | 1 |
| c0/D | 0.476093, 4.441574 | 25.109910 | 25.120985 | 1 |
| c1/D | 0.337951, 4.647358 | 25.741710 | 25.748096 | 2 |
| c1/A | 0.413772, 1.784656 | 25.347232 | 25.366754 | 1 |

**Every next query occurred at least 25 ms after its preceding response.** Every wait status is SATISFIED with a retained absolute poll deadline, unchanged overall deadline, hash, requested/observed durations and wake records.

The c1/D wait exercised the correction on the real host:

- Requested 25 ms; first wake observed **24.507450 ms**.
- The observer did not query the receipt early. It requested the remaining wait, rounded up to **1 ms**.
- That wake took **1.211639 ms**; the full response-to-wait-end interval was **25.741710 ms**, and the next query began at **25.748096 ms** after the previous response.
- The original overall receipt deadline was not reset or extended. There was no transaction retry.

At most two wakes were used, below the 32-wakeup bound. All live RPCs and observations remained inside the frozen budgets. No live fault was injected to exhaust a timeout or wake limit: those fail-closed cases passed the offline tests and their enforcing source hashes matched the live freeze. The tests do not imply that an exhaustion fault was observed live.

The saved timestamps establish receipt-availability brackets only. **Precise mining/inclusion latency remains N/A**; scheduler and RPC response delays must not be interpreted as contract execution time. Actual RPC timings and wait overshoots are exposed above rather than subtracted or treated as hidden improvements.

Four initial `eth_chainId` readiness probes recorded `fetch failed` before their owned processes were ready. Those startup-only probes are preserved outside selected timing intervals. There were no selected-action RPC errors, incomplete observations, failed guards or substituted successful trials.

## Journal exclusion, protected state and resets

Live persistence counters were:

| Diagnostic | Buffered entries | Flushed entries | Flush status |
|---|---:|---:|---|
| c0/A | 433 | 433 | PASS, after timing |
| c0/D | 407 | 407 | PASS, after timing |
| c1/D | 407 | 407 | PASS, after timing |
| c1/A | 434 | 434 | PASS, after timing |

The hash-bound executing code buffers every timed transport/adapter record and child-log write, marks post-state-validation end, detaches the timing controller and then invokes persistence. Live completed records validate that path and its after-timing counters. No source-changing write probe or OS syscall tracing was introduced; the exclusion is verified by audited control flow and completed buffer state, not independent per-syscall timestamps. Buffering/serialization CPU overhead remains part of client processing where it occurs in the measured window.

For every action, independent bridge/Python validation confirms:

- Exact deployment/runtime identities and initial protected state on a fresh reset fixture.
- The prescribed token debit and recipient credit, with all other monitored balances unchanged.
- Unchanged monitored allowances and authorization/configuration storage; A's 16 raw account slots are unchanged, and D's owner, pending owner, validator, pause/registration/strike/quarantine/threshold/evidence state remains as expected.
- Correct agent/owner outer nonces and selected intent nonce false→true→false across pre-state, action and reset.
- Exact reset snapshot readback and one consumed successful `evm_revert` per action, followed by clean process shutdown.

A and D share the declared action and financial-state projection. They retain different protection mechanisms and do not have full transaction, state-root or security-policy equivalence. These legitimate-only diagnostics do not demonstrate attack rejection, rollback-path correctness, evidence retention after violations or quarantine denial rates.

## Tests and independent audit

- **51/51 targeted offline timing/driver/transport/fee regressions passed** before live execution, including early wakes, bounded no-progress, hard timeouts, invalid clocks and failure persistence.
- Full automatic independent Python conformance analysis: **PASS, four records**.
- **25 saved-RPC integrity checks passed**, covering all 76 signed submissions, receipts, runtime hashes, state/nonce/reset observations, exact ordering, polling gaps, deadlines and process lifecycle.
- **12 saved-evidence tests passed**: full positive validation, corruption rejection for early queries, extended deadlines, changed wake limits/caps/gas/allowances, in-window persistence claims, missing receipts, failed resets or dropped slots, plus rejection of research execution.
- Research rejection was tested even with a purpose-specific unit-only attestation and complete conformance proof; the real backend was never prepared by those negative tests. No usable pilot approval was created.

No implementation changed in this task, so existing frozen build/contract/frontend results were not represented as new live measurements or rerun as additional cohorts. Source and artifact hashes still match the approved candidate. The existing Node module-type warning remains; no dependency/configuration was changed to suppress it.

## Readiness and remaining gaps

**The corrected deadline instrumentation passes fresh-chain conformance for all four selected actions.** There is no instrumentation/protocol failure observed in this bounded run. It is reasonable to advance to review of a separately authorized four-call research pilot, with fresh chains and new observations; these diagnostics must not be relabeled as research samples.

An intentional operational gate remains: this freeze is conformance-only. Candidate research execution is still hard-rejected independently of the conformance approval. A future task must explicitly authorize and review research-mode activation and the associated freeze/conformance-proof linkage before measurements can run. This report does not unlock that gate or execute a pilot.

A two-context pilot would be an engineering feasibility check, not the larger repeated experiment or the primary V2/SCOPE 10% endpoint. No SCOPE implementation exists in this work. Timing precision is limited by RPCs, polling and OS scheduling; precise mining time stays unavailable. Full compiler-backed policy-only PEC and whole-program predicate NE remain N/A, as do unmeasured security population metrics. Applicable security cohorts and explicit equivalence/exclusion rules remain required for any larger comparative study.

`eligibility-matrix.json` retains all 192 slots, 104 design N/A exclusions and the 86 out-of-scope conditional pairs. Only the two selected A/D pairs gain current deadline-profile conformance status; no pair is currently authorized for research execution.

## Preservation

`preservation.json` verifies **855 pre-existing protected files**, **333 original tracked files**, all Git refs and all bound execution-source hashes are unchanged. Previous failed c1/D evidence, old freezes, datasets and production sources are intact. No full corpus, additional live cohort, SCOPE optimization, public network, real asset, push or merge was used.

Stop after this conformance report. Separate research-measurement approval is required.
