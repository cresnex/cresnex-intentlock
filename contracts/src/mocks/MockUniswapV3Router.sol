// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface IMintableToken is IERC20 {
    function mint(address to, uint256 amount) external;
}

/// @notice Deterministic Uniswap V3 router fixture for tests; not a protocol router.
contract MockUniswapV3Router {
    using SafeERC20 for IERC20;

    enum Behavior {
        Normal,
        WrongPath,
        WrongRecipient,
        UnderDeliver,
        FeeOnTransfer,
        ExcessiveInput,
        RevertAfterInput
    }

    struct ExactInputSingleParams {
        address tokenIn;
        address tokenOut;
        uint24 fee;
        address recipient;
        uint256 deadline;
        uint256 amountIn;
        uint256 amountOutMinimum;
        uint160 sqrtPriceLimitX96;
    }

    struct ExactInputSingleParams02 {
        address tokenIn;
        address tokenOut;
        uint24 fee;
        address recipient;
        uint256 amountIn;
        uint256 amountOutMinimum;
        uint160 sqrtPriceLimitX96;
    }

    error MockSwapFailure();

    Behavior public behavior;
    uint256 public outputAmount;
    address public wrongOutputToken;

    function setBehavior(Behavior behavior_) external {
        behavior = behavior_;
    }

    function setOutputAmount(uint256 amount) external {
        outputAmount = amount;
    }

    function setWrongOutputToken(address token) external {
        wrongOutputToken = token;
    }

    function exactInputSingle(ExactInputSingleParams calldata params) external returns (uint256 amountOut) {
        return _swap(params.tokenIn, params.tokenOut, params.recipient, params.amountIn, params.amountOutMinimum);
    }

    function exactInputSingle(ExactInputSingleParams02 calldata params) external returns (uint256 amountOut) {
        return _swap(params.tokenIn, params.tokenOut, params.recipient, params.amountIn, params.amountOutMinimum);
    }

    function _swap(address tokenIn, address tokenOut, address recipient, uint256 amountIn, uint256 amountOutMinimum)
        private
        returns (uint256 amountOut)
    {
        uint256 debit = amountIn + (behavior == Behavior.ExcessiveInput ? 1 : 0);
        IERC20(tokenIn).safeTransferFrom(msg.sender, address(this), debit);
        if (behavior == Behavior.RevertAfterInput) revert MockSwapFailure();

        tokenOut = behavior == Behavior.WrongPath ? wrongOutputToken : tokenOut;
        address receiver = behavior == Behavior.WrongRecipient ? address(this) : recipient;
        uint256 delivered = outputAmount == 0 ? amountOutMinimum : outputAmount;
        if (behavior == Behavior.UnderDeliver && delivered != 0) --delivered;
        if (tokenOut != address(0) && delivered != 0) {
            if (behavior == Behavior.FeeOnTransfer) {
                IMintableToken(tokenOut).mint(address(this), delivered);
                IERC20(tokenOut).safeTransfer(receiver, delivered);
            } else {
                IMintableToken(tokenOut).mint(receiver, delivered);
            }
        }
        return delivered;
    }
}

/// @notice Test-only output token that burns a configured share of transfers.
contract MockFeeOnTransferToken is ERC20 {
    uint16 public immutable feeBps;

    constructor(uint16 feeBps_) ERC20("Mock Fee Token", "mFEE") {
        require(feeBps_ <= 10_000);
        feeBps = feeBps_;
    }

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    function _update(address from, address to, uint256 value) internal override {
        if (from == address(0) || to == address(0) || feeBps == 0) {
            super._update(from, to, value);
            return;
        }
        uint256 fee = value * feeBps / 10_000;
        super._update(from, to, value - fee);
        if (fee != 0) super._update(from, address(0), fee);
    }
}
