# Conformance-only activation and real-Anvil timing validation

**Phase A passed. Phase B is FAILED / INCOMPLETE.** Three selected diagnostic transactions were submitted: two validated successfully and the third failed the receipt-wait timing guard. The fourth was not submitted. No selected transaction was retried or replaced. No Phase 3 research pilot was executed.

Work stayed on `research/scope`. Complete policy-only PEC and whole-program predicate NE remain N/A.

## Approved patch inspection and activation

The applied diff exactly matches the approved `activation-proposal-NOT-APPLIED.patch`. Only two execution-source files changed:

- `web/scripts/scope-phase3-comparative-bridge.mjs`: requires the matching hash-bound approval before allowing candidate `selected-input-conformance`; candidate research mode remains rejected independently of the approval. Freeze metadata now distinguishes approval-required conformance from disabled research execution.
- `web/scripts/scope-phase3-comparative-runtime.mjs`: permits that same conformance-only mode after approval validation, replacing its unconditional live hold.

`applied-activation.patch` is the exact applied diff, and `patch-inspection.json` records the inspection. A new authorization test file adds positive offline-sentinel activation and negative approval/mode/hash/selection tests. No production contract, fee logic, timing method, runtime hash, state guard or chain-isolation check was changed.

All original freezes, failed preflight reports and raw evidence remain unchanged.

## Phase A checks and new freeze

- **36 activation/bridge tests passed**: nine activation tests plus 27 existing bridge checks.
- **97 regression/adapter tests passed**, including timing, transport, fee, binding and baseline adapters.
- **99 Python tests passed**.
- Existing offline Foundry formatting/build and **391 contract unit tests passed**.
- SDK, frontend lint, typecheck and production build passed.

Negative activation tests reject missing/unapproved approval, wrong purpose/mode, mismatched hash, shortened/widened action or pair scope, unsupported baseline/configuration and research execution even with a matching purpose-specific unit attestation. Offline factories and a sentinel were used; Phase A launched no chain.

New freeze: `docs/research/scope-latency-activation-conformance-20261028/freeze-001/`

Full request hash: **`7b394404c277057cb579081516f415b9a9575978b6aa1cb98cb1842b4bce672b`**

`freeze-verification.json` compares it to the original `8d8d699f144c0cff3bcd53215609772b3bedecf1e6670b9cbb4ce15f3a9a1bd4`. Inputs, actor/recipient/amount/nonce/timestamp bindings, signatures, fee fields, runtime/compiler hashes, deployment recipes, chain settings, latency profile and measurement definitions are identical. The only changed execution-source hashes are the two approved activation files. The new offline four-slot fixture validation passed both readers before Phase B.

The current user's conditional approval was recorded against the new hash for conformance only after Phase A passed. Candidate research execution and both general collection flags remain disabled.

## Actual real-Anvil run and stop

One live attempt (`live-001`) used four fresh PID-owned Anvil chains bound to `127.0.0.1`, Cancun/chain 31337, mock tokens and disposable accounts, with no public fork. All four fixtures completed their 18 excluded owner setup transactions: **72 setup transactions total**.

The bridge prepared both actors before each pair and followed A→D then D→A. The first pair completed. During the third action, `legitimate/c1/AD/D`, the first receipt query returned null. The observer requested a 25 ms sleep, then its monotonic guard reported:

`poll wait shorter than declared`

The run stopped, reverted that action's isolation snapshot, and closed all four chains with exit code 0. The fourth action was not sent. The overall result remains `FAILED_OR_EXCLUDED` with four enrolled slots, two valid records and two excluded slots; the exclusions distinguish the third's failed observation from the fourth's non-execution in `partial-audit.json`.

### Results and gas comparison

These are **diagnostics, not research benchmark measurements**.

