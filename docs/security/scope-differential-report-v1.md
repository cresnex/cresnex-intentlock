# V2 vs SCOPE v1.2 Differential Report v1

## Design difference

SCOPE v1.2 is an experimental candidate account with a separate immutable policy validator. The intended change is limited to fusing Swap asset-address validation and input/output membership checks in `ScopeV12PolicyValidator._validateSwapAssetsAndMembership`. It reads raw ABI words for comparisons but still executes full `abi.decode` validation later and scans every asset entry to preserve mandatory zero-address checks and revert priority. Execution, nonce, strike, evidence and outcome logic are intended to match V2.

## Fresh differential evidence

Command:

```bash
GIT_CONFIG_COUNT=2 \
GIT_CONFIG_KEY_0=submodule.contracts/lib/forge-std.update GIT_CONFIG_VALUE_0=none \
GIT_CONFIG_KEY_1=submodule.contracts/lib/openzeppelin-contracts.update GIT_CONFIG_VALUE_1=none \
$HOME/.foundry/versions/foundry-rs/foundry/v1.9.0/forge test \
  --root outputs/intentlock-sdk-phase1/development/contracts --offline \
  --match-path 'test/research/ScopeV12.t.sol' \
  --out /tmp/intentlock-s1-out --cache-path /tmp/intentlock-s1-cache -vv
```

Result: 66 passed, 0 failed, 1 intentional skip across three suites. Matched execution cases compare the same signed input sequence, return/decision and evidence hash, account/validator runtime code hashes, events, selected protected state and refund. Tests cover allow paths, malformed authentication, policy rollback, ordinary target failure, nonce replay, quarantine, policy substitution, call-order substitution, allowance postconditions and shape witnesses. Shape differential includes two 256-run fuzz cases plus dirty/truncated encodings, every tested membership position and boundary values.

Fresh invariants for V2 and SCOPE each passed four properties over 128 runs/4,096 handler calls. Separate `ScopeSecurityDriverConformance.t.sol` passed 2/2, including exact ordinary target-failure event binding without a policy strike.

## Interpretation

No behavioral mismatch was observed in the exercised cases. This is finite differential evidence, not full equivalence: generated execution-level cases are limited, token mocks are conventional, and results cover only the configured test harness. Do not infer approval of adversarial tokens or economic outcomes.

The `ScopeV12.t.sol` gas logger emits 320,900 vs 311,040 for its `swap-8-late` harness invocation in this run (difference 9,860). The frozen evaluation table separately records V2 274,132 and SCOPE v1.2 264,272 for its `account_call_cold_5M_frame` matched workload. These absolute values belong to different harness boundaries; only use the frozen CSV values when quoting that benchmark. Do not substitute the targeted test's logger values or call them receipt gas.

## SCOPE limits

SCOPE v1.2 remains experimental. Its measured performance benefit is workload-specific; other paths can regress. Formal equivalence and formal verification are **NOT RUN**.
