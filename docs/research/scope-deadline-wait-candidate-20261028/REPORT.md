# Monotonic receipt-wait correction — offline candidate

**Implemented and validated offline on `research/scope`. No Anvil process, selected diagnostic action or research pilot was executed.** Complete policy-only PEC and whole-program predicate NE remain N/A.

## Root cause

The previous observer requested one 25 ms timer sleep, then treated that callback's return as a guarantee that at least 25 ms had elapsed on its monotonic clock. The real c1/D diagnostic exposed an early wake. The guard correctly stopped the run, but it threw before storing the failed wait's start/end/duration. The prior failed observation therefore cannot be retroactively assigned an exact shortfall.

The correction preserves the intended rule—**no next receipt query before the preceding response plus 25 ms**—and implements that rule as an absolute monotonic deadline. It does not relax the interval guard or reinterpret the old failed diagnostic as a success. Original freezes, the failed c1/D raw records and all earlier reports remain unchanged.

## Deadline-based wait

The new observation profile is **`scope-latency-v2-deadline-wait`**:

- First receipt query remains immediate after submission acknowledgement.
- Each missing-receipt response establishes `not_before = response_end + 25,000,000 ns`.
- The observer sleeps for the rounded-up remaining duration, checks the monotonic clock, and waits again if it woke early. There is no busy-wait and no additional receipt query while the deadline is unmet.
- Additional wakes are bounded: **maximum 32 wakeups per poll wait**. A stalled clock/no-progress scheduler fails rather than looping indefinitely.
- A late wake is acceptable only if still inside the original observation budget. The actual overshoot is recorded.
- The overall **10,000 ms receipt-observation deadline is anchored to the existing submission acknowledgement**, not reset on observer entry, polls or additional sleeps.
- The **1,000 ms RPC maximum** and overall remaining budget constrain every query. Millisecond budgets are rounded down; less than one feasible millisecond fails closed. No minimum-one-millisecond clamp silently extends the overall deadline.
- Bounded operations have aborting watchdogs. Late RPC completion or a late wake beyond its original monotonic budget is rejected even if a callback arrives later. Node/event-loop scheduling is not claimed to provide hard real-time preemption.
- Maximum receipt-query attempts remains 401; RPC errors are not silently retried as missing receipts or replaced successful trials.

A wait can finish after its 25 ms target because of scheduler granularity, RPC work and client processing. It cannot issue the next query before that target. Re-waiting an early timer wake does not resubmit a transaction, restart the observation budget or replace a failed diagnostic.

## Telemetry and post-submission classification

A poll-wait record is inserted **before** sleeping. It retains:

- transaction hash, response timestamp, entry timestamp, poll not-before deadline and overall deadline;
- requested duration, actual elapsed duration when the clock is valid, completion/failure status and reason;
- every wake's requested duration, before/after timestamps, observed elapsed duration and error.

Each receipt RPC similarly retains its original budget, start/end, elapsed duration, identity and error. On invalid/nonmonotonic clocks, the offending raw sample and last valid timestamp are retained; unavailable end times/durations remain null rather than being invented.

The timeline records submission state explicitly:

| Known state at failure | Classification |
|---|---|
| No broadcast attempted | `UNSENT` |
| Broadcast attempted but acknowledgement unavailable | `BROADCAST_ATTEMPTED_OUTCOME_UNKNOWN` |
| Submission acknowledged; later observation/validation/persistence failed | `SUBMITTED_BUT_INCOMPLETELY_OBSERVED` |

Expected signed hash and acknowledged hash are preserved where known. A receipt RPC error, incomplete receipt, clock failure or flush failure after acknowledgement cannot be mislabeled as unsent. The coordinator retains this classification and hash in its failure result in addition to the raw partial journal.

For failure persistence, `persistFailureAfterStop` captures the partial timeline, detaches the active timing controller and then flushes buffered evidence. Output-sink tests assert that timing has stopped before any write. On flush failure, original timing failure, submission classification and unpersisted entries remain available in memory; no retry or successful record is produced. Storage failure or abrupt process death can still prevent durable recovery, which remains an explicit incomplete result.

Normal completion still marks adapter post-state-validation end before flushing. The existing buffered RPC/child-log path, signer/no-fork guards and protected-state checks remain intact.

## Timing boundaries and historical compatibility

The metric definitions are unchanged:

- **Submission latency:** dispatch through parsed acknowledgement, including guarded client transport processing.
- **Receipt-observation latency:** acknowledgement through observed receipt, including documented waits and RPC processing.
- **Total processing:** transaction preparation through adapter post-state/outcome validation. Signing is nested inside preparation; submission and receipt observation are nested inside the total.

Actual mining/inclusion time remains N/A. Receipt visibility and its bracket must not be relabeled as precise mining time.

Historical v1 timing records remain readable with their original profile. Both current readers now bind a completed record to the **specific profile in its frozen request**: a historical timing record cannot satisfy a new deadline-wait request merely because its numerical summary looks plausible. New observations use only the new profile. Historical raw evidence is not modified or re-certified as current conformance.

## Exact implementation diff

The complete final diff is `final-implementation-and-tests.patch`; `final-modified-files.json` lists all 13 implementation/test files.

