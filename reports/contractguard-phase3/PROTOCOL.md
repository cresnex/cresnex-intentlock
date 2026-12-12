# ContractGuard inspired Phase 3 experimental protocol

**Status: frozen before Phase 3 result collection.** This file defines the training corpus, held-out case list, arms, metric rules and validation workflow. Any later protocol change requires a dated amendment and a fresh result directory; results before/after an amendment must not be pooled.

## Research question and scope

Compare signed-intent authorization/replay handling and financial outcome enforcement with an external call-context comparator and a manually instrumented internal control-flow comparator on deterministic local fixtures. This is an adapted methodology study. It does not reproduce ContractGuard's bytecode instrumentation, path enumeration, training procedure, benchmarks or published evaluation. No local metric is directly compared with ContractGuard's published 83.3% recall.

All evaluated accounts, tokens, routers and vaults are test-only or research-only local artifacts. No chain deployment is part of the protocol.

## Frozen experimental arms

| Arm | Authorization, nonce, prechecks | External call-context guard | Adapted internal path guard | OBER outcome enforcement |
|---|---|---|---|---|
| A | Same signed V2 semantics | Off | Off | Off |
| B | Same signed V2 semantics | On | Off | Off |
| C | Existing V2 implementation | Off | Off | On |
| D | Same signed V2 semantics | On | Off | On |
| E | Same signed V2 semantics | Off | On | Off |
| F | Same signed V2 semantics | Off | On | On |

For matched cases, use the same owner/agent keys, chain ID, policy and call encoding, nonce value per isolated fixture, timestamp, initial asset/share balances, initial allowance and target behavior. Accounts are independently instantiated; the account address is necessarily included in signatures and context hashes, so signatures are regenerated per arm from the same semantic intent. Training transactions are reverted before held-out measurements. Case order is lexical by stable case ID and each case receives a clean fixture state.

## Frozen profile training corpus

Train E/F only on one benign successful execution per exercised call family: Uniswap-shaped `exactInputSingle`, ERC-20 `transfer`, ERC-20 `approve`, vault `deposit`, and vault `withdraw`. Phase 3’s additional spending/recipient mutations live in `Phase3InstrumentedPathERC20`; the Phase 2 token fixture remains unchanged. Where a family is executed via a composed account intent, train on the complete ordered call list and each resulting instrumented target trace. No held-out case, abnormal branch, policy violation, ordinary revert or compliant alternate-flow case may enter training. Store the exact ordered case IDs and profile digests in the phase3 JSON output. Freeze profiles before any held-out execution.

## Frozen held-out workload

| Family | Compliant controls | Held-out path/policy cases |
|---|---|---|
| Swap | ordinary successful swap; compliant alternate implementation flow where the signed output recipient remains satisfied | same-path insufficient output; wrong-recipient abnormal branch; actual excessive input spend in a nested token call; ordinary target revert |
| Transfer | bounded transfer; transfer with unused balance above protected floor | actual excess spend; abnormal token-side wrong-recipient branch; protected final-balance violation |
| Allowance | bounded approval; zero-residual approval | excessive residual allowance and wrong spender |
| Vault deposit | normal deposit with expected shares | excessive asset pull; same-path too-few shares; wrong beneficiary; residual allowance |
| Vault withdrawal | normal withdrawal to signed receiver | same-path insufficient assets; wrong recipient; excess share burn |

An `unseen_compliant` flow is a false positive only where its final state satisfies the signed policy and differs from the frozen benign trace. Same-path financial cases deliberately preserve the explicit trace tags while violating an OBER postcondition. Ordinary target reverts are reported separately and excluded from violation recall and compliant-success denominators.

## Fixture-equivalence checks

Before outcome collection, compare original and instrumented fixture families with enforcement disabled: (1) Uniswap-shaped router successful swap effects; (2) ERC-20 mint, transfer, transferFrom and approval storage/balance effects; (3) ERC-4626-shaped deposit effects (asset/share balances and allowance); and (4) withdrawal effects (asset/share balances and allowance). Inputs and initial states are paired; assertions compare return values and all relevant balances/allowances. These checks establish equivalence only for the listed inputs and branches.

## Independent security-mechanism controls

Run focused paired experiments independently of path/outcome arms:

