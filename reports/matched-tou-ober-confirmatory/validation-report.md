# Matched TOU–OBER confirmatory comparison

Date: 2026-12-12  
Scope: local Foundry research fixtures only; no public deployment.

## Result summary

This controlled three-arm run used the same research account implementation and common SIVA signature checks, nonce/replay protection, pre-execution validator and isolated execution frame. Arms A and B had the OBER toggle disabled; arm C enabled only the account's post-execution outcome enforcement. Adapted TOU was enabled only for B in the research ERC-20 fixture, where each outgoing transfer was rejected when `amount > max(training outflows)`. That wrapper is an adaptation, not Trace2Inv's original instrumented runtime.

| Metric | A: common baseline | B: adapted per-transfer TOU | C: IntentLock OBER |
|---|---:|---:|---:|
| Financial-policy violation prevention | 0/4 (0%) | 1/4 (25%) | 4/4 (100%) |
| False-positive rate | 0/6 (0%) | 1/6 (16.67%) | 0/6 (0%) |
| Compliant transaction success | 6/6 (100%) | 5/6 (83.33%) | 6/6 (100%) |
| OBER post-execution rollback effectiveness | n/a | n/a | 4/4 (100%) |
| Pre-execution rejection records | 0/12 | 0/12 | 0/12 |
| Attack cases passing common prechecks and reaching a target | 4/4 | 4/4 | 4/4 |

The primary denominator comprises four in-scope cases independently realized as violations in A by measured net account debit above the signed maximum. Prevention requires no prohibited final debit in the measured arm state. The OBER arm had all four target executions reach the outcome check, then returned MaxSpend violation code 1, restored the account/recipient balances, and persisted nonzero evidence with one strike. Thus the four OBER preventions are post-execution rollbacks, not pre-execution rejections.

The adapted TOU arm blocked the matched `101 > 100` transfer. It missed three other observed policy violations: a signed cap below the historical maximum, cumulative transfers where each transfer remained below the learned maximum, and a same-token outflow partly offset by an inflow while net debit still exceeded the signed maximum. It also rejected the compliant `120` transfer whose signed maximum was `150` while the learned historical maximum was `100`; that is the one false positive among six compliant controls.

## Per-case observations

| Scenario | A baseline | B adapted TOU | C OBER |
|---|---|---|---|
| `matched_limit_plus_one` | Harm persisted | Runtime rejection; no harm | OBER rollback |
| `matched_limit_equal` | Success | Success | Success |
| `matched_limit_minus_one` | Success | Success | Success |
| `signed_limit_below_history_violation` | Harm persisted | Harm persisted | OBER rollback |
| `signed_limit_below_history_compliant` | Success | Success | Success |
| `signed_limit_above_history_compliant` | Success | False-positive rejection | Success |
| `cumulative_outflow_violation` | Harm persisted | Harm persisted | OBER rollback |
| `cumulative_outflow_at_limit` | Success | Success | Success |
| `same_token_net_spend_at_limit` | Success | Success | Success |
| `same_token_net_spend_violation` | Harm persisted | Harm persisted | OBER rollback |
| `unsupported_third_party_rebase` | Out-of-scope harm persisted | Out-of-scope harm persisted | Out-of-scope harm persisted |
| `ordinary_target_failure_after_transfer` | Ordinary target failure; state restored | Same | Same |

The same-token cases use the frozen OBER/account-balance-delta interpretation of spend: outflow 110 and inflow 60 yields net debit 50 (compliant at the signed cap); outflow 110 and inflow 20 yields net debit 90 (violation). TOU independently checks each outgoing transfer against the learned per-transfer maximum of 120. This makes the distinction between gross transfer size and net account spend explicit.

The unsupported rebase reduced a third-party balance from 100 to 40 while the controlled account's own balance stayed unchanged. It was intentionally out of scope for the account-centric policy metric and was not prevented by any arm (0/1 in each arm). The ordinary target failure occurred after an initial token transfer call; the shared isolated frame restored balances, and no policy strike was recorded. It is excluded from attack and compliant-control denominators.

## Evidence, validation and failures

