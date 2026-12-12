// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {MockERC20} from "../src/mocks/MockERC20.sol";

/// @notice Research-only router double with explicit basic-block path IDs.
/// @dev This is Solidity-level instrumentation, not compiler-generated EVM CFG profiling.
contract InstrumentedUniswapV3Router {
    using SafeERC20 for IERC20;

    enum Behavior {
        Normal,
        WrongRecipient,
        CompliantAlternateFlow,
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

    enum BlockId {
        ClassicEntry,
        Router02Entry,
        InputTransfer,
        RevertBranch,
        NormalRecipient,
        WrongRecipient,
        AlternateRecipient,
        OutputPresent,
        OutputAbsent,
        OutputMinted,
        Exit
    }

    error MockSwapFailure();

    Behavior public behavior;
    uint256 public outputAmount;
    bytes32 public executionPath;

    function setBehavior(Behavior behavior_) external {
        behavior = behavior_;
    }

    function setOutputAmount(uint256 amount) external {
        outputAmount = amount;
    }

    function exactInputSingle(ExactInputSingleParams calldata params) external returns (uint256 amountOut) {
        bytes32 path = _enter(BlockId.ClassicEntry);
        return _swap(params.tokenIn, params.tokenOut, params.recipient, params.amountIn, params.amountOutMinimum, path);
    }

    function exactInputSingle(ExactInputSingleParams02 calldata params) external returns (uint256 amountOut) {
        bytes32 path = _enter(BlockId.Router02Entry);
        return _swap(params.tokenIn, params.tokenOut, params.recipient, params.amountIn, params.amountOutMinimum, path);
    }

    function _enter(BlockId entry) private view returns (bytes32) {
        return keccak256(abi.encode(address(this), msg.sender, entry));
    }

    function _swap(
        address tokenIn,
        address tokenOut,
        address recipient,
        uint256 amountIn,
        uint256 amountOutMinimum,
        bytes32 path
    ) private returns (uint256 amountOut) {
        path = _step(path, BlockId.InputTransfer);
        IERC20(tokenIn).safeTransferFrom(msg.sender, address(this), amountIn);

        if (behavior == Behavior.RevertAfterInput) {
            path = _step(path, BlockId.RevertBranch);
            path;
            revert MockSwapFailure();
        }

        address receiver = recipient;
        if (behavior == Behavior.WrongRecipient) {
            path = _step(path, BlockId.WrongRecipient);
            receiver = address(this);
        } else if (behavior == Behavior.CompliantAlternateFlow) {
            path = _step(path, BlockId.AlternateRecipient);
        } else {
            path = _step(path, BlockId.NormalRecipient);
        }

        amountOut = outputAmount == 0 ? amountOutMinimum : outputAmount;
        if (amountOut == 0) {
            path = _step(path, BlockId.OutputAbsent);
        } else {
            path = _step(path, BlockId.OutputPresent);
            MockERC20(tokenOut).mint(receiver, amountOut);
            path = _step(path, BlockId.OutputMinted);
        }
        executionPath = _step(path, BlockId.Exit);
    }

    function _step(bytes32 prefix, BlockId blockId) private pure returns (bytes32) {
        return keccak256(abi.encode(prefix, blockId));
    }
}
