# Algorithm improvement report

Evidence labels: **MEASURED** = newly observed gas/measurement; **TESTED** = executed finite automated checks; **FORMALLY PROVED** = solver-verified with reviewed assumptions (none here); **INFERRED** = source/logic analysis; **NOT VERIFIED** = not executed, unavailable, or outside the tested model. Paper-reported results are not locally MEASURED.


## Result
The corrected original baseline reproduces at **543 passed / 0 failed / 1 skipped**, and its research suite at **177 / 0 / 1**. The expanded final suite is **676 / 0 / 2**, research **281 / 0 / 2**. These are current runs, not borrowed historical counts. One candidate encoding-order regression was found and fixed without changing its assertion. No observed security mismatch remains in the final tested scenarios.

Only SCOPE received an algorithm implementation change: a new opt-in v1.2 research account/validator. SIVA, OBER and EBAQ were audited and receive stronger test evidence; their implementation behavior was preserved. No unsubstantiated code optimization was invented for those security boundaries. The candidate account matches the existing accounts after normalizing names/imports/comments/whitespace; policy-validator changes remain the substantive implementation difference (audit-evidence/normalized-account-comparison.json).

## Controlled experiment
- solc **0.8.26**, optimizer **200**, **via IR**, EVM **Cancun**; full resolved settings and Forge version archived.
- Same-address snapshot restoration, same token/router/receiver fixtures, same block state and signed payload bytes across V2/v1/v1.1/candidate. Account/validator/tokens/router/receiver addresses and storage are cooled with vm.cool. Exactly **5,000,000 gas** forwarded on every measured call, asserted by the harness.
- Account-call gas = `vm.lastCallGas().gasTotalUsed`, with refunds recorded separately. Signature creation, deployment, assertions, setup strikes/replay prerequisites and comparison logic are outside that frame. Foundry calls this helper deprecated in favor of lastFrameGas; the installed version and returned struct are recorded and the same helper is used throughout.
- 18 matched scenarios × 4 policy accounts = **72** observations. Seven common single-call signature-only observations bring the measured total to **79**; **11** unsupported/weaker-interface baseline rows are explicit N/A. Signature-only is not treated as security-equivalent.
- Two final runs produce identical gas/outcome rows (audit-evidence/matrix-repeat-check.json). Decisions/evidence, recorded log hashes, selected state digests and refunds are asserted equivalent inside each policy-account comparison, not inferred from gas alone.
- Deployment is a separate gasleft-defined **CREATE region**, including account constructor/immutable validator creation and code deposit, excluding transaction intrinsic/calldata fees and caller dispatch outside the region. It is not receipt gas.
- **Full transaction-receipt gas: NOT VERIFIED / not measured. Execution submission/mining latency: NOT VERIFIED / not measured.** No node was started and nothing was broadcast, deployed to a network, pushed or published. Test-VM CREATE instructions are ordinary local test setup, not a network deployment. Test-suite duration is not presented as transaction latency.

## Account-call measurements — MEASURED
Gas Saving (%) = (V2 gas − implementation gas) / V2 gas × 100. Negative values are regressions, not improvements.

| Workload | V2 | v1 | v1.1 | candidate | Candidate saving vs V2 |
|---|---:|---:|---:|---:|---:|
| token-transfer | 104,276 | 104,276 | 104,276 | 104,371 | -0.0911% |
| native-transfer | 97,499 | 97,499 | 97,499 | 97,567 | -0.0697% |
| erc20-approval | 96,346 | 96,346 | 96,346 | 96,448 | -0.1059% |
| swap-2-early | 202,882 | 203,130 | 201,711 | 200,972 | +0.9414% |
| swap-8-late | 274,132 | 271,841 | 266,739 | 264,272 | +3.5968% |
| swap-8-early | 267,130 | 267,017 | 265,959 | 264,272 | +1.0699% |
| ordered-batch | 107,656 | 107,656 | 107,656 | 107,758 | -0.0947% |
| invalid-signature | 33,572 | 33,572 | 33,572 | 33,667 | -0.2830% |
| nonce-replay | 12,422 | 12,422 | 12,422 | 12,422 | +0.0000% |
| overspend-rollback | 385,320 | 383,029 | 377,927 | 375,460 | +2.5589% |
| native-target-failure | 72,929 | 72,929 | 72,929 | 72,997 | -0.0932% |
| third-strike-quarantine | 390,242 | 387,951 | 382,849 | 380,382 | +2.5266% |
| post-quarantine-rejection | 7,613 | 7,613 | 7,613 | 7,613 | +0.0000% |
| wrong-recipient-rollback | 390,461 | 388,170 | 383,068 | 380,601 | +2.5252% |
| ordered-call-mutation | 24,468 | 24,468 | 24,468 | 24,570 | -0.4169% |
| policy-substitution | 28,562 | 28,562 | 28,562 | 28,657 | -0.3326% |
| wrong-chain | 10,065 | 10,065 | 10,065 | 10,065 | +0.0000% |
| unsigned-recipient-mutation | 23,844 | 23,844 | 23,844 | 23,939 | -0.3984% |


