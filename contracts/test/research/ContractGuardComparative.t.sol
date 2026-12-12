// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {ContractGuardComparativeAccount} from "../../research/ContractGuardComparativeAccount.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {MockUniswapV3Router} from "../../src/mocks/MockUniswapV3Router.sol";
import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";

/// @notice Deterministic research experiment; no production or deployable account is changed.
contract ContractGuardComparativeTest is CresnexIntentLockAccountV2Test {
    uint256 private constant INPUT = 100e6;
    uint256 private constant OUTPUT = 2 ether;

    function testA_AuthorizationOnlySamePathFinancialViolationPasses() public {
        _runUnderDelivery(false, false, 900, true);
    }

    function testB_PathGuardSamePathFinancialViolationPasses() public {
        _runUnderDelivery(true, false, 900, true);
    }

    function testC_OBERDetectsRollsBackAndPersistsEvidence() public {
        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.UnderDeliver);
        uniswapRouter.setOutputAmount(OUTPUT);
        vm.prank(address(account));
        usdc.approve(address(uniswapRouter), INPUT);
        IntentTypesV2.Policy memory policy = _policyV2(address(uniswapRouter));
        IntentTypesV2.ExecutionCall[] memory calls = _calls(address(uniswapRouter), OUTPUT);
        uint256 inputBefore = usdc.balanceOf(address(account));
        (, bytes32 evidence) = _executeV2(calls, policy, 900);
        assertNotEq(evidence, bytes32(0));
        assertTrue(account.usedNonces(900));
        assertEq(usdc.balanceOf(address(account)), inputBefore);
        assertEq(weth.balanceOf(recipient), 0);
        (,, uint64 strikes) = account.agents(agent);
        assertEq(strikes, 1);
        (,, ICresnexIntentLockV2.ViolationCode code,,,,,,,) = account.violations(evidence);
        assertEq(uint8(code), uint8(ICresnexIntentLockV2.ViolationCode.MinOutputNotMet));
    }

    function testD_PathGuardAndOBERDetectsRollsBackAndPersistsEvidence() public {
        _runUnderDelivery(true, true, 900, false);
    }

    function testA_CompliantSamePathSucceeds() public {
        _runCompliant(false, false, 910);
    }

    function testB_CompliantSamePathSucceeds() public {
        _runCompliant(true, false, 910);
    }

    function testC_CompliantSamePathSucceeds() public {
        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.Normal);
        uniswapRouter.setOutputAmount(OUTPUT);
        vm.prank(address(account));
        usdc.approve(address(uniswapRouter), INPUT);
        IntentTypesV2.ExecutionCall[] memory calls = _calls(address(uniswapRouter), OUTPUT);
        (bool ok, bytes32 evidence) = _executeV2(calls, _policyV2(address(uniswapRouter)), 910);
        assertTrue(ok);
        assertEq(evidence, bytes32(0));
        assertEq(weth.balanceOf(recipient), OUTPUT);
    }

    function testD_CompliantSamePathSucceeds() public {
        _runCompliant(true, true, 910);
    }

    function testB_AbnormalButPolicyCompliantPathIsBlockedBeforeTarget() public {
        _runAbnormalCompliantPath(true, false, 904);
    }

    function testD_AbnormalButPolicyCompliantPathIsBlockedBeforeTarget() public {
        _runAbnormalCompliantPath(true, true, 914);
    }

    function _runAbnormalCompliantPath(bool pathGuard, bool enforceOutcomes, uint256 nonce) private {
        ContractGuardComparativeAccount comp = _newAccount(pathGuard, enforceOutcomes);
        MockUniswapV3Router alternateRouter = new MockUniswapV3Router();
        alternateRouter.setOutputAmount(OUTPUT);
        vm.prank(address(comp));
        usdc.approve(address(alternateRouter), INPUT);
        IntentTypesV2.Policy memory trainingPolicy = _policy(comp, address(uniswapRouter));
        IntentTypesV2.ExecutionCall[] memory trainingCalls = _calls(address(uniswapRouter), OUTPUT);
        _trainAndFreeze(comp, trainingCalls, trainingPolicy);

        IntentTypesV2.Policy memory heldOutPolicy = _policy(comp, address(alternateRouter));
        IntentTypesV2.ExecutionCall[] memory heldOutCalls = _calls(address(alternateRouter), OUTPUT);
        vm.recordLogs();
        (bool ok, bytes32 evidence) = _execute(comp, heldOutCalls, heldOutPolicy, nonce);
        Vm.Log[] memory logs = vm.getRecordedLogs();

        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertTrue(_hasPathRejection(logs, address(comp)));
        assertEq(usdc.balanceOf(address(comp)), 1_000_000e6);
        assertEq(weth.balanceOf(recipient), 0);
        assertTrue(comp.usedNonces(nonce));
        assertEq(weth.balanceOf(address(alternateRouter)), 0);
        (,, uint64 strikes) = comp.agents(agent);
        assertEq(strikes, 0);
    }

    function testC_AlternateCompliantPathSucceedsAndOrdinaryTargetFailureIsNotPolicyEvidence() public {
        MockUniswapV3Router alternateRouter = new MockUniswapV3Router();
        alternateRouter.setOutputAmount(OUTPUT);
        vm.prank(address(account));
        usdc.approve(address(alternateRouter), INPUT);
        vm.prank(address(account));
        usdc.approve(address(uniswapRouter), INPUT);
        IntentTypesV2.ExecutionCall[] memory calls = _calls(address(alternateRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _policyV2(address(alternateRouter));
        (bool ok,) = _executeV2(calls, policy, 905);
        assertTrue(ok);
        assertEq(weth.balanceOf(recipient), OUTPUT);

        // Same selector and signed constraints; the target itself reverts after pulling input.
        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.RevertAfterInput);
        IntentTypesV2.ExecutionCall[] memory failingCalls = _calls(address(uniswapRouter), OUTPUT);
        IntentTypesV2.Policy memory failingPolicy = _policyV2(address(uniswapRouter));
        bytes32 failureEvidence;
        vm.recordLogs();
        (ok, failureEvidence) = _executeV2(failingCalls, failingPolicy, 906);
        Vm.Log[] memory failureLogs = vm.getRecordedLogs();
        assertFalse(ok);
        assertNotEq(failureEvidence, bytes32(0));
        assertTrue(
            _hasEvent(failureLogs, address(account), keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)"))
        );
        assertEq(usdc.balanceOf(address(account)), 1_000_000e6 - INPUT);
        assertEq(weth.balanceOf(recipient), OUTPUT);
        (,, uint64 strikes) = account.agents(agent);
        assertEq(strikes, 0);
        (bool recordExists, bytes memory raw) =
            address(account).staticcall(abi.encodeWithSignature("violations(bytes32)", failureEvidence));
        assertTrue(recordExists);
        ICresnexIntentLockV2.ViolationRecord memory absentRecord =
            abi.decode(raw, (ICresnexIntentLockV2.ViolationRecord));
        assertEq(uint8(absentRecord.code), uint8(ICresnexIntentLockV2.ViolationCode.None));
    }

    function _runUnderDelivery(bool pathGuard, bool enforceOutcomes, uint256 nonce, bool expectedSuccess) private {
        ContractGuardComparativeAccount comp = _newAccount(pathGuard, enforceOutcomes);
        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.UnderDeliver);
        uniswapRouter.setOutputAmount(OUTPUT);
        IntentTypesV2.Policy memory policy = _policy(comp, address(uniswapRouter));
        IntentTypesV2.ExecutionCall[] memory calls = _calls(address(uniswapRouter), OUTPUT);
        if (pathGuard) {
            _trainAndFreeze(comp, _calls(address(uniswapRouter), OUTPUT), _policy(comp, address(uniswapRouter)));
        }

        bytes32 profiledPath = comp.pathFingerprint(calls, policy);
        uint256 inputBefore = usdc.balanceOf(address(comp));
        uint256 outputBefore = weth.balanceOf(recipient);
        (bool ok, bytes32 evidence) = _execute(comp, calls, policy, nonce);

        assertEq(ok, expectedSuccess);
        assertTrue(comp.usedNonces(nonce));
        // Phase4 call validation accepted the signed call. Reaching postcondition handling is
        // established by the arm-specific state transition below.
        if (enforceOutcomes) {
            assertNotEq(evidence, bytes32(0));
            assertEq(usdc.balanceOf(address(comp)), inputBefore);
            assertEq(weth.balanceOf(recipient), outputBefore);
            (,, uint64 strikes) = comp.agents(agent);
            assertEq(strikes, 1);
            (bool found, bytes memory raw) =
                address(comp).staticcall(abi.encodeWithSignature("violations(bytes32)", evidence));
            assertTrue(found);
            ICresnexIntentLockV2.ViolationRecord memory record = abi.decode(raw, (ICresnexIntentLockV2.ViolationRecord));
            assertEq(uint8(record.code), uint8(ICresnexIntentLockV2.ViolationCode.MinOutputNotMet));
        } else {
            assertEq(evidence, bytes32(0));
            assertEq(usdc.balanceOf(address(comp)), inputBefore - INPUT);
            assertEq(weth.balanceOf(recipient), outputBefore + OUTPUT - 1);
        }
        if (pathGuard) {
            assertTrue(comp.pathProfileFrozen());
            assertTrue(comp.safePathProfiles(profiledPath));
        }
    }

    function _runCompliant(bool pathGuard, bool enforceOutcomes, uint256 nonce) private {
        ContractGuardComparativeAccount comp = _newAccount(pathGuard, enforceOutcomes);
        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.Normal);
        uniswapRouter.setOutputAmount(OUTPUT);
        IntentTypesV2.Policy memory policy = _policy(comp, address(uniswapRouter));
        IntentTypesV2.ExecutionCall[] memory calls = _calls(address(uniswapRouter), OUTPUT);
        if (pathGuard) _trainAndFreeze(comp, calls, policy);
        uint256 outputBefore = weth.balanceOf(recipient);
        (bool ok, bytes32 evidence) = _execute(comp, calls, policy, nonce);
        assertTrue(ok);
        assertEq(evidence, bytes32(0));
        assertEq(usdc.balanceOf(address(comp)), 1_000_000e6 - INPUT);
        assertEq(weth.balanceOf(recipient), outputBefore + OUTPUT);
    }

    function _newAccount(bool pathGuard, bool enforceOutcomes) private returns (ContractGuardComparativeAccount comp) {
        comp = new ContractGuardComparativeAccount(owner, pathGuard, enforceOutcomes);
        usdc.mint(address(comp), 1_000_000e6);
        vm.prank(owner);
        comp.registerAgent(agent);
        vm.prank(address(comp));
        usdc.approve(address(uniswapRouter), INPUT);
    }

    function _policy(ContractGuardComparativeAccount comp, address routerAddress)
        private
        view
        returns (IntentTypesV2.Policy memory policy)
    {
        policy.module = IntentTypesV2.PolicyModule.Swap;
        policy.assets = new IntentTypesV2.AssetConstraint[](2);
        policy.assets[0] = IntentTypesV2.AssetConstraint(address(usdc), INPUT, address(comp), 0, 0);
        policy.assets[1] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, OUTPUT, 0);
        policy.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        policy.allowances[0] = IntentTypesV2.AllowanceConstraint(address(usdc), routerAddress, 0);
        policy.moduleData = abi.encode(routerAddress, address(usdc), address(weth), recipient);
    }

    function _policyV2(address routerAddress) private view returns (IntentTypesV2.Policy memory policy) {
        policy.module = IntentTypesV2.PolicyModule.Swap;
        policy.assets = new IntentTypesV2.AssetConstraint[](2);
        policy.assets[0] = IntentTypesV2.AssetConstraint(address(usdc), INPUT, address(account), 0, 0);
        policy.assets[1] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, OUTPUT, 0);
        policy.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        policy.allowances[0] = IntentTypesV2.AllowanceConstraint(address(usdc), routerAddress, 0);
        policy.moduleData = abi.encode(routerAddress, address(usdc), address(weth), recipient);
    }

    function _calls(address routerAddress, uint256 minOutput)
        private
        view
        returns (IntentTypesV2.ExecutionCall[] memory calls)
    {
        MockUniswapV3Router.ExactInputSingleParams memory params = MockUniswapV3Router.ExactInputSingleParams(
            address(usdc), address(weth), 3000, recipient, block.timestamp + 1 hours, INPUT, minOutput, 0
        );
        calls = new IntentTypesV2.ExecutionCall[](1);
        calls[0] = IntentTypesV2.ExecutionCall(
            routerAddress,
            0,
            abi.encodeWithSelector(
                bytes4(keccak256("exactInputSingle((address,address,uint24,address,uint256,uint256,uint256,uint160))")),
                params
            ),
            IntentTypesV2.Operation.Call
        );
    }

    function _trainAndFreeze(
        ContractGuardComparativeAccount comp,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private {
        vm.startPrank(owner);
        comp.addTrainingPath(calls, policy);
        comp.freezeTrainingProfile();
        vm.stopPrank();
    }

    function _execute(
        ContractGuardComparativeAccount comp,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private returns (bool, bytes32) {
        IntentTypesV2.IntentManifest memory manifest = IntentTypesV2.IntentManifest(
            2,
            address(comp),
            owner,
            agent,
            block.chainid,
            comp.hashCalls(calls),
            comp.hashPolicy(policy),
            nonce,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            false,
            1
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, comp.hashIntent(manifest));
        string memory arm = comp.pathGuardEnabled()
            ? (comp.outcomeEnforcementEnabled() ? "D" : "B")
            : (comp.outcomeEnforcementEnabled() ? "C" : "A");
        string memory gasLabel = string(abi.encodePacked(arm, "_", _decimal(nonce)));
        vm.startSnapshotGas("ContractGuardComparative", gasLabel);
        vm.prank(agent);
        (bool success, bytes32 evidence) = comp.executeIntent(manifest, calls, policy, abi.encodePacked(r, s, v));
        vm.stopSnapshotGas();
        return (success, evidence);
    }

    function _executeV2(IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory policy, uint256 nonce)
        private
        returns (bool, bytes32)
    {
        IntentTypesV2.IntentManifest memory manifest = IntentTypesV2.IntentManifest(
            2,
            address(account),
            owner,
            agent,
            block.chainid,
            account.hashCalls(calls),
            account.hashPolicy(policy),
            nonce,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            false,
            1
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(manifest));
        vm.startSnapshotGas("ContractGuardComparative", string(abi.encodePacked("C_", _decimal(nonce))));
        vm.prank(agent);
        (bool success, bytes32 evidence) = account.executeIntent(manifest, calls, policy, abi.encodePacked(r, s, v));
        vm.stopSnapshotGas();
        return (success, evidence);
    }

    function _decimal(uint256 value) private pure returns (string memory) {
        if (value == 0) return "0";
        uint256 digits;
        uint256 copy = value;
        while (copy != 0) {
            ++digits;
            copy /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            buffer[--digits] = bytes1(uint8(48 + value % 10));
            value /= 10;
        }
        return string(buffer);
    }

    function _hasPathRejection(Vm.Log[] memory logs, address emitter) private pure returns (bool) {
        return _hasEvent(logs, emitter, keccak256("ResearchPathRejected(bytes32,bytes32)"));
    }

    function _hasEvent(Vm.Log[] memory logs, address emitter, bytes32 topic) private pure returns (bool) {
        for (uint256 i; i < logs.length; ++i) {
            if (logs[i].emitter == emitter && logs[i].topics.length > 0 && logs[i].topics[0] == topic) return true;
        }
        return false;
    }
}