- `web/scripts/scope-phase3-latency.mjs`: bounded monotonic wait, hard-budget receipt observer, wake/RPC/failure telemetry, submission state and post-stop failure persistence.
- `scope-phase3-v2-driver.mjs`: records broadcast attempt/acknowledgement, validates complete candidate receipts, propagates classified timing failures and emits the versioned timing profile.
- `scope-phase3-v2-adapter.mjs`: accepts the explicitly versioned new profile while preserving its legacy checks and all outcome/security checks.
- `scope-phase3-comparative-runtime.mjs`: uses post-stop failure persistence and retains the active timeline even if persistence fails after normal timing ends.
- `scope-phase3-comparative-bridge.mjs`: versioned request, frozen-profile timing binding and classified failed-result metadata. Approval/selection/mode guards remain unchanged; candidate research stays rejected.
- `scope-phase3-latency-fixtures.mjs`, `scope-phase3-comparative-fixtures.mjs`: synthetic early-wake and post-submission failure fixtures only.
- `scripts/paper/scope3_latency.py`, `scope3_comparative.py`: independent wake/deadline/budget/profile verification, preserving historical read-only support.
- New deadline tests and updates to latency/bridge/Python reader tests cover the new behavior without weakening rejected outcomes.

No production smart contract, compiler setting, dependency, fee configuration or enforcement algorithm changed. Pre-change measurement source snapshots are under `source-before/`. The prior comparison fixture baseline was recovered from the exact edit and verified against its original frozen SHA; existing test baselines were reconstructed from their exact edits for the review diff.

## Offline tests and evidence

Final stable-source results:

| Check | Result |
|---|---:|
| Activation/bridge tests, including unauthorized modes and submitted failures | 37 passed |
| Deadline/timing/transport/fee and existing adapter/binding regressions | 113 passed |
| Python analyzer/security/fixture/readers | 101 passed |
| Existing offline contract unit tests | 391 passed |
| Contract formatting/build | Passed |
| SDK, frontend lint, typecheck and production build | Passed |

Tests include early and late wakes, multiple partial sleeps, no-progress bounds, observation/RPC timeout exhaustion, a hung sleep abort, delayed RPC completion, missing/wrong/incomplete receipts, post-submission RPC errors, nonmonotonic clocks, output flush failures, rejected research modes and strict profile binding. The final serialized candidate also passes the bridge and independent Python reader.

`offline-failure-telemetry.json` provides five explicitly **synthetic, not measured** examples:

1. A requested 25 ms wait wakes at logical 24.9 ms, then requests the remaining wait and completes at logical 25.9 ms. Both wake records remain; no early query is issued.
2. A scheduler error retains the requested duration and partial 10 ms elapsed interval before failure propagation.
3. A clock regression retains the negative sample and null unverifiable endpoint.
4. An acknowledged transaction followed by an RPC error is persisted as submitted-but-incompletely-observed, with its hash.
5. A no-progress scheduler exhausts 32 bounded wakes and persists all failed-wait telemetry.

Tests separately demonstrate three partial sleeps totaling 25 ms, no query before the deadline, overall-budget exhaustion without extension, RPC failure after submission and failed persistence without retry. The fixtures use logical clocks and mock methods, not a node or real transaction. Their durations are test inputs/results, not performance claims.

Intermediate development logs and the first offline candidate remain retained. They include an initial rejection-message assertion update and source-hash guard failures caused by edits during a test run. Final stable-source suites passed without disabling those guards. `freeze-001`/`offline-001` are superseded by the final profile-bound candidate; no live action ran under either iteration.

## Final candidate freeze

Directory: `docs/research/scope-deadline-wait-candidate-20261028/freeze-002/`

Request schema: **`approval-scoped-ad-candidate-v4-deadline-waits`**

Observation profile: **`scope-latency-v2-deadline-wait`**

Full request hash: **`3cdc5e3399eee08a5094885eba36c9bde0f075d27d308a48a23eb670a849c1b6`**

`final-invariants-and-freeze-change.json` compares the new request with the previous real-conformance freeze. Pair/action order, exact inputs, signatures, actors, recipients, amounts, nonces/timestamps, deployment recipes, runtime/compiler artifacts, EIP-1559 fields, gas-related chain settings and independent research-disable/approval controls are unchanged. Only the wait/telemetry/profile-reader implementation and their bound hashes/version change.

All four offline candidate signed transaction byte strings match their corresponding previous accepted type-2 conformance transactions exactly. The driver regression also preserves replayed receipt gas between observation paths. **No new gas measurement occurred**: actual gas invariance and scheduler behavior still require separately approved fresh-chain conformance.

Final synthetic four-slot evidence is in `offline-002/`. Full source/environment checks and independent analysis passed. All approval templates remain false; no new real-conformance or research approval receipt was created during this task. Research collection remains disabled independently of conformance activation.

## Readiness and preservation

The candidate is ready for review and a **separately approved rerun of all four real-Anvil conformance diagnostics on fresh isolated chains**. It is not certified for research measurements. Do not pool the previous run's two successes with future diagnostics as if the earlier four-action suite completed. Any future incomplete observation must remain a failure with its original submission classification and provenance.

Real timer scheduling, receipt visibility and persistence behavior remain to be validated on Anvil. Millisecond watchdog cancellation is subject to event-loop scheduling, but no completion beyond the original monotonic budget is accepted. The wakeup bound can intentionally fail under pathological scheduling/clock behavior rather than wait indefinitely. Pure mining time, complete policy-only PEC, whole-program predicate NE and security population rates remain N/A.

`preservation.json` verifies all original protected artifacts, current failed c1/D evidence, original tracked files and Git refs remain unchanged. No Anvil launch, selected action, research pilot, full-corpus execution, SCOPE optimization, dependency/system change, push or merge occurred. Stop here pending separate real-conformance approval.
