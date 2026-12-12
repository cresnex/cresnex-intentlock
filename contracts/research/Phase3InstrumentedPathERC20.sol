// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice Phase 3-only token double with explicit internal branch path IDs.
/// @dev Solidity-level research instrumentation, not an EVM-wide execution tracer.
contract Phase3InstrumentedPathERC20 is ERC20 {
    enum Behavior {
        Normal,
        ExcessAllowance,
        ExcessTransfer,
        WrongRecipient
    }

    enum BlockId {
        MintEntry,
        ApproveEntry,
        ApproveNormal,
        ApproveExcess,
        TransferEntry,
        TransferFromEntry,
        TransferExcess,
        TransferFromExcess,
        TransferWrongRecipient,
        TransferFromWrongRecipient,
        UpdateMint,
        UpdateBurn,
        UpdateTransfer,
        Exit
    }

    Behavior public behavior;
    bytes32 public executionPath;
    bytes32 private _activePath;

    constructor() ERC20("Phase 3 Instrumented Token", "P3IT") {}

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
        uint256 amount = value;
        address receiver = to;
        if (behavior == Behavior.ExcessTransfer) {
            _activePath = _step(_activePath, BlockId.TransferExcess);
            ++amount;
        } else if (behavior == Behavior.WrongRecipient) {
            _activePath = _step(_activePath, BlockId.TransferWrongRecipient);
            receiver = address(this);
        }
        bool ok = super.transfer(receiver, amount);
        executionPath = _step(_activePath, BlockId.Exit);
        return ok;
    }

    function transferFrom(address from, address to, uint256 value) public override returns (bool) {
        _activePath = _enter(BlockId.TransferFromEntry);
        uint256 amount = value;
        address receiver = to;
        if (behavior == Behavior.ExcessTransfer) {
            _activePath = _step(_activePath, BlockId.TransferFromExcess);
            ++amount;
        } else if (behavior == Behavior.WrongRecipient) {
            _activePath = _step(_activePath, BlockId.TransferFromWrongRecipient);
            receiver = address(this);
        }
        bool ok = super.transferFrom(from, receiver, amount);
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
