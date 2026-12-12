# ContractGuard inspired Phase 2 validation

Phase 1 sources, raw results, CSV/JSON, and the `ContractGuardComparative` gas snapshot are retained unchanged. Phase 2 writes to `reports/contractguard-phase2/` and `contracts/snapshots/ContractGuardPhase2.json`.

## Audit of the Phase 1 profile

`ContractGuardComparativeAccount._pathFingerprint` hashes account/chain context, policy module, call count, ordered call index, previous selector, target, selector, and value. It observes the account's external call list. It does **not** observe branches inside the target, internal function calls, return-data dependent paths, or nested EVM call stacks. The Phase 1 name “path guard” therefore means external call-context membership in that experiment.

## Phase 2 arms

| Arm | Comparator |
|---|---|
| A | Authorization/replay and pre-execution checks; no path guard or OBER outcome checks (research copy) |
| B | Existing external call-context guard (Phase 1 comparator) |
| C | Existing deployable V2 implementation with OBER |
| D | External call-context guard plus OBER |
| E | Adapted internal control-flow profile; OBER off |
| F | Adapted internal control-flow profile plus OBER |

The improved adapted detector uses explicit Solidity basic-block tags in research-only router, ERC-20, and ERC-4626-shaped mock contracts. Each mock exposes an `executionPath()` digest that includes method entry, manually tagged branch blocks, and caller context where applicable. The account combines those observed paths with its signed call context and ordered call list. The owner adds a profile from an actual benign mock execution and freezes it before the held-out tests. Internal-guard accounts reject targets that do not expose a nonzero instrumented path.

This is **not a faithful ContractGuard reproduction**. The profile is manually instrumented at selected Solidity blocks; it is not generated from EVM bytecode, Ball–Larus edge numbering, full acyclic-path profiling, broad contract corpus, nor the paper's training/evaluation protocol. It also does not reconstruct the complete nested EVM call stack. The detector is an adapted control-flow comparator suitable for this bounded fixture study.

## Workload and interpretation

The deterministic tests cover swaps, a same-internal-path output shortfall, an abnormal wrong-recipient branch, an unseen compliant branch, an ordinary target revert, direct asset spending with a protected-balance floor, runtime allowance excess, and ERC-4626-shaped share shortfall. The swap's target, selector, calldata, policy, owner, agent, nonce, and starting state are fixed across matched branches. The output shortfall changes only a nonzero output amount, so its manually instrumented branch trace remains the trained trace. Wrong-recipient, alternate-compliant, excessive-allowance, and too-few-share behaviors change their tagged internal paths.

The uninstrumented and instrumented router happy paths are compared with enforcement disabled. This validates their tested token deltas and output effects for that workload; it is not general behavioral equivalence across all router inputs or failures.

## Reproduction

From repository root:

```bash
cd contracts
forge fmt --check research/ContractGuardControlFlowAccount.sol research/InstrumentedUniswapV3Router.sol research/InstrumentedPathERC20.sol research/InstrumentedPathERC4626Vault.sol test/research/ContractGuardPhase2.t.sol
forge build
forge test --match-contract ContractGuardPhase2Test -vv
forge test --json --match-contract ContractGuardPhase2Test > ../reports/contractguard-phase2/raw-forge.json
cd ..
python3 scripts/contractguard/collect_phase2.py \
  --input reports/contractguard-phase2/raw-forge.json \
  --output-prefix reports/contractguard-phase2/results
forge test
make web-check
```

The collector writes per-case CSV and JSON with test status, execution gas snapshots, precheck/target reachability, internal path change/detection, financial violation detection, prevention, compliant success, false positives, rollback, evidence event/record persistence, and target-failure classification. JSON records toolchain, source hashes, per-arm denominators/rates, raw Foundry test statuses, and limitations.

All accounts and instrumented mocks are research/test artifacts. No production-facing account, validator, SIVA, replay, OBER, EBAQ, SCOPE v1.2, deployment, or manuscript is modified by this phase.
