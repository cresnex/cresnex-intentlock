// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test, Vm} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {CresnexIntentLockAccountScopeV11} from "../../research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";

/// @dev Deliberately nonstandard fixture: transfer returns false and changes no balances.
contract FalseReturnNoOpTokenV11 {
    mapping(address => uint256) private _balances;

    function mint(address account, uint256 amount) external {
        _balances[account] += amount;
    }

    function balanceOf(address account) external view returns (uint256) {
        return _balances[account];
    }

    function transfer(address, uint256) external pure returns (bool) {
        return false;
    }
}

contract F01ScopeV11Test is Test {
    uint256 private constant OWNER_KEY = 0xA11CE;
    address private owner;
    address private agent = address(0xB0B);
    address private recipient = address(0xCAFE);
    CresnexIntentLockAccountScopeV11 private account;
    FalseReturnNoOpTokenV11 private token;

    function setUp() public {
        vm.warp(1_700_000_000);
        owner = vm.addr(OWNER_KEY);
        account = new CresnexIntentLockAccountScopeV11(owner);
        token = new FalseReturnNoOpTokenV11();
        token.mint(address(account), 1_000);
        vm.prank(owner);
        account.registerAgent(agent);
    }

    function testFalseReturnNoOpWithZeroMinimumIsReportedExecutedV11() public {
        (IntentTypesV2.IntentManifest memory manifest, IntentTypesV2.ExecutionCall[] memory calls,
            IntentTypesV2.Policy memory policy, bytes memory signature) = _signedTransfer(701, 0);

        vm.recordLogs();
        vm.prank(agent);
        (bool success, bytes32 evidence) = account.executeIntent(manifest, calls, policy, signature);

        assertTrue(success, "documented F-01: false-return no-op is accepted");
        assertEq(evidence, bytes32(0));
        assertEq(token.balanceOf(address(account)), 1_000);
        assertEq(token.balanceOf(recipient), 0);
        assertTrue(account.usedNonces(manifest.nonce));
        (bool registered, bool quarantined, uint64 strikes) = account.agents(agent);
        assertTrue(registered);
        assertFalse(quarantined);
        assertEq(strikes, 0);

        uint256 executedEvents;
        Vm.Log[] memory logs = vm.getRecordedLogs();
        for (uint256 i; i < logs.length; ++i) {
            if (
                logs[i].emitter == address(account)
                    && logs[i].topics[0] == keccak256("IntentExecuted(bytes32,address,bytes32)")
            ) ++executedEvents;
        }
        assertEq(executedEvents, 1, "account emits IntentExecuted for the no-op");
    }

    function testFalseReturnNoOpWithPositiveMinimumRecordsViolationV11() public {
        (IntentTypesV2.IntentManifest memory manifest, IntentTypesV2.ExecutionCall[] memory calls,
            IntentTypesV2.Policy memory policy, bytes memory signature) = _signedTransfer(702, 100);

        vm.prank(agent);
        (bool success, bytes32 evidence) = account.executeIntent(manifest, calls, policy, signature);

        assertFalse(success);
        assertNotEq(evidence, bytes32(0));
        assertEq(token.balanceOf(address(account)), 1_000);
        assertEq(token.balanceOf(recipient), 0);
        assertTrue(account.usedNonces(manifest.nonce));
        (,, uint64 strikes) = account.agents(agent);
        assertEq(strikes, 1);
    }

    function _signedTransfer(uint256 nonce, uint256 minReceive)
        private
        view
        returns (
            IntentTypesV2.IntentManifest memory manifest,
            IntentTypesV2.ExecutionCall[] memory calls,
            IntentTypesV2.Policy memory policy,
            bytes memory signature
        )
    {
        calls = new IntentTypesV2.ExecutionCall[](1);
        calls[0] = IntentTypesV2.ExecutionCall(
            address(token), 0, abi.encodeCall(IERC20.transfer, (recipient, 100)), IntentTypesV2.Operation.Call
        );
        policy.module = IntentTypesV2.PolicyModule.Transfer;
        policy.assets = new IntentTypesV2.AssetConstraint[](1);
        policy.assets[0] = IntentTypesV2.AssetConstraint(address(token), 100, recipient, minReceive, 0);
        policy.allowances = new IntentTypesV2.AllowanceConstraint[](0);
        policy.moduleData = abi.encode(address(token), recipient, uint256(100), false, address(token), IERC20.transfer.selector);

        manifest = IntentTypesV2.IntentManifest({
            version: 2,
            account: address(account),
            owner: owner,
            agent: agent,
            chainId: block.chainid,
            callsHash: account.hashCalls(calls),
            policyHash: account.hashPolicy(policy),
            nonce: nonce,
            validAfter: uint48(block.timestamp),
            validUntil: uint48(block.timestamp + 1 hours),
            allowBatch: false,
            evidenceMode: 1
        });
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(manifest));
        signature = abi.encodePacked(r, s, v);
    }
}
