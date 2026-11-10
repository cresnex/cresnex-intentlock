# Phase 3 latency candidate — offline implementation and validation

**Implemented and validated offline only on `research/scope`. No Anvil chain, selected action or research pilot was executed.** Full Phase 3 collection remains disabled. Complete policy-only PEC and whole-program predicate NE remain N/A.

## Root causes addressed

The previous submit-to-receipt clock included transport journal callbacks that synchronously called `appendFileSync`, despite the frozen exclusion of file writes. It also mixed pre-broadcast transaction validation, HTTP/RPC processing, block watching, receipt retrieval and client processing into one value. Viem's 4000 ms block watcher amplified an initial A/D receipt-availability race. Untimestamped prior RPC logs cannot establish the actual mining duration or separate that duration from polling delay. Earlier preflight logs, conformance observations and freezes remain unchanged.

The candidate uses explicit phases, buffers all timed transport records and child stdout/stderr logs, and observes receipts directly rather than waiting on a block watcher. It preserves the guards and separately identifies their client-processing cost. No previous observation was corrected by subtracting an assumed polling delay or relabeled as new research data.

## Corrected timing boundaries

All timestamps use the same monotonic `process.hrtime.bigint()` domain in the prospective local runtime. Fixtures inject a logical clock and are explicitly synthetic. Negative, noncanonical, missing or nonmonotonic timestamps invalidate a completed record.

| Reported metric | Start | End | Included work |
|---|---|---|---|
| Submission latency | `broadcast_start` | `broadcast_response` | Guarded client dispatch, HTTP/RPC handling and parsed submission acknowledgement |
| Receipt-observation latency | `broadcast_response` | `receipt_observed` | Direct receipt queries, their RPC processing and explicitly recorded waits |
| Total end-to-end transaction processing | `preparation_start` | `post_state_validation_end` | Nonce/base-fee preparation, signing, submission, receipt observation, fee checks and adapter post-state/outcome validation |
| Broadcast-to-receipt span | `broadcast_start` | `receipt_observed` | Submission plus receipt observation; a compatibility span, not an additional independent duration |
| Actual mining/inclusion latency | N/A | N/A | Not independently observable from these client RPCs |

Additional markers record signing start/end, preparation end, fee-validation start/end and post-state-validation start/end. Each transport RPC records validation start, validation end, request-dispatch start and response-body-parsed end. Those RPC spans include local JSON processing; they are not pure network or server execution times. Buffer allocation/cloning overhead remains client instrumentation overhead and is not claimed to be zero.

Signing is nested inside preparation. The first three metrics are not independent quantities to sum indiscriminately: total processing already contains submission and receipt observation. Coordinator acceptance readbacks after the adapter returns, setup, snapshots/resets, durable persistence and cleanup are outside the declared total-processing metric. Post-state validation refers to the adapter's actual protected-state/security checks and runtime normalization before its return.

## Documented receipt-observation method

Profile: **`scope-latency-v1`**.

- Immediate first `eth_getTransactionReceipt` query after submission acknowledgement.
- Serial direct receipt RPCs, with the next query starting after the preceding response completes plus **25 ms**. Same method/settings for A and D.
- **1000 ms per-RPC timeout**, **10000 ms overall observation timeout**, maximum **401 attempts**. Actual waits and RPC start/end timestamps are retained; OS scheduling can exceed the requested delay.
- A null receipt is an incomplete observation followed by the declared wait. RPC errors/timeouts fail the trial; they are not silently treated as missing receipts or retried as successful replacements.
- No block watcher, replacement-detection loop, implicit 4000 ms first delay, or hidden client retry on this selected-action path.
- Setup retains its old 4000 ms client receipt waiter and is excluded from selected-action measurements. The freeze names setup and selected polling separately.

The recorded receipt-availability bracket uses the last absent query's start and the first present response's end. It describes client/RPC receipt visibility under the owned-chain assumptions, **not exact block-inclusion time**. RPC indexing/processing, polling and OS scheduling remain part of detection uncertainty. Precise mining latency stays null/N/A.

## Journal buffering and failure handling

The candidate runtime opens a measurement buffer before adapter execution. All transport records, signed/mined-fee observations, adapter journal records and child-process log bytes are copied into memory while the window is active. It marks `post_state_validation_end` before persisting any buffered entry. Data serialization/validation after that marker and the durable flush are outside measured durations.

On a failed measurement, the available partial timeline and original buffered records are flushed as **incomplete**, without inventing missing timestamps or producing a valid completed metric. A flush failure is fatal: the buffer retains its unpersisted entries and successful-prefix count, reports incomplete evidence and refuses an automatic retry. No completed trial is accepted without successful post-timing persistence. A storage outage or abrupt process kill can still prevent durable recovery of in-memory observations; that cannot be certified as success.

The transport keeps its loopback-only endpoint checks, disposable signer/chain verification and no-fork reset restrictions. Moving recording to memory does not remove those guards. Synchronous writes remain possible outside the candidate measurement window, including fixture setup and post-timing persistence. Historical entry points and their historical timing definitions are not retroactively changed or certified by this candidate.

## Modified files

