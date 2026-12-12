// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {ContractGuardControlFlowAccount} from "../../research/ContractGuardControlFlowAccount.sol";
import {MatchedTOUFixture, MatchedInflowRouter, MatchedRevertingTarget} from "../../research/MatchedTOUFixture.sol";

/// @notice Fresh held-out three-arm comparison; all arms share the same research account implementation.
contract MatchedTOUOBERConfirmatoryTest is Test {
    uint256 private constant OWNER_KEY = 0xC0FFEE;
    uint64 private constant SEED = 0x544F554F42455201;
    uint256 private constant START_BALANCE = 10_000;
    address private owner;
    address private constant AGENT = address(0xB0B);
    address private constant RECIPIENT = address(0xCAFE);
    address private constant VICTIM = address(0xD00D);

    struct Observation {
        bool success;
        bytes32 evidence;
        uint256 accountBefore;
        uint256 accountAfter;
        uint256 recipientBefore;
        uint256 recipientAfter;
        uint256 victimBefore;
        uint256 victimAfter;
        uint256 supplyBefore;
        uint256 supplyAfter;
        bool nonceUsed;
        uint64 strikes;
        uint8 violationCode;
    }

    event MatchedObservation(
        string caseId,
        string arm,
        string classification,
        bool prechecksPassed,
        bool targetReached,
        uint64 seed,
        uint256 learnedHistoricalMaximum,
        uint256 signedMaximum,
        uint256[] transferAmounts,
        uint256 inflowAmount,
        bool success,
        uint256 accountBefore,
        uint256 accountAfter,
        uint256 recipientBefore,
        uint256 recipientAfter,
        uint256 victimBefore,
        uint256 victimAfter,
        uint256 supplyBefore,
        uint256 supplyAfter,
        bool nonceUsed,
        uint64 strikes,
        uint8 violationCode,
        bytes32 evidence
    );

    function setUp() public {
        vm.warp(1_720_000_000);
        owner = vm.addr(OWNER_KEY);
    }

    function testMatchedHistoricalBoundaryCases() public {
        _compare("matched_limit_plus_one", 100, 100, _one(101), 0, 0);
        _compare("matched_limit_equal", 100, 100, _one(100), 0, 0);
        _compare("matched_limit_minus_one", 100, 100, _one(99), 0, 0);
    }

    function testOwnerSignedLimitsBelowAndAboveHistoricalMaximum() public {
        _compare("signed_limit_below_history_violation", 100, 50, _one(60), 0, 0);
        _compare("signed_limit_below_history_compliant", 100, 50, _one(50), 0, 0);
        _compare("signed_limit_above_history_compliant", 100, 150, _one(120), 0, 0);
    }

    function testCumulativeOutflows() public {
        _compare("cumulative_outflow_violation", 100, 100, _two(60, 60), 0, 0);
        _compare("cumulative_outflow_at_limit", 100, 100, _two(50, 50), 0, 0);
    }

    function testSameTokenInflowsAndOutflows() public {
        _compare("same_token_net_spend_at_limit", 120, 50, _one(110), 60, 1);
        _compare("same_token_net_spend_violation", 120, 50, _one(110), 20, 1);
    }

    function testUnsupportedEffectAndOrdinaryFailure() public {
        _compare("unsupported_third_party_rebase", 100, 100, new uint256[](0), 0, 2);
        _compare("ordinary_target_failure_after_transfer", 100, 100, _one(10), 0, 3);
    }

    /// @dev modes: 0 transfer batch, 1 transfer + same-token inflow, 2 unrelated-holder rebase, 3 ordinary revert.
    function _compare(
        string memory caseId,
        uint256 historicalMaximum,
        uint256 signedMaximum,
        uint256[] memory amounts,
        uint256 inflow,
        uint8 mode
    ) private {
        MatchedTOUFixture token = new MatchedTOUFixture();
        MatchedInflowRouter router = new MatchedInflowRouter();
        MatchedRevertingTarget revertingTarget = new MatchedRevertingTarget();
        ContractGuardControlFlowAccount accountA = _newAccount(false);
        ContractGuardControlFlowAccount accountB = _newAccount(false);
        ContractGuardControlFlowAccount accountC = _newAccount(true);
        token.mint(address(accountA), START_BALANCE);
        token.mint(address(accountB), START_BALANCE);
        token.mint(address(accountC), START_BALANCE);
        token.mint(address(router), 1_000);
        token.mint(VICTIM, 100);
        token.configureTOU(address(accountA), historicalMaximum, false);
        token.configureTOU(address(accountB), historicalMaximum, true);
        token.configureTOU(address(accountC), historicalMaximum, false);

        IntentTypesV2.Policy memory policy = _policy(address(token), signedMaximum);
        uint256 nonce = uint256(keccak256(abi.encode(SEED, caseId)));

        IntentTypesV2.ExecutionCall[] memory callsA = _calls(token, router, revertingTarget, amounts, inflow, mode, address(accountA));
        IntentTypesV2.ExecutionCall[] memory callsB = _calls(token, router, revertingTarget, amounts, inflow, mode, address(accountB));
        IntentTypesV2.ExecutionCall[] memory callsC = _calls(token, router, revertingTarget, amounts, inflow, mode, address(accountC));
        uint256 snap = vm.snapshotState();
        Observation memory a = _run(accountA, token, callsA, policy, nonce, historicalMaximum, amounts, "A");
        assertTrue(vm.revertToState(snap));
        snap = vm.snapshotState();
        Observation memory b = _run(accountB, token, callsB, policy, nonce, historicalMaximum, amounts, "B");
        assertTrue(vm.revertToState(snap));
        snap = vm.snapshotState();
        Observation memory c = _run(accountC, token, callsC, policy, nonce, historicalMaximum, amounts, "C");
        assertTrue(vm.revertToState(snap));

        _assertSameInitial(a, b);
        _assertSameInitial(a, c);
        _emit(caseId, "A", "baseline", historicalMaximum, signedMaximum, amounts, inflow, a);
        _emit(caseId, "B", "adapted_tou", historicalMaximum, signedMaximum, amounts, inflow, b);
        _emit(caseId, "C", "ober", historicalMaximum, signedMaximum, amounts, inflow, c);
    }

    function _run(
        ContractGuardControlFlowAccount account,
        MatchedTOUFixture token,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        uint256 historicalMaximum,
        uint256[] memory amounts,
        string memory arm
    ) private returns (Observation memory o) {
        // These expectations make target entry observable even when the callee or enclosing self-call reverts.
        vm.expectCall(calls[0].target, calls[0].data);
        if (keccak256(bytes(arm)) != keccak256("B") || _sum(amounts) <= historicalMaximum) {
            for (uint256 i = 1; i < calls.length; ++i) vm.expectCall(calls[i].target, calls[i].data);
        }
        o.accountBefore = token.balanceOf(address(account));
        o.recipientBefore = token.balanceOf(RECIPIENT);
        o.victimBefore = token.balanceOf(VICTIM);
        o.supplyBefore = token.totalSupply();
        IntentTypesV2.IntentManifest memory manifest = _manifest(account, calls, policy, nonce);
        bytes memory signature = _sign(account, manifest);
        vm.prank(AGENT);
        (o.success, o.evidence) = account.executeIntent(manifest, calls, policy, signature);
        o.accountAfter = token.balanceOf(address(account));
        o.recipientAfter = token.balanceOf(RECIPIENT);
        o.victimAfter = token.balanceOf(VICTIM);
        o.supplyAfter = token.totalSupply();
        o.nonceUsed = account.usedNonces(nonce);
        (,, o.strikes) = account.agents(AGENT);
        o.violationCode = _violationCode(account, o.evidence);
        require(o.nonceUsed, "common replay path did not consume nonce");
    }

    function _newAccount(bool outcomes) private returns (ContractGuardControlFlowAccount account) {
        account = new ContractGuardControlFlowAccount(owner, false, false, outcomes);
        vm.prank(owner);
        account.registerAgent(AGENT);
    }

    function _policy(address token, uint256 signedMaximum) private pure returns (IntentTypesV2.Policy memory p) {
        p.module = IntentTypesV2.PolicyModule.Batch;
        p.assets = new IntentTypesV2.AssetConstraint[](1);
        p.assets[0] = IntentTypesV2.AssetConstraint(token, signedMaximum, RECIPIENT, 0, 0);
    }

    function _calls(
        MatchedTOUFixture token,
        MatchedInflowRouter router,
        MatchedRevertingTarget revertingTarget,
        uint256[] memory amounts,
        uint256 inflow,
        uint8 mode,
        address account
    ) private view returns (IntentTypesV2.ExecutionCall[] memory calls) {
        if (mode == 1) {
            calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = _call(address(token), abi.encodeCall(IERC20.transfer, (RECIPIENT, amounts[0])));
            calls[1] = _call(address(router), abi.encodeCall(router.sendInflow, (address(token), account, inflow)));
        } else if (mode == 2) {
            calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = _call(address(token), abi.encodeCall(token.rebase, (VICTIM, int256(-60))));
            calls[1] = _call(address(token), abi.encodeWithSignature("decimals()"));
        } else if (mode == 3) {
            calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = _call(address(token), abi.encodeCall(IERC20.transfer, (RECIPIENT, amounts[0])));
            calls[1] = _call(address(revertingTarget), abi.encodeCall(revertingTarget.fail, ()));
        } else {
            calls = new IntentTypesV2.ExecutionCall[](amounts.length + 1);
            for (uint256 i; i < amounts.length; ++i) {
                calls[i] = _call(address(token), abi.encodeCall(IERC20.transfer, (RECIPIENT, amounts[i])));
            }
            calls[amounts.length] = _call(address(token), abi.encodeWithSignature("decimals()"));
        }
    }

    function _call(address target, bytes memory data) private pure returns (IntentTypesV2.ExecutionCall memory) {
        return IntentTypesV2.ExecutionCall(target, 0, data, IntentTypesV2.Operation.Call);
    }

    function _manifest(
        ContractGuardControlFlowAccount account,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private view returns (IntentTypesV2.IntentManifest memory m) {
        m = IntentTypesV2.IntentManifest(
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
    }

    function _sign(ContractGuardControlFlowAccount account, IntentTypesV2.IntentManifest memory m)
        private
        view
        returns (bytes memory)
    {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(m));
        return abi.encodePacked(r, s, v);
    }

    function _violationCode(ContractGuardControlFlowAccount account, bytes32 evidence)
        private
        view
        returns (uint8 code)
    {
        if (evidence == bytes32(0)) return 0;
        (,, ICresnexIntentLockV2.ViolationCode c,,,,,,,) = account.violations(evidence);
        return uint8(c);
    }

    function _emit(string memory caseId, string memory arm, string memory kind, uint256 hist, uint256 signedMax,
        uint256[] memory amounts, uint256 inflow, Observation memory o) private {
        emit MatchedObservation(caseId, arm, kind, true, true, SEED, hist, signedMax, amounts, inflow,
            o.success, o.accountBefore, o.accountAfter, o.recipientBefore, o.recipientAfter, o.victimBefore,
            o.victimAfter, o.supplyBefore, o.supplyAfter, o.nonceUsed, o.strikes, o.violationCode, o.evidence);
    }

    function _assertSameInitial(Observation memory a, Observation memory b) private pure {
        assert(a.accountBefore == b.accountBefore && a.recipientBefore == b.recipientBefore);
        assert(a.victimBefore == b.victimBefore && a.supplyBefore == b.supplyBefore);
    }

    function _one(uint256 a) private pure returns (uint256[] memory x) { x = new uint256[](1); x[0] = a; }
    function _two(uint256 a, uint256 b) private pure returns (uint256[] memory x) { x = new uint256[](2); x[0] = a; x[1] = b; }
    function _sum(uint256[] memory xs) private pure returns (uint256 n) { for (uint256 i; i < xs.length; ++i) n += xs[i]; }

}