| Trial | Result | Previous receipt gas | New observed receipt gas | Difference |
|---|---|---:|---:|---:|
| `legitimate/c0/AD/A` | Valid diagnostic | 86,721 | 86,721 | 0 |
| `legitimate/c0/AD/D` | Valid diagnostic | 139,080 | 139,080 | 0 |
| `legitimate/c1/AD/D` | Submitted; timing observation failed | 139,080 | N/A | N/A |
| `legitimate/c1/AD/A` | Not submitted after abort | 86,709 | N/A | N/A |

All three submitted type-2 envelopes match their corresponding previous conformance signed bytes exactly. Both signed fee caps are 2,000,000,000 wei; chain ID, 8,000,000 gas limit, empty access list, zero value, nonce and calldata match the new freeze. The two observed receipts confirm effective price 2 gwei and exact expected token effects. The third's identical signed hash does **not** substitute for a newly observed receipt, gas value, outcome or economic post-state; those remain N/A.

### Corrected latency breakdown

| Trial | Submission ms | Receipt observation after ACK ms | Total processing ms | Combined dispatch-to-receipt ms |
|---|---:|---:|---:|---:|
| `legitimate/c0/AD/A` | 5.313764 | 30.400236 | 234.408922 | 35.714000 |
| `legitimate/c0/AD/D` | 4.360649 | 38.531220 | 257.194933 | 42.891869 |
| `legitimate/c1/AD/D` | 4.119713, partial failed record | N/A | N/A | N/A |
| `legitimate/c1/AD/A` | N/A | N/A | N/A | N/A |

The third acknowledgement duration is available from its partial markers but is not a validated completed latency measurement. No missing endpoint was fabricated.

Submission is dispatch through parsed acknowledgement, including guarded client transport processing. Receipt observation starts after acknowledgement and includes direct RPCs plus waits. Total processing starts at transaction preparation and ends after adapter protected-state/outcome validation. Nested preparation/signing durations must not be added again to totals. Successful records preserve all monotonic phase and per-RPC timestamps.

For the valid rows, preparation/signing/post-state-validation durations were:

| Trial | Preparation ms | Signing ms, nested in preparation | Post-state validation ms |
|---|---:|---:|---:|
| c0/A | 15.617264 | 1.499773 | 177.170235 |
| c0/D | 10.950320 | 0.969690 | 188.590411 |

The previous combined observations were 14.616055 ms (c0/A) and 4,024.068868 ms (c0/D). The new combined values above use a changed observation/logging method, so they are **not algorithm-speed or contract-execution comparisons**. The previous run did not separately instrument submission, receipt-wait or full processing endpoints. No percentage improvement is calculated.

### Observed polling and visibility

Both valid actions returned null on the first direct receipt query and succeeded on the second:

| Trial | Receipt RPC durations ms | Requested wait ms | Actual monotonic wait ms |
|---|---|---:|---:|
| c0/A | 1.216497, 3.026434 | 25 | 25.545999 |
| c0/D | 1.490118, 11.687751 | 25 | 25.188799 |

The requested interval was identical. Actual RPC response time and scheduler overhead remain visible. The old hidden block-watcher path was not used. These receipt observations provide visibility brackets only; **precise mining/inclusion time remains N/A**.

For c1/D, the guard establishes that its sampled wait was less than the requested 25 ms, but the exact shortfall is unavailable: the implementation checks the duration and throws **before** appending the failed wait's start/end record. The partial timeline retains the first missing-receipt query and preparation/submission markers, with no receipt-observed/post-state endpoint. That is an additional failure-telemetry gap, not a successful measurement.

Four initial `eth_chainId` readiness probes encountered transient `fetch failed` before their owned processes were ready; these are preserved and segregated from selected-action timing. No selected-action RPC error response was converted into a missing receipt or silently retried. The terminating error was the local timing guard.

## Buffered persistence, state and reset verification

The two valid records report 434 and 407 buffered entries respectively, all persisted after `post_state_validation_end`. Audited hash-bound code routes every timed RPC/adapter record and child stdout/stderr byte through that buffer while active, then flushes after its endpoint. This structural verification and live buffer counters confirm deferred persistence; no additional OS syscall trace or write timestamp instrumentation was introduced.

