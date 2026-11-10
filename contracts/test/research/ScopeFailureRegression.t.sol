// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV1} from "../../research/scope-v1/CresnexIntentLockAccountScopeV1.sol";
import {CresnexIntentLockAccountScopeV11} from "../../research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {MockDexRouter} from "../../src/mocks/MockDexRouter.sol";

/// @notice Offline EVM calibration of driver bindings; no Anvil, RPC or gas measurements.
contract ScopeFailureRegressionTest is Test {
    uint256 private constant KEY = 0xA11CE;
    address private constant AGENT = address(0xB0B);
    address private constant RECIPIENT = address(0xCAFE);
    CresnexIntentLockAccountV2 private account;
    MockERC20 private input;
    MockERC20 private output;
    MockERC20 private filler;
    MockDexRouter private router;

    function prepare(uint8 scope) private {
        vm.warp(1_700_000_100);
        account = scope == 2
            ? CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV11(vm.addr(KEY)))))
            : scope == 1
                ? CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV1(vm.addr(KEY)))))
                : new CresnexIntentLockAccountV2(vm.addr(KEY));
        input = new MockERC20("Input", "IN", 6);
        output = new MockERC20("Output", "OUT", 18);
        filler = new MockERC20("Filler", "FILL", 18);
        router = new MockDexRouter();
        input.mint(address(account), 1_000_000e6);
        vm.prank(vm.addr(KEY));
        account.registerAgent(AGENT);
    }

    function packet(uint256 nonce, MockDexRouter.Behavior behavior, uint256 approval)
        private
        view
        returns (
            IntentTypesV2.IntentManifest memory m,
            IntentTypesV2.ExecutionCall[] memory calls,
            IntentTypesV2.Policy memory p
        )
    {
        p.module = IntentTypesV2.PolicyModule.Swap;
        p.assets = new IntentTypesV2.AssetConstraint[](8);
        for (uint256 i; i < 6; ++i) {
            p.assets[i] = IntentTypesV2.AssetConstraint(address(filler), 0, RECIPIENT, 0, 0);
        }
        p.assets[6] = IntentTypesV2.AssetConstraint(address(input), 100e6, address(account), 0, 0);
        p.assets[7] = IntentTypesV2.AssetConstraint(address(output), 0, RECIPIENT, 2 ether, 0);
        p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(input), address(router), 0);
        p.moduleData = abi.encode(address(router), address(input), address(output), RECIPIENT);
        calls = new IntentTypesV2.ExecutionCall[](2);
        calls[0] = IntentTypesV2.ExecutionCall(
            address(input), 0, abi.encodeCall(IERC20.approve, (address(router), approval)), IntentTypesV2.Operation.Call
        );
        calls[1] = IntentTypesV2.ExecutionCall(
            address(router),
            0,
            abi.encodeCall(MockDexRouter.swap, (address(input), address(output), 100e6, 2 ether, RECIPIENT, behavior)),
            IntentTypesV2.Operation.Call
        );
        m = IntentTypesV2.IntentManifest(
            2,
            address(account),
            vm.addr(KEY),
            AGENT,
            block.chainid,
            account.hashCalls(calls),
            account.hashPolicy(p),
            nonce,
            1_700_000_000,
            1_700_003_600,
            true,
            1
        );
    }

    function signature(IntentTypesV2.IntentManifest memory m, uint256 key) private view returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, account.hashIntent(m));
        return abi.encodePacked(r, s, v);
    }

    function record(bytes32 key) private view returns (ICresnexIntentLockV2.ViolationRecord memory v) {
        (bool ok, bytes memory data) = address(account).staticcall(abi.encodeWithSignature("violations(bytes32)", key));
        require(ok);
        return abi.decode(data, (ICresnexIntentLockV2.ViolationRecord));
    }

    function restored(uint64 strikes, bool quarantined) private view {
        assertEq(input.balanceOf(address(account)), 1_000_000e6);
        assertEq(input.balanceOf(address(router)), 0);
        assertEq(output.totalSupply(), 0);
        assertEq(output.balanceOf(RECIPIENT), 0);
        assertEq(output.balanceOf(address(router)), 0);
        assertEq(input.allowance(address(account), address(router)), 0);
        (bool registered, bool q, uint64 s) = account.agents(AGENT);
        assertTrue(registered);
        assertEq(q, quarantined);
        assertEq(s, strikes);
        assertEq(
            uint256(vm.load(address(account), keccak256(abi.encode(AGENT, uint256(5))))),
            1 + (quarantined ? 256 : 0) + (uint256(strikes) << 16)
        );
        bytes32 allowanceBase = keccak256(abi.encode(address(account), uint256(1)));
        assertEq(vm.load(address(input), keccak256(abi.encode(address(router), allowanceBase))), bytes32(0));
        assertEq(uint256(vm.load(address(input), keccak256(abi.encode(address(account), uint256(0))))), 1_000_000e6);
    }

    function testMatchedAuthenticationContainmentEvidenceAndQuarantine() public {
        this.exerciseContainment(0);
        this.exerciseContainment(1);
        this.exerciseContainment(2);
    }

    function exerciseContainment(uint8 scope) external {
        prepare(scope);
        (
            IntentTypesV2.IntentManifest memory m,
            IntentTypesV2.ExecutionCall[] memory calls,
            IntentTypesV2.Policy memory p
        ) = packet(41001, MockDexRouter.Behavior.Valid, 100e6);
        bytes memory bad = signature(m, 0xBAD);
        vm.expectRevert(CresnexIntentLockAccountV2.InvalidOwnerSignature.selector);
        vm.prank(AGENT);
        account.executeIntent(m, calls, p, bad);
        assertFalse(account.usedNonces(41001));
        restored(0, false);
        bytes32[3] memory keys;
        for (uint256 i; i < 3; ++i) {
            vm.roll(8 + i);
            vm.warp(1_700_000_100 + i);
            MockDexRouter.Behavior behavior = i == 0
                ? MockDexRouter.Behavior.ExcessiveInput
                : i == 1 ? MockDexRouter.Behavior.WrongRecipient : MockDexRouter.Behavior.InsufficientOutput;
            (m, calls, p) = packet(51001 + i, behavior, i == 0 ? 100e6 + 1 : 100e6);
            bytes32 digest = account.hashIntent(m);
            bytes32 inner = keccak256(
                abi.encode(i == 0 ? 6 : 7, i == 0 ? 100e6 + 1 : i == 1 ? 0 : 2 ether - 1, i == 0 ? 100e6 : 2 ether)
            );
            uint8 code = i == 0 ? 1 : 2;
            bytes memory signed = signature(m, KEY);
            vm.prank(AGENT);
            (bool success, bytes32 key) = account.executeIntent(m, calls, p, signed);
            assertFalse(success);
            assertEq(
                key,
                keccak256(
                    abi.encode(
                        digest,
                        AGENT,
                        code,
                        p.module,
                        m.callsHash,
                        inner,
                        uint64(i + 1),
                        i == 2,
                        block.number,
                        block.timestamp
                    )
                )
            );
            keys[i] = key;
            assertTrue(account.usedNonces(51001 + i));
            assertEq(vm.load(address(account), keccak256(abi.encode(51001 + i, uint256(6)))), bytes32(uint256(1)));
            restored(uint64(i + 1), i == 2);
            for (uint256 k; k <= i; ++k) {
                ICresnexIntentLockV2.ViolationRecord memory v = record(keys[k]);
                assertEq(v.strikeCount, k + 1);
                assertEq(v.quarantined, k == 2);
                assertNotEq(v.intentDigest, bytes32(0));
                assertEq(vm.load(address(account), keccak256(abi.encode(keys[k], uint256(7)))), v.intentDigest);
            }
        }
        (m, calls, p) = packet(51004, MockDexRouter.Behavior.Valid, 100e6);
        bytes memory valid = signature(m, KEY);
        vm.expectRevert(CresnexIntentLockAccountV2.AgentQuarantinedError.selector);
        vm.prank(AGENT);
        account.executeIntent(m, calls, p, valid);
        assertFalse(account.usedNonces(51004));
        restored(3, true);
        for (uint256 i; i < 3; ++i) {
            assertEq(record(keys[i]).strikeCount, i + 1);
        }
    }

    function testMatchedOrdinaryTargetFailureBindingWithoutPolicyStrike() public {
        this.exerciseOrdinary(0);
        this.exerciseOrdinary(1);
        this.exerciseOrdinary(2);
    }

    function exerciseOrdinary(uint8 scope) external {
        prepare(scope);
        (
            IntentTypesV2.IntentManifest memory m,
            IntentTypesV2.ExecutionCall[] memory calls,
            IntentTypesV2.Policy memory p
        ) = packet(61001, MockDexRouter.Behavior.RevertAfterInput, 100e6);
        bytes32 targetHash = keccak256(abi.encodePacked(uint256(4), MockDexRouter.MockPartialFailure.selector));
        bytes memory inner =
            abi.encodeWithSelector(CresnexIntentLockAccountV2.TargetCallFailed.selector, uint256(1), targetHash);
        bytes32 expected = keccak256(abi.encode(account.hashIntent(m), m.callsHash, keccak256(inner)));
        bytes memory signed = signature(m, KEY);
        vm.recordLogs();
        vm.prank(AGENT);
        uint256 gasBefore = gasleft();
        (bool success, bytes32 key) = account.executeIntent(m, calls, p, signed);
        uint256 gasUsed = gasBefore - gasleft();
        emit log_named_uint(
            scope == 0
                ? "V2 executeIntent gas"
                : scope == 1 ? "SCOPE v1 executeIntent gas" : "SCOPE v1.1 executeIntent gas",
            gasUsed
        );
        assertFalse(success);
        assertEq(key, expected);
        assertTrue(account.usedNonces(61001));
        assertEq(record(key).intentDigest, bytes32(0));
        restored(0, false);
        // Bind every outer failure event field; do not depend on reverted-frame recorder behavior.
        Vm.Log[] memory logs = vm.getRecordedLogs();
        uint256 accountEvents;

        for (uint256 i; i < logs.length; ++i) {
            if (logs[i].emitter == address(account)) {
                ++accountEvents;
                assertEq(logs[i].topics.length, 4);
                assertEq(logs[i].topics[1], account.hashIntent(m));
                assertEq(logs[i].topics[2], bytes32(uint256(uint160(AGENT))));
                assertEq(logs[i].topics[3], m.callsHash);
                assertEq(logs[i].data, abi.encode(expected));
                assertEq(logs[i].topics[0], keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)"));
            }
        }
        assertEq(accountEvents, 1);
        vm.expectRevert(CresnexIntentLockAccountV2.NonceAlreadyUsed.selector);
        vm.prank(AGENT);
        account.executeIntent(m, calls, p, signed);
        restored(0, false);
    }
}
