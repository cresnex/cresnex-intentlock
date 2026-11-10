# Cresnex IntentLock — Token Support Policy v1

**Status: observed behavior and proposed acceptance boundary; not an adopted allowlist or a new contract guarantee.** The inspected source does not define a token allowlist or publish a complete supported-token policy. Do not infer support merely because a nonzero token address passes shape validation.

## What the current implementation assumes

1. `balanceOf(account)` and `allowance(account, spender)` return truthful, stable values for the before/after checks made during one execution.
2. A successful token call has the intended token effect, or the signed `minReceive` and `maxSpend` constraints are sufficient to detect a no-op or unexpected result.
3. The account’s balance delta is the intended meaning of “spend”, and recipient balance delta is the intended meaning of “received”. These are net deltas, not gross transfer amounts or market value.
4. Token units are raw base units. IntentLock does not call `decimals()` or normalize amounts.
5. Token behavior does not change between signing and execution in a way that invalidates owner assumptions. The account does not verify code immutability or proxy implementation state.

These are assumptions observed from use of the token interface, not documented guarantees that IntentLock can enforce for arbitrary token contracts.

## Observed compatibility matrix

| Token behavior | Current observed result |
|---|---|
| Conventional truthful ERC-20, successful transfer, accurate reads | Constraints operate on raw before/after balance and allowance values. |
| Transfer returns `false` and does nothing | Low-level call still reports EVM success. If `minReceive == 0`, the Transfer intent can return success and emit `IntentExecuted` with no balance movement. This is the confirmed F-01 issue. |
| Transfer returns no data but performs the transfer | Low-level call is accepted if measured postconditions pass. |
| Fee-on-transfer | Account loss and recipient gain are measured separately. A sufficiently high `minReceive` rejects insufficient receipt and rolls back inner effects. With minimum zero, fee loss may satisfy policy. |
| Rebasing/reflection | Outcome checks use net balance delta. A balance decrease can cause `MaxSpendExceeded`; an increase can offset a transfer in the observed delta. Side effects within the self-call roll back on a policy violation. |
| `balanceOf` or `allowance` reverts | Isolated call reverts; outer frame can report ordinary `ExecutionFailed` without a policy strike. |
| Dishonest `balanceOf`/`allowance` | Can mask actual spend or residual allowance. The implementation cannot independently verify the token’s own reports. |
| `transferFrom` ignores allowance | Truthful balance deltas can still detect excess spending and roll back the inner frame; allowance is not a substitute for balance outcome checks. |
| Allowance does not decrement | Final allowance cap can catch it if the cap requires zero; a larger signed cap permits residual allowance by design. |
| Unusual `decimals()` | Not consulted; all signed limits must be supplied in raw units. |

`SafeERC20.safeTransfer` appears in owner recovery; it does not wrap arbitrary signed execution calls. Do not generalize SafeERC20 handling to the execution path.

## Proposed support boundary for deployment review

Before an asset is treated as supported, document and test its exact token address and implementation/proxy, chain, decimals, transfer return behavior, balance/allowance semantics, fee/rebase/callback behavior, pause/blacklist behavior, upgrade authority, and any wrapper or adapter assumptions. For predictable policy interpretation, prefer allowlisted assets with truthful balance/allowance reads and stable conventional transfer semantics.

If fee-on-transfer or rebasing tokens are intentionally supported, define max spend and minimum receive in net units, require explicit positive `minReceive` where a receipt is required, and test the exact token behavior. If they are not supported, reject them in the application’s asset-selection/operations policy rather than implying the contract has an on-chain allowlist.

Recommended contract-side review items (not implemented): check recognized ERC-20 boolean return values; decide whether empty return data is allowed and under what asset policy; consider explicit minimum receipt semantics for transfer intents; specify token allowlisting or opt-in risk acknowledgement; and ensure evidence distinguishes ordinary token failure from policy violation. Any change requires separate review and tests.

## Limitations

This policy document does not add code enforcement, does not certify any token, and does not convert malicious-token results into confirmed IntentLock vulnerabilities. Formal verification is **NOT RUN**; independent audit is **NOT COMPLETED**.