- Frozen protocol v2: SHA-256 `b86480e4f332a6496fe9940315f161469649cca76e8ba72d01842b94142a32ce`. The earlier v1 protocol and failed compile preflight remain preserved; v2 changes no workload or metric rules and updates the corrected test-source hash before observation collection.
- Raw Foundry trace: SHA-256 `31e376d94fe7ab7aa1e08722d858c8539254a80be7e76dfedaa2b5bf01be07a7`.
- Raw trace has 36 emitted observations; the collector verified 12 cases with one observation per arm, matching inputs, nonce consumption and paired starting balances. Independent recalculation from the CSV/raw trace reproduced the reported numerators and denominators.
- Seven frozen source/config hashes in the protocol validate. The account and validator source files are unchanged; all new executable code is under `contracts/research` and `contracts/test/research`.
- Focused Foundry suite: 5 test methods passed, 0 failed, 0 skipped. The test's `expectCall` assertions verified target entry; all four A/B/C attack observations report prechecks passed and target reached. For OBER attacks, violation code/evidence and restored state verify the later postcondition rollback.
- A later full repository Foundry run completed: **866 passed, 0 failed, 2 skipped** across 57 suites. The earlier interrupted attempt is retained as `full-regression-incomplete.txt`; the completed run is retained as `full-regression-passed.txt`. Repeated deterministic executions are not counted as new attack scenarios.
- `forge fmt --check` on the two new Solidity files reported formatting diffs. No formatting changes were applied after the source hash was frozen. This is a style-check failure, not a Solidity compile/test failure.
- An earlier v1 compile preflight failed before any case execution because a test helper omitted two arguments. It is preserved in `failed-compile-preflight.txt`; v2 corrected only that test plumbing. The first collector drafts failed while writing derived CSV/figure outputs and were corrected; raw trace and protocol were not changed. Final collection completed with zero invalid cases and zero unexpected observation mismatches. The final collector hash is in `artifact-manifest.json`.
- A development smoke invocation of the deterministic tests occurred before protocol freeze and printed only the test summary, not per-case observations. The confirmatory trace was collected only after v2 was frozen. This prior smoke exposure weakens strict preregistration and is disclosed; it is not represented as a blind study.
- Receipt gas was not measured. Foundry suite gas is aggregate test-harness gas and is not reported as transaction gas.

## Reproduction

From the repository root:

```sh
forge test --root contracts \
  --match-path test/research/MatchedTOUOBERConfirmatory.t.sol -vvvv \
  > reports/matched-tou-ober-confirmatory/raw-trace.txt 2>&1
python3 scripts/collect_matched_tou_ober.py \
  reports/matched-tou-ober-confirmatory/raw-trace.txt \
  reports/matched-tou-ober-confirmatory/protocol.json \
  reports/matched-tou-ober-confirmatory
```

The collector refuses a protocol/source-hash mismatch, malformed/duplicate/missing arm observations, nonmatching paired starts or a workload that differs from the frozen manifest. It computes outcomes from measured states and event evidence; expected classifications are retained as validation fields.

## Interpretation and limitations

This is a bounded deterministic mock-contract comparison with four distinct in-scope violation scenarios and six compliant controls. The four attacks are not a random sample of a broader exploit population; repeated arms are paired measurements, not independent attack samples. The training profiles each contain only three synthetic amounts. The TOU runtime is a mock-token `_update` hook implementing the published per-transfer predicate; it maps transfers into one synthetic outflow context. The original artifact keys bounds by target function and type. See `tou-semantics-audit.md`. This is not a faithful Trace2Inv software reproduction. Both arms use distinct account addresses and therefore distinct EIP-712 signatures, but the same account source, signer, agent, call/policy semantics, nonce, and snapshot-restored state.

The research token’s TOU configuration setter is unrestricted; this adapter is suitable only for the controlled local fixture and is not a deployable security guard.

The observed 4/4 OBER prevention supports only the claim that OBER prevented these four frozen account-level policy violations in this local fixture. It does not imply universal protection, historical exploit blocking, or superiority on other workloads. Do not compare these local percentages with Trace2Inv's published 17/27 result.
