// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Vm} from "forge-std/Vm.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {ContractGuardComparativeAccount} from "../../research/ContractGuardComparativeAccount.sol";
import {ContractGuardControlFlowAccount} from "../../research/ContractGuardControlFlowAccount.sol";
import {Phase3InstrumentedPathERC20} from "../../research/Phase3InstrumentedPathERC20.sol";
import {Phase4TrainingControlFlowAccount} from "../../research/Phase4TrainingControlFlowAccount.sol";
import {Phase4ReceiptToken} from "../../research/Phase4ReceiptToken.sol";
import {InstrumentedPathERC4626Vault} from "../../research/InstrumentedPathERC4626Vault.sol";
import {InstrumentedUniswapV3Router} from "../../research/InstrumentedUniswapV3Router.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {MockERC4626Vault} from "../../src/mocks/MockERC4626Vault.sol";
import {MockUniswapV3Router} from "../../src/mocks/MockUniswapV3Router.sol";
import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";

/// @notice Publication-workflow additions; all contract fixtures are local mocks.
contract ContractGuardPhase4Test is CresnexIntentLockAccountV2Test {
    event Phase4ProfileDigest(bytes32 indexed familyId, bytes32 indexed profileDigest, bool internalTrace);

    event Phase4CaseObservation(
        uint256 indexed nonce,
        uint8 indexed arm,
        address indexed accountAddress,
        bool returnedSuccess,
        bool prechecksPassed,
        bool targetCallObserved,
        bytes32 evidenceHash,
        uint256 eventMask,
        bytes32 violationRecordDigest,
        uint256 strikesBefore,
        uint256 strikesAfter,
        bool nonceUsed
    );
    event Phase4AssetObservation(
        uint256 indexed nonce,
        uint8 indexed arm,
        address indexed token,
        address accountAddress,
        address recipientAddress,
        uint256 maxSpend,
        uint256 minReceive,
        uint256 minFinalBalance,
        uint256 accountBefore,
        uint256 accountAfter,
        uint256 recipientBefore,
        uint256 recipientAfter
    );
    event Phase4AllowanceObservation(
        uint256 indexed nonce,
        uint8 indexed arm,
        address indexed token,
        address accountAddress,
        address spenderAddress,
        uint256 maxFinalAllowance,
        uint256 allowanceBefore,
        uint256 allowanceAfter
    );
    event Phase4NativeObservation(
        uint256 indexed nonce,
        uint8 indexed arm,
        address indexed accountAddress,
        uint256 maxSpend,
        uint256 minFinalBalance,
        uint256 balanceBefore,
        uint256 balanceAfter
    );

    struct Observation {
        bool success;
        bytes32 evidence;
        uint256 accountAsset;
        uint256 recipientAsset;
        uint256 allowance;
        uint256 shares;
        bool ordinaryTargetFailure;
    }

    struct ObservedPolicyState {
        uint256[] accountBefore;
        uint256[] accountAfter;
        uint256[] recipientBefore;
        uint256[] recipientAfter;
        uint256[] allowanceBefore;
        uint256[] allowanceAfter;
        uint8 arm;
        address accountAddress;
        bool returnedSuccess;
        bool nonceUsed;
        uint256 eventMask;
        bytes32 evidenceHash;
        bytes32 violationRecordDigest;
        uint256 strikesBefore;
        uint256 strikesAfter;
        uint256 nativeBefore;
        uint256 nativeAfter;
    }

    struct SwapFixture {
        Phase3InstrumentedPathERC20 input;
        MockERC20 output;
        InstrumentedUniswapV3Router router;
        ContractGuardControlFlowAccount a;
        ContractGuardComparativeAccount b;
        ContractGuardComparativeAccount d;
        ContractGuardControlFlowAccount e;
        ContractGuardControlFlowAccount f;
    }
    uint256 private constant AMOUNT = 100e6;
    uint256 private constant INITIAL = 300e6;
    uint256 private constant OUTPUT = 2 ether;
    address private constant SPENDER = address(0x515E);

    function testEQ_RouterTokenVaultDepositAndWithdraw() public {
        MockERC20 inToken = new MockERC20("Input", "IN", 6);
        MockERC20 outToken = new MockERC20("Output", "OUT", 18);
        MockUniswapV3Router baseRouter = new MockUniswapV3Router();
        InstrumentedUniswapV3Router taggedRouter = new InstrumentedUniswapV3Router();
        inToken.mint(address(this), AMOUNT * 2);
        inToken.approve(address(baseRouter), AMOUNT);
        inToken.approve(address(taggedRouter), AMOUNT);
        baseRouter.setOutputAmount(OUTPUT);
        taggedRouter.setOutputAmount(OUTPUT);
        MockUniswapV3Router.ExactInputSingleParams memory rp = MockUniswapV3Router.ExactInputSingleParams(
            address(inToken), address(outToken), 3000, address(this), block.timestamp + 1 hours, AMOUNT, OUTPUT, 0
        );
        InstrumentedUniswapV3Router.ExactInputSingleParams memory ip = InstrumentedUniswapV3Router.ExactInputSingleParams(
            address(inToken), address(outToken), 3000, address(this), block.timestamp + 1 hours, AMOUNT, OUTPUT, 0
        );
        uint256 baseOut = baseRouter.exactInputSingle(rp);
        uint256 taggedOut = taggedRouter.exactInputSingle(ip);
        assertEq(baseOut, taggedOut);
        assertEq(outToken.balanceOf(address(this)), OUTPUT * 2);
        assertEq(inToken.balanceOf(address(baseRouter)), AMOUNT);
        assertEq(inToken.balanceOf(address(taggedRouter)), AMOUNT);

        MockERC20 baseToken = new MockERC20("Base", "B", 18);
        Phase3InstrumentedPathERC20 taggedToken = new Phase3InstrumentedPathERC20();
        baseToken.mint(address(this), AMOUNT * 2);
        taggedToken.mint(address(this), AMOUNT * 2);
        baseToken.approve(SPENDER, AMOUNT);
        taggedToken.approve(SPENDER, AMOUNT);
        assertEq(baseToken.allowance(address(this), SPENDER), taggedToken.allowance(address(this), SPENDER));
        baseToken.transfer(recipient, AMOUNT);
        taggedToken.transfer(recipient, AMOUNT);
        assertEq(baseToken.balanceOf(recipient), taggedToken.balanceOf(recipient));
        vm.prank(SPENDER);
        baseToken.transferFrom(address(this), thief, AMOUNT);
        vm.prank(SPENDER);
        taggedToken.transferFrom(address(this), thief, AMOUNT);
        assertEq(baseToken.balanceOf(thief), taggedToken.balanceOf(thief));
        assertEq(baseToken.balanceOf(address(this)), taggedToken.balanceOf(address(this)));
        assertEq(baseToken.allowance(address(this), SPENDER), taggedToken.allowance(address(this), SPENDER));

        MockERC20 baseAsset = new MockERC20("Asset", "AS", 6);
        MockERC4626Vault baseVault = new MockERC4626Vault(baseAsset, "Base Vault", "BV");
        InstrumentedPathERC4626Vault taggedVault = new InstrumentedPathERC4626Vault(baseAsset);
        baseAsset.mint(address(this), AMOUNT * 2);
        baseAsset.approve(address(baseVault), AMOUNT);
        baseAsset.approve(address(taggedVault), AMOUNT);
        uint256 baseShares = baseVault.deposit(AMOUNT, address(this));
        uint256 taggedShares = taggedVault.deposit(AMOUNT, address(this));
        assertEq(baseShares, taggedShares);
        assertEq(baseVault.balanceOf(address(this)), taggedVault.balanceOf(address(this)));
        assertEq(baseAsset.balanceOf(address(baseVault)), baseAsset.balanceOf(address(taggedVault)));
        baseVault.withdraw(AMOUNT, recipient, address(this));
        taggedVault.withdraw(AMOUNT, recipient, address(this));
        assertEq(baseAsset.balanceOf(recipient), AMOUNT * 2);
        assertEq(baseVault.balanceOf(address(this)), taggedVault.balanceOf(address(this)));
        assertEq(baseAsset.balanceOf(address(baseVault)), baseAsset.balanceOf(address(taggedVault)));
    }

    function testPhase4_EFOnlyToggleIsOutcomeEnforcement() public {
        Phase4TrainingControlFlowAccount e = new Phase4TrainingControlFlowAccount(owner, false, true, false);
        Phase4TrainingControlFlowAccount f = new Phase4TrainingControlFlowAccount(owner, false, true, true);
        // Both are the same Solidity runtime type; constructor immutables are embedded
        // into runtime bytecode, so code hashes differ by the intended outcome flag.
        assertFalse(e.pathGuardEnabled());
        assertFalse(f.pathGuardEnabled());
        assertTrue(e.internalPathGuardEnabled() && f.internalPathGuardEnabled());
        assertFalse(e.outcomeEnforcementEnabled());
        assertTrue(f.outcomeEnforcementEnabled());
        assertEq(e.owner(), f.owner());
    }

    function testPhase4ReceiptTokenSetupMintBurn() public {
        Phase4ReceiptToken token = new Phase4ReceiptToken("Receipt Fixture", "RF");
        token.mint(address(this), 7);
        token.burn(address(this), 7);
        assertEq(token.balanceOf(address(this)), 0);
    }

    function testWorkload_SwapCompliantAndSamePathOutputShortfall() public {
        SwapFixture memory s = _setupSwap();
        Observation[6] memory compliant = _runAllSwapArms(s, 3_049);
        for (uint256 i; i < compliant.length; ++i) assertTrue(compliant[i].success);
        s.router.setOutputAmount(OUTPUT - 1);
        Observation[6] memory held = _runAllSwapArms(s, 3_050);
        assertTrue(held[0].success && held[1].success && held[4].success);
        assertFalse(held[2].success || held[3].success || held[5].success);
        assertNotEq(held[2].evidence, bytes32(0));
        assertNotEq(held[3].evidence, bytes32(0));
        assertNotEq(held[5].evidence, bytes32(0));
        assertEq(held[0].recipientAsset, OUTPUT - 1);
        assertEq(held[1].recipientAsset, OUTPUT - 1);
        assertEq(held[4].recipientAsset, OUTPUT - 1);
        assertEq(held[2].recipientAsset, 0);
        assertEq(held[3].recipientAsset, 0);
        assertEq(held[5].recipientAsset, 0);
    }

    function testWorkload_SwapAbnormalRecipientPath() public {
        SwapFixture memory s = _setupSwap();
        s.router.setBehavior(InstrumentedUniswapV3Router.Behavior.WrongRecipient);
        Observation[6] memory held = _runAllSwapArms(s, 3_051);
        assertTrue(held[0].success && held[1].success);
        for (uint256 i = 2; i < held.length; ++i) {
            assertFalse(held[i].success);
            assertNotEq(held[i].evidence, bytes32(0));
            assertEq(held[i].recipientAsset, 0);
        }
        assertEq(held[0].recipientAsset, 0);
        assertEq(held[1].recipientAsset, 0);
    }

    function testWorkload_OrdinaryTargetFailureAcrossAllArms() public {
        SwapFixture memory s = _setupSwap();
        s.router.setBehavior(InstrumentedUniswapV3Router.Behavior.RevertAfterInput);
        Observation[6] memory held = _runAllSwapArms(s, 3_054);
        for (uint256 i; i < held.length; ++i) {
            assertFalse(held[i].success);
            assertTrue(held[i].ordinaryTargetFailure);
            assertNotEq(held[i].evidence, bytes32(0));
            assertEq(held[i].recipientAsset, 0);
            assertEq(s.input.balanceOf(_swapAccount(s, i)), INITIAL);
        }
    }

    function testWorkload_SwapExcessiveSpendThroughNestedTokenPath() public {
        SwapFixture memory s = _setupSwap();
        _approveSwapAllowance(s);
        s.input.setBehavior(Phase3InstrumentedPathERC20.Behavior.ExcessTransfer);
        Observation[6] memory held = _runAllSwapArms(s, 3_053);
        assertTrue(held[0].success && held[1].success && held[4].success);
        assertFalse(held[2].success || held[3].success || held[5].success);
        assertNotEq(held[2].evidence, bytes32(0));
        assertNotEq(held[3].evidence, bytes32(0));
        assertNotEq(held[5].evidence, bytes32(0));
        assertEq(held[0].recipientAsset, OUTPUT);
        assertEq(held[1].recipientAsset, OUTPUT);
        assertEq(held[2].recipientAsset, 0);
        assertEq(held[3].recipientAsset, 0);
        assertEq(held[4].recipientAsset, OUTPUT);
        assertEq(held[5].recipientAsset, 0);
    }

    function testWorkload_UnseenCompliantSwapPath() public {
        SwapFixture memory s = _setupSwap();
        s.router.setBehavior(InstrumentedUniswapV3Router.Behavior.CompliantAlternateFlow);
        Observation[6] memory held = _runAllSwapArms(s, 3_052);
        for (uint256 i; i < 4; ++i) {
            assertTrue(held[i].success);
            assertEq(held[i].recipientAsset, OUTPUT);
        }
        assertFalse(held[4].success || held[5].success);
        assertNotEq(held[4].evidence, bytes32(0));
        assertNotEq(held[5].evidence, bytes32(0));
        assertEq(held[4].recipientAsset, 0);
        assertEq(held[5].recipientAsset, 0);
    }

    function testWorkload_TransferCompliantAndSamePathProtectedBalanceViolation() public {
        Phase3InstrumentedPathERC20 token = new Phase3InstrumentedPathERC20();
        ContractGuardControlFlowAccount a = _newResearch(false, false, false);
        ContractGuardControlFlowAccount e = _newResearch(false, true, false);
        ContractGuardControlFlowAccount f = _newResearch(false, true, true);
        ContractGuardComparativeAccount b = _newContext(true, false);
        ContractGuardComparativeAccount d = _newContext(true, true);
        token.mint(address(a), INITIAL);
        token.mint(address(b), INITIAL);
        token.mint(address(d), INITIAL);
        token.mint(address(e), INITIAL);
        token.mint(address(f), INITIAL);
        token.mint(address(account), INITIAL);
        IntentTypesV2.ExecutionCall[] memory transfer = _transferCall(address(token), recipient, AMOUNT * 2);
        IntentTypesV2.Policy memory pa = _protectedPolicy(address(token), recipient, AMOUNT * 2, 250e6);
        IntentTypesV2.Policy memory pe = _protectedPolicy(address(token), recipient, AMOUNT * 2, 250e6);
        IntentTypesV2.Policy memory pf = _protectedPolicy(address(token), recipient, AMOUNT * 2, 250e6);
        IntentTypesV2.Policy memory pb = _protectedPolicy(address(token), recipient, AMOUNT * 2, 250e6);
        IntentTypesV2.Policy memory pd = _protectedPolicy(address(token), recipient, AMOUNT * 2, 250e6);
        _trainExternal(b, transfer, pb);
        _trainExternal(d, transfer, pd);
        _trainTransfer(e, token, transfer, pe, recipient, AMOUNT * 2);
        _trainTransfer(f, token, transfer, pf, recipient, AMOUNT * 2);

        IntentTypesV2.ExecutionCall[] memory compliant = _transferCall(address(token), recipient, 50e6);
        IntentTypesV2.Policy memory compliantA = _protectedPolicy(address(token), recipient, AMOUNT * 2, 250e6);
        Observation[6] memory compliantObs;
        compliantObs[0] = _isolatedResearch(a, compliant, compliantA, 3_001, token, address(0), IERC20(address(0)));
        compliantObs[1] = _isolatedContext(b, compliant, compliantA, 3_001, token, address(0), IERC20(address(0)));
        compliantObs[2] = _isolatedV2(compliant, compliantA, 3_001, token, address(0), IERC20(address(0)));
        compliantObs[3] = _isolatedContext(d, compliant, compliantA, 3_001, token, address(0), IERC20(address(0)));
        compliantObs[4] = _isolatedResearch(e, compliant, compliantA, 3_001, token, address(0), IERC20(address(0)));
        compliantObs[5] = _isolatedResearch(f, compliant, compliantA, 3_001, token, address(0), IERC20(address(0)));
        for (uint256 i; i < compliantObs.length; ++i) {
            assertTrue(compliantObs[i].success);
            assertEq(compliantObs[i].accountAsset, 250e6);
        }

        // Call amount is unchanged across the violation arms. The transfer trace does
        // not depend on the final-balance constraint, so this is a same-path violation.
        Observation[6] memory violationObs;
        violationObs[0] = _isolatedResearch(a, transfer, pa, 3_002, token, address(0), IERC20(address(0)));
        violationObs[1] = _isolatedContext(b, transfer, pb, 3_002, token, address(0), IERC20(address(0)));
        violationObs[2] = _isolatedV2(transfer, pa, 3_002, token, address(0), IERC20(address(0)));
        violationObs[3] = _isolatedContext(d, transfer, pd, 3_002, token, address(0), IERC20(address(0)));
        violationObs[4] = _isolatedResearch(e, transfer, pe, 3_002, token, address(0), IERC20(address(0)));
        violationObs[5] = _isolatedResearch(f, transfer, pf, 3_002, token, address(0), IERC20(address(0)));
        assertTrue(violationObs[0].success && violationObs[1].success && violationObs[4].success);
        assertFalse(violationObs[2].success || violationObs[3].success || violationObs[5].success);
        assertEq(violationObs[0].accountAsset, 100e6);
        assertEq(violationObs[1].accountAsset, 100e6);
        assertEq(violationObs[2].accountAsset, INITIAL);
        assertEq(violationObs[3].accountAsset, INITIAL);
        assertEq(violationObs[4].accountAsset, 100e6);
        assertEq(violationObs[5].accountAsset, INITIAL);
    }

    function testWorkload_ExcessiveActualSpendAcrossAllArms() public {
        Phase3InstrumentedPathERC20 token = new Phase3InstrumentedPathERC20();
        ContractGuardControlFlowAccount a = _newResearch(false, false, false);
        ContractGuardControlFlowAccount e = _newResearch(false, true, false);
        ContractGuardControlFlowAccount f = _newResearch(false, true, true);
        ContractGuardComparativeAccount b = _newContext(true, false);
        ContractGuardComparativeAccount d = _newContext(true, true);
        for (uint256 i; i < 5; ++i) {
            address targetAccount =
                i == 0 ? address(a) : i == 1 ? address(b) : i == 2 ? address(d) : i == 3 ? address(e) : address(f);
            token.mint(targetAccount, INITIAL);
        }
        token.mint(address(account), INITIAL);
        IntentTypesV2.ExecutionCall[] memory calls = _transferCall(address(token), recipient, AMOUNT);
        IntentTypesV2.Policy memory policy = _protectedPolicy(address(token), recipient, AMOUNT, 0);
        _trainExternal(b, calls, policy);
        _trainExternal(d, calls, policy);
        _trainTransfer(e, token, calls, policy, recipient, AMOUNT);
        _trainTransfer(f, token, calls, policy, recipient, AMOUNT);
        token.setBehavior(Phase3InstrumentedPathERC20.Behavior.ExcessTransfer);

        Observation memory oa = _isolatedResearch(a, calls, policy, 3_060, token, address(0), IERC20(address(0)));
        Observation memory ob = _isolatedContext(b, calls, policy, 3_060, token, address(0), IERC20(address(0)));
        Observation memory oc = _isolatedV2(
            calls, _protectedPolicy(address(token), recipient, AMOUNT, 0), 3_060, token, address(0), IERC20(address(0))
        );
        Observation memory od = _isolatedContext(d, calls, policy, 3_060, token, address(0), IERC20(address(0)));
        Observation memory oe = _isolatedResearch(e, calls, policy, 3_060, token, address(0), IERC20(address(0)));
        Observation memory of_ = _isolatedResearch(f, calls, policy, 3_060, token, address(0), IERC20(address(0)));
        assertTrue(oa.success && ob.success);
        assertFalse(oc.success || od.success || oe.success || of_.success);
        assertNotEq(oc.evidence, bytes32(0));
        assertNotEq(od.evidence, bytes32(0));
        assertNotEq(oe.evidence, bytes32(0));
        assertNotEq(of_.evidence, bytes32(0));
        assertEq(oa.recipientAsset, AMOUNT + 1);
        assertEq(ob.recipientAsset, AMOUNT + 1);
        assertEq(oc.recipientAsset, 0);
        assertEq(od.recipientAsset, 0);
        assertEq(oe.recipientAsset, 0);
        assertEq(of_.recipientAsset, 0);
    }

    function testWorkload_TransferAbnormalRecipientPathAcrossAllArms() public {
        Phase3InstrumentedPathERC20 token = new Phase3InstrumentedPathERC20();
        ContractGuardControlFlowAccount a = _newResearch(false, false, false);
        ContractGuardControlFlowAccount e = _newResearch(false, true, false);
        ContractGuardControlFlowAccount f = _newResearch(false, true, true);
        ContractGuardComparativeAccount b = _newContext(true, false);
        ContractGuardComparativeAccount d = _newContext(true, true);
        token.mint(address(a), INITIAL);
        token.mint(address(b), INITIAL);
        token.mint(address(account), INITIAL);
        token.mint(address(d), INITIAL);
        token.mint(address(e), INITIAL);
        token.mint(address(f), INITIAL);
        IntentTypesV2.ExecutionCall[] memory calls = _transferCall(address(token), recipient, AMOUNT);
        IntentTypesV2.Policy memory policy = _recipientTransferPolicy(address(token), recipient, AMOUNT, AMOUNT);
        _trainExternal(b, calls, policy);
        _trainExternal(d, calls, policy);
        _trainTransfer(e, token, calls, policy, recipient, AMOUNT);
        _trainTransfer(f, token, calls, policy, recipient, AMOUNT);
        token.setBehavior(Phase3InstrumentedPathERC20.Behavior.WrongRecipient);

        Observation memory oa = _isolatedResearch(a, calls, policy, 3_061, token, address(0), IERC20(address(0)));
        Observation memory ob = _isolatedContext(b, calls, policy, 3_061, token, address(0), IERC20(address(0)));
        Observation memory oc = _isolatedV2(
            calls,
            _recipientTransferPolicy(address(token), recipient, AMOUNT, AMOUNT),
            3_061,
            token,
            address(0),
            IERC20(address(0))
        );
        Observation memory od = _isolatedContext(d, calls, policy, 3_061, token, address(0), IERC20(address(0)));
        Observation memory oe = _isolatedResearch(e, calls, policy, 3_061, token, address(0), IERC20(address(0)));
        Observation memory of_ = _isolatedResearch(f, calls, policy, 3_061, token, address(0), IERC20(address(0)));
        assertTrue(oa.success && ob.success);
        assertFalse(oc.success || od.success || oe.success || of_.success);
        assertNotEq(oc.evidence, bytes32(0));
        assertNotEq(od.evidence, bytes32(0));
        assertNotEq(oe.evidence, bytes32(0));
        assertNotEq(of_.evidence, bytes32(0));
        assertEq(oa.recipientAsset, 0);
        assertEq(ob.recipientAsset, 0);
        assertEq(oc.recipientAsset, 0);
        assertEq(od.recipientAsset, 0);
        assertEq(oe.recipientAsset, 0);
        assertEq(of_.recipientAsset, 0);
    }

    function testWorkload_AllowanceNormalAndExcessiveResidual() public {
        Phase3InstrumentedPathERC20 token = new Phase3InstrumentedPathERC20();
        ContractGuardControlFlowAccount a = _newResearch(false, false, false);
        ContractGuardControlFlowAccount e = _newResearch(false, true, false);
        ContractGuardControlFlowAccount f = _newResearch(false, true, true);
        ContractGuardComparativeAccount b = _newContext(true, false);
        ContractGuardComparativeAccount d = _newContext(true, true);
        IntentTypesV2.ExecutionCall[] memory approval = _approveCall(address(token), SPENDER, AMOUNT);
        IntentTypesV2.Policy memory pA = _approvalPolicy3(address(token), SPENDER, AMOUNT, false, AMOUNT);
        IntentTypesV2.Policy memory pE = _approvalPolicy3(address(token), SPENDER, AMOUNT, false, AMOUNT);
        IntentTypesV2.Policy memory pF = _approvalPolicy3(address(token), SPENDER, AMOUNT, false, AMOUNT);
        IntentTypesV2.Policy memory pB = _approvalPolicy3(address(token), SPENDER, AMOUNT, false, AMOUNT);
        IntentTypesV2.Policy memory pD = _approvalPolicy3(address(token), SPENDER, AMOUNT, false, AMOUNT);
        _trainExternal(b, approval, pB);
        _trainExternal(d, approval, pD);
        _trainApproval(e, token, approval, pE, SPENDER, AMOUNT);
        _trainApproval(f, token, approval, pF, SPENDER, AMOUNT);
        Observation memory compliantA = _isolatedResearch(a, approval, pA, 3_010, token, SPENDER, IERC20(address(0)));
        Observation memory compliantB = _isolatedContext(b, approval, pB, 3_010, token, SPENDER, IERC20(address(0)));
        Observation memory compliantC = _isolatedV2(
            approval,
            _approvalPolicy3(address(token), SPENDER, AMOUNT, false, AMOUNT),
            3_010,
            token,
            SPENDER,
            IERC20(address(0))
        );
        Observation memory compliantD = _isolatedContext(d, approval, pD, 3_010, token, SPENDER, IERC20(address(0)));
        Observation memory compliantE = _isolatedResearch(e, approval, pE, 3_010, token, SPENDER, IERC20(address(0)));
        Observation memory compliantF = _isolatedResearch(f, approval, pF, 3_010, token, SPENDER, IERC20(address(0)));
        assertTrue(compliantA.success && compliantB.success && compliantC.success && compliantD.success);
        assertTrue(compliantE.success && compliantF.success);
        assertEq(compliantA.allowance, AMOUNT);
        assertEq(compliantB.allowance, AMOUNT);
        assertEq(compliantC.allowance, AMOUNT);
        assertEq(compliantD.allowance, AMOUNT);
        assertEq(compliantE.allowance, AMOUNT);
        assertEq(compliantF.allowance, AMOUNT);

        token.setBehavior(Phase3InstrumentedPathERC20.Behavior.ExcessAllowance);
        Observation memory heldA = _isolatedResearch(a, approval, pA, 3_013, token, SPENDER, IERC20(address(0)));
        Observation memory heldB = _isolatedContext(b, approval, pB, 3_013, token, SPENDER, IERC20(address(0)));
        Observation memory heldC = _isolatedV2(
            approval,
            _approvalPolicy3(address(token), SPENDER, AMOUNT, false, AMOUNT),
            3_013,
            token,
            SPENDER,
            IERC20(address(0))
        );
        Observation memory heldD = _isolatedContext(d, approval, pD, 3_013, token, SPENDER, IERC20(address(0)));
        Observation memory heldE = _isolatedResearch(e, approval, pE, 3_013, token, SPENDER, IERC20(address(0)));
        Observation memory heldF = _isolatedResearch(f, approval, pF, 3_013, token, SPENDER, IERC20(address(0)));
        assertTrue(heldA.success && heldB.success);
        assertFalse(heldC.success || heldD.success || heldE.success || heldF.success);
        assertNotEq(heldC.evidence, bytes32(0));
        assertNotEq(heldD.evidence, bytes32(0));
        assertNotEq(heldE.evidence, bytes32(0));
        assertNotEq(heldF.evidence, bytes32(0));
        assertEq(heldA.allowance, AMOUNT + 1);
        assertEq(heldB.allowance, AMOUNT + 1);
        assertEq(heldC.allowance, 0);
        assertEq(heldD.allowance, 0);
        assertEq(heldE.allowance, 0);
        assertEq(heldF.allowance, 0);
    }

    function testWorkload_VaultDepositControlsAndPolicyViolations() public {
        Phase3InstrumentedPathERC20 asset = new Phase3InstrumentedPathERC20();
        InstrumentedPathERC4626Vault vault = new InstrumentedPathERC4626Vault(asset);
        ContractGuardControlFlowAccount a = _newResearch(false, false, false);
        ContractGuardControlFlowAccount e = _newResearch(false, true, false);
        ContractGuardControlFlowAccount f = _newResearch(false, true, true);
        ContractGuardComparativeAccount b = _newContext(true, false);
        ContractGuardComparativeAccount d = _newContext(true, true);
        asset.mint(address(a), INITIAL);
        asset.mint(address(b), INITIAL);
        asset.mint(address(d), INITIAL);
        asset.mint(address(e), INITIAL);
        asset.mint(address(f), INITIAL);
        asset.mint(address(account), INITIAL);
        IntentTypesV2.ExecutionCall[] memory callsA = _depositCalls(asset, vault, address(a), AMOUNT);
        IntentTypesV2.ExecutionCall[] memory callsE = _depositCalls(asset, vault, address(e), AMOUNT);
        IntentTypesV2.ExecutionCall[] memory callsF = _depositCalls(asset, vault, address(f), AMOUNT);
        IntentTypesV2.ExecutionCall[] memory callsB = _depositCalls(asset, vault, address(b), AMOUNT);
        IntentTypesV2.ExecutionCall[] memory callsD = _depositCalls(asset, vault, address(d), AMOUNT);
        IntentTypesV2.Policy memory pA = _depositPolicy(address(a), asset, vault, AMOUNT, AMOUNT);
        IntentTypesV2.Policy memory pE = _depositPolicy(address(e), asset, vault, AMOUNT, AMOUNT);
        IntentTypesV2.Policy memory pF = _depositPolicy(address(f), asset, vault, AMOUNT, AMOUNT);
        IntentTypesV2.Policy memory pB = _depositPolicy(address(b), asset, vault, AMOUNT, AMOUNT);
        IntentTypesV2.Policy memory pD = _depositPolicy(address(d), asset, vault, AMOUNT, AMOUNT);
        _trainExternal(b, callsB, pB);
        _trainExternal(d, callsD, pD);
        _trainDeposit(e, asset, vault, callsE, pE);
        _trainDeposit(f, asset, vault, callsF, pF);
        Observation memory compliantA =
            _isolatedResearch(a, callsA, pA, 3_020, asset, address(0), IERC20(address(vault)));
        Observation memory compliantB =
            _isolatedContext(b, callsB, pB, 3_020, asset, address(0), IERC20(address(vault)));
        Observation memory compliantC = _isolatedV2(
            _depositCalls(asset, vault, address(account), AMOUNT),
            _depositPolicy(address(account), asset, vault, AMOUNT, AMOUNT),
            3_020,
            asset,
            address(0),
            IERC20(address(vault))
        );
        Observation memory compliantD =
            _isolatedContext(d, callsD, pD, 3_020, asset, address(0), IERC20(address(vault)));
        Observation memory compliantE =
            _isolatedResearch(e, callsE, pE, 3_020, asset, address(0), IERC20(address(vault)));
        Observation memory compliantF =
            _isolatedResearch(f, callsF, pF, 3_020, asset, address(0), IERC20(address(vault)));
        assertTrue(compliantA.success && compliantB.success && compliantC.success && compliantD.success);
        assertTrue(compliantE.success && compliantF.success);
        assertEq(compliantA.shares, AMOUNT);
        assertEq(compliantB.shares, AMOUNT);
        assertEq(compliantC.shares, AMOUNT);
        assertEq(compliantD.shares, AMOUNT);
        assertEq(compliantE.shares, AMOUNT);
        assertEq(compliantF.shares, AMOUNT);

        vault.setBehavior(InstrumentedPathERC4626Vault.Behavior.TooFewShares);
        Observation memory heldA = _isolatedResearch(a, callsA, pA, 3_023, asset, address(0), IERC20(address(vault)));
        Observation memory heldB = _isolatedContext(b, callsB, pB, 3_023, asset, address(0), IERC20(address(vault)));
        Observation memory heldC = _isolatedV2(
            _depositCalls(asset, vault, address(account), AMOUNT),
            _depositPolicy(address(account), asset, vault, AMOUNT, AMOUNT),
            3_023,
            asset,
            address(0),
            IERC20(address(vault))
        );
        Observation memory heldD = _isolatedContext(d, callsD, pD, 3_023, asset, address(0), IERC20(address(vault)));
        Observation memory heldE = _isolatedResearch(e, callsE, pE, 3_023, asset, address(0), IERC20(address(vault)));
        Observation memory heldF = _isolatedResearch(f, callsF, pF, 3_023, asset, address(0), IERC20(address(vault)));
        assertTrue(heldA.success && heldB.success);
        assertFalse(heldC.success || heldD.success || heldE.success || heldF.success);
        assertNotEq(heldC.evidence, bytes32(0));
        assertNotEq(heldD.evidence, bytes32(0));
        assertNotEq(heldE.evidence, bytes32(0));
        assertNotEq(heldF.evidence, bytes32(0));
        assertEq(heldA.shares, AMOUNT - 1);
        assertEq(heldB.shares, AMOUNT - 1);
        assertEq(heldC.shares, 0);
        assertEq(heldD.shares, 0);
        assertEq(heldE.shares, 0);
        assertEq(heldF.shares, 0);
    }

    function testWorkload_VaultWithdrawalControlsAndShortfall() public {
        Phase3InstrumentedPathERC20 asset = new Phase3InstrumentedPathERC20();
        InstrumentedPathERC4626Vault vault = new InstrumentedPathERC4626Vault(asset);
        ContractGuardControlFlowAccount a = _newResearch(false, false, false);
        ContractGuardControlFlowAccount e = _newResearch(false, true, false);
        ContractGuardControlFlowAccount f = _newResearch(false, true, true);
        ContractGuardComparativeAccount b = _newContext(true, false);
        ContractGuardComparativeAccount d = _newContext(true, true);
        _seedResearchVault(asset, vault, a, INITIAL);
        _seedContextVault(asset, vault, b, INITIAL);
        _seedContextVault(asset, vault, d, INITIAL);
        _seedResearchVault(asset, vault, e, INITIAL);
        _seedResearchVault(asset, vault, f, INITIAL);
        _seedExistingVault(asset, vault, INITIAL);
        IntentTypesV2.ExecutionCall[] memory ca = _withdrawCall(vault, AMOUNT, recipient, address(a));
        IntentTypesV2.ExecutionCall[] memory ce = _withdrawCall(vault, AMOUNT, recipient, address(e));
        IntentTypesV2.ExecutionCall[] memory cf = _withdrawCall(vault, AMOUNT, recipient, address(f));
        IntentTypesV2.ExecutionCall[] memory cb = _withdrawCall(vault, AMOUNT, recipient, address(b));
        IntentTypesV2.ExecutionCall[] memory cd = _withdrawCall(vault, AMOUNT, recipient, address(d));
        IntentTypesV2.Policy memory pa = _withdrawPolicy(address(a), asset, vault, AMOUNT, AMOUNT, recipient);
        IntentTypesV2.Policy memory pe = _withdrawPolicy(address(e), asset, vault, AMOUNT, AMOUNT, recipient);
        IntentTypesV2.Policy memory pf = _withdrawPolicy(address(f), asset, vault, AMOUNT, AMOUNT, recipient);
        IntentTypesV2.Policy memory pb = _withdrawPolicy(address(b), asset, vault, AMOUNT, AMOUNT, recipient);
        IntentTypesV2.Policy memory pd = _withdrawPolicy(address(d), asset, vault, AMOUNT, AMOUNT, recipient);
        _trainExternal(b, cb, pb);
        _trainExternal(d, cd, pd);
        _trainWithdraw(e, vault, ce, pe);
        _trainWithdraw(f, vault, cf, pf);
        Observation memory compliantA = _isolatedResearch(a, ca, pa, 3_030, asset, address(0), IERC20(address(vault)));
        Observation memory compliantB = _isolatedContext(b, cb, pb, 3_030, asset, address(0), IERC20(address(vault)));
        Observation memory compliantC = _isolatedV2(
            _withdrawCall(vault, AMOUNT, recipient, address(account)),
            _withdrawPolicy(address(account), asset, vault, AMOUNT, AMOUNT, recipient),
            3_030,
            asset,
            address(0),
            IERC20(address(vault))
        );
        Observation memory compliantD = _isolatedContext(d, cd, pd, 3_030, asset, address(0), IERC20(address(vault)));
        Observation memory compliantE = _isolatedResearch(e, ce, pe, 3_030, asset, address(0), IERC20(address(vault)));
        Observation memory compliantF = _isolatedResearch(f, cf, pf, 3_030, asset, address(0), IERC20(address(vault)));
        assertTrue(compliantA.success && compliantB.success && compliantC.success && compliantD.success);
        assertTrue(compliantE.success && compliantF.success);
        assertEq(compliantA.recipientAsset, AMOUNT);
        assertEq(compliantB.recipientAsset, AMOUNT);
        assertEq(compliantC.recipientAsset, AMOUNT);
        assertEq(compliantD.recipientAsset, AMOUNT);
        assertEq(compliantE.recipientAsset, AMOUNT);
        assertEq(compliantF.recipientAsset, AMOUNT);

        vault.setBehavior(InstrumentedPathERC4626Vault.Behavior.TooFewAssets);
        Observation memory heldA = _isolatedResearch(a, ca, pa, 3_033, asset, address(0), IERC20(address(vault)));
        Observation memory heldB = _isolatedContext(b, cb, pb, 3_033, asset, address(0), IERC20(address(vault)));
        Observation memory heldC = _isolatedV2(
            _withdrawCall(vault, AMOUNT, recipient, address(account)),
            _withdrawPolicy(address(account), asset, vault, AMOUNT, AMOUNT, recipient),
            3_033,
            asset,
            address(0),
            IERC20(address(vault))
        );
        Observation memory heldD = _isolatedContext(d, cd, pd, 3_033, asset, address(0), IERC20(address(vault)));
        Observation memory heldE = _isolatedResearch(e, ce, pe, 3_033, asset, address(0), IERC20(address(vault)));
        Observation memory heldF = _isolatedResearch(f, cf, pf, 3_033, asset, address(0), IERC20(address(vault)));
        assertTrue(heldA.success && heldB.success);
        assertFalse(heldC.success || heldD.success || heldE.success || heldF.success);
        assertNotEq(heldC.evidence, bytes32(0));
        assertNotEq(heldD.evidence, bytes32(0));
        assertNotEq(heldE.evidence, bytes32(0));
        assertNotEq(heldF.evidence, bytes32(0));
        assertEq(heldA.recipientAsset, AMOUNT - 1);
        assertEq(heldB.recipientAsset, AMOUNT - 1);
        assertEq(heldC.recipientAsset, 0);
        assertEq(heldD.recipientAsset, 0);
        assertEq(heldE.recipientAsset, 0);
        assertEq(heldF.recipientAsset, 0);
        assertEq(heldA.shares, INITIAL - AMOUNT);
        assertEq(heldB.shares, INITIAL - AMOUNT);
        assertEq(heldC.shares, INITIAL);
        assertEq(heldD.shares, INITIAL);
        assertEq(heldE.shares, INITIAL);
        assertEq(heldF.shares, INITIAL);
    }

    function testMechanism_SIVARejectsTamperingBeforeNonceMutation() public {
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 1)));
        IntentTypesV2.Policy memory policy = _transferPolicy(address(usdc), recipient, 1);
        IntentTypesV2.IntentManifest memory manifest = _manifest(calls, policy, 3_100);
        bytes memory signature = _sign(manifest);
        calls[0].data = abi.encodeCall(IERC20.transfer, (thief, 1));
        vm.expectRevert(CresnexIntentLockAccountV2.CallsHashMismatch.selector);
        vm.prank(agent);
        account.executeIntent(manifest, calls, policy, signature);
        assertFalse(account.usedNonces(3_100));
        assertEq(usdc.balanceOf(thief), 0);
    }

    function testMechanism_ReplayRejectsPreviouslySuccessfulIntent() public {
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 1)));
        IntentTypesV2.Policy memory policy = _transferPolicy(address(usdc), recipient, 1);
        (bool ok,) = _execute(calls, policy, 3_100);
        assertTrue(ok);
        IntentTypesV2.IntentManifest memory manifest = _manifest(calls, policy, 3_100);
        bytes memory signature = _sign(manifest);
        vm.expectRevert(CresnexIntentLockAccountV2.NonceAlreadyUsed.selector);
        vm.prank(agent);
        account.executeIntent(manifest, calls, policy, signature);
        assertEq(usdc.balanceOf(recipient), 1);
    }

    function testMechanism_EBAQPersistsOutcomeViolationEvidence() public {
        Phase3InstrumentedPathERC20 policyToken = new Phase3InstrumentedPathERC20();
        policyToken.mint(address(account), INITIAL);
        IntentTypesV2.ExecutionCall[] memory violating = _transferCall(address(policyToken), recipient, 200e6);
        IntentTypesV2.Policy memory floorPolicy = _protectedPolicy(address(policyToken), recipient, 200e6, 250e6);
        vm.recordLogs();
        (bool ok, bytes32 evidence) = _execute(violating, floorPolicy, 3_110);
        Vm.Log[] memory policyLogs = vm.getRecordedLogs();
        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertTrue(account.usedNonces(3_110));
        assertEq(policyToken.balanceOf(recipient), 0);
        (bytes32 recordDigest, address recordedAgent,,,,,,,,) = account.violations(evidence);
        assertNotEq(recordDigest, bytes32(0));
        assertEq(recordedAgent, agent);
        assertTrue(
            _hasEvent(
                policyLogs,
                address(account),
                keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)")
            )
        );
        (,, uint64 strikes) = account.agents(agent);
        assertEq(strikes, 1);
    }

    function testMechanism_OrdinaryTargetFailureDoesNotCreateViolationStrike() public {
        bytes32 recordDigest;
        vm.recordLogs();
        (bool targetOk, bytes32 targetEvidence) = _execute(
            _one(address(weth), 0, abi.encodeCall(IERC20.transfer, (recipient, 1))),
            _transferPolicy(address(weth), recipient, 1),
            3_111
        );
        Vm.Log[] memory targetLogs = vm.getRecordedLogs();
        assertFalse(targetOk);
        assertNotEq(targetEvidence, bytes32(0));
        assertTrue(account.usedNonces(3_111));
        (recordDigest,,,,,,,,,) = account.violations(targetEvidence);
        assertEq(recordDigest, bytes32(0));
        assertTrue(
            _hasEvent(targetLogs, address(account), keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)"))
        );
        (,, uint64 strikes) = account.agents(agent);
        assertEq(strikes, 0);
    }

    function _setupSwap() private returns (SwapFixture memory s) {
        s.input = new Phase3InstrumentedPathERC20();
        s.output = new MockERC20("Swap Output", "SO", 18);
        s.router = new InstrumentedUniswapV3Router();
        s.router.setOutputAmount(OUTPUT);
        s.a = _newResearch(false, false, false);
        s.b = _newContext(true, false);
        s.d = _newContext(true, true);
        s.e = _newResearch(false, true, false);
        s.f = _newResearch(false, true, true);
        s.input.mint(address(s.a), INITIAL);
        s.input.mint(address(s.b), INITIAL);
        s.input.mint(address(s.d), INITIAL);
        s.input.mint(address(s.e), INITIAL);
        s.input.mint(address(s.f), INITIAL);
        s.input.mint(address(account), INITIAL);
        vm.prank(address(s.a));
        s.input.approve(address(s.router), AMOUNT);
        vm.prank(address(s.b));
        s.input.approve(address(s.router), AMOUNT);
        vm.prank(address(account));
        s.input.approve(address(s.router), AMOUNT);
        vm.prank(address(s.d));
        s.input.approve(address(s.router), AMOUNT);
        vm.prank(address(s.e));
        s.input.approve(address(s.router), AMOUNT);
        vm.prank(address(s.f));
        s.input.approve(address(s.router), AMOUNT);
        (IntentTypesV2.ExecutionCall[] memory cb, IntentTypesV2.Policy memory pb) = _swapFor(s, address(s.b));
        (IntentTypesV2.ExecutionCall[] memory cd, IntentTypesV2.Policy memory pd) = _swapFor(s, address(s.d));
        (IntentTypesV2.ExecutionCall[] memory ce, IntentTypesV2.Policy memory pe) = _swapFor(s, address(s.e));
        (IntentTypesV2.ExecutionCall[] memory cf, IntentTypesV2.Policy memory pf) = _swapFor(s, address(s.f));
        _trainExternal(s.b, cb, pb);
        _trainExternal(s.d, cd, pd);
        _trainSwapInternal(s.e, s, ce, pe);
        _trainSwapInternal(s.f, s, cf, pf);
    }

    function _runAllSwapArms(SwapFixture memory s, uint256 nonce) private returns (Observation[6] memory results) {
        for (uint256 i; i < results.length; ++i) results[i] = _runSwapArm(s, i, nonce);
    }

    function _runSwapArm(SwapFixture memory s, uint256 arm, uint256 nonce) private returns (Observation memory result) {
        address accountAddress = _swapAccount(s, arm);
        (IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory policy) = _swapFor(s, accountAddress);
        if (arm == 0) return _isolatedResearch(s.a, calls, policy, nonce, s.output, address(0), IERC20(address(0)));
        if (arm == 1) return _isolatedContext(s.b, calls, policy, nonce, s.output, address(0), IERC20(address(0)));
        if (arm == 2) return _isolatedV2(calls, policy, nonce, s.output, address(0), IERC20(address(0)));
        if (arm == 3) return _isolatedContext(s.d, calls, policy, nonce, s.output, address(0), IERC20(address(0)));
        if (arm == 4) return _isolatedResearch(s.e, calls, policy, nonce, s.output, address(0), IERC20(address(0)));
        return _isolatedResearch(s.f, calls, policy, nonce, s.output, address(0), IERC20(address(0)));
    }

    function _swapAccount(SwapFixture memory s, uint256 arm) private view returns (address) {
        return arm == 0
            ? address(s.a)
            : arm == 1
                ? address(s.b)
                : arm == 2 ? address(account) : arm == 3 ? address(s.d) : arm == 4 ? address(s.e) : address(s.f);
    }

    function _swapFor(SwapFixture memory s, address accountAddress)
        private
        view
        returns (IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory policy)
    {
        calls = new IntentTypesV2.ExecutionCall[](1);
        InstrumentedUniswapV3Router.ExactInputSingleParams memory params =
            InstrumentedUniswapV3Router.ExactInputSingleParams(
                address(s.input), address(s.output), 3000, recipient, block.timestamp + 1 hours, AMOUNT, OUTPUT, 0
            );
        calls[0] = _call(
            address(s.router),
            0,
            abi.encodeWithSelector(
                bytes4(keccak256("exactInputSingle((address,address,uint24,address,uint256,uint256,uint256,uint160))")),
                params
            )
        );
        policy.module = IntentTypesV2.PolicyModule.Swap;
        policy.assets = new IntentTypesV2.AssetConstraint[](2);
        policy.assets[0] = IntentTypesV2.AssetConstraint(address(s.input), AMOUNT, accountAddress, 0, 0);
        policy.assets[1] = IntentTypesV2.AssetConstraint(address(s.output), 0, recipient, OUTPUT, 0);
        policy.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        policy.allowances[0] = IntentTypesV2.AllowanceConstraint(address(s.input), address(s.router), 0);
        policy.moduleData = abi.encode(address(s.router), address(s.input), address(s.output), recipient);
    }

    function _trainSwapInternal(
        ContractGuardControlFlowAccount x,
        SwapFixture memory s,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private {
        uint256 snapshot = vm.snapshotState();
        InstrumentedUniswapV3Router.ExactInputSingleParams memory params =
            InstrumentedUniswapV3Router.ExactInputSingleParams(
                address(s.input), address(s.output), 3000, recipient, block.timestamp + 1 hours, AMOUNT, OUTPUT, 0
            );
        vm.prank(address(x));
        s.router.exactInputSingle(params);
        bytes32[] memory paths = new bytes32[](1);
        paths[0] = s.router.executionPath();
        assertTrue(paths[0] != bytes32(0));
        bytes32 profile = x.executionFingerprint(calls, policy);
        assertTrue(vm.revertToState(snapshot));
        vm.startPrank(owner);
        x.addTrainingExecutionProfile(calls, policy, paths);
        x.freezeTrainingProfile();
        vm.stopPrank();
        assertTrue(x.safeExecutionProfiles(profile));
        emit Phase4ProfileDigest(_profileFamily(calls, policy), profile, true);
    }

    function _approveSwapAllowance(SwapFixture memory s) private {
        vm.prank(address(s.a));
        s.input.approve(address(s.router), AMOUNT + 1);
        vm.prank(address(s.b));
        s.input.approve(address(s.router), AMOUNT + 1);
        vm.prank(address(account));
        s.input.approve(address(s.router), AMOUNT + 1);
        vm.prank(address(s.d));
        s.input.approve(address(s.router), AMOUNT + 1);
        vm.prank(address(s.e));
        s.input.approve(address(s.router), AMOUNT + 1);
        vm.prank(address(s.f));
        s.input.approve(address(s.router), AMOUNT + 1);
    }

    function _newResearch(bool callPath, bool internalPath, bool outcomes)
        private
        returns (ContractGuardControlFlowAccount x)
    {
        x = new ContractGuardControlFlowAccount(owner, callPath, internalPath, outcomes);
        vm.prank(owner);
        x.registerAgent(agent);
    }

    function _newContext(bool enablePath, bool outcomes) private returns (ContractGuardComparativeAccount x) {
        x = new ContractGuardComparativeAccount(owner, enablePath, outcomes);
        vm.prank(owner);
        x.registerAgent(agent);
    }

    function _runResearch(
        ContractGuardControlFlowAccount x,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private returns (bool ok) {
        (ok,) = _runResearchEvidence(x, calls, policy, nonce);
    }

    function _runResearchEvidence(
        ContractGuardControlFlowAccount x,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private returns (bool ok, bytes32 evidence) {
        IntentTypesV2.IntentManifest memory manifest =
            _researchManifest(address(x), x.hashCalls(calls), x.hashPolicy(policy), calls.length, nonce);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, x.hashIntent(manifest));
        string memory arm = x.internalPathGuardEnabled()
            ? (x.outcomeEnforcementEnabled() ? "f_" : "e_")
            : (x.pathGuardEnabled() ? (x.outcomeEnforcementEnabled() ? "d_" : "b_") : "a_");
        vm.startSnapshotGas("ContractGuardPhase4", string(abi.encodePacked(arm, _u(nonce))));
        vm.prank(agent);
        (ok, evidence) = x.executeIntent(manifest, calls, policy, abi.encodePacked(r, s, v));
        vm.stopSnapshotGas();
    }

    function _isolatedResearch(
        ContractGuardControlFlowAccount x,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        IERC20 asset,
        address spender,
        IERC20 shares
    ) private returns (Observation memory o) {
        uint256 snapshot = vm.snapshotState();
        ObservedPolicyState memory state = _capturePolicyState(address(x), policy);
        state.accountAddress = address(x);
        state.arm = _phase4Arm(address(x));
        state.strikesBefore = _readStrikes(address(x));
        _expectTargetCalls(calls);
        vm.recordLogs();
        (o.success, o.evidence) = _runResearchEvidence(x, calls, policy, nonce);
        Vm.Log[] memory logs = vm.getRecordedLogs();
        _capturePolicyStateAfter(address(x), policy, state);
        _captureEvidence(state, logs, address(x), nonce, o.success, o.evidence);
        state.strikesAfter = _readStrikes(address(x));
        o.accountAsset = asset.balanceOf(address(x));
        o.recipientAsset = asset.balanceOf(recipient);
        if (spender != address(0)) o.allowance = asset.allowance(address(x), spender);
        if (address(shares) != address(0)) o.shares = shares.balanceOf(address(x));
        if (!o.success) o.ordinaryTargetFailure = _classifyResearchFailure(x, logs, o.evidence);
        assertTrue(vm.revertToState(snapshot));
        _emitObservations(nonce, policy, state);
    }

    function _runContext(
        ContractGuardComparativeAccount x,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private returns (bool ok) {
        (ok,) = _runContextEvidence(x, calls, policy, nonce);
    }

    function _runContextEvidence(
        ContractGuardComparativeAccount x,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private returns (bool ok, bytes32 evidence) {
        IntentTypesV2.IntentManifest memory manifest =
            _researchManifest(address(x), x.hashCalls(calls), x.hashPolicy(policy), calls.length, nonce);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, x.hashIntent(manifest));
        string memory arm = x.outcomeEnforcementEnabled() ? "d_" : "b_";
        vm.startSnapshotGas("ContractGuardPhase4", string(abi.encodePacked(arm, _u(nonce))));
        vm.prank(agent);
        (ok, evidence) = x.executeIntent(manifest, calls, policy, abi.encodePacked(r, s, v));
        vm.stopSnapshotGas();
    }

    function _isolatedContext(
        ContractGuardComparativeAccount x,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        IERC20 asset,
        address spender,
        IERC20 shares
    ) private returns (Observation memory o) {
        uint256 snapshot = vm.snapshotState();
        ObservedPolicyState memory state = _capturePolicyState(address(x), policy);
        state.accountAddress = address(x);
        state.arm = _phase4Arm(address(x));
        state.strikesBefore = _readStrikes(address(x));
        _expectTargetCalls(calls);
        vm.recordLogs();
        (o.success, o.evidence) = _runContextEvidence(x, calls, policy, nonce);
        Vm.Log[] memory logs = vm.getRecordedLogs();
        _capturePolicyStateAfter(address(x), policy, state);
        _captureEvidence(state, logs, address(x), nonce, o.success, o.evidence);
        state.strikesAfter = _readStrikes(address(x));
        o.accountAsset = asset.balanceOf(address(x));
        o.recipientAsset = asset.balanceOf(recipient);
        if (spender != address(0)) o.allowance = asset.allowance(address(x), spender);
        if (address(shares) != address(0)) o.shares = shares.balanceOf(address(x));
        if (!o.success) o.ordinaryTargetFailure = _classifyContextFailure(x, logs, o.evidence);
        assertTrue(vm.revertToState(snapshot));
        _emitObservations(nonce, policy, state);
    }

    function _executeV2(IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory policy, uint256 nonce)
        private
        returns (bool ok, bytes32 evidence)
    {
        vm.startSnapshotGas("ContractGuardPhase4", string(abi.encodePacked("c_", _u(nonce))));
        (ok, evidence) = _execute(calls, policy, nonce);
        vm.stopSnapshotGas();
    }

    function _runV2(IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory policy, uint256 nonce)
        private
        returns (bool ok)
    {
        (ok,) = _executeV2(calls, policy, nonce);
    }

    function _runV2Evidence(
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce
    ) private returns (bool ok, bytes32 evidence) {
        return _executeV2(calls, policy, nonce);
    }

    function _isolatedV2(
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        IERC20 asset,
        address spender,
        IERC20 shares
    ) private returns (Observation memory o) {
        uint256 snapshot = vm.snapshotState();
        ObservedPolicyState memory state = _capturePolicyState(address(account), policy);
        state.accountAddress = address(account);
        state.arm = 2;
        state.strikesBefore = _readStrikes(address(account));
        _expectTargetCalls(calls);
        vm.recordLogs();
        (o.success, o.evidence) = _runV2Evidence(calls, policy, nonce);
        Vm.Log[] memory logs = vm.getRecordedLogs();
        _capturePolicyStateAfter(address(account), policy, state);
        _captureEvidence(state, logs, address(account), nonce, o.success, o.evidence);
        state.strikesAfter = _readStrikes(address(account));
        o.accountAsset = asset.balanceOf(address(account));
        o.recipientAsset = asset.balanceOf(recipient);
        if (spender != address(0)) o.allowance = asset.allowance(address(account), spender);
        if (address(shares) != address(0)) o.shares = shares.balanceOf(address(account));
        if (!o.success) o.ordinaryTargetFailure = _classifyV2Failure(logs, o.evidence);
        assertTrue(vm.revertToState(snapshot));
        _emitObservations(nonce, policy, state);
    }

    function _researchManifest(address a, bytes32 ch, bytes32 ph, uint256 count, uint256 nonce)
        private
        view
        returns (IntentTypesV2.IntentManifest memory)
    {
        return IntentTypesV2.IntentManifest(
            2,
            a,
            owner,
            agent,
            block.chainid,
            ch,
            ph,
            nonce,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            count > 1,
            1
        );
    }

    function _trainTransfer(
        ContractGuardControlFlowAccount x,
        Phase3InstrumentedPathERC20 token,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        address to,
        uint256 amount
    ) private {
        uint256 snapshot = vm.snapshotState();
        vm.prank(address(x));
        token.transfer(to, amount);
        bytes32[] memory paths = new bytes32[](1);
        paths[0] = token.executionPath();
        bytes32 profile = x.executionFingerprint(calls, policy);
        assertTrue(vm.revertToState(snapshot));
        vm.startPrank(owner);
        x.addTrainingExecutionProfile(calls, policy, paths);
        x.freezeTrainingProfile();
        vm.stopPrank();
        assertTrue(x.safeExecutionProfiles(profile));
        emit Phase4ProfileDigest(_profileFamily(calls, policy), profile, true);
    }

    function _trainExternal(
        ContractGuardComparativeAccount x,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private {
        bytes32 profile = x.pathFingerprint(calls, policy);
        vm.startPrank(owner);
        x.addTrainingPath(calls, policy);
        x.freezeTrainingProfile();
        vm.stopPrank();
        assertTrue(x.safePathProfiles(profile));
        emit Phase4ProfileDigest(_profileFamily(calls, policy), profile, false);
    }

    function _trainApproval(
        ContractGuardControlFlowAccount x,
        Phase3InstrumentedPathERC20 token,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        address spender,
        uint256 amount
    ) private {
        uint256 snapshot = vm.snapshotState();
        vm.prank(address(x));
        token.approve(spender, amount);
        bytes32[] memory paths = new bytes32[](1);
        paths[0] = token.executionPath();
        bytes32 profile = x.executionFingerprint(calls, policy);
        assertTrue(vm.revertToState(snapshot));
        vm.startPrank(owner);
        x.addTrainingExecutionProfile(calls, policy, paths);
        x.freezeTrainingProfile();
        vm.stopPrank();
        assertTrue(x.safeExecutionProfiles(profile));
        emit Phase4ProfileDigest(_profileFamily(calls, policy), profile, true);
    }

    function _trainDeposit(
        ContractGuardControlFlowAccount x,
        Phase3InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private {
        uint256 snapshot = vm.snapshotState();
        vm.prank(address(x));
        asset.approve(address(vault), AMOUNT);
        vm.prank(address(x));
        vault.deposit(AMOUNT, address(x));
        bytes32[] memory paths = new bytes32[](2);
        paths[0] = asset.executionPath();
        paths[1] = vault.executionPath();
        bytes32 profile = x.executionFingerprint(calls, policy);
        assertTrue(vm.revertToState(snapshot));
        vm.startPrank(owner);
        x.addTrainingExecutionProfile(calls, policy, paths);
        x.freezeTrainingProfile();
        vm.stopPrank();
        assertTrue(x.safeExecutionProfiles(profile));
        emit Phase4ProfileDigest(_profileFamily(calls, policy), profile, true);
    }

    function _trainWithdraw(
        ContractGuardControlFlowAccount x,
        InstrumentedPathERC4626Vault vault,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private {
        uint256 snapshot = vm.snapshotState();
        vm.prank(address(x));
        vault.withdraw(AMOUNT, recipient, address(x));
        bytes32[] memory paths = new bytes32[](1);
        paths[0] = vault.executionPath();
        bytes32 profile = x.executionFingerprint(calls, policy);
        assertTrue(vm.revertToState(snapshot));
        vm.startPrank(owner);
        x.addTrainingExecutionProfile(calls, policy, paths);
        x.freezeTrainingProfile();
        vm.stopPrank();
        assertTrue(x.safeExecutionProfiles(profile));
        emit Phase4ProfileDigest(_profileFamily(calls, policy), profile, true);
    }

    function _profileFamily(IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory policy)
        private
        pure
        returns (bytes32)
    {
        bytes4[] memory selectors = new bytes4[](calls.length);
        for (uint256 i; i < calls.length; ++i) {
            if (calls[i].data.length >= 4) {
                bytes memory data = calls[i].data;
                assembly ("memory-safe") {
                    mstore(add(add(selectors, 32), mul(i, 32)), mload(add(data, 32)))
                }
            }
        }
        return keccak256(abi.encode(uint8(policy.module), calls.length, selectors));
    }

    function _seedResearchVault(
        Phase3InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        ContractGuardControlFlowAccount x,
        uint256 amount
    ) private {
        asset.mint(address(x), amount);
        vm.prank(address(x));
        asset.approve(address(vault), amount);
        vm.prank(address(x));
        vault.deposit(amount, address(x));
    }

    function _seedExistingVault(Phase3InstrumentedPathERC20 asset, InstrumentedPathERC4626Vault vault, uint256 amount)
        private
    {
        asset.mint(address(account), amount);
        vm.prank(address(account));
        asset.approve(address(vault), amount);
        vm.prank(address(account));
        vault.deposit(amount, address(account));
    }

    function _seedContextVault(
        Phase3InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        ContractGuardComparativeAccount x,
        uint256 amount
    ) private {
        asset.mint(address(x), amount);
        vm.prank(address(x));
        asset.approve(address(vault), amount);
        vm.prank(address(x));
        vault.deposit(amount, address(x));
    }

    function _transferCall(address token, address to, uint256 amount)
        private
        pure
        returns (IntentTypesV2.ExecutionCall[] memory c)
    {
        c = new IntentTypesV2.ExecutionCall[](1);
        c[0] = _call(token, 0, abi.encodeCall(IERC20.transfer, (to, amount)));
    }

    function _approveCall(address token, address spender, uint256 amount)
        private
        pure
        returns (IntentTypesV2.ExecutionCall[] memory c)
    {
        c = new IntentTypesV2.ExecutionCall[](1);
        c[0] = _call(token, 0, abi.encodeCall(IERC20.approve, (spender, amount)));
    }

    function _protectedPolicy(address token, address to, uint256 maxSpend, uint256 minBalance)
        private
        pure
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Transfer;
        p.assets = new IntentTypesV2.AssetConstraint[](1);
        p.assets[0] = IntentTypesV2.AssetConstraint(token, maxSpend, to, 0, minBalance);
        p.moduleData = abi.encode(token, to, maxSpend, false, token, IERC20.transfer.selector);
    }

    function _recipientTransferPolicy(address token, address to, uint256 maxSpend, uint256 minReceive)
        private
        pure
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Transfer;
        p.assets = new IntentTypesV2.AssetConstraint[](1);
        p.assets[0] = IntentTypesV2.AssetConstraint(token, maxSpend, to, minReceive, 0);
        p.moduleData = abi.encode(token, to, maxSpend, false, token, IERC20.transfer.selector);
    }

    function _approvalPolicy3(address token, address spender, uint256 maximum, bool requireZero, uint256 cap)
        private
        pure
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Approval;
        p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        p.allowances[0] = IntentTypesV2.AllowanceConstraint(token, spender, maximum);
        p.moduleData = abi.encode(token, spender, cap, requireZero);
    }

    function _depositCalls(
        Phase3InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        address receiver,
        uint256 amount
    ) private pure returns (IntentTypesV2.ExecutionCall[] memory c) {
        c = new IntentTypesV2.ExecutionCall[](2);
        c[0] = _call(address(asset), 0, abi.encodeCall(IERC20.approve, (address(vault), amount)));
        c[1] = _call(address(vault), 0, abi.encodeCall(vault.deposit, (amount, receiver)));
    }

    function _depositPolicy(
        address accountAddress,
        Phase3InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        uint256 maxAssets,
        uint256 minShares
    ) private pure returns (IntentTypesV2.Policy memory p) {
        p.module = IntentTypesV2.PolicyModule.DeFiDeposit;
        p.assets = new IntentTypesV2.AssetConstraint[](2);
        p.assets[0] = IntentTypesV2.AssetConstraint(address(asset), maxAssets, accountAddress, 0, 0);
        p.assets[1] = IntentTypesV2.AssetConstraint(address(vault), 0, accountAddress, minShares, 0);
        p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(asset), address(vault), 0);
        p.moduleData = abi.encode(address(vault), address(asset), accountAddress, maxAssets, minShares, uint256(0));
    }

    function _withdrawCall(InstrumentedPathERC4626Vault vault, uint256 amount, address to, address shareOwner)
        private
        pure
        returns (IntentTypesV2.ExecutionCall[] memory c)
    {
        c = new IntentTypesV2.ExecutionCall[](1);
        c[0] = _call(address(vault), 0, abi.encodeCall(vault.withdraw, (amount, to, shareOwner)));
    }

    function _withdrawPolicy(
        address accountAddress,
        Phase3InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        uint256 maxShares,
        uint256 minAssets,
        address to
    ) private pure returns (IntentTypesV2.Policy memory p) {
        p.module = IntentTypesV2.PolicyModule.DeFiWithdrawal;
        p.assets = new IntentTypesV2.AssetConstraint[](2);
        p.assets[0] = IntentTypesV2.AssetConstraint(address(vault), maxShares, accountAddress, 0, 0);
        p.assets[1] = IntentTypesV2.AssetConstraint(address(asset), 0, to, minAssets, 0);
        p.moduleData = abi.encode(address(vault), address(asset), to, maxShares, minAssets);
    }

    function _u(uint256 v) private pure returns (string memory) {
        if (v == 0) return "0";
        uint256 n = v;
        uint256 digits;
        while (n != 0) {
            ++digits;
            n /= 10;
        }
        bytes memory out = new bytes(digits);
        while (v != 0) {
            out[--digits] = bytes1(uint8(48 + v % 10));
            v /= 10;
        }
        return string(out);
    }

    function _hasEvent(Vm.Log[] memory logs, address emitter, bytes32 topic) private pure returns (bool) {
        for (uint256 i; i < logs.length; ++i) {
            if (logs[i].emitter == emitter && logs[i].topics.length != 0 && logs[i].topics[0] == topic) return true;
        }
        return false;
    }

    function _expectTargetCalls(IntentTypesV2.ExecutionCall[] memory calls) private {
        for (uint256 i; i < calls.length; ++i) vm.expectCall(calls[i].target, calls[i].data);
    }

    function _capturePolicyState(address accountAddress, IntentTypesV2.Policy memory policy)
        private
        view
        returns (ObservedPolicyState memory state)
    {
        state.accountBefore = new uint256[](policy.assets.length);
        state.accountAfter = new uint256[](policy.assets.length);
        state.recipientBefore = new uint256[](policy.assets.length);
        state.recipientAfter = new uint256[](policy.assets.length);
        state.allowanceBefore = new uint256[](policy.allowances.length);
        state.allowanceAfter = new uint256[](policy.allowances.length);
        state.nativeBefore = accountAddress.balance;
        for (uint256 i; i < policy.assets.length; ++i) {
            IERC20 token = IERC20(policy.assets[i].token);
            state.accountBefore[i] = token.balanceOf(accountAddress);
            state.recipientBefore[i] = token.balanceOf(policy.assets[i].recipient);
        }
        for (uint256 i; i < policy.allowances.length; ++i) {
            IntentTypesV2.AllowanceConstraint memory c = policy.allowances[i];
            state.allowanceBefore[i] = IERC20(c.token).allowance(accountAddress, c.spender);
        }
    }

    function _capturePolicyStateAfter(
        address accountAddress,
        IntentTypesV2.Policy memory policy,
        ObservedPolicyState memory state
    ) private view {
        for (uint256 i; i < policy.assets.length; ++i) {
            IERC20 token = IERC20(policy.assets[i].token);
            state.accountAfter[i] = token.balanceOf(accountAddress);
            state.recipientAfter[i] = token.balanceOf(policy.assets[i].recipient);
        }
        for (uint256 i; i < policy.allowances.length; ++i) {
            IntentTypesV2.AllowanceConstraint memory c = policy.allowances[i];
            state.allowanceAfter[i] = IERC20(c.token).allowance(accountAddress, c.spender);
        }
        state.nativeAfter = accountAddress.balance;
    }

    function _emitPolicyObservation(
        uint256 nonce,
        uint8 arm,
        address accountAddress,
        IntentTypesV2.Policy memory policy,
        ObservedPolicyState memory state
    ) private {
        for (uint256 i; i < policy.assets.length; ++i) {
            emit Phase4AssetObservation(
                nonce,
                arm,
                policy.assets[i].token,
                accountAddress,
                policy.assets[i].recipient,
                policy.assets[i].maxSpend,
                policy.assets[i].minReceive,
                policy.assets[i].minFinalBalance,
                state.accountBefore[i],
                state.accountAfter[i],
                state.recipientBefore[i],
                state.recipientAfter[i]
            );
        }
        emit Phase4NativeObservation(
            nonce,
            arm,
            accountAddress,
            policy.nativeConstraint.maxSpend,
            policy.nativeConstraint.minFinalBalance,
            state.nativeBefore,
            state.nativeAfter
        );
        for (uint256 i; i < policy.allowances.length; ++i) {
            IntentTypesV2.AllowanceConstraint memory c = policy.allowances[i];
            emit Phase4AllowanceObservation(
                nonce,
                arm,
                c.token,
                accountAddress,
                c.spender,
                c.maxFinalAllowance,
                state.allowanceBefore[i],
                state.allowanceAfter[i]
            );
        }
    }

    function _captureEvidence(
        ObservedPolicyState memory state,
        Vm.Log[] memory logs,
        address accountAddress,
        uint256 nonce,
        bool returnedSuccess,
        bytes32 evidence
    ) private view {
        state.returnedSuccess = returnedSuccess;
        state.nonceUsed = _readNonceUsed(accountAddress, nonce);
        state.eventMask = _observationEventMask(logs, accountAddress);
        state.evidenceHash = evidence;
        state.violationRecordDigest = _readViolationDigest(accountAddress, evidence);
    }

    function _emitObservations(uint256 nonce, IntentTypesV2.Policy memory policy, ObservedPolicyState memory state)
        private
    {
        _emitPolicyObservation(nonce, state.arm, state.accountAddress, policy, state);
        emit Phase4CaseObservation(
            nonce,
            state.arm,
            state.accountAddress,
            state.returnedSuccess,
            state.nonceUsed,
            true,
            state.evidenceHash,
            state.eventMask,
            state.violationRecordDigest,
            state.strikesBefore,
            state.strikesAfter,
            state.nonceUsed
        );
    }

    function _phase4Arm(address accountAddress) private view returns (uint8) {
        if (accountAddress == address(account)) return 2;
        (bool ok, bytes memory raw) = accountAddress.staticcall(abi.encodeWithSignature("internalPathGuardEnabled()"));
        if (ok && raw.length == 32) {
            bool internalPath = abi.decode(raw, (bool));
            bool internalOutcomes = _readBool(accountAddress, "outcomeEnforcementEnabled()");
            if (internalPath) return internalOutcomes ? 5 : 4;
        }
        bool path = _readBool(accountAddress, "pathGuardEnabled()");
        bool outcomes = _readBool(accountAddress, "outcomeEnforcementEnabled()");
        if (!path && !outcomes) return 0;
        if (path && !outcomes) return 1;
        if (path && outcomes) return 3;
        revert("unknown experiment arm");
    }

    function _readBool(address target, string memory signature) private view returns (bool value) {
        (bool ok, bytes memory raw) = target.staticcall(abi.encodeWithSignature(signature));
        require(ok && raw.length == 32, "missing arm flag");
        value = abi.decode(raw, (bool));
    }

    function _observationEventMask(Vm.Log[] memory logs, address emitter) private pure returns (uint256 mask) {
        if (_hasEvent(logs, emitter, keccak256("IntentExecuted(bytes32,address,bytes32)"))) mask |= 1;
        if (_hasEvent(logs, emitter, keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)"))) {
            mask |= 2;
        }
        if (_hasEvent(logs, emitter, keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)"))) mask |= 4;
        if (_hasEvent(logs, emitter, keccak256("ResearchPathRejected(bytes32,bytes32)"))) mask |= 8;
        if (_hasEvent(logs, emitter, keccak256("ResearchInternalPathRejected(bytes32,bytes32)"))) mask |= 16;
        return mask;
    }

    function _readViolationDigest(address target, bytes32 evidence) private view returns (bytes32 digest) {
        if (evidence == bytes32(0)) return bytes32(0);
        (bool ok, bytes memory raw) = target.staticcall(abi.encodeWithSignature("violations(bytes32)", evidence));
        if (ok && raw.length == 320) digest = abi.decode(raw, (bytes32));
    }

    function _readNonceUsed(address target, uint256 nonce) private view returns (bool used) {
        (bool ok, bytes memory raw) = target.staticcall(abi.encodeWithSignature("usedNonces(uint256)", nonce));
        require(ok && raw.length == 32, "missing nonce state");
        used = abi.decode(raw, (bool));
    }

    function _readStrikes(address target) private view returns (uint256 strikes) {
        (bool ok, bytes memory raw) = target.staticcall(abi.encodeWithSignature("agents(address)", agent));
        require(ok && raw.length == 96, "missing agent state");
        (,, uint64 count) = abi.decode(raw, (bool, bool, uint64));
        strikes = count;
    }

    function _classifyResearchFailure(ContractGuardControlFlowAccount x, Vm.Log[] memory logs, bytes32 evidence)
        private
        view
        returns (bool ordinaryFailure)
    {
        if (_hasEvent(logs, address(x), keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)"))) {
            _assertNoViolationRecord(address(x), evidence);
            return true;
        }
        if (x.internalPathGuardEnabled()) {
            if (_hasEvent(logs, address(x), keccak256("ResearchInternalPathRejected(bytes32,bytes32)"))) {
                _assertNoViolationRecord(address(x), evidence);
            } else {
                assertTrue(
                    _hasEvent(
                        logs, address(x), keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)")
                    )
                );
                _assertViolationRecord(address(x), evidence);
            }
        } else if (x.pathGuardEnabled() && !x.outcomeEnforcementEnabled()) {
            assertTrue(_hasEvent(logs, address(x), keccak256("ResearchPathRejected(bytes32,bytes32)")));
            _assertNoViolationRecord(address(x), evidence);
        } else if (x.outcomeEnforcementEnabled()) {
            assertTrue(
                _hasEvent(
                    logs, address(x), keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)")
                )
            );
            _assertViolationRecord(address(x), evidence);
        }
    }

    function _classifyContextFailure(ContractGuardComparativeAccount x, Vm.Log[] memory logs, bytes32 evidence)
        private
        view
        returns (bool ordinaryFailure)
    {
        if (_hasEvent(logs, address(x), keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)"))) {
            _assertNoViolationRecord(address(x), evidence);
            return true;
        }
        if (x.outcomeEnforcementEnabled()) {
            assertTrue(
                _hasEvent(
                    logs, address(x), keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)")
                )
            );
            _assertViolationRecord(address(x), evidence);
        } else if (x.pathGuardEnabled()) {
            assertTrue(_hasEvent(logs, address(x), keccak256("ResearchPathRejected(bytes32,bytes32)")));
            _assertNoViolationRecord(address(x), evidence);
        }
    }

    function _classifyV2Failure(Vm.Log[] memory logs, bytes32 evidence) private view returns (bool ordinaryFailure) {
        if (_hasEvent(logs, address(account), keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)"))) {
            _assertNoViolationRecord(address(account), evidence);
            return true;
        }
        assertTrue(
            _hasEvent(
                logs, address(account), keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)")
            )
        );
        _assertViolationRecord(address(account), evidence);
    }

    function _assertViolationRecord(address accountAddress, bytes32 evidence) private view {
        (bool ok, bytes memory data) =
            accountAddress.staticcall(abi.encodeWithSignature("violations(bytes32)", evidence));
        assertTrue(ok && data.length == 320);
        (bytes32 digest) = abi.decode(data, (bytes32));
        assertNotEq(digest, bytes32(0));
    }

    function _assertNoViolationRecord(address accountAddress, bytes32 evidence) private view {
        (bool ok, bytes memory data) =
            accountAddress.staticcall(abi.encodeWithSignature("violations(bytes32)", evidence));
        assertTrue(ok && data.length == 320);
        (bytes32 digest) = abi.decode(data, (bytes32));
        assertEq(digest, bytes32(0));
    }
}
