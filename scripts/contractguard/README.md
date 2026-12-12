# ContractGuard inspired Phase 1 experiment

This is an adapted, research-only comparison. `ContractGuardComparativeAccount.sol` is copied from V2 so A/B can disable OBER postcondition enforcement without editing deployable V2. Its constructor exposes only the path guard and outcome-enforcement switches. Authentication, EIP-712 commitments, nonce consumption, Phase4 validation, external-self-call isolation, and the outer EBAQ result handler remain shared. C executes the existing `CresnexIntentLockAccountV2` directly; D is the research copy with path membership and OBER both enabled.

The path profile is a frozen set of context-tagged acyclic call-path hashes. Each hash binds chain, account, policy module, call count, ordered call index, prior selector, target, selector, and call value. The benign training path is inserted by the test owner and frozen before held-out trials. An alternative, policy-valid router path is held out to measure the profile's false positive. Financial under-delivery uses the exact trained path, demonstrating that path membership alone does not detect a post-state shortfall.

This does not reproduce ContractGuard's instrumentation, compiler transformation, corpus, or benchmark. It is a small adapted methodology using repository mocks. The test suite inherits existing V2 tests as additional regression coverage; the collector includes only named experimental scenarios in its CSV rows. Gas snapshots are per `executeIntent` call, not whole test/deployment gas.

## Reproduction

From the repository root:

```bash
cd contracts
forge fmt --check research/ContractGuardComparativeAccount.sol test/research/ContractGuardComparative.t.sol
forge build
forge test --match-contract ContractGuardComparativeTest -vv
forge test
forge test --json --match-contract ContractGuardComparativeTest > ../reports/contractguard-phase1/raw-forge.json
cd ..
python3 scripts/contractguard/collect_phase1.py \
  --input reports/contractguard-phase1/raw-forge.json \
  --output-prefix reports/contractguard-phase1/results
```

The CSV has one row per arm/scenario/trial and includes test status, execution gas, precheck/target reachability, detection type, execution blocking, harmful-effect prevention, compliant success, false positives, rollback, returned evidence, persistent violation records/events, and ordinary target failures. The JSON contains the same rows, aggregate counts, per-arm rates, toolchain metadata, and Foundry test statuses. The raw Foundry JSON is retained beside them.

For this Phase 1 slice, use a single deterministic run. The four arms use the same owner, agent, signed policy bounds, nonce per scenario, mock behavior, and starting token balances. Account address necessarily differs across arms and is bound into each EIP-712 intent, so signatures are regenerated per account. The current workload uses ERC-20 tokens and the existing Uniswap V3 mock; the existing ERC-4626 fixtures remain for a later workload expansion. No statistical claim should be made from this slice.
