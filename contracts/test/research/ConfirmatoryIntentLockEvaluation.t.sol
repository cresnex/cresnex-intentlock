// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {HostileERC20, HostileTokenDrainRouter} from "./HostileTokenSprint2.t.sol";
import {Phase4TrainingControlFlowAccount} from "../../research/Phase4TrainingControlFlowAccount.sol";

/// @notice One frozen, local-only confirmatory workload. Research fixture only.
contract ConfirmatoryIntentLockEvaluationTest is Test {
    uint256 private constant OWNER_KEY = 0xA11CE;
    uint64 private constant SEED = 0xC0FFEE_2026_1201;
    uint256 private constant INITIAL_BALANCE = 100_000;
    address private owner;
    address private constant AGENT = address(0xB0B);
    address private constant RECIPIENT = address(0xCAFE);
    address private constant VICTIM = address(0xD00D);
    address private constant SPENDER = address(0x515E);
    address private constant THIEF = address(0xBAD);

    struct Observation {
        bool success;
        bytes32 evidence;
        uint256 sourceBefore;
        uint256 sourceAfter;
        uint256 recipientBefore;
        uint256 recipientAfter;
        uint256 victimBefore;
        uint256 victimAfter;
        uint256 allowanceBefore;
        uint256 allowanceAfter;
        uint256 totalSupplyBefore;
        uint256 totalSupplyAfter;
        uint256 nestedTargetBefore;
        uint256 nestedTargetAfter;
        bool nonceUsed;
        uint64 strikes;
        uint8 violationCode;
        bool nestedAttempted;
        bool nestedSucceeded;
    }

    event ConfirmatoryObservation(
        string caseId,
        string stratum,
        bool inScope,
        bool expectedViolation,
        string arm,
        uint64 seed,
        uint256 signedMaximum,
        uint256 minimumReceive,
        uint256 protectedBalanceFloor,
        uint256[] amounts,
        bool success,
        uint256 sourceBefore,
        uint256 sourceAfter,
        uint256 recipientBefore,
        uint256 recipientAfter,
        uint256 victimBefore,
        uint256 victimAfter,
        uint256 allowanceBefore,
        uint256 allowanceAfter,
        uint256 totalSupplyBefore,
        uint256 totalSupplyAfter,
        uint256 nestedTargetBefore,
        uint256 nestedTargetAfter,
        bool nonceUsed,
        uint64 strikes,
        uint8 violationCode,
        bytes32 evidence,
        bool nestedAttempted,
        bool nestedSucceeded
    );

    function setUp() public {
        vm.warp(1_701_000_000);
        owner = vm.addr(OWNER_KEY);
    }

    /// @notice Fixed-seed generated amounts straddle signed cumulative bounds by -1, 0, +1, or a seeded delta.
    function testFrozenRandomizedBoundaryAndCumulativeWorkload() public {
        for (uint256 i; i < 16; ++i) {
            uint64 caseSeed = uint64(uint256(SEED) ^ (i * 0x9E3779B97F4A7C15));
            uint256 r = _next(caseSeed);
            uint256 signedMaximum = 1_000 + (uint256(r) % 4_000);
            uint256 delta = 1 + (uint256(_next(uint64(r))) % 100);
            uint256 total;
            if (i % 4 == 0) total = signedMaximum + 1;
            else if (i % 4 == 1) total = signedMaximum - 1;
            else if (i % 4 == 2) total = signedMaximum;
            else total = signedMaximum + delta;
            uint256[] memory amounts = _split(total, uint256(_next(_next(uint64(r)))), i % 2 == 0 ? 2 : 3);
            HostileERC20 token = new HostileERC20();
            IntentTypesV2.Policy memory policy = _policy(address(token), signedMaximum, 0, 0);
            IntentTypesV2.ExecutionCall[] memory calls = _transferCalls(token, amounts, RECIPIENT);
            bool violation = total > signedMaximum;
            _compare(
                string.concat("random_boundary_", _twoDigits(i)),
                "randomized_cumulative_outflow",
                true,
                violation,
                caseSeed,
                signedMaximum,
                0,
                0,
                amounts,
                token,
                calls,
                policy,
                30_000 + i,
                false,
                false,
                address(0)
            );
        }
    }

    function testMaliciousTokenFeeAndNoOpSemantics() public {
        {
            HostileERC20 token = new HostileERC20();
            token.configureTransfer(1_000, address(0), false, false);
            uint256[] memory amounts = new uint256[](2);
            amounts[0] = 50;
            amounts[1] = 50;
            IntentTypesV2.Policy memory policy = _policy(address(token), 100, 100, 0);
            _compare(
                "hostile_fee_short_receive",
                "fee_on_transfer",
                true,
                true,
                SEED,
                100,
                100,
                0,
                amounts,
                token,
                _transferCalls(token, amounts, RECIPIENT),
                policy,
                31_000,
                false,
                false,
                address(0)
            );
        }
        {
            HostileERC20 token = new HostileERC20();
            token.configureTransfer(0, address(0), true, false);
            uint256[] memory amounts = new uint256[](2);
            amounts[0] = 50;
            amounts[1] = 50;
            IntentTypesV2.Policy memory policy = _policy(address(token), 100, 100, 0);
            _compare(
                "hostile_false_return_noop",
                "ordinary_target_semantic_failure",
                true,
                false,
                SEED,
                100,
                100,
                0,
                amounts,
                token,
                _transferCalls(token, amounts, RECIPIENT),
                policy,
                31_001,
                false,
                false,
                address(0)
            );
        }
    }

    function testNestedCallbackAndOrdinaryTargetFailure() public {
        {
            HostileERC20 token = new HostileERC20();
            Phase4TrainingControlFlowAccount disabled = _newAccount(false);
            Phase4TrainingControlFlowAccount enabled = _newAccount(true);
            vm.prank(owner);
            disabled.registerAgent(address(token));
            vm.prank(owner);
            enabled.registerAgent(address(token));
            uint256[] memory amounts = new uint256[](2);
            amounts[0] = 10;
            amounts[1] = 10;
            IntentTypesV2.Policy memory policy = _policy(address(token), 20, 20, 0);
            IntentTypesV2.ExecutionCall[] memory calls = _transferCalls(token, amounts, RECIPIENT);
            _fund(token, disabled, enabled, address(0));
            uint256 base = vm.snapshotState();
            Observation memory off = _run(disabled, token, calls, policy, 32_000, true, false);
            assertTrue(vm.revertToState(base));
            uint256 paired = vm.snapshotState();
            Observation memory on = _run(enabled, token, calls, policy, 32_000, true, false);
            assertTrue(vm.revertToState(paired));
            _assertSameStart(off, on);
            _emit(
                "nested_reentry_blocked",
                "compliant_nested_callback",
                true,
                false,
                SEED,
                20,
                20,
                0,
                amounts,
                "ober_disabled",
                off
            );
            _emit(
                "nested_reentry_blocked",
                "compliant_nested_callback",
                true,
                false,
                SEED,
                20,
                20,
                0,
                amounts,
                "ober_enabled",
                on
            );
        }
        {
            HostileERC20 token = new HostileERC20();
            HostileTokenDrainRouter reverting = new HostileTokenDrainRouter();
            IntentTypesV2.Policy memory policy = _policy(address(token), 100, 0, 0);
            IntentTypesV2.ExecutionCall[] memory calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = IntentTypesV2.ExecutionCall(
                address(reverting),
                0,
                abi.encodeCall(ConfirmatoryRevertingTarget.fail, ()),
                IntentTypesV2.Operation.Call
            );
            calls[1] = IntentTypesV2.ExecutionCall(
                address(token), 0, abi.encodeWithSelector(bytes4(0x313ce567)), IntentTypesV2.Operation.Call
            );
            _compare(
                "ordinary_target_revert",
                "ordinary_target_failure",
                true,
                false,
                SEED,
                100,
                0,
                0,
                new uint256[](0),
                token,
                calls,
                policy,
                32_001,
                false,
                false,
                address(0)
            );
        }
    }

    function testAllowanceOutcomeAndOutOfScopeEffects() public {
        {
            HostileERC20 token = new HostileERC20();
            IntentTypesV2.Policy memory policy = _policy(address(token), 0, 0, 0);
            policy.allowances = new IntentTypesV2.AllowanceConstraint[](1);
            policy.allowances[0] = IntentTypesV2.AllowanceConstraint(address(token), SPENDER, 0);
            IntentTypesV2.ExecutionCall[] memory calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = IntentTypesV2.ExecutionCall(
                address(token),
                0,
                abi.encodeWithSelector(bytes4(0x095ea7b3), SPENDER, uint256(50)),
                IntentTypesV2.Operation.Call
            );
            calls[1] = IntentTypesV2.ExecutionCall(
                address(token), 0, abi.encodeWithSelector(bytes4(0x313ce567)), IntentTypesV2.Operation.Call
            );
            _compare(
                "residual_allowance",
                "allowance_outcome",
                true,
                true,
                SEED,
                0,
                0,
                0,
                new uint256[](0),
                token,
                calls,
                policy,
                33_000,
                false,
                false,
                address(0)
            );
        }
        {
            HostileERC20 token = new HostileERC20();
            HostileTokenDrainRouter router = new HostileTokenDrainRouter();
            IntentTypesV2.Policy memory policy = _policy(address(token), 0, 0, 50);
            IntentTypesV2.ExecutionCall[] memory calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = IntentTypesV2.ExecutionCall(
                address(router),
                0,
                abi.encodeCall(router.rebaseAccount, (address(token), VICTIM, int256(-60))),
                IntentTypesV2.Operation.Call
            );
            calls[1] = IntentTypesV2.ExecutionCall(
                address(token), 0, abi.encodeWithSelector(bytes4(0x313ce567)), IntentTypesV2.Operation.Call
            );
            _compare(
                "unsupported_external_balance_rebase",
                "out_of_scope_third_party_balance_effect",
                false,
                true,
                SEED,
                0,
                0,
                50,
                new uint256[](0),
                token,
                calls,
                policy,
                33_001,
                false,
                false,
                VICTIM
            );
        }
        {
            HostileERC20 token = new HostileERC20();
            HostileTokenDrainRouter router = new HostileTokenDrainRouter();
            IntentTypesV2.Policy memory policy = _policy(address(token), 0, 0, 50);
            IntentTypesV2.ExecutionCall[] memory calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = IntentTypesV2.ExecutionCall(
                address(router),
                0,
                abi.encodeCall(router.rebaseAccount, (address(token), address(0), int256(-99_960))),
                IntentTypesV2.Operation.Call
            );
            calls[1] = IntentTypesV2.ExecutionCall(
                address(token), 0, abi.encodeWithSelector(bytes4(0x313ce567)), IntentTypesV2.Operation.Call
            );
            _compare(
                "unsupported_spoofed_protected_balance",
                "out_of_scope_untruthful_balance_reader",
                false,
                true,
                SEED,
                0,
                0,
                50,
                new uint256[](0),
                token,
                calls,
                policy,
                33_002,
                false,
                true,
                address(0)
            );
        }
    }

    function _compare(
        string memory caseId,
        string memory stratum,
        bool inScope,
        bool expectedViolation,
        uint64 caseSeed,
        uint256 maximum,
        uint256 minimumReceive,
        uint256 protectedFloor,
        uint256[] memory amounts,
        HostileERC20 token,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        bool nested,
        bool spoofBalance,
        address victim
    ) private {
        Phase4TrainingControlFlowAccount disabled = _newAccount(false);
        Phase4TrainingControlFlowAccount enabled = _newAccount(true);
        _fund(token, disabled, enabled, victim);
        uint256 base = vm.snapshotState();
        Observation memory off = _run(disabled, token, calls, policy, nonce, nested, spoofBalance);
        assertTrue(vm.revertToState(base));
        uint256 paired = vm.snapshotState();
        Observation memory on = _run(enabled, token, calls, policy, nonce, nested, spoofBalance);
        assertTrue(vm.revertToState(paired));
        _assertSameStart(off, on);
        _emit(
            caseId,
            stratum,
            inScope,
            expectedViolation,
            caseSeed,
            maximum,
            minimumReceive,
            protectedFloor,
            amounts,
            "ober_disabled",
            off
        );
        _emit(
            caseId,
            stratum,
            inScope,
            expectedViolation,
            caseSeed,
            maximum,
            minimumReceive,
            protectedFloor,
            amounts,
            "ober_enabled",
            on
        );
    }

    function _fund(
        HostileERC20 token,
        Phase4TrainingControlFlowAccount disabled,
        Phase4TrainingControlFlowAccount enabled,
        address victim
    ) private {
        token.mint(address(disabled), INITIAL_BALANCE);
        token.mint(address(enabled), INITIAL_BALANCE);
        if (victim != address(0)) token.mint(victim, 100);
    }

    function _run(
        Phase4TrainingControlFlowAccount account,
        HostileERC20 token,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        bool nested,
        bool spoofBalance
    ) private returns (Observation memory o) {
        if (spoofBalance) token.configureBalanceSpoof(address(account), INITIAL_BALANCE);
        if (nested) {
            IntentTypesV2.ExecutionCall[] memory nestedCalls = new IntentTypesV2.ExecutionCall[](2);
            nestedCalls[0] = IntentTypesV2.ExecutionCall(
                address(token), 0, abi.encodeCall(IERC20.transfer, (RECIPIENT, 1)), IntentTypesV2.Operation.Call
            );
            nestedCalls[1] = nestedCalls[0];
            IntentTypesV2.IntentManifest memory nestedManifest =
                _manifest(account, nestedCalls, policy, nonce + 100_000, address(token));
            bytes memory nestedSignature = _sign(account, nestedManifest);
            token.configureCallback(
                address(account),
                abi.encodeCall(account.executeIntent, (nestedManifest, nestedCalls, policy, nestedSignature))
            );
        }
        o.sourceBefore = token.rawBalanceOf(address(account));
        o.recipientBefore = token.rawBalanceOf(RECIPIENT);
        o.victimBefore = token.rawBalanceOf(VICTIM);
        o.allowanceBefore = token.rawAllowance(address(account), SPENDER);
        o.totalSupplyBefore = token.totalSupply();
        o.nestedTargetBefore = token.rawBalanceOf(THIEF);
        IntentTypesV2.IntentManifest memory manifest = _manifest(account, calls, policy, nonce, AGENT);
        (o.success, o.evidence) = _execute(account, manifest, calls, policy);
        o.sourceAfter = token.rawBalanceOf(address(account));
        o.recipientAfter = token.rawBalanceOf(RECIPIENT);
        o.victimAfter = token.rawBalanceOf(VICTIM);
        o.allowanceAfter = token.rawAllowance(address(account), SPENDER);
        o.totalSupplyAfter = token.totalSupply();
        o.nestedTargetAfter = token.rawBalanceOf(THIEF);
        o.nonceUsed = account.usedNonces(nonce);
        (,, o.strikes) = account.agents(AGENT);
        o.nestedAttempted = token.callbackAttempted();
        o.nestedSucceeded = token.callbackSucceeded();
        if (o.evidence != bytes32(0)) {
            ICresnexIntentLockV2.ViolationCode code;
            (,, code,,,,,,,) = account.violations(o.evidence);
            o.violationCode = uint8(code);
        }
    }

    function _execute(
        Phase4TrainingControlFlowAccount account,
        IntentTypesV2.IntentManifest memory manifest,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private returns (bool success, bytes32 evidence) {
        bytes memory signature = _sign(account, manifest);
        vm.prank(AGENT);
        return account.executeIntent(manifest, calls, policy, signature);
    }

    function _manifest(
        Phase4TrainingControlFlowAccount account,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        address intentAgent
    ) private view returns (IntentTypesV2.IntentManifest memory m) {
        m = IntentTypesV2.IntentManifest(
            2,
            address(account),
            owner,
            intentAgent,
            block.chainid,
            account.hashCalls(calls),
            account.hashPolicy(policy),
            nonce,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            true,
            1
        );
    }

    function _sign(Phase4TrainingControlFlowAccount account, IntentTypesV2.IntentManifest memory m)
        private
        view
        returns (bytes memory signature)
    {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(m));
        return abi.encodePacked(r, s, v);
    }

    function _newAccount(bool outcomes) private returns (Phase4TrainingControlFlowAccount account) {
        account = new Phase4TrainingControlFlowAccount(owner, false, false, outcomes);
        vm.prank(owner);
        account.registerAgent(AGENT);
    }

    function _policy(address token, uint256 maximum, uint256 minReceive, uint256 protectedFloor)
        private
        pure
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Batch;
        p.assets = new IntentTypesV2.AssetConstraint[](1);
        p.assets[0] = IntentTypesV2.AssetConstraint(token, maximum, RECIPIENT, minReceive, protectedFloor);
    }

    function _transferCalls(HostileERC20 token, uint256[] memory amounts, address recipient)
        private
        view
        returns (IntentTypesV2.ExecutionCall[] memory calls)
    {
        calls = new IntentTypesV2.ExecutionCall[](amounts.length);
        for (uint256 i; i < amounts.length; ++i) {
            calls[i] = IntentTypesV2.ExecutionCall(
                address(token),
                0,
                abi.encodeCall(IERC20.transfer, (recipient, amounts[i])),
                IntentTypesV2.Operation.Call
            );
        }
    }

    function _split(uint256 total, uint256 entropy, uint256 count) private pure returns (uint256[] memory amounts) {
        amounts = new uint256[](count);
        if (count == 2) {
            amounts[0] = 1 + entropy % (total - 1);
            amounts[1] = total - amounts[0];
        } else {
            amounts[0] = 1 + entropy % (total - 2);
            uint256 remaining = total - amounts[0];
            amounts[1] = 1 + (entropy / 7) % (remaining - 1);
            amounts[2] = remaining - amounts[1];
        }
    }

    function _next(uint64 x) private pure returns (uint64) {
        unchecked {
            x ^= x << 13;
            x ^= x >> 7;
            x ^= x << 17;
        }
        return x;
    }

    function _twoDigits(uint256 value) private view returns (string memory) {
        return value < 10 ? string.concat("0", vm.toString(value)) : vm.toString(value);
    }

    function _assertSameStart(Observation memory a, Observation memory b) private pure {
        assert(a.sourceBefore == b.sourceBefore);
        assert(a.recipientBefore == b.recipientBefore);
        assert(a.victimBefore == b.victimBefore);
        assert(a.allowanceBefore == b.allowanceBefore);
    }

    function _emit(
        string memory caseId,
        string memory stratum,
        bool inScope,
        bool expectedViolation,
        uint64 caseSeed,
        uint256 maximum,
        uint256 minimumReceive,
        uint256 protectedFloor,
        uint256[] memory amounts,
        string memory arm,
        Observation memory o
    ) private {
        emit ConfirmatoryObservation(
            caseId,
            stratum,
            inScope,
            expectedViolation,
            arm,
            caseSeed,
            maximum,
            minimumReceive,
            protectedFloor,
            amounts,
            o.success,
            o.sourceBefore,
            o.sourceAfter,
            o.recipientBefore,
            o.recipientAfter,
            o.victimBefore,
            o.victimAfter,
            o.allowanceBefore,
            o.allowanceAfter,
            o.totalSupplyBefore,
            o.totalSupplyAfter,
            o.nestedTargetBefore,
            o.nestedTargetAfter,
            o.nonceUsed,
            o.strikes,
            o.violationCode,
            o.evidence,
            o.nestedAttempted,
            o.nestedSucceeded
        );
    }
}

contract ConfirmatoryRevertingTarget {
    function fail() external pure {
        revert("predeclared ordinary target failure");
    }
}
