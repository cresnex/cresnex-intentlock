// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @notice Research-only runtime wrapper for Trace2Inv's inferred TOU predicate.
/// @dev The historical upper bound is frozen at construction. This is an adaptation,
///      not the authors' original runtime enforcement implementation.
contract AdaptedTOURuntimeGuard {
    error UnauthorizedAgent();
    error TokenOutUpperBoundExceeded(uint256 amount, uint256 learnedMaximum);
    error TokenTransferFailed();

    address public immutable owner;
    address public immutable agent;
    uint256 public immutable learnedMaximum;

    event TOUTransfer(address indexed token, address indexed recipient, uint256 amount, uint256 learnedMaximum);

    constructor(address owner_, address agent_, uint256 learnedMaximum_) {
        require(owner_ != address(0) && agent_ != address(0), "zero principal");
        owner = owner_;
        agent = agent_;
        learnedMaximum = learnedMaximum_;
    }

    function executeTransfer(IERC20 token, address recipient, uint256 amount) external {
        if (msg.sender != agent) revert UnauthorizedAgent();
        // Preserves TOU's amount > maximum rejection predicate. Bound inference is external.
        if (amount > learnedMaximum) revert TokenOutUpperBoundExceeded(amount, learnedMaximum);
        if (!token.transfer(recipient, amount)) revert TokenTransferFailed();
        emit TOUTransfer(address(token), recipient, amount, learnedMaximum);
    }
}
