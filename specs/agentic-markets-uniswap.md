# Policy-enforced Uniswap V3 exact-input swap

## Status and scope

This specification describes new ETHGlobal Agentic Markets work. The existing V2 `Swap` policy recognizes a configured router call and relies on signed call data, generic asset-balance deltas, and allowance limits. It does not validate a Uniswap V3 function selector or decode its arguments. No live Uniswap integration is claimed by this specification.

The feature adds a single-call Uniswap V3 `exactInputSingle` path to `CresnexIntentLockAccountV2` on Base Sepolia. It keeps V1/V2 EIP-712 domain strings, manifest type hashes, and policy type hashes unchanged. The existing `Policy.moduleData` commitment binds the Uniswap policy parameters; the existing calls hash binds complete router calldata.

## Signed policy and call

The feature accepts two static `exactInputSingle` tuple formats:

```solidity
exactInputSingle((address,address,uint24,address,uint256,uint256,uint256,uint160))
```

Classic `SwapRouter` uses selector `0x414bf389` and includes `deadline`. Base Sepolia `SwapRouter02` uses selector `0x04e45aaf` and the seven-field tuple `(address,address,uint24,address,uint256,uint256,uint160)`, without an inner deadline. Its expiry is enforced by the signed IntentLock V2 manifest `validUntil`.

For this feature, the V2 `Swap` policy data remains ABI encoded as `(address router,address tokenIn,address tokenOut,address recipient)`. The policy's asset constraints supply the maximum input (`tokenIn.maxSpend`) and minimum received output (`tokenOut.minReceive`); the allowance constraint limits the token-in approval for the router. The signed `ExecutionCall` must target the policy router and carry the exact encoded call data.

`Phase4PolicyValidator.validateCalls` must enforce all of the following before the account executes the target call:

1. Exactly one call is present, its target is the policy router, and its operation is `Call`.
2. Calldata has exactly 260 bytes for `0x414bf389` or 228 bytes for `0x04e45aaf`. Reject unknown selectors, truncated data, trailing data, and malformed values.
3. Decode the matching tuple. The classic selector includes `deadline`; SwapRouter02 relies on the outer manifest deadline.
4. `tokenIn`, `tokenOut`, and `recipient` match the policy module data and the corresponding asset constraints.
5. `amountIn` is nonzero and no greater than the signed `tokenIn.maxSpend`.
6. `amountOutMinimum` is at least the signed `tokenOut.minReceive`.
7. The account's existing post-call balance-delta validation confirms actual token-in spend is within `maxSpend` and actual token-out receipt meets `minReceive`. Router return data is not proof of the outcome.

The classic deadline, fee tier, and `sqrtPriceLimitX96` are signed as exact call data. For SwapRouter02, the fee and price limit are signed in calldata and the manifest `validUntil` provides expiry. The validator must not reinterpret caller-selected targets or route execution through a user-selected validator. Reverts in validation must remain authenticated `PolicyViolation` results and preserve the V2 outer-frame nonce/evidence behavior.

## Implementation files

| File | Change |
| --- | --- |
| `contracts/src/policies/Phase4PolicyValidator.sol` | Add strict selector, length, argument, deadline, and policy-bound validation for the V2 `Swap` module. Preserve existing generic behavior only if a separate, explicitly bounded policy path is retained; do not silently treat arbitrary router calls as Uniswap calls. |
| `contracts/src/mocks/MockUniswapV3Router.sol` | Add a deterministic mock implementing the `exactInputSingle` tuple and controllable input/output/recipient/failure cases. Label it as a test mock; it must not be presented as the Uniswap deployment. |
| `contracts/test/unit/IntentLockV2Uniswap.t.sol` | Cover valid execution, wrong selector/router/tokens/recipient, malformed calldata, trailing bytes, excessive input, low `amountOutMinimum`, expired deadline, actual output below floor, rollback, nonce consumption, and violation evidence. |
| `contracts/test/fuzz/IntentLockV2UniswapFuzz.t.sol` | Fuzz input cap, output floor, deadline boundary, and malformed calldata length/selector. |
| `sdk/src/adapters/uniswapV3.ts` | Provide typed encoding for `exactInputSingle` and construction of matching V2 `Swap` policy data. Do not sign, submit, or select an unverified router address implicitly. |
| `sdk/src/index.ts` | Export the adapter if required by the current package export pattern. |
| `sdk/test/cases.mjs` | Test tuple encoding, policy matching, invalid bounds, and package compatibility. |
| `web/lib/marketConfig.ts` | Define explicit Base Sepolia chain and router configuration, with no private keys or default-to-mainnet behavior. |
| `web/components/V2IntentLab.tsx` | Add a Uniswap exact-input intent builder using the SDK encoder and the existing V2 account flow. Display the signed max input, minimum output, fee, deadline, recipient, and router. |
| `web/lib/marketConfig.test.ts` | Test chain/address configuration and absence of silent production defaults. |

## Verification and demo acceptance

- Run the focused Uniswap unit and fuzz suites, then the complete `forge test` suite.
- Run the SDK tests, TypeScript typecheck, web lint, web tests, and production build.
- Verify the emitted calldata selector and decoded tuple against the signed policy in tests.
- Verify failed postconditions revert target token changes inside the isolated frame while the outer V2 transaction retains its consumed nonce and policy-violation evidence.
- For a live demo, the Base Sepolia preset uses SwapRouter02 `0x94cC0AaC535CCDB3C01d6787D6413C739ae12bc4`, WETH `0x4200000000000000000000000000000000000006`, Circle USDC `0x036CbD53842c5426634e7929541eC2318f3dCF7e`, and fee tier `3000`. Execute one small, owner-signed swap with a registered agent and record the chain, transaction hash, block, account address, and router address. Do not treat the mock-router tests as live evidence.

The baseline contains the generic V2 `Swap` module and `MockDexRouter`. The new work is the Uniswap-specific calldata enforcement, adapter, UI flow, tests, and (only when actually performed) Base Sepolia transaction. Keep feature commits separate from the baseline cleanup and update [the continuity record](../CONTINUITY.md) with commit IDs and verifiable demo references.