- New `web/scripts/scope-phase3-latency.mjs`: phase clocks, receipt observer, bounded timeouts, buffer/flush state machine, metrics and strict completed-evidence validation.
- New `scope-phase3-latency-fixtures.mjs`: explicitly synthetic controlled-delay timelines.
- New latency, driver and transport test files beside those modules.
- `scope-phase3-owned-anvil.mjs`: timestamped RPC recorder, optional buffered child logs, and an injectable transport-only recorder for offline tests. No process or network is created by importing it.
- `scope-phase3-v2-driver.mjs`: opt-in candidate observation and phase markers; legacy setup/default paths remain available for historical compatibility.
- `scope-phase3-fixed-fees.mjs`: optional signing phase hooks; signed fee settings/payload generation are unchanged.
- `scope-phase3-v2-adapter.mjs`: recognizes the explicit candidate timing profile while preserving the legacy profile checks and all existing outcome/state checks.
- `scope-phase3-comparative-runtime.mjs`: measurement buffering, post-state endpoint and deferred persistence. Candidate live use is held disabled.
- `scope-phase3-comparative-bridge.mjs`, its fixtures/tests: versioned candidate protocol, exact timing checks and explicit live hold; pair/order/approval restrictions remain intact.
- New `scripts/paper/scope3_latency.py` and reader tests: independent phase, interval, timeout, units, summary and persistence validation.
- `scripts/paper/scope3_comparative.py`: routes candidate timings through the new reader and preserves historical reader compatibility.

No production Solidity source or frozen dataset was modified. Pre-edit instrumentation sources are preserved under `source-before/`.

## Offline validation

- **35/35 timing/driver/transport/fee tests passed.** Cases include delayed mining/receipt visibility, changed submission duration, direct polling, RPC rejection, hung RPC abort, timeout, wrong receipt identity, missing/nonmonotonic timestamps, invalid intervals, buffered records and child logs, flush failures and refusal to retry.
- **27/27 bridge tests passed**, retaining selection, source/environment/fee integrity, approval, stale-state, outcome, evidence and reset checks. Candidate live paths remain blocked.
- **99/99 Python tests passed**, including independent candidate timing analysis and historical evidence readers.
- **62/62 existing Node adapter/binding tests passed**.
- Existing offline Foundry formatting/build and **391/391 contract tests passed**. These are unit checks, not selected live transactions or additional research/security-cohort collections.
- SDK checks, frontend lint, typecheck and production build passed. Existing Node module-type and read-only Foundry cache warnings remain; dependencies/system configuration were not changed to silence them.
- New offline four-slot fixture validation passed both bridge and Python readers; serialized candidate observations and preserved historical conformance were separately revalidated.

Controlled logical-clock examples below are **synthetic test inputs/results, not real timing or improvement claims**:

| Controlled receipt visibility after acknowledgement | Submission ms | Observed receipt-wait ms |
|---:|---:|---:|
| 0 ms | 2 | 1 |
| 20 ms | 2 | 27 |
| 80 ms | 2 | 105 |

The observer responds to controlled availability and RPC overhead at its documented resolution instead of an unexplained 4000 ms wait. No claim is made that actual A/D execution takes any of those times.

## Payload, gas, semantics and ordering invariants

`method-change-and-invariants.json` compares the candidate to the accepted EIP-1559 freeze. Selected pair IDs and A→D / D→A order, context nonce/timestamps, actor/recipient/amount/policy inputs, signatures, deployment recipes, compiled artifacts, runtime hashes, EIP-1559 caps, gas limit and security configuration are unchanged.

All four candidate fixture signed transaction byte strings exactly match the corresponding accepted real conformance transactions. The real signing/driver regression also compares legacy-observer versus candidate-observer payload bytes and verifies that the replayed receipt gas is unchanged. Those are offline invariants, **not new on-chain gas measurements**. Actual new-chain gas usage, RPC overhead, mining/visibility behavior and post-state timing still require separately approved conformance. Production security checks and contract sources remain unchanged.

## Versioned candidate freeze

Directory: `docs/research/scope-latency-candidate-20261028/freeze-001/`

Schema: **`approval-scoped-ad-candidate-v3-latency`**

Request hash: **`8d8d699f144c0cff3bcd53215609772b3bedecf1e6670b9cbb4ce15f3a9a1bd4`**

The request binds the new measurement definitions, 25 ms receipt profile, source/reader hashes, buffered-journal method and unchanged action/security/fee inputs. `offline-001/` contains only synthetic validation records. Approval templates remain false, and candidate live modes are explicitly blocked pending separate review/approval. Old freezes and failed preflight logs are unchanged; their observations cannot be substituted for candidate conformance.

## Remaining limitations and next approval boundary

The candidate has not been exercised against real Anvil. Timer scheduling, receipt service visibility, instrumentation overhead and memory/flush failure behavior under an actual process still need validation. The 25 ms requested cadence is not a guarantee of a 25 ms detection bound; RPC duration and scheduling are explicitly recorded and must be assessed. Pure mining/EVM execution time remains N/A. A and D still have different security capabilities; legitimate-only observations do not certify security population rates or rollback guarantees.

Complete policy-only PEC and whole-program NE remain N/A. No SCOPE optimization, full corpus, new gas/latency research results, push or merge occurred. The next proposed task is separately approved candidate real-Anvil conformance for the same two A/D selections, with the live hold reviewed and an exact matching freeze/approval. This task stops at offline validation; it does not authorize that run or a research pilot.