For both validated actions, independent readers confirm exact account debits/recipient credits, all declared protected balances and allowances, expected nonce consumption, outer nonce increment, runtime hashes, identity/configuration and D containment/evidence invariants. The common financial starting projection matches between A and D. Security mechanisms remain different; no security equivalence claim is made.

All three submitted-action snapshots were reverted successfully. Saved RPC readbacks verify final protected token/native balances, allowances, owner/agent nonces and D authorization/containment fields returned to their initial state on every prepared chain. The fourth chain remained at its prepared initial state without an action snapshot. No new actor or cohort was introduced.

For the third action, a successful snapshot reset is not proof that its pre-reset legitimate economic post-state was verified. That post-state was not collected/validated before the timing failure; it remains unknown rather than inferred from the transaction hash or earlier conformance.

## Independent evidence checks and preserved failures

`partial-audit.json` cross-checks all 75 submitted signed envelopes (72 setup + 3 selected), owner/agent identities, exact deployment inputs, selected type-2 fields and previous signed bytes, two actual receipts, runtime hashes, final protected state, three consumed/reverted snapshots and four verified shutdowns. It explicitly reports overall conformance **FAILED_INCOMPLETE**, despite the saved-evidence consistency audit passing.

`partial-independent-validation.json` validates each of the two complete rows through the existing security/fee/latency readers and confirms that the full four-slot comparison is rejected as incomplete. The command exited nonzero, and no `live-001/validation.json` certifying the full suite was created.

A new **offline-only** replay test reproduces an early wake with an injected logical clock and demonstrates that the current guard throws without retaining the offending wait duration. Its simulated duration is a test input, not the real third wait. No chain or transaction was repeated. Reader-development logs are also retained; adjustments concerned startup readiness classification and nested BigInt decoding only and did not modify raw execution evidence.

## Remaining blocker and correction proposed for separate approval

The observer assumes that a single `setTimeout(25)` completion guarantees a full 25 ms monotonic delay. The real guard failure shows that assumption is insufficient. Node's pinned [v22.22.2 timer documentation](https://raw.githubusercontent.com/nodejs/node/v22.22.2/doc/api/timers.md) states that callback timing is not exact. The offline fixtures advanced the injected clock by the full requested delay and did not establish actual scheduler behavior.

Propose a narrowly scoped timing correction, **not implemented here**:

1. Define a monotonic not-before deadline for each receipt-poll wait.
2. On an early timer wake, record it and sleep only the rounded-up remaining duration; do not issue another receipt query before the deadline. Re-waiting a timer is not retrying a transaction or replacing a diagnostic.
3. Preserve the strict minimum-interval guard, monotonicity/deadline checks and bounded no-progress/timeout behavior; do not simply allow undersleeps or delete the guard.
4. Record every wake's before/after timestamps, requested/actual duration and terminal status **before** any error can be thrown, so failed waits remain auditable.
5. Add deterministic early-wake, repeated early-wake, oversleep, no-progress, error and timeout tests; keep buffer/approval/fee/state guards intact.
6. Issue a new versioned freeze and seek separate approval for the same four conformance diagnostics before research measurements. Preserve this failed run and do not pool its two successes with a replacement run as if four trials completed.

This timing-method correction exceeds the approved minimal activation diff, so it was not applied or run. No guard was relaxed, and no failed selected transaction was retried.

## Readiness and preservation

**Not ready for the four-call research pilot or larger experiments.** Activation works as authorized, and two corrected-timing actions validated, but the required four-action timing conformance did not complete. Complete PEC, whole-program NE and security population rates remain N/A. No SCOPE implementation or optimization claim exists.

`preservation.json` confirms original frozen evidence, production sources, original tracked files and Git refs are unchanged. The only execution changes remain the two approved activation files. No dependencies/system configuration were changed, and nothing was pushed or merged. Stop here pending separate approval for the timing wait/telemetry correction and new conformance.
