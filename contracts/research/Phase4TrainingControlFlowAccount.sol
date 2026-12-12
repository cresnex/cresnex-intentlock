// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {ContractGuardControlFlowAccount} from "./ContractGuardControlFlowAccount.sol";

/// @notice Local gas-study helper. Training calls are owner-only and must not be used in deployment code.
contract Phase4TrainingControlFlowAccount is ContractGuardControlFlowAccount {
    constructor(address initialOwner, bool callPath, bool internalPath, bool outcomes)
        ContractGuardControlFlowAccount(initialOwner, callPath, internalPath, outcomes)
    {}

    function trainingCall(address target, bytes calldata data) external onlyOwner returns (bytes memory result) {
        (bool ok, bytes memory returned) = target.call(data);
        if (!ok) {
            assembly ("memory-safe") {
                revert(add(returned, 32), mload(returned))
            }
        }
        return returned;
    }
}
