# Independent validation: paired OBER outcome-enforcement ablation

## Scope and preservation

This correction preserves the prior 60-scenario adapted-TOU versus OBER experiment and all its files. The 15 paired cases below reuse the existing ten cumulative-outflow violations and five cumulative controls. They are added as a separate validation artifact; they do not replace, renumber, or increase the reported sample size of the prior 60-scenario experiment.

The implementation is research-only. No production account, V2/V3 logic, SIVA, replay protection, EBAQ, or SCOPE code was changed. The E/F-style comparison uses the same `ContractGuardControlFlowAccount` source and constructor settings except for the `enforceOutcomes` boolean: both arms disable the external path guard and enable the same internal path guard. The source-level branch toggled is the call to `_validateOutcomes` after target calls and internal-path validation.

## Execution ordering and prechecks

The prior 60-scenario experiment contains 30 financial-violation scenarios. In its OBER arm:

- **20 single-transfer violations** are rejected during `Phase4PolicyValidator.validateCalls`, before any target call. These are the ten transfers exceeding the historical maximum and ten transfers exceeding their lower owner-signed maximum.
- **10 cumulative-outflow violations** consist of individually permitted transfers whose sum exceeds the signed maximum. Their batch shape passes the precheck; target transfers execute; `_validateOutcomes` then raises `MaxSpendExceeded`; the isolated self-call rolls back token effects while the outer account records evidence and a strike.

These counts are scenarios, not case-arm observations. The distinction is visible in `Phase4PolicyValidator._validateTransfer` and `ContractGuardControlFlowAccount.executeIsolated`. The cumulative-only paired ablation specifically isolates the latter post-execution behavior. In that paired test, all ten violation cases pass prechecks and reach the instrumented token in both arms. The raw Foundry trace shows every expected target transfer in the enabled arm before `PolicyViolation(1, ...)`; final balances and event observations show rollback. The test's `MaxSpendExceeded` outcome is reached only after the internal path check and target-call loop.

## Matched design

Each arm uses the same declared benign training profiles for the same two- and three-call transfer shapes, the same signed policy, amount vector, recipient, agent, owner key, nonce, time window, target implementation, precheck code, and per-pair starting balances. `vm.snapshotState` restores the shared token and account state between arms. Both arm-specific account instances are funded to 10,000,000,000 token base units before evaluation. The signatures are independently formed over their respective account addresses, with the same owner and the same intent contents. Each resulting nonce is consumed once.

Training profiles are observed and frozen in `setUp` before the held-out test methods run. Profiles are account-context-specific because the instrumentation deliberately fingerprints the calling account. This is a fixed synthetic training fixture, not an independent training sample or a faithful Trace2Inv profile.

## Observed results

The observation-driven collector parsed 30 actual `AblationObservation` records (15 cases × two arms), matched each to one raw `executeIntent` trace frame, and verified that every requested token transfer appears in that frame (30/30 execution frames). It checked the amounts against the signed bound, validated paired inputs and pre-balances, and recalculated balance deltas, verdicts, nonce use, strikes, violation codes, and evidence hashes. It does not infer the result from the emitted expected classification; it checks that label against the sum of the observed transaction input amounts and then classifies from that calculation.

| Metric | OBER disabled | OBER enabled |
|---|---:|---:|
| Framework policy-violation prevention on cumulative cases | 0/10 (0%) | 10/10 (100%) |
| OBER-specific incremental prevention | — | 10/10 (100%) |
| False-positive rate on compliant controls | 0/5 (0%) | 0/5 (0%) |
| Compliant success | 5/5 (100%) | 5/5 (100%) |

For the OBER-disabled arm, prohibited effects persisted in **10/10** violation cases: the measured account debit and recipient credit each equaled the sum of transfers. For the OBER-enabled arm, prohibited effects were rolled back in **10/10** cases: both measured balance deltas were zero, each execution returned a failed verdict, and each case recorded one strike, a nonzero evidence hash, and `MaxSpendExceeded`. All individual transfers were below their historical maximum; the violation was cumulative relative to the owner-signed bound.

All ten violation cases are **synthetic signed-policy-violation scenarios**, not independently demonstrated exploits against vulnerable contracts. The same is true of all 30 violation scenarios in the preserved 60-case workload. No genuine exploit attempts were evaluated, so an exploit-blocking rate against genuine exploits has no applicable denominator. The five controls are synthetic compliant executions. No population-level inference is warranted; repeated deterministic runs are not treated as independent samples. This is a bounded framework-level prevention result for the defined cumulative policy workload, not an exploit-blocking-rate result for a vulnerability benchmark.

## Independent integrity checks

The raw trace, generated CSV, and JSON are linked by SHA-256 in `artifact-manifest.json`. The collector also records source hashes and hashes for the preserved Phase 4 raw trace and observations CSV. The prior 60-scenario evidence files remain present and unchanged by this correction.

Selected hashes:

