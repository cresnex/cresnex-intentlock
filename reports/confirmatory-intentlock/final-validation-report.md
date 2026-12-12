# Final confirmatory IntentLock evaluation and audit

## Verdict

**Conditional pass for the bounded, in-scope mock workload; external validity remains limited.** The frozen, paired run found OBER prevented all ten observed in-scope policy violations, with no false positives in nine compliant controls. It also found one real out-of-scope harmful effect that OBER did not prevent and one predeclared out-of-scope case that failed to execute because its frozen target calldata named the zero address. That failed case is excluded from the out-of-scope prevention denominator and retained as a reported failure.

This is one deterministic confirmatory run over synthetic local fixtures. It does not establish a population rate, general exploit-blocking performance, faithful Trace2Inv reproduction, or universal protection. The result is suitable for a manuscript only with the bounded scope, failed case, semantic no-op behavior, and out-of-scope miss stated explicitly.

## Freeze and preservation

The threat model, 23-case workload, random seed and generator, expected case classifications, ground-truth rules, metric definitions, source hashes, toolchain and prior-artifact hashes were recorded before the first confirmatory test execution. Frozen protocol SHA-256:

`40bb28677661b771fae220336524a38d377d6a4c111ad17f889e72c550cabad0`

The raw trace SHA-256 is `e9785e28a0dbecffbe2d4f652949bdb51bbc8dde3c99ea8ffa9df73a0ccd451e`. The frozen source hashes and hashes of selected Phase 1–4 / TOU artifacts still validate. The earlier 60-case comparison and paired OBER ablation were not edited or replaced.

The compared arms are isolated research accounts using the same account source, authorization, agent, signed calls and policy, paired nonce, precheck code, target fixture and snapshot-restored starting state. The only intended constructor difference is the post-execution outcome-enforcement flag. Production security implementations were not changed.

## Observed outcomes

The raw Foundry trace contains **46 observations for 23 distinct cases**. An independent post-run audit recalculated outcomes from raw token balances, recipient balances, total supply, allowances, nested-target balances, verdicts, strikes, evidence and the frozen rules. It did not use the guard verdict as ground truth.

The fixed seed pseudorandomizes amounts and splits, while the workload deliberately cycles four boundary relations. This is balanced edge coverage, not random sampling: the 16 boundary cases contain eight above-bound attacks and eight at/below-bound controls by design. The hand-authored malicious-token and out-of-scope cases are also mechanism-targeted, so workload selection bias remains a limitation.

| In-scope metric | OBER disabled | OBER enabled |
|---|---:|---:|
| Policy-violation prevention | 0/10 (0%) | 10/10 (100%) |
| False-positive rate | 0/9 (0%) | 0/9 (0%) |
| Compliant success | 9/9 (100%) | 9/9 (100%) |
| Harmful effects persisting among in-scope violations | 10/10 | 0/10 |
| Pre-execution rejections in this batch workload | 0 | 0 |
| Post-execution policy rollbacks | 0 | 10 |

The ten in-scope violations were eight seeded cumulative-boundary violations, one fee-on-transfer short receipt and one residual allowance. In the disabled arm, all ten effects persisted. In the enabled arm, all ten reached target execution and were then rolled back with a policy code, one strike and nonzero evidence. Specifically, the fee token debited 100 units, credited only 90 and burned 10 units of supply without OBER; OBER restored all three measures. The allowance case left 50 units of raw allowance without OBER and zero with OBER.

The randomized boundary set contained eight compliant totals (below or equal to the signed maximum) and eight violating totals (above it). All compliant boundary cases succeeded in both arms. The nested callback was attempted in both arms, failed to reenter, left the thief balance unchanged, and the outer compliant operation succeeded.

## Failures and out-of-scope results

- **Untruthful balance-reader case invalid:** The frozen calldata called `rebaseAccount(token, address(0), -99960)` rather than rebasing the account. The target reverted because the zero address had no balance to reduce. Both arms reported an ordinary target failure; raw account balances did not change. The frozen collector correctly rejected the workload because the declared protected-balance breach was absent. This case is preserved and excluded from all prevention metrics. It was not repaired or rerun after observing the result.
- **Actual out-of-scope miss:** In the valid third-party rebase case, a victim balance fell from 100 to 40 and total supply fell by 60. OBER accepted the operation in both arms because the effect changed an unrelated holder’s balance, outside its account-centric signed outcomes. Thus the observed out-of-scope prevention result is **0/1**; one other planned out-of-scope case was invalid.
- **False-return no-op:** The disabled arm reported success despite no token movement. The enabled arm rejected the unmet signed `minReceive` with a policy strike. This was classified as a semantic target failure, not as a harmful-state attack or compliant false-positive control.
- **Ordinary target revert:** Both arms failed with no policy strike and no financial state change. These observations are kept separate from policy prevention and FPR.

