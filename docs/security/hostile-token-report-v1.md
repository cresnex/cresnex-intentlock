# Cresnex IntentLock — Hostile Token Security Report v1

**Sprint 2 focus:** ERC-20 trust assumptions and outcome integrity. **Scope:** V2 and SCOPE v1.2 on local Foundry, using owner-signed EIP-712 intents and isolated adversarial token/router fixtures. **No production source was changed.** Formal verification: **NOT RUN**. This is not an independent audit.

## Result summary

- New hostile-token suite: **15 passed, 0 failed, 0 skipped**, including a 256-run fee fuzz campaign with seed `0x5eed2026`.
- Final full Solidity suite: **706 passed, 0 failed, 2 skipped** across 46 suites. The skips are the existing opcode-trace test in two test contracts.
- No V2/SCOPE divergence was observed in paired hostile-token cases.
- **Confirmed low-severity outcome-integrity issue:** a token that returns `false` and makes no transfer can still cause `executeIntent` to return success and emit `IntentExecuted` when the signed transfer policy sets `minReceive == 0`. A positive minimum causes a policy violation and rollback.
- Dishonest `balanceOf` and `allowance` fixtures demonstrate that those token-reported values are security oracles: a malicious token can hide a real spend or residual allowance. This is not a confirmed bypass for conventional truthful ERC-20 tokens; token support policy is currently unspecified.
- Rebase, fee and reflection behavior is evaluated as net balance change. Depending on the signed constraints, a rebase can cause a strike/quarantine even though its inner state change rolls back; reflection can be accepted when the net delta satisfies the signed limits.

## Token interaction and trust model found in source

| Interaction | Observed behavior |
|---|---|
| Snapshot timing | After authentication, nonce consumption, call validation and stateful-policy validation, but before the first signed target call, `executeIsolated` snapshots account native balance and per-asset account/recipient balances. |
| External calls | Signed calls are raw EVM `call`s in `_boundedCall`; EVM `success` is checked. Return bytes from a successful target call are not decoded as an ERC-20 boolean. A failed target call is wrapped as `TargetCallFailed`. |
| Transfer/transferFrom/approve | These are submitted as signed external calls. V2 itself uses `SafeERC20` only in the owner recovery function; the signed execution path does not use SafeERC20 wrappers. |
| Spending and receipt | `maxSpend` is checked against measured net account balance decrease; `minReceive` against measured net recipient balance increase. Policy violations revert the inner frame. If the outer frame completes, the nonce remains consumed and the agent receives a strike/evidence record. |
| Allowance | `allowance(account, spender)` is read after the signed calls and compared with `maxFinalAllowance`. The account relies on the token’s reported value. |
| Read failures | A reverting balance/allowance read reverts the isolated frame. The outer frame records ordinary `ExecutionFailed`, consumes the authenticated nonce if it completes, and does not add a policy strike. |
| Decimals | `decimals()` is not consulted in these contract paths. Amounts and constraints are raw token base units; callers must provide the correct units. |
| Recovery | `recoverUnsupportedToken` uses OpenZeppelin `SafeERC20.safeTransfer`, a distinct owner-only code path that handles token return data differently from signed execution. |
| External dependencies | Token code, routers, vaults, marketplaces, recipients and configured oracles execute or report state outside the account’s control. The account does not establish that an arbitrary token is honest. |

Key source locations: `contracts/src/CresnexIntentLockAccountV2.sol` (execute, snapshots, outcome reads, recovery); `contracts/src/policies/Phase4PolicyValidator.sol` (module call and outcome checks); SCOPE equivalents in `contracts/research/scope-v1_2/`.

## Adversarial fixture matrix

The research fixture is `contracts/test/research/HostileTokenSprint2.t.sol`. Each paired case drives both V2 and SCOPE v1.2 through actual `executeIntent` with an EIP-712 owner signature, then reads raw fixture storage as well as account nonce/agent state.

