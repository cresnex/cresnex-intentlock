# Cresnex IntentLock — Production Security Hardening Sprint 2 Findings

## Executive result

**Production readiness remains NOT READY.** Sprint 2 tested hostile token semantics in V2 and SCOPE v1.2 with owner-signed local intents. The final full suite completed: **706 passed, 0 failed, 2 skipped**. The new hostile-token suite passed 15/15, including 256 deterministic fee fuzz runs. No production contracts, SDK, frontend, benchmarks or frozen Phase 1 evidence were changed.

One low-severity outcome-integrity issue was reproduced: false-return/no-op ERC-20 `transfer` can be reported as executed when minimum receipt is zero. Dishonest token reads can also defeat balance/allowance checks, but that behavior depends on a malicious/nonstandard token; because the project has not published a supported-token policy, those findings remain needs-investigation items rather than confirmed conventional-token vulnerabilities. Formal verification: **NOT RUN**.

## Findings

### F-01 — False-returning ERC-20 no-op can be reported as executed

- **Classification:** CONFIRMED VULNERABILITY, **LOW** severity (execution outcome integrity; no direct asset theft demonstrated).
- **Affected path:** `executeIntent` → `executeIsolated` → `_boundedCall` → `_validateOutcomes` in `CresnexIntentLockAccountV2.sol`; same behavior in SCOPE v1.2.
- **Reproduction:** `HostileTokenSprint2Test.testFalseReturnWithoutTransferCanBeAcceptedWhenMinimumIsZero` creates a token whose `transfer` returns ABI `false` without changing balances. A valid owner-signed Transfer intent requests 100 units, has `maxSpend = 100` and `minReceive = 0`. Both V2 and SCOPE return success, return zero evidence, emit exactly one `IntentExecuted`, and add no strike, while raw account balance remains 1,000 and recipient balance remains zero.
- **Why:** `_boundedCall` checks EVM call success only. It does not inspect the returned ERC-20 boolean. Since no account loss occurs and minimum receipt is zero, measured postconditions pass.
- **Impact:** An indexer, caller or downstream transaction planner can treat a failed token transfer as completed. This is not an unauthorized-spend or nonce-replay bypass; the nonce is consumed and no token moved.
- **Control case:** `testFalseReturnNoOpIsRejectedWhenMinimumReceiveIsPositive` shows a positive `minReceive` causes rollback and a policy strike.
- **Recommended remediation (not applied):** Decode and reject a false return for recognized ERC-20 operations, or otherwise make an explicit positive receipt condition mandatory when a Transfer intent is expected to complete. Preserve deliberate support for no-return tokens only through a documented, tested compatibility rule.

### F-02 — Dishonest balance report can hide a Swap spend

- **Classification:** NEEDS INVESTIGATION; malicious-token boundary, not a confirmed bypass for truthful conventional ERC-20s.
- **Reproduction:** `testDishonestBalanceCanMaskSwapSpendAboveSignedLimitV2AndScope`. A signed Swap has `maxSpend = 1`, approves 100 to its signed router, and the router transfers 100 to a thief. The token reports the account’s balance as unchanged. V2 and SCOPE accept; raw state is account 0 / thief 100.
- **Impact/prerequisite:** Requires the asset token to lie in `balanceOf`, and a signed router interaction to spend the approved amount. No protection can derive truthful balances from a token contract that intentionally lies. The contracts have no visible token allowlist, so intended deployment semantics are undocumented.
- **Recommended action:** Decide whether arbitrary token addresses are ever accepted. Publish an allowlist/support policy, validate exact token implementations, and treat malicious read behavior as outside the supported boundary if that is the intended model. Consider redundant balance/outcome evidence only if it has a trustworthy independent source.

### F-03 — Dishonest allowance report can hide residual approval

- **Classification:** NEEDS INVESTIGATION; malicious-token boundary.
- **Reproduction:** `testDishonestAllowanceCanHideResidualApprovalV2AndScope`. Approval is set to 50 while `allowance(account, spender)` reports zero; a policy cap of zero passes, but raw fixture storage retains allowance 50.
- **Impact/prerequisite:** Requires dishonest allowance reporting. The account’s final allowance guarantee is only as truthful as the token’s own `allowance` implementation.
- **Recommended action:** Same token allowlist/support decision as F-02; do not describe allowance caps as enforceable against a malicious token that lies about its own state.

