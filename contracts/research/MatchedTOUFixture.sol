// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice Research-only ERC-20 fixture with an optional adapted per-transfer TOU check.
/// @dev The learned bound is set from frozen historical training values. This is not
///      Trace2Inv's instrumentation engine or runtime implementation.
contract MatchedTOUFixture is ERC20 {
    error AdaptedTOUBoundExceeded(address account, uint256 amount, uint256 learnedMaximum);

    mapping(address => bool) public touEnabled;
    mapping(address => uint256) public learnedMaximum;

    constructor() ERC20("Matched TOU OBER Fixture", "MTO") {}

    function mint(address recipient, uint256 amount) external {
        _mint(recipient, amount);
    }

    function configureTOU(address account, uint256 maximum, bool enabled) external {
        learnedMaximum[account] = maximum;
        touEnabled[account] = enabled;
    }

    function rebase(address account, int256 delta) external {
        if (delta < 0) _burn(account, uint256(-delta));
        else _mint(account, uint256(delta));
    }

    function _update(address from, address to, uint256 value) internal override {
        if (from != address(0) && to != address(0) && touEnabled[from] && value > learnedMaximum[from]) {
            revert AdaptedTOUBoundExceeded(from, value, learnedMaximum[from]);
        }
        super._update(from, to, value);
    }
}

/// @notice Research-only helper that sends previously funded tokens into an account.
contract MatchedInflowRouter {
    function sendInflow(address token, address recipient, uint256 amount) external {
        (bool ok, bytes memory data) = token.call(abi.encodeWithSignature("transfer(address,uint256)", recipient, amount));
        require(ok && (data.length == 0 || abi.decode(data, (bool))), "inflow transfer failed");
    }
}

contract MatchedRevertingTarget {
    error DeliberateTargetFailure();

    function fail() external pure {
        revert DeliberateTargetFailure();
    }
}