In the frozen workload, no financial violation was rejected before execution: batch shape prechecks passed. This is distinct from the prior 60-case experiment, where 20 single-transfer cases were rejected by prechecks and ten cumulative cases reached the target and were rolled back after execution.

## Collector and independent audit

The pre-frozen collector aborted rather than silently accepting the invalid spoofed-balance case. A separate post-run audit script then checked the frozen source and prior-artifact hashes, recalculated the in-scope results from the raw trace, retained all 46 rows, marked the invalid scenario, and reported the valid out-of-scope miss separately. This post-run audit is explicitly not part of the frozen experiment.

Artifacts:

- [Frozen protocol](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/reports/confirmatory-intentlock/frozen-protocol.json)
- [Protocol hash](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/reports/confirmatory-intentlock/frozen-protocol.sha256)
- [Raw Foundry trace](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/reports/confirmatory-intentlock/raw-trace.txt)
- [All audited observations CSV](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/reports/confirmatory-intentlock/audited-observations.csv)
- [Audited results JSON](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/reports/confirmatory-intentlock/audited-results.json)
- [Audit manifest and hashes](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/reports/confirmatory-intentlock/audit-manifest.json)
- [Frozen collector rejection output](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/reports/confirmatory-intentlock/collector-rejection.txt)
- [Research-only evaluation test](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/contracts/test/research/ConfirmatoryIntentLockEvaluation.t.sol)
- [Frozen protocol generator](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/scripts/freeze_confirmatory_intentlock_protocol.py)
- [Frozen observation collector](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/scripts/collect_confirmatory_intentlock.py)
- [Post-run independent audit script](/home/rootmaster/Desktop/intentlock/cresnex-intentlock/scripts/audit_confirmatory_intentlock_results.py)

## Validation and reproduction

The one focused Foundry execution passed **4/4 test methods**. The raw output includes all emitted observations. The frozen collector’s rejection is a validation finding, not a Solidity test failure. The full regression suite was not rerun because doing so would execute the confirmatory workload a second time; the most recent prior full-suite result remains 857 passed, 0 failed, 2 skipped, before this test file was added. No transaction-receipt gas was measured.

Reproduce into a separate output path without overwriting frozen evidence:

```sh
cd contracts
forge test --root . --out /tmp/confirmatory-replay-out --cache-path /tmp/confirmatory-replay-cache \
  --match-path test/research/ConfirmatoryIntentLockEvaluation.t.sol -vvvv \
  > /tmp/confirmatory-replay-trace.txt 2>&1
cd ..
python3 scripts/audit_confirmatory_intentlock_results.py \
  /tmp/confirmatory-replay-trace.txt \
  reports/confirmatory-intentlock/frozen-protocol.json \
  /tmp/confirmatory-replay-audit
```

The frozen collector command is also in `frozen-protocol.json`; it is expected to reject the invalid spoofed-balance case rather than report a complete workload result.

Selected final artifact hashes:

| Artifact | SHA-256 |
|---|---|
| Frozen protocol | `40bb28677661b771fae220336524a38d377d6a4c111ad17f889e72c550cabad0` |
| Raw Foundry trace | `e9785e28a0dbecffbe2d4f652949bdb51bbc8dde3c99ea8ffa9df73a0ccd451e` |
| Audited observations CSV | `4cc49e464aa7354f4cba8423b51d251741689e2627491800a353a0c7881a8d89` |
| Audited results JSON | `bcc5f1fc0edb783b7b3b3f81719ebe230309d40c35608e79f3c9a2e2d2fa1d27` |
| Frozen collector rejection log | `3e9b569e32af0cd6dfb18b455fa714b04226b3128da8ec133874446916d15438` |

## Publication limitations

The seed produces deterministic mock inputs, not independent random attack mechanisms. The positive in-scope result is conditional on the modeled token observations and account-centric constraints. The out-of-scope victim rebase demonstrates a concrete boundary of that model. The invalid second out-of-scope case weakens coverage of malicious balance reporting, so no conclusion about OBER’s behavior against a successfully executed spoofed-balance attack is supported. The no-op result also shows that low-level target success can differ from meaningful token-operation success when the token returns `false` without state change.

Do not combine these confirmatory metrics with the prior 60-case TOU comparison or prior OBER ablation. Do not compare them to Trace2Inv’s published benchmark.
