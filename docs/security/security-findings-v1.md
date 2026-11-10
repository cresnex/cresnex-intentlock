# Security Findings v1

**Review type:** source review plus targeted local Foundry tests; not an independent audit. Production contracts were not modified. Formal verification: **NOT RUN**.

## Confirmed vulnerabilities

**None confirmed in the reviewed scope.** This is bounded to inspected source and named finite tests. It is not a statement that IntentLock is safe for production.

## Unconfirmed hypotheses / limitations

| Priority | Item | Evidence and classification | Recommended validation |
|---|---|---|---|
| NEEDS INVESTIGATION | ERC-20 outcome checks rely on token-reported balance/allowance deltas. Rebasing, reflection, fee, callback or malicious tokens can make net deltas diverge from gross assets transferred or received. | Source uses `balanceOf` before/after and `allowance` postconditions; standard mock tests passed. No exploit demonstrated against a supported production token. Treat as an integration limitation, not a confirmed vulnerability. | Define supported-token policy; test fee-on-transfer/rebase/false-return/no-return/callback tokens and explicit malicious balance reporting. Consider conservative allowlisting/adapter policy. |
| NEEDS INVESTIGATION | Yield rebalance uses a configured external oracle `price(vault)` without visible freshness/round/market-integrity checks in the outcome function. | Deterministic local oracle fixture only; no live-feed, flash-loan or manipulation study. | Audit each oracle contract and decimals/freshness assumptions; simulate stale/manipulated values and same-transaction price changes. |
| LOW-MEDIUM | Outer-call gas exhaustion can revert the entire call, including nonce consumption and evidence, even though the inner execution boundary contains ordinary reverts. | EVM atomicity and nested-call flow; no outer-OOG experiment in the offline Phase 1 demonstration and none run here. | Add local gas-limit boundary tests for expensive targets, balance reads, validator calls and large revert data. Distinguish persistent denial from transaction revert. |
| INFORMATIONAL | Strike counter uses unchecked increment of a `uint64`. Reaching the maximum via policy violations quarantines at the maximum threshold; a later owner-authorized unquarantine/reset is required to continue. | Source review only; no practical exploit path established. Owner controls govern reset/unquarantine. | Prefer checked/saturating increment as defense-in-depth in a future approved code change; add boundary tests before modifying. |
| INFORMATIONAL | ERC-1271 contract-wallet owner signatures are not supported by the inspected ECDSA recovery path. | Source calls OpenZeppelin `ECDSA.recover`. | State EOA-owner requirement in deployment/SDK docs or add reviewed ERC-1271 support in a future approved feature. |

## No finding from tested SCOPE differences

SCOPE v1.2 matched V2 for the exercised executions and shape/encoding fuzz. No authorization expansion or mismatch was observed. This does not establish whole-program equivalence.

## Status

Production readiness decision: **NOT READY** on this evidence alone. The source is explicitly marked unaudited/research; the independent security audit is incomplete; adversarial token/oracle, outer-gas, deployment and operational assumptions remain; formal verification is **NOT RUN**. Recommended next step: commission an independent Solidity audit against a frozen commit and scope, while separately extending hostile-token/oracle and outer-gas tests.
