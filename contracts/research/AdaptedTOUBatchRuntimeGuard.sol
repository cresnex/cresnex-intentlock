// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {AdaptedTOURuntimeGuard} from "./AdaptedTOURuntimeGuard.sol";

/// @notice Research-only batch adapter preserving TOU's per-transfer bound check.
/// @dev Does not add an aggregate check and is not the original Trace2Inv runtime implementation.
contract AdaptedTOUBatchRuntimeGuard is AdaptedTOURuntimeGuard {
    constructor(address owner_, address agent_, uint256 learnedMaximum_)
        AdaptedTOURuntimeGuard(owner_, agent_, learnedMaximum_)
    {}

    function executeTransfers(IERC20 token, address[] calldata recipients, uint256[] calldata amounts) external {
        if (msg.sender != agent) revert UnauthorizedAgent();
        if (recipients.length == 0 || recipients.length != amounts.length) revert TokenTransferFailed();
        for (uint256 i; i < amounts.length; ++i) {
            if (amounts[i] > learnedMaximum) revert TokenOutUpperBoundExceeded(amounts[i], learnedMaximum);
        }
        for (uint256 i; i < amounts.length; ++i) {
            if (!token.transfer(recipients[i], amounts[i])) revert TokenTransferFailed();
            emit TOUTransfer(address(token), recipients[i], amounts[i], learnedMaximum);
        }
    }
}