| Artifact | SHA-256 |
|---|---|
| Paired raw Foundry trace | `f2e3755d7f5963f50dfe40e1a4ba276082978603cf86c4c3da03713e1108e7f3` |
| Paired per-arm observations CSV | `6975009ee5a808e69c9f35f5e3bd636473a6b2c2842d139d9c946a8205d1b9cb` |
| Paired result JSON | `2153811d13ebb24a8d51e7c1f4697d184a0f1ff0c777f351b1cfe820c321a51b` |
| Preserved 60-case raw trace | `9863c443a79979d7b86f947ec5753df0aeff4e6d25cccc4ae9f711a77a3acbc3` |
| Preserved 60-case observations CSV | `c79e5bf8bd237789c3e7506ae2eed5047c9c0e53eb728415b33b6dfcc83ebbf7` |
| Full regression log | `4f50652b222a4cdb894d5660ce34cfff61eb2cfff72ffdb3f97a7e60379db963` |

Toolchain: Foundry **1.10.1** (commit `7c15a1dd0ca75f2b4d6d7961ac55aacbe5cf6378`), Solidity **0.8.26**.

An independent second pass over `observations.csv` recomputed each sum and balance delta, confirmed the paired workload keys and starting balances, and obtained the same four metric numerators and denominators. No transaction-receipt gas is claimed; Foundry trace gas is harness gas.

## Tests and reproducibility

Commands from the repository root:

```sh
cd contracts
forge fmt --check test/research/OBEROutcomeAblation.t.sol
forge test --root . --match-path test/research/OBEROutcomeAblation.t.sol -vv
forge test --root . --match-path test/research/OBEROutcomeAblation.t.sol -vvvv \
  > ../reports/ober-outcome-ablation/raw-trace.txt 2>&1
cd ..
python3 scripts/collect_ober_outcome_ablation.py \
  reports/ober-outcome-ablation/raw-trace.txt \
  reports/ober-outcome-ablation \
  --test-source contracts/test/research/OBEROutcomeAblation.t.sol \
  --account-source contracts/research/ContractGuardControlFlowAccount.sol \
  --validator-source contracts/src/policies/Phase4PolicyValidator.sol \
  --token-source contracts/research/InstrumentedPathERC20.sol \
  --prior-trace reports/adapted-tou-ober-workload-trace.txt \
  --prior-observations reports/adapted-tou-ober-workload-observations.csv \
  --regression-log reports/ober-outcome-ablation/full-regression.txt
cd contracts
forge test --root .
```

Observed validation: the focused ablation passed **2/2 tests**. The complete Foundry regression passed **857 tests, 0 failed, 2 skipped**, across 55 suites. Compilation produced existing shadowing/mutability warnings. Foundry also warned that its global signature cache under `/home/rootmaster/.foundry/cache` was read-only; outputs and cache for these runs were directed to `/tmp` where applicable. No production contracts changed.

During harness development, one test run failed because an assertion incorrectly expected OBER-disabled execution to fail on a policy violation. The raw call trace and source semantics showed that this arm should succeed and retain the cumulative transfers. The assertion was corrected; the final raw trace and all reported observations come from the passing run. This was a harness expectation error, not an excluded experimental observation.

## Findings resolution and remaining limitations

| Finding | Status | Evidence / limitation |
|---|---|---|
| Precheck rejection conflated with OBER rollback | Resolved | Prior workload separated 20 single-transfer precheck rejections from 10 cumulative post-execution rollbacks. |
| Existing E/F test only checked constructor flags | Resolved for cumulative cases | New paired test executes ten existing cumulative violations and five controls with only outcome enforcement toggled. |
| No proof violations reached target in both arms | Resolved for these cases | Raw trace contains target transfer calls before postcondition failure; OBER-off balances show persistent debit/credit. |
| Authorization, replay, prechecks, state, or target confounded | Resolved within this bounded harness | Same owner, intent contents, agent, nonce per pair, target behavior, validator, internal-path setting, and snapshot-restored state; account addresses necessarily differ and signatures bind each address. |
| Genuine exploit status unclear | Disclosed | The 10 cases are synthetic signed policy violations, not vulnerability exploits. Genuine exploit denominator: not applicable / none demonstrated. |
| Preregistered freeze of this correction run | Limitation remains | Workload is inherited from the preserved Phase 4 corpus and training freezes in test setup. The paired correction protocol/source manifest was not committed before the first exploratory run, so no preregistration claim is made. |
| Trace2Inv equivalence | Limitation remains | This is an IntentLock outcome-enforcement ablation on instrumented mock ERC-20s, not a faithful Trace2Inv reproduction or a comparison to its published benchmark. |

**Scientific verdict:** The paired evidence supports a narrow, auditable claim: for these ten predeclared cumulative mock-token policy violations, disabling OBER allowed all prohibited transfers to persist, while enabling OBER rolled back all ten after target execution; both arms accepted all five compliant controls. It does not support a general exploit-prevention claim, a population estimate, or a Trace2Inv reproduction/improvement claim.
