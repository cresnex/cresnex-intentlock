// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/// @notice Research-only ERC-4626-shaped vault with explicit internal path tags.
contract InstrumentedPathERC4626Vault is ERC20 {
    using SafeERC20 for IERC20;

    enum Behavior {
        Normal,
        ExcessiveAssetPull,
        TooFewShares,
        TooFewAssets,
        WrongRecipient,
        ExcessiveShareBurn
    }
    enum BlockId {
        DepositEntry,
        PullNormal,
        PullExcess,
        ShareNormal,
        ShareShort,
        WithdrawEntry,
        BurnNormal,
        BurnExcess,
        PayNormal,
        PayShort,
        PayWrong,
        Exit
    }

    IERC20 public immutable asset;
    Behavior public behavior;
    bytes32 public executionPath;

    constructor(IERC20 asset_) ERC20("Instrumented Research Vault", "iRV") {
        asset = asset_;
    }

    function setBehavior(Behavior behavior_) external {
        behavior = behavior_;
    }

    function deposit(uint256 assets, address receiver) external returns (uint256 shares) {
        bytes32 path = _enter(BlockId.DepositEntry);
        uint256 pulled = assets;
        if (behavior == Behavior.ExcessiveAssetPull) {
            path = _step(path, BlockId.PullExcess);
            ++pulled;
        } else {
            path = _step(path, BlockId.PullNormal);
        }
        asset.safeTransferFrom(msg.sender, address(this), pulled);
        shares = assets;
        if (behavior == Behavior.TooFewShares && assets != 0) {
            path = _step(path, BlockId.ShareShort);
            --shares;
        } else {
            path = _step(path, BlockId.ShareNormal);
        }
        _mint(receiver, shares);
        executionPath = _step(path, BlockId.Exit);
    }

    function withdraw(uint256 assets, address receiver, address owner) external returns (uint256 shares) {
        bytes32 path = _enter(BlockId.WithdrawEntry);
        shares = assets;
        if (behavior == Behavior.ExcessiveShareBurn) {
            path = _step(path, BlockId.BurnExcess);
            ++shares;
        } else {
            path = _step(path, BlockId.BurnNormal);
        }
        if (msg.sender != owner) _spendAllowance(owner, msg.sender, shares);
        _burn(owner, shares);
        uint256 paid = assets;
        address actualReceiver = receiver;
        if (behavior == Behavior.TooFewAssets && assets != 0) {
            path = _step(path, BlockId.PayShort);
            --paid;
        } else if (behavior == Behavior.WrongRecipient) {
            path = _step(path, BlockId.PayWrong);
            actualReceiver = address(this);
        } else {
            path = _step(path, BlockId.PayNormal);
        }
        asset.safeTransfer(actualReceiver, paid);
        executionPath = _step(path, BlockId.Exit);
    }

    function _step(bytes32 prior, BlockId blockId) private pure returns (bytes32) {
        return keccak256(abi.encode(prior, blockId));
    }

    function _enter(BlockId blockId) private view returns (bytes32) {
        return keccak256(abi.encode(address(this), msg.sender, blockId));
    }
}