### F-04 — Rebase side effect can cause strikes and quarantine after rollback

- **Classification:** SUPPORTED-BEHAVIOR LIMITATION / NEEDS POLICY DECISION, not a confirmed vulnerability.
- **Reproduction:** `testRebaseDuringSignedSwapCanAccumulateStrikesAndQuarantine`. Three valid signed Swap calls invoke a router that rebases the account’s token balance down by 10 under `maxSpend = 0`. Each inner balance change is rolled back; the outer frame persists the `MaxSpendExceeded` strike/evidence. The third attempt quarantines the agent in both V2 and SCOPE.
- **Interpretation:** This follows current net-balance policy semantics. A rebasing token can make an intended agent action appear to violate a spending bound, and repeated external side effects can exhaust strikes. Whether the violation should be charged to an agent depends on intended semantics for external token effects.
- **Recommended action:** Define rebasing-token support and strike attribution before deployment. Test real supported rebasing tokens and operator recovery workflows; no code change was made.

## Other behaviors tested

- Fee-on-transfer with `minReceive` equal to requested amount: rejected and inner token effects roll back.
- Reflection to sender: accepted when net spend and recipient receipt exactly meet signed net-delta limits.
- Callback reentrancy: blocked by `nonReentrant`; no nested transfer persisted.
- Missing return data with actual transfer: accepted when measured postconditions pass.
- Reverting `balanceOf`/`allowance`: contained ordinary failure, inner state rolls back, nonce persists when the outer frame completes, no policy strike.
- Allowance that does not decrement: rejected when final cap is zero and approval/transfer roll back.
- `transferFrom` that ignores allowance: truthful balance-delta check catches spend over zero and rolls back.
- Unusual decimals: not consulted; limits remain raw-unit values.

No other confirmed vulnerability was found in these cases. Existing standard-token tests and the new local fixtures do not establish arbitrary-token safety.

## Full-suite timeout investigation

The previous Sprint 1 full run used a 300-second limit and stopped while compiling. In Sprint 2, Forge 1.9.0 / solc 0.8.26 with `via_ir = true` compiled the full tree successfully after **546.61 seconds**. The copied old `contracts/out` and `contracts/cache` were not reusable across the isolated root/configuration: Forge announced a cold compile of 125 files. There was no compiler error. Once the cache was warmed, the final test-only edit compiled in 32.39 seconds and the complete suite executed in under 5 seconds. Thus the earlier timeout was insufficient compile time for a cold `via_ir` build, not a reported failing test. The exact successful command and results are in `hostile-token-report-v1.md`.

## Reproducibility and evidence preservation

- Forge 1.9.0, solc 0.8.26, offline local run; seed `0x5eed2026`, fuzz runs 256.
- New suite: 15 passed, 0 failed, 0 skipped; full suite: 706 passed, 0 failed, 2 skipped.
- No Slither/Echidna/Medusa installation or dependency download. Foundry printed a missing-dependency warning but skipped submodule updates.
- New test source: `contracts/test/research/HostileTokenSprint2.t.sol` only. Production source unchanged.
- Build/cache, verbose logs and full-test logs were stored under `/tmp`; no gas benchmark was run or edited.
- Phase 1 protected file hashes and original seals are rechecked after the report is written.

## Remaining gaps and next steps

1. Adopt a token support policy and explicitly decide whether arbitrary token addresses are allowed.
2. Fix or formally constrain false-return execution semantics before claiming successful ERC-20 transfer outcomes.
3. Expand testing to real supported fee/rebase/reflection tokens, token proxies/upgrades, blacklist/pause behavior, unusual transferFrom/approve behavior and malicious callbacks.
4. Add outer-OOG and gas-grief testing; those cases were not part of this sprint’s hostile-token tests.
5. Review all yield oracles, router assumptions and production deployment roles independently.
6. Commission the independent security audit and run reviewed formal specifications. Formal verification remains **NOT RUN**.

**Updated status: NOT READY for production custody or deployment.**