* **SIVA:** valid signed intent succeeds; one-field call/policy/chain/signature tamper is rejected before execution, nonce consumption or strike.
* **Replay protection:** successful nonce is rejected on exact replay; a fresh nonce succeeds under identical otherwise-valid intent. Count exact-replay rejection separately.
* **EBAQ:** authenticated OBER policy violation rolls back target state, persists a nonzero evidence record/event and increments the agent strike; ordinary target failure rolls back target state, persists execution-failure evidence, consumes the nonce as specified, and does not increment a policy strike. Exercise threshold crossing/quarantine separately from attack-case outcome rates.

These are mechanism conformance experiments, not independent estimates of security effectiveness.

## Metric definitions

All metrics are ratios of **case outcomes**, not repeated executions. A denominator of zero is `null`, never zero. Report integer numerator and denominator beside every ratio.

* Financial-violation detection recall = held-out financial-policy violations detected by either internal-path rejection or OBER / all executed held-out financial-policy violations.
* Prevention rate = financial-policy violations whose harmful state changes are rolled back / all executed held-out financial-policy violations.
* False-positive rate = compliant held-out cases rejected by a policy/path guard / all compliant held-out cases.
* Compliant success rate = compliant held-out cases completing with expected state / all compliant held-out cases.
* Evidence persistence = detected OBER violations with durable evidence record **and** event / all detected OBER violations. Separately report path-rejection event persistence, execution-failure evidence persistence and policy violation record persistence.
* Adapted path anomaly detection rate = financial-violation cases with a tagged abnormal internal path rejected by the internal path profile / all financial-violation cases with a tagged abnormal internal path. The denominator includes the nested-token branch the account-level comparator cannot observe. Same-path violations and the separately measured unseen-compliant false-positive control are excluded from this denominator.
* Gas overhead = arm case execution gas minus paired A baseline gas for the same case, reported in gas units and percent. For arms whose case behavior is stopped at precheck, gas is labeled precheck/rejection gas; no target execution gas is imputed.
* Receipt gas = `gasUsed` from mined local Anvil transactions for a separately labeled transaction harness. It is not pooled with Foundry test gas or used as a substitute when no comparable baseline receipt exists.

No confidence interval, significance test, or independent-sample inferential test will be applied to one deterministic observation per case. If repetitions are reported for tool stability, they are grouped by scenario and are not counted as independent attack cases.

## Collection and reproducibility

Use the pinned repository `foundry.toml` compiler, optimizer and `via_ir` configuration. Record git revision, dirty status, Forge/solc/Anvil versions, source SHA-256 hashes, profile digests and exact command lines. Store raw Forge JSON before deriving per-case CSV/JSON. The collector must fail on missing or failed expected tests, duplicate case IDs, unknown cases or protocol hash mismatch. Verbose raw traces are required to retain each emitted `Phase3ProfileDigest` event with its frozen profile family.

Required commands from repository root (paths may be adjusted only if the package documents the equivalent command):

```sh
cd contracts
forge fmt --check research test/research/ContractGuardPhase3.t.sol
forge build
forge test --match-contract ContractGuardPhase3Test -vv
forge test --json -vvvv --match-contract ContractGuardPhase3Test > ../reports/contractguard-phase3/raw-forge.json
cd ..
python3 scripts/contractguard/collect_phase3.py --raw reports/contractguard-phase3/raw-forge.json --out reports/contractguard-phase3/results
forge test
make web-check
```

Plots are deterministic derivatives of the frozen per-case CSV and include sample counts in labels/captions. Preserve raw JSON and all failed or unexpected case rows. No results may be removed to improve an arm's score.

## Known validity limits

Manual branch tags can omit real Solidity/EVM paths and do not provide full nested call-stack or bytecode path coverage. The account queries each declared external target's `executionPath()` after the entire call list, so a later nested call can overwrite an earlier target trace; repeated calls to one target are not individually traced. The profile has a small training corpus and fixed test doubles, not production DeFi contracts. The workload is deterministic and adversarially designed, so its case proportions are not a prevalence sample. The arms have separate account deployments to isolate rollback/state, but regenerated signatures and addresses mean byte-identical EIP-712 digests across accounts are not possible. Gas is sensitive to EVM/tool versions and harness structure. This protocol makes no universal-security, production-false-positive-rate, or cross-paper performance claim.
