# Phase 3 experimental validation report

## Validation state

Frozen protocol SHA-256: `09955e46cd901c742c215887ad9ca9337c472dd9b3637929767db6538b04f5a1`.
Foundry tests in collected suite: 28 passed; 0 failed.
Case rows: 96 (16 scenario IDs × six arms).
No failed tests are accepted by the collector; collection aborts if any expected test fails or is missing.

## Per-arm outcomes

| Arm | Financial recall | Prevention | False positive | Compliant success | Path anomaly detect | Evidence event | OBER record | Mean Foundry gas | Mean paired gas overhead |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A | 0/9 (0.000) | 0/9 (0.000) | 0/6 (0.000) | 6/6 (1.000) | 0/7 (0.000) | NA | NA | 211424 | 0 |
| B | 0/9 (0.000) | 0/9 (0.000) | 0/6 (0.000) | 6/6 (1.000) | 0/7 (0.000) | NA | NA | 217705 | 6281 |
| C | 9/9 (1.000) | 9/9 (1.000) | 0/6 (0.000) | 6/6 (1.000) | 0/7 (0.000) | 9/9 (1.000) | 9/9 (1.000) | 317942 | 106519 |
| D | 9/9 (1.000) | 9/9 (1.000) | 0/6 (0.000) | 6/6 (1.000) | 0/7 (0.000) | 9/9 (1.000) | 9/9 (1.000) | 292471 | 81048 |
| E | 6/9 (0.667) | 6/9 (0.667) | 1/6 (0.167) | 5/6 (0.833) | 6/7 (0.857) | 6/6 (1.000) | NA | 224939 | 13515 |
| F | 9/9 (1.000) | 9/9 (1.000) | 1/6 (0.167) | 5/6 (0.833) | 6/7 (0.857) | 9/9 (1.000) | 3/3 (1.000) | 250814 | 39390 |

## Mechanism controls

| Control | Result | Assertions |
|---|---|---:|
| SIVA_tampering | tamper_rejected_before_nonce | 1/1 |
| replay_exact_reuse | exact_replay_rejected_after_success | 1/1 |
| EBAQ_violation_record | event_and_record_persisted | 1/1 |
| ordinary_target_failure | failure_event_without_policy_record_or_strike | 1/1 |

## Interpretation limits

These are deterministic mock-case results, not independent attack samples. Recall and prevention are case-level proportions with exact denominators; repeated execution or Foundry reruns do not increase the independent sample count. No confidence intervals or significance tests are appropriate for this design.
The account-level adapted comparator sees instrumented paths only for explicit call targets. In the nested-token swap excess-spend control, the token's internal path changes while the router's observed path remains normal. Arm E therefore misses that policy violation; F detects it through OBER. This is a concrete limit of the adaptation and must not be described as full internal EVM control-flow coverage.
The account reads target path digests after the call list completes. A later nested call can overwrite an earlier target's digest; internal paths of nested contracts are not independently observed by the account-level comparator.
The result collector uses the frozen case mapping and the suite's explicit state/event assertions to classify each row. Raw traces, exact per-case fixture assertions and gas snapshots are preserved so classifications can be audited; the collector is not a general-purpose trace classifier.
Foundry gas snapshots are reported as harness execution gas. Anvil receipt gas was not collected because it would require deployment of a transaction harness, prohibited by the task. No cross-paper comparison with ContractGuard's published 83.3% result is made.

The plot is `results-metrics.svg`; per-case rows are in `results.csv`, arm rates and exact numerators/denominators are in `results-arms.csv`, and complete metadata/results are in `results.json`.
