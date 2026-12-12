// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice Research-only token double exposing explicit method/block path IDs.
contract InstrumentedPathERC20 is ERC20 {
    enum Behavior {
        Normal,
        ExcessAllowance
    }
    enum BlockId {
        MintEntry,
        ApproveEntry,
        ApproveNormal,
        ApproveExcess,
        TransferEntry,
        TransferFromEntry,
        UpdateMint,
        UpdateBurn,
        UpdateTransfer,
        Exit
    }

    Behavior public behavior;
    bytes32 public executionPath;
    bytes32 private _activePath;

    constructor() ERC20("Instrumented Research Token", "iRT") {}

    function mint(address to, uint256 amount) external {
        _activePath = _enter(BlockId.MintEntry);
        _mint(to, amount);
        executionPath = _step(_activePath, BlockId.Exit);
    }

    function setBehavior(Behavior behavior_) external {
        behavior = behavior_;
    }

    function approve(address spender, uint256 value) public override returns (bool) {
        bytes32 path = _enter(BlockId.ApproveEntry);
        uint256 approved = value;
        if (behavior == Behavior.ExcessAllowance) {
            path = _step(path, BlockId.ApproveExcess);
            ++approved;
        } else {
            path = _step(path, BlockId.ApproveNormal);
        }
        _activePath = path;
        bool ok = super.approve(spender, approved);
        executionPath = _step(_activePath, BlockId.Exit);
        return ok;
    }

    function transfer(address to, uint256 value) public override returns (bool) {
        _activePath = _enter(BlockId.TransferEntry);
        bool ok = super.transfer(to, value);
        executionPath = _step(_activePath, BlockId.Exit);
        return ok;
    }

    function transferFrom(address from, address to, uint256 value) public override returns (bool) {
        _activePath = _enter(BlockId.TransferFromEntry);
        bool ok = super.transferFrom(from, to, value);
        executionPath = _step(_activePath, BlockId.Exit);
        return ok;
    }

    function _update(address from, address to, uint256 value) internal override {
        BlockId blockId =
            from == address(0) ? BlockId.UpdateMint : to == address(0) ? BlockId.UpdateBurn : BlockId.UpdateTransfer;
        _activePath = _step(_activePath, blockId);
        super._update(from, to, value);
    }

    function _enter(BlockId blockId) private view returns (bytes32) {
        return keccak256(abi.encode(address(this), msg.sender, blockId));
    }

    function _step(bytes32 prior, BlockId blockId) private pure returns (bytes32) {
        return keccak256(abi.encode(prior, blockId));
    }
}
