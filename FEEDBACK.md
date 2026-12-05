# Uniswap integration feedback

## Integration used

The Base Sepolia dashboard preset encodes Uniswap V3 `SwapRouter02.exactInputSingle` using selector `0x04e45aaf` and the seven-field parameter tuple. The signed IntentLock V2 `validUntil` supplies the expiry bound. `Phase4PolicyValidator` also accepts the classic eight-field `SwapRouter` selector `0x414bf389`. The local Foundry demo uses `MockUniswapV3Router`; no Base Sepolia swap transaction is claimed.

This project integrates the on-chain V3 router interface directly. It does not use the Uniswap API or Developer Platform API.

## Developer feedback

The key integration detail is the ABI difference between classic `SwapRouter` and `SwapRouter02`: the selector and tuple layout change, and `SwapRouter02.exactInputSingle` has no tuple deadline. A deployment reference that puts the router version, function signature, selector, and expiry mechanism beside each chain address would make it easier to select the correct ABI when generating calldata. The interface is straightforward to encode once the deployed router version is identified.
