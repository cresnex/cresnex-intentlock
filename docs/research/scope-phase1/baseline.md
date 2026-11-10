# Cresnex IntentLock research baseline

FROZEN_PILOT_BASELINE_ONLY_NO_SCOPE_COMPARISON

Generated final scenarios: 1,000; measured final-corpus executions: 0.
Pilot: 10 concepts, 40 rows, 27 measured transactions, 13 N/A. N/A excluded from applicable denominators.
No SCOPE improvement is measured. Recorded receipt gas is total transaction gas, not policy-only or Foundry test-function gas.

## Primary metric coverage

| Parameter | Coverage |
|---|---|
| PEC — Policy Evaluation Cost (gas and ETH) | MISSING policy-only gas and effectiveGasPrice; receipt transaction gas reported separately. ETH cost unavailable. |
| NE — Number of Evaluations (count) | PARTIAL: measured outer transactions counted; internal policy evaluation counts not recorded. |
| PO — Policy Overlap (average pairwise Jaccard Index) | MISSING: no explicit canonical policy condition-set protocol; no Jaccard estimate. |
| EL — Execution Latency (milliseconds) | OBSERVED: local signed-submit-to-receipt milliseconds, by baseline/failure path; one repetition. |
| ARR — Attack Rejection Rate (%) | PARTIAL: evidence-qualified pilot rates; UNKNOWN_FAILURE stays unresolved; not a full-corpus estimate. |
| LCR — Legitimate Completion Rate (%) | OBSERVED PILOT ONLY: one legitimate scenario per baseline; not broad legitimate coverage. |
| RC — Rollback Correctness (%) | PARTIAL: two traced postcondition-failure trials; limited state readback. Four pre-call policy rejections do not demonstrate exercised rollback. |

## Evidence-qualified pilot rates

Rates below use recorded journal evidence and limited state readback. They do not establish general attack containment.

| Baseline | Transactions | ARR | LCR | RC |
|---|---:|---|---|---|
| A | 7 | 16.67% (1/6; unresolved=0) | 100.00% (1/1; unresolved=0) | N/A (0/0; unresolved=0) |
| B | 4 | N/A (1/3; unresolved=1) | 100.00% (1/1; unresolved=0) | N/A (0/0; unresolved=0) |
| C | 6 | N/A (1/5; unresolved=1) | 100.00% (1/1; unresolved=0) | N/A (0/0; unresolved=0) |
| D | 10 | 100.00% (9/9; unresolved=0) | 100.00% (1/1; unresolved=0) | 100.00% (2/2; unresolved=0) |

RC denominator includes traced postcondition-failure rows only; pre-call policy/authentication/quarantine rejection is not a demonstrated rollback experiment.
Unknown ARR cases invalidate the percentage; the numerator is a confirmed count, not an evaluable-only success rate.

## Transaction gas and execution latency

| Baseline / observed path | N | Mean receipt gas | Mean local latency (ms) |
|---|---:|---:|---:|
| A / ALLOW_SUCCESS | 6 | 93842.67 | 9.370159 |
| A / NONCE_REPLAY | 1 | 32265.00 | 5.862174 |
| B / ALLOW_SUCCESS | 2 | 86103.00 | 11.125007 |
| B / NONCE_REPLAY | 1 | 31731.00 | 6.362444 |
| B / UNKNOWN_FAILURE | 1 | 36023.00 | 8.303048 |
| C / ALLOW_SUCCESS | 4 | 84576.50 | 9.800386 |
| C / NONCE_REPLAY | 1 | 32542.00 | 10.143943 |
| C / UNKNOWN_FAILURE | 1 | 37210.00 | 7.274619 |
| D / ALLOW_SUCCESS | 1 | 138876.00 | 47.770332 |
| D / CALL_HASH_MISMATCH | 1 | 59296.00 | 18.169507 |
| D / NONCE_REPLAY | 1 | 47022.00 | 4.565216 |
| D / POLICY_VIOLATION | 4 | 216608.50 | 1025.362110 |
| D / POSTCONDITION_VIOLATION | 2 | 360545.00 | 4027.012722 |
| D / QUARANTINE_REJECTION | 1 | 42213.00 | 3.224267 |

## Validation and limits

Baseline: `60fcd0a715fe4dd05bcf0771d69b5e99c775857f`. Measured source: `bbff8573c0a314aaf328211f1f807de2862ec14d`.
Validated frozen bytes, source-freeze hashes, ancestor commits, gitlinks, configuration/lockfiles, corpus generator output, schema, pilot labels, journal pairing and receipt/timing fields.
Historical toolchain verification passed; it is not a fresh toolchain check. Missing current tools: forge, cast, anvil, node, npm.
Persisted observations validated; no live chain replay or independent receipt/trace reacquisition.
Receipt gas excludes setup transactions, but includes execution/authentication/evidence work. No effective gas price is persisted, so ETH costs are missing. No policy-only gas attribution or internal evaluation count is inferred.
Path groups are descriptive and may contain different workloads; they are not paired overhead estimates. Raw per-execution values remain in the hashed frozen inputs. No exchange rate, synthetic gas price or Foundry test gas is used.
PO requires an explicit policy unit, canonical atomic conditions, comparability rules and empty-set convention. Policy hashes, enum names and calldata are not substitute condition sets.
Existing source-based correctness manifests and Foundry snapshots remain supplementary historical evidence. No supplementary security metric replaces the seven primary parameters.

## Prioritized research gaps

1. P0: Specify PEC measurement boundary, NE evaluation unit, canonical PO condition sets, and ARR/RC eligibility protocol.
2. P0: Restore pinned Foundry/Node/npm toolchain; rerun existing validator and correctness checks in fresh outputs; retain coverage failure logs.
3. P1: Resolve baseline B/C guard taxonomy through versioned derived classifications; preserve raw UNKNOWN_FAILURE labels.
4. P1: Capture policy-only gas, effectiveGasPrice and evaluation counters in an independently versioned off-chain measurement harness.
5. P1: Extend state-accounting/trace evidence and full-corpus execution; keep 1000 definitions separate from pilot observations.
6. P2: Collect preregistered repetitions/order and path-matched comparisons; include V3/CRE as a separate stratum.
7. P2: Specify SCOPE and semantic baseline E before any improvement claim; production security edits require separate approval.
