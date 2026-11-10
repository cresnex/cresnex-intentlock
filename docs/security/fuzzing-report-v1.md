# Fuzzing Report v1

## Freshly run

Forge 1.9.0; Solidity 0.8.26 compiler; offline; local fixtures; outputs in `/tmp/intentlock-s1-out` and cache in `/tmp/intentlock-s1-cache`.

| Target | Result |
|---|---|
| `test/unit/CresnexIntentLockAccountV2.t.sol` | 12 passed, 0 failed, 0 skipped |
| `test/research/ScopeV12.t.sol` | 66 passed, 0 failed, 1 skipped; includes 34 differential, 13 inherited-security and 19 shape-differential tests. Skip is `testOpcodeTraceOriginalRegressions`. |
| `test/invariant/IntentLockV2Invariant.t.sol` | 4 invariants passed; 128 runs / 4,096 calls / 0 handler reverts |
| `test/research/ScopeV12Invariant.t.sol` | 4 invariants passed; 128 runs / 4,096 calls / 0 handler reverts |
| `test/research/ScopeSecurityDriverConformance.t.sol` | 2 passed, including ordinary target failure event/evidence binding and policy violation/quarantine matching |

The SCOPE shape differential included `testFuzzRawAssetWordEquivalence` (256 runs) and `testFuzzSwapShapeEquivalence` (256 runs). Both passed. The project config declares 256 general fuzz runs, 128 invariant runs and depth 32. The invariant handlers invoked 4,096 calls each. Forge did not print a seed; no seed was explicitly fixed. Do not claim seeded reproducibility.

## Commands used

Replace `<TEST_PATH>` with each path in the table above:

```bash
GIT_CONFIG_COUNT=2 \
GIT_CONFIG_KEY_0=submodule.contracts/lib/forge-std.update GIT_CONFIG_VALUE_0=none \
GIT_CONFIG_KEY_1=submodule.contracts/lib/openzeppelin-contracts.update GIT_CONFIG_VALUE_1=none \
$HOME/.foundry/versions/foundry-rs/foundry/v1.9.0/forge test \
  --root outputs/intentlock-sdk-phase1/development/contracts --offline \
  --match-path '<TEST_PATH>' \
  --out /tmp/intentlock-s1-out --cache-path /tmp/intentlock-s1-cache -vv
```

Tool discovery: Forge and Anvil were available at `[LOCAL_PATH]`; they were not on `PATH`. Slither, Echidna and Medusa were not installed/on `PATH`; not run. No tool or dependency was installed. Foundry printed a missing-dependency warning but skipped submodule updates; compilation succeeded for the successful targets.

## Full-suite status

Attempted `forge test --root ... --offline --out /tmp/intentlock-s1-out --cache-path /tmp/intentlock-s1-cache -q` with a 300-second timeout. Forge began compiling 39 files; the command timed out (exit 124) before reporting test results. This is **NOT RUN TO COMPLETION**, not a failure or pass. The previously reported 691 Solidity tests are historical baseline evidence, not a fresh count from this audit.

## Coverage limits

Generated inputs exercised amount boundaries, array bounds, swap shape/membership positions, dirty address words and wrong-chain mutation. These campaigns did not cover all arbitrary calldata, all token behaviors, adversarial external targets, all ABI selectors, outer-OOG boundaries, economic/MEV attack conditions or every policy-module combination. A finite fuzz run cannot establish absence of vulnerabilities. Formal verification: **NOT RUN**.