The final late-eight-asset successful swap is **3.5968%** cheaper than V2 and **0.9249%** cheaper than v1.1. The validator-only regression is 10,775 → 8,281 gas (23.1462%); these are different measurement boundaries and must not be substituted for one another.

Candidate non-Swap overhead and SCOPE v1's two-asset regression remain in the table. No aggregate percentage is reported across unlike decisions or security models. Invalid/replay/quarantine rejection costs cannot be pooled with successful execution costs.

## CREATE-region measurements — MEASURED, not receipt gas
| Implementation | CREATE-region gas |
|---|---:|
| signature-only | 333,624 |
| V2 | 6,116,436 |
| SCOPE-v1 | 6,175,236 |
| SCOPE-v1.1 | 6,161,375 |
| SCOPE-v1.2-candidate | 6,175,836 |


Candidate adds +14,461 CREATE-region gas versus v1.1. `AlgorithmEvaluation` also logs an earlier broad setup/creation region; those DEPLOY lines include fixture assignment overhead and are diagnostic only. The table and CSV use the dedicated AlgorithmDeployment measurement instead.

## Historical claims independently checked
- 543/0/1 and 177/0/1: reproduced on the corrected baseline, before including new test classes. Baseline full command excludes only new `ScopeV12|Algorithm` classes; the original test inventory remains present.
- 4.17%: reproduced as **4.1659%** on the original **warm ordinary-target-failure** eight-asset harness, 184881 → 177179 gas. It is not a receipt-gas result or a universal swap result.
- Pilot 6/6: six historical journal flags inspected, not replayed. Four are policy-stage rejects and two are trace-bearing postcondition cases; this does not establish six current nonzero-movement rollback traces.
- 1000-corpus experiments: not run; the metadata describes preregistered unexecuted definitions. No attack-rate/population inference is made.

## Failure and validation record
A no-op candidate first failed the declared gas-improvement test with identical 10,775 gas. Initial fusion passed that workload but introduced a zero-token/dirty-recipient revert-priority mismatch (InvalidPolicy vs empty decoder revert). Exact-error regression failed before the correction and passes afterward. Both failing artifacts and rejected source are retained. Intermediate full runs made while the candidate was still unoptimized are explicitly retained as intermediate evidence, not final baseline/proof results.

Full-suite, research-suite, 2048-run seeded shape/raw-calldata fuzz, additional seeded malformed-input fuzz, stateful invariants, optional opcode tests, targeted formatting and build results are archived under audit-evidence. Missing Slither/Aderyn/Halmos/Certora checks are NOT RUN. Frontend lint/typecheck/build are NOT RUN because node/npm are unavailable and no frontend was changed.

## Verdict and exact contribution work remaining
| Algorithm | Verdict | Remaining work to substantiate stronger claims |
|---|---|---|
| SIVA | READY FOR RESEARCH EVALUATION | Prove strict nonce/domain/call-binding properties with reviewed crypto/callee assumptions; do not claim a new authorization primitive or contract-owner signature support |
| SCOPE | READY FOR RESEARCH EVALUATION | Candidate is workload-specific; reduce or justify non-Swap/deployment regressions, formally validate raw-ABI equivalence and resource assumptions, add matched receipts only under new authorization |
| OBER | READY FOR RESEARCH EVALUATION | Complete token/native/allowance formal model, nonzero-movement witnesses and unknown-callee/reentrancy coverage; test nonstandard token classes before extending guarantees |
| EBAQ | READY FOR RESEARCH EVALUATION | Prove evidence/strike/quarantine transitions including admin recovery and arithmetic boundaries; characterize gas-completion and bounded-revert-hash forensic limits |

“Ready” refers only to honest evaluation of this finite research package. **Formal verification is BLOCKED; production readiness and superiority over published systems are NOT VERIFIED.** No production implementation was replaced. Remaining performance regressions are documented tradeoffs; no observed security regression was left unresolved.