| Behavior | Test result and persistent EVM state | Classification |
|---|---|---|
| A. Fee-on-transfer | With 10% burned fee and `minReceive = requested amount`, the operation is rejected as a policy violation; token balances return to pre-call values, nonce is consumed and strike is recorded. Pinned fuzz varied fee 1–9,999 bps and amounts 10,000–10,000,000. | Expected postcondition enforcement; no bypass observed |
| B. Rebasing | A direct fixture rebase changes raw balance as configured. During a signed Swap call, a router-triggered negative rebase violates `maxSpend = 0`; inner balance change rolls back, but the authenticated policy violation persists. Three distinct signed attempts reach the default threshold and quarantine the agent. V2 and SCOPE agree. | Supported-behavior limitation / attribution risk; not a spend-limit bypass |
| C. Reflection / redistribution | A 10% transfer fee is reflected back to the sending account. The account’s net balance loss is 90, recipient gain is 90, and policy (`maxSpend = 90`, `minReceive = 90`) succeeds. This matches the implementation’s net-delta semantics. | Expected under net-delta policy; not a vulnerability |
| D. Callback reentrancy | During token transfer, fixture calls back into `executeIntent` using a separately owner-signed nested intent and a registered token-agent identity. `nonReentrant` blocks the callback; no thief transfer occurs; outer signed operation completes. V2 and SCOPE agree. | No reentrancy bypass observed |
| E. False ERC-20 return | `transfer` returns ABI `false` and changes no balances. With `minReceive = 0`, both accounts return `(true, 0)` and emit one `IntentExecuted` while account/recipient balances remain unchanged. With positive `minReceive`, V2 rejects and records a policy violation. | **Confirmed low-severity outcome-integrity vulnerability**, conditional on `IntentExecuted` representing a completed transfer (see finding F-01) |
| F. Missing return data | Fixture performs the transfer but returns zero bytes. With matching measured constraints, V2 and SCOPE accept it and raw balances show the requested movement. | Tolerated by raw-call path; missing return alone is not a bypass |
| G. Reverting reads | Reverting `balanceOf` before execution or `allowance` after approval causes contained ordinary failure. Inner effects roll back; nonce is consumed on completed outer call; no strike is added. V2 and SCOPE agree. | Expected failure containment |
| H. Manipulated `balanceOf` | A Swap signs `maxSpend = 1`, approves 100, and drains 100 to a thief through the signed router. The token reports the account balance as unchanged; both V2 and SCOPE accept and raw fixture storage shows account 0 / thief 100. | **Needs investigation / dishonest-token boundary**; not a confirmed bypass for a truthful conventional token |
| I. Nonstandard allowance | A token that does not decrement allowance is caught when final cap is zero; approval and transfer roll back. A token that ignores `transferFrom` allowance is still caught by truthful balance deltas and rolled back. A token that lies and reports allowance 0 after retaining 50 is accepted under cap 0; raw state shows the residual 50. | Correct on truthful reports; dishonest allowance is a trust-boundary gap (needs investigation) |
| J. Unusual side effects and decimals | Unusual decimals (36) are not normalized; raw-unit transfer checks still apply. Rebase and reflection effects are observed through net balance deltas. | Integrator must use base units and understand token-specific net balance semantics |

## Persistent-state and evidence interpretation

- Fee and nonstandard allowance violations are caught inside the nested frame; token writes roll back. When the outer call completes, the authenticated nonce and policy strike/evidence persist.
- Reverting `balanceOf`/`allowance` is not reported as a policy violation: the outer result is a nonzero failure hash, nonce is consumed, strikes remain unchanged, and inner state rolls back.
- False-return no-op is the exception: raw EVM call success is `true`; with no positive receipt constraint, the account reports execution success and emits `IntentExecuted` despite no transfer.
- Dishonest balance/allowance readbacks produce actual persistent state that contradicts the reported state. The fixtures are malicious and nonstandard; their result demonstrates dependence on trusted token semantics, not a conventional-token exploit.
- No quarantine bypass or V2/SCOPE divergence was found. A rebase-triggered policy violation can accumulate strikes and quarantine; whether this is correct depends on the protocol’s intended handling of rebasing assets and signed integrations.

## Exact commands and versions

Forge: **1.9.0**, commit `6056c5845d34205a83cf7108042adb137325c9df`. Compiler: **solc 0.8.26**. The binary was invoked by absolute path because it was not on `PATH`. Forge printed a missing-dependency warning but skipped both submodule updates; no dependencies were installed.

Hostile-token suite, pinned seed:

```bash
GIT_CONFIG_COUNT=2 \
GIT_CONFIG_KEY_0=submodule.contracts/lib/forge-std.update GIT_CONFIG_VALUE_0=none \
GIT_CONFIG_KEY_1=submodule.contracts/lib/openzeppelin-contracts.update GIT_CONFIG_VALUE_1=none \
$HOME/.foundry/versions/foundry-rs/foundry/v1.9.0/forge test \
  --root outputs/intentlock-sdk-phase1/development/contracts --offline \
  --match-path 'test/research/HostileTokenSprint2.t.sol' \
  --fuzz-seed 0x5eed2026 --fuzz-runs 256 \
  --out /tmp/intentlock-s2-full-out --cache-path /tmp/intentlock-s2-full-cache -vv
```

Full suite, same seed and cache:

```bash
GIT_CONFIG_COUNT=2 \
GIT_CONFIG_KEY_0=submodule.contracts/lib/forge-std.update GIT_CONFIG_VALUE_0=none \
GIT_CONFIG_KEY_1=submodule.contracts/lib/openzeppelin-contracts.update GIT_CONFIG_VALUE_1=none \
$HOME/.foundry/versions/foundry-rs/foundry/v1.9.0/forge test \
  --root outputs/intentlock-sdk-phase1/development/contracts --offline \
  --fuzz-seed 0x5eed2026 --fuzz-runs 256 \
  --out /tmp/intentlock-s2-full-out --cache-path /tmp/intentlock-s2-full-cache -vv
```

The pinned targeted campaign passed 15/15 tests; the fee fuzz test ran 256 cases. Final full run passed **706 tests, 0 failed, 2 skipped** in 46 suites. The final warm compile after the last test-only edit took 32.96 seconds and the test suites 4.53 seconds. An earlier fresh full compile took 546.61 seconds; see the Sprint 2 findings report for timeout analysis.

## Remaining limits

No public RPC, fork, Anvil deployment, real key or external service was used. Tests do not model every rebasing/reflection design, upgradeable token, callback sequence, malicious oracle, outer-OOG condition or token-specific fee schedule. The independent audit remains incomplete; formal verification is **NOT RUN**.
