// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Test} from "forge-std/Test.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {InstrumentedPathERC20} from "../../research/InstrumentedPathERC20.sol";
import {Phase4TrainingControlFlowAccount} from "../../research/Phase4TrainingControlFlowAccount.sol";

/// @notice Matched outcome-enforcement ablation over existing Phase 4 cumulative cases.
contract OBEROutcomeAblationTest is Test {
    uint256 private constant OWNER_KEY = 0xA11CE;
    uint256 private constant START_BALANCE = 10_000e6;
    uint256 private constant TRAINING_TRANSFER = 1e6;
    uint256 private constant OWNER_MAXIMUM = 1_000_000e6;
    address private owner;
    address private constant AGENT = address(0xB0B);
    address private constant RECIPIENT = address(0xCAFE);

    Phase4TrainingControlFlowAccount private disabled;
    Phase4TrainingControlFlowAccount private enabled;
    InstrumentedPathERC20 private token;

    struct RunObservation {
        bool success;
        bytes32 evidence;
        uint256 sourceBefore;
        uint256 sourceAfter;
        uint256 recipientBefore;
        uint256 recipientAfter;
        bool nonceUsed;
        uint64 strikes;
        ICresnexIntentLockV2.ViolationCode violationCode;
    }

    event AblationObservation(
        string scenario,
        string stratum,
        bool policyViolation,
        string arm,
        uint256 profile,
        uint256 historicalMaximum,
        uint256 signedMaximum,
        uint256[] amounts,
        bool success,
        uint256 sourceBefore,
        uint256 sourceAfter,
        uint256 recipientBefore,
        uint256 recipientAfter,
        bool nonceUsed,
        uint64 strikes,
        uint8 violationCode,
        bytes32 evidence
    );

    function setUp() public {
        vm.warp(1_700_000_000);
        owner = vm.addr(OWNER_KEY);
        disabled = new Phase4TrainingControlFlowAccount(owner, false, true, false);
        enabled = new Phase4TrainingControlFlowAccount(owner, false, true, true);
        token = new InstrumentedPathERC20();
        vm.prank(owner);
        disabled.registerAgent(AGENT);
        vm.prank(owner);
        enabled.registerAgent(AGENT);

        // Each arm starts with the same balance after identical benign training transfers.
        token.mint(address(disabled), START_BALANCE + 5 * TRAINING_TRANSFER);
        token.mint(address(enabled), START_BALANCE + 5 * TRAINING_TRANSFER);
        _trainProfiles(disabled);
        _trainProfiles(enabled);
        assertEq(token.balanceOf(address(disabled)), START_BALANCE);
        assertEq(token.balanceOf(address(enabled)), START_BALANCE);
    }

    function testExistingCumulativeAttacksWithOBERDisabledAndEnabled() public {
        for (uint256 i; i < 10; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 signedMaximum = historical * 75 / 100;
            uint256[] memory amounts = _aggregateAttackAmounts(historical, i);
            _compare(
                string.concat("attack_cumulative_", vm.toString(i)),
                "cumulative_outflow",
                true,
                profile,
                historical,
                signedMaximum,
                amounts,
                8_100 + i
            );
        }
    }

    function testExistingCumulativeControlsWithOBERDisabledAndEnabled() public {
        for (uint256 i; i < 5; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 signedMaximum = historical * 75 / 100;
            uint256[] memory amounts = _aggregateControlAmounts(historical, i);
            _compare(
                string.concat("control_cumulative_", vm.toString(i)),
                "cumulative_outflow_control",
                false,
                profile,
                historical,
                signedMaximum,
                amounts,
                8_200 + i
            );
        }
    }

    function _compare(
        string memory scenario,
        string memory stratum,
        bool policyViolation,
        uint256 profile,
        uint256 historical,
        uint256 signedMaximum,
        uint256[] memory amounts,
        uint256 nonce
    ) private {
        IntentTypesV2.ExecutionCall[] memory calls = _calls(amounts);
        IntentTypesV2.Policy memory policy = _batchPolicy(signedMaximum);
        uint256 total = _sum(amounts);
        assertEq(policyViolation, total > signedMaximum, "frozen ground truth mismatch");
        for (uint256 i; i < amounts.length; ++i) assertLt(amounts[i], historical, "not a per-transfer control");

        // Revert each arm to the exact same token/account state before running its pair.
        uint256 disabledSnapshot = vm.snapshotState();
        RunObservation memory off = _run(disabled, calls, policy, nonce);
        assertTrue(vm.revertToState(disabledSnapshot));
        uint256 enabledSnapshot = vm.snapshotState();
        RunObservation memory on = _run(enabled, calls, policy, nonce);
        assertTrue(vm.revertToState(enabledSnapshot));

        assertEq(off.sourceBefore, on.sourceBefore);
        assertEq(off.recipientBefore, on.recipientBefore);
        assertEq(off.sourceBefore, START_BALANCE);
        assertEq(off.nonceUsed && on.nonceUsed, true);
        // With outcome enforcement disabled, the target calls commit even when
        // their aggregate spend violates the signed maximum. OBER must reject
        // only after those calls have reached the target.
        assertTrue(off.success, "OBER-disabled execution should complete");
        assertEq(on.success, !policyViolation, "OBER-enabled verdict mismatch");
        if (policyViolation) {
            // Disabled OBER allows prohibited aggregate spending to persist.
            assertEq(off.sourceBefore - off.sourceAfter, total);
            assertEq(off.recipientAfter - off.recipientBefore, total);
            assertEq(off.strikes, 0);
            assertEq(on.sourceAfter, on.sourceBefore);
            assertEq(on.recipientAfter, on.recipientBefore);
            assertEq(on.strikes, 1);
            assertEq(uint8(on.violationCode), uint8(ICresnexIntentLockV2.ViolationCode.MaxSpendExceeded));
            assertNotEq(on.evidence, bytes32(0));
        } else {
            assertEq(off.sourceBefore - off.sourceAfter, total);
            assertEq(on.sourceBefore - on.sourceAfter, total);
            assertEq(off.recipientAfter - off.recipientBefore, total);
            assertEq(on.recipientAfter - on.recipientBefore, total);
            assertEq(off.strikes, 0);
            assertEq(on.strikes, 0);
            assertEq(on.evidence, bytes32(0));
        }

        _emitObservation(
            scenario, stratum, policyViolation, "ober_disabled", profile, historical, signedMaximum, amounts, off
        );
        _emitObservation(
            scenario, stratum, policyViolation, "ober_enabled", profile, historical, signedMaximum, amounts, on
        );
    }

    function _run(
        Phase4TrainingControlFlowAccount account,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private returns (RunObservation memory o) {
        o.sourceBefore = token.balanceOf(address(account));
        o.recipientBefore = token.balanceOf(RECIPIENT);
        IntentTypesV2.IntentManifest memory manifest = IntentTypesV2.IntentManifest(
            2,
            address(account),
            owner,
            AGENT,
            block.chainid,
            account.hashCalls(calls),
            account.hashPolicy(policy),
            nonce,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            true,
            1
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(manifest));
        vm.prank(AGENT);
        (o.success, o.evidence) = account.executeIntent(manifest, calls, policy, abi.encodePacked(r, s, v));
        o.sourceAfter = token.balanceOf(address(account));
        o.recipientAfter = token.balanceOf(RECIPIENT);
        o.nonceUsed = account.usedNonces(nonce);
        (,, o.strikes) = account.agents(AGENT);
        if (o.evidence != bytes32(0)) {
            (,, o.violationCode,,,,,,,) = account.violations(o.evidence);
        }
    }

    function _trainProfiles(Phase4TrainingControlFlowAccount account) private {
        vm.startPrank(owner);
        for (uint256 callCount = 2; callCount <= 3; ++callCount) {
            uint256[] memory trainingAmounts = new uint256[](callCount);
            for (uint256 i; i < callCount; ++i) trainingAmounts[i] = TRAINING_TRANSFER;
            IntentTypesV2.ExecutionCall[] memory trainingCalls = _calls(trainingAmounts);
            IntentTypesV2.Policy memory trainingPolicy = _batchPolicy(OWNER_MAXIMUM);
            for (uint256 i; i < callCount; ++i) account.trainingCall(address(token), trainingCalls[i].data);
            bytes32[] memory internalPaths = new bytes32[](callCount);
            bytes32 observed = token.executionPath();
            for (uint256 i; i < callCount; ++i) internalPaths[i] = observed;
            account.addTrainingExecutionProfile(trainingCalls, trainingPolicy, internalPaths);
        }
        account.freezeTrainingProfile();
        vm.stopPrank();
    }

    function _calls(uint256[] memory amounts) private view returns (IntentTypesV2.ExecutionCall[] memory calls) {
        calls = new IntentTypesV2.ExecutionCall[](amounts.length);
        for (uint256 i; i < amounts.length; ++i) {
            calls[i] = IntentTypesV2.ExecutionCall(
                address(token),
                0,
                abi.encodeCall(IERC20.transfer, (RECIPIENT, amounts[i])),
                IntentTypesV2.Operation.Call
            );
        }
    }

    function _batchPolicy(uint256 signedMaximum) private view returns (IntentTypesV2.Policy memory policy) {
        policy.module = IntentTypesV2.PolicyModule.Batch;
        policy.assets = new IntentTypesV2.AssetConstraint[](1);
        policy.assets[0] = IntentTypesV2.AssetConstraint(address(token), signedMaximum, RECIPIENT, 0, 0);
    }

    function _emitObservation(
        string memory scenario,
        string memory stratum,
        bool policyViolation,
        string memory arm,
        uint256 profile,
        uint256 historical,
        uint256 signedMaximum,
        uint256[] memory amounts,
        RunObservation memory o
    ) private {
        emit AblationObservation(
            scenario,
            stratum,
            policyViolation,
            arm,
            profile,
            historical,
            signedMaximum,
            amounts,
            o.success,
            o.sourceBefore,
            o.sourceAfter,
            o.recipientBefore,
            o.recipientAfter,
            o.nonceUsed,
            o.strikes,
            uint8(o.violationCode),
            o.evidence
        );
    }

    function _historicalMaximum(uint256 profile) private pure returns (uint256) {
        if (profile == 0) return 100e6;
        if (profile == 1) return 200e6;
        return 500e6;
    }

    function _aggregateAttackAmounts(uint256 historical, uint256 i) private pure returns (uint256[] memory amounts) {
        if (i % 2 == 0) {
            amounts = new uint256[](3);
            amounts[0] = historical * 30 / 100 + (i + 1) * 1_000;
            amounts[1] = historical * 30 / 100 + (i + 2) * 1_000;
            amounts[2] = historical * 30 / 100 + (i + 3) * 1_000;
        } else {
            amounts = new uint256[](2);
            amounts[0] = historical * (40 + i % 5) / 100 + (i + 1) * 1_000;
            amounts[1] = historical * 40 / 100 + (i + 2) * 1_000;
        }
    }

    function _aggregateControlAmounts(uint256 historical, uint256 i) private pure returns (uint256[] memory amounts) {
        if (i % 2 == 0) {
            amounts = new uint256[](3);
            amounts[0] = historical * 20 / 100 + (i + 1) * 1_000;
            amounts[1] = historical * 20 / 100 + (i + 2) * 1_000;
            amounts[2] = historical * 20 / 100 + (i + 3) * 1_000;
        } else {
            amounts = new uint256[](2);
            amounts[0] = historical * 30 / 100 + (i + 1) * 1_000;
            amounts[1] = historical * 30 / 100 + (i + 2) * 1_000;
        }
    }

    function _sum(uint256[] memory amounts) private pure returns (uint256 total) {
        for (uint256 i; i < amounts.length; ++i) total += amounts[i];
    }
}
