// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {ContractGuardComparativeAccount} from "../../research/ContractGuardComparativeAccount.sol";
import {ContractGuardControlFlowAccount} from "../../research/ContractGuardControlFlowAccount.sol";
import {InstrumentedUniswapV3Router} from "../../research/InstrumentedUniswapV3Router.sol";
import {InstrumentedPathERC20} from "../../research/InstrumentedPathERC20.sol";
import {InstrumentedPathERC4626Vault} from "../../research/InstrumentedPathERC4626Vault.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {MockUniswapV3Router} from "../../src/mocks/MockUniswapV3Router.sol";
import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";

/// @notice Phase 2 methodological tests. All new paths are local research instrumentation.
contract ContractGuardPhase2Test is CresnexIntentLockAccountV2Test {
    uint256 private constant INPUT = 100e6;
    uint256 private constant OUTPUT = 2 ether;
    uint256 private constant OWNER_ASSETS = 150e6;
    address private constant SPENDER = address(0x515E);
    InstrumentedUniswapV3Router private pathRouter;

    function setUp() public override {
        super.setUp();
        pathRouter = new InstrumentedUniswapV3Router();
    }

    function testAudit_CallContextProfileCannotSeeRouterInternalBranch() public {
        ContractGuardComparativeAccount oldPath = _newCallContextAccount();
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(oldPath), address(pathRouter));
        _trainCallContext(oldPath, calls, policy);
        bytes32 beforePath = oldPath.pathFingerprint(calls, policy);

        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.WrongRecipient);
        bytes32 afterPath = oldPath.pathFingerprint(calls, policy);
        assertEq(beforePath, afterPath);
    }

    function testCallContextBaselineAllowsSameCallWithAbnormalInternalBranch() public {
        ContractGuardComparativeAccount oldPath = _newCallContextAccount();
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(oldPath), address(pathRouter));
        _trainCallContext(oldPath, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.WrongRecipient);

        vm.startSnapshotGas("ContractGuardPhase2", "B_call_context_abnormal_internal");
        (bool ok,) = _executeCallContext(oldPath, calls, policy, 2_001);
        vm.stopSnapshotGas();
        assertTrue(ok);
        assertEq(usdc.balanceOf(address(oldPath)), 1_000_000e6 - INPUT);
        assertEq(weth.balanceOf(recipient), 0);
        assertEq(weth.balanceOf(address(pathRouter)), OUTPUT);
    }

    function testCallContextBaselineAllowsUnseenCompliantInternalBranch() public {
        ContractGuardComparativeAccount oldPath = _newCallContextAccount();
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(oldPath), address(pathRouter));
        _trainCallContext(oldPath, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.CompliantAlternateFlow);

        vm.startSnapshotGas("ContractGuardPhase2", "B_call_context_unseen_compliant");
        (bool ok,) = _executeCallContext(oldPath, calls, policy, 2_017);
        vm.stopSnapshotGas();
        assertTrue(ok);
        assertEq(weth.balanceOf(recipient), OUTPUT);
    }

    function testD_CallContextPlusOBERDetectsEffectsButNotInternalPath() public {
        ContractGuardComparativeAccount armD = new ContractGuardComparativeAccount(owner, true, true);
        usdc.mint(address(armD), 1_000_000e6);
        vm.prank(owner);
        armD.registerAgent(agent);
        vm.prank(address(armD));
        usdc.approve(address(pathRouter), INPUT);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(armD), address(pathRouter));
        _trainCallContext(armD, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.WrongRecipient);
        vm.startSnapshotGas("ContractGuardPhase2", "D_call_context_ober_abnormal_internal");
        (bool ok, bytes32 evidence) = _executeCallContext(armD, calls, policy, 2_018);
        vm.stopSnapshotGas();
        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertEq(usdc.balanceOf(address(armD)), 1_000_000e6);
        (,, ICresnexIntentLockV2.ViolationCode code,,,,,,,) = armD.violations(evidence);
        assertEq(uint8(code), uint8(ICresnexIntentLockV2.ViolationCode.MinOutputNotMet));
    }

    function testInternalProfileSamePathShortfallIsNotDetectedWithoutOBER() public {
        ContractGuardControlFlowAccount accountE = _newInternalAccount(false);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(accountE), address(pathRouter));
        _trainInternal(accountE, calls, policy);
        pathRouter.setOutputAmount(OUTPUT - 1);

        (bool ok, bytes32 evidence) = _executeInternal(accountE, calls, policy, 2_002, "E_samepath_shortfall");
        assertTrue(ok);
        assertEq(evidence, bytes32(0));
        assertEq(weth.balanceOf(recipient), OUTPUT - 1);
    }

    function testInternalProfileSamePathShortfallIsDetectedByOBER() public {
        ContractGuardControlFlowAccount accountF = _newInternalAccount(true);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(accountF), address(pathRouter));
        _trainInternal(accountF, calls, policy);
        uint256 inputBefore = usdc.balanceOf(address(accountF));
        pathRouter.setOutputAmount(OUTPUT - 1);

        (bool ok, bytes32 evidence) = _executeInternal(accountF, calls, policy, 2_003, "F_samepath_shortfall");
        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertEq(usdc.balanceOf(address(accountF)), inputBefore);
        assertEq(weth.balanceOf(recipient), 0);
        (,, ICresnexIntentLockV2.ViolationCode code,,,,,,,) = accountF.violations(evidence);
        assertEq(uint8(code), uint8(ICresnexIntentLockV2.ViolationCode.MinOutputNotMet));
    }

    function testInternalProfileDetectsAbnormalBranchOnSameExternalCall() public {
        ContractGuardControlFlowAccount accountE = _newInternalAccount(false);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(accountE), address(pathRouter));
        _trainInternal(accountE, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.WrongRecipient);
        vm.recordLogs();
        (bool ok, bytes32 evidence) = _executeInternal(accountE, calls, policy, 2_004, "E_internal_abnormal");
        Vm.Log[] memory logs = vm.getRecordedLogs();

        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertTrue(_hasEvent(logs, address(accountE), keccak256("ResearchInternalPathRejected(bytes32,bytes32)")));
        assertEq(usdc.balanceOf(address(accountE)), 1_000_000e6);
        assertEq(weth.balanceOf(address(pathRouter)), 0);
    }

    function testInternalProfileAndOBERDetectAbnormalBranchBeforePostcondition() public {
        ContractGuardControlFlowAccount accountF = _newInternalAccount(true);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(accountF), address(pathRouter));
        _trainInternal(accountF, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.WrongRecipient);
        vm.recordLogs();
        (bool ok, bytes32 evidence) = _executeInternal(accountF, calls, policy, 2_015, "F_internal_abnormal");
        Vm.Log[] memory logs = vm.getRecordedLogs();

        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertTrue(_hasEvent(logs, address(accountF), keccak256("ResearchInternalPathRejected(bytes32,bytes32)")));
        (,, uint64 strikes) = accountF.agents(agent);
        assertEq(strikes, 0);
        assertEq(usdc.balanceOf(address(accountF)), 1_000_000e6);
    }

    function testInternalProfileRejectsUnseenCompliantInternalPathAsFalsePositive() public {
        ContractGuardControlFlowAccount accountE = _newInternalAccount(false);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(accountE), address(pathRouter));
        _trainInternal(accountE, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.CompliantAlternateFlow);
        vm.recordLogs();
        (bool ok, bytes32 evidence) = _executeInternal(accountE, calls, policy, 2_005, "E_unseen_compliant");
        Vm.Log[] memory logs = vm.getRecordedLogs();

        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertTrue(_hasEvent(logs, address(accountE), keccak256("ResearchInternalPathRejected(bytes32,bytes32)")));
        assertEq(weth.balanceOf(recipient), 0);
        assertEq(usdc.balanceOf(address(accountE)), 1_000_000e6);
    }

    function testInternalProfileAndOBERRejectUnseenCompliantPathAsFalsePositive() public {
        ContractGuardControlFlowAccount accountF = _newInternalAccount(true);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(accountF), address(pathRouter));
        _trainInternal(accountF, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.CompliantAlternateFlow);
        vm.recordLogs();
        (bool ok, bytes32 evidence) = _executeInternal(accountF, calls, policy, 2_016, "F_unseen_compliant");
        Vm.Log[] memory logs = vm.getRecordedLogs();

        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertTrue(_hasEvent(logs, address(accountF), keccak256("ResearchInternalPathRejected(bytes32,bytes32)")));
        assertEq(weth.balanceOf(recipient), 0);
        assertEq(usdc.balanceOf(address(accountF)), 1_000_000e6);
    }

    function testInternalProfileOrdinaryTargetFailureIsClassifiedSeparately() public {
        ContractGuardControlFlowAccount accountE = _newInternalAccount(false);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory policy = _swapPolicy(address(accountE), address(pathRouter));
        _trainInternal(accountE, calls, policy);
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.RevertAfterInput);
        vm.recordLogs();
        (bool ok, bytes32 evidence) = _executeInternal(accountE, calls, policy, 2_006, "E_target_revert");
        Vm.Log[] memory logs = vm.getRecordedLogs();

        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertTrue(_hasEvent(logs, address(accountE), keccak256("ExecutionFailed(bytes32,address,bytes32,bytes32)")));
        assertFalse(_hasEvent(logs, address(accountE), keccak256("ResearchInternalPathRejected(bytes32,bytes32)")));
        (,, uint64 strikes) = accountE.agents(agent);
        assertEq(strikes, 0);
        assertEq(usdc.balanceOf(address(accountE)), 1_000_000e6);
    }

    function testInstrumentedAndOriginalRoutersAreEquivalentWhenGuardsAreOff() public {
        ContractGuardControlFlowAccount instrumentedControl = _newControlAccount(false, false, false);
        ContractGuardControlFlowAccount originalControl = _newControlAccount(false, false, false);
        pathRouter.setOutputAmount(OUTPUT);
        uniswapRouter.setOutputAmount(OUTPUT);
        vm.prank(address(instrumentedControl));
        usdc.approve(address(pathRouter), INPUT);
        vm.prank(address(originalControl));
        usdc.approve(address(uniswapRouter), INPUT);

        IntentTypesV2.ExecutionCall[] memory originalCalls = _phase1SwapCalls(address(uniswapRouter), OUTPUT);
        IntentTypesV2.Policy memory originalPolicy = _swapPolicy(address(originalControl), address(uniswapRouter));
        (bool originalOk,) =
            _executeControl(originalControl, originalCalls, originalPolicy, 2_007, "EQ_uninstrumented_router");

        IntentTypesV2.ExecutionCall[] memory instrumentedCalls = _swapCalls(address(pathRouter), OUTPUT);
        IntentTypesV2.Policy memory instrumentedPolicy = _swapPolicy(address(instrumentedControl), address(pathRouter));
        (bool instrumentedOk,) =
            _executeControl(instrumentedControl, instrumentedCalls, instrumentedPolicy, 2_008, "EQ_instrumented_router");

        assertTrue(originalOk && instrumentedOk);
        assertEq(usdc.balanceOf(address(originalControl)), usdc.balanceOf(address(instrumentedControl)));
        assertEq(weth.balanceOf(recipient), OUTPUT * 2);
        assertEq(weth.balanceOf(address(uniswapRouter)), 0);
        assertEq(weth.balanceOf(address(pathRouter)), 0);
    }

    function testProtectedBalanceLossAversusC_PassesPrechecksThenOBERRollsBack() public {
        InstrumentedPathERC20 token = new InstrumentedPathERC20();
        ContractGuardControlFlowAccount armA = _newControlAccount(false, false, false);
        token.mint(address(armA), OWNER_ASSETS);
        token.mint(address(account), OWNER_ASSETS);
        IntentTypesV2.ExecutionCall[] memory callsA = _tokenTransfer(address(token), recipient, 120e6);
        IntentTypesV2.Policy memory policyA = _transferPolicy(address(armA), address(token), recipient, 120e6, 50e6);
        (bool okA,) = _executeControl(armA, callsA, policyA, 2_009, "A_protected_loss");
        assertTrue(okA);
        assertEq(token.balanceOf(address(armA)), 30e6);

        IntentTypesV2.ExecutionCall[] memory callsC = _tokenTransfer(address(token), recipient, 120e6);
        IntentTypesV2.Policy memory policyC = _transferPolicy(address(account), address(token), recipient, 120e6, 50e6);
        uint256 beforeC = token.balanceOf(address(account));
        (bool okC, bytes32 evidenceC) = _executeV2(callsC, policyC, 2_010);
        assertFalse(okC);
        assertNotEq(evidenceC, bytes32(0));
        assertEq(token.balanceOf(address(account)), beforeC);
        (,, ICresnexIntentLockV2.ViolationCode code,,,,,,,) = account.violations(evidenceC);
        assertEq(uint8(code), uint8(ICresnexIntentLockV2.ViolationCode.ProtectedAssetLoss));
    }

    function testInternalProfileCoversAssetSpendAndProtectedBalanceFloor() public {
        InstrumentedPathERC20 token = new InstrumentedPathERC20();
        ContractGuardControlFlowAccount accountE = _newInternalAccount(false);
        ContractGuardControlFlowAccount accountF = _newInternalAccount(true);
        token.mint(address(accountE), OWNER_ASSETS);
        token.mint(address(accountF), OWNER_ASSETS);
        IntentTypesV2.ExecutionCall[] memory callsE = _tokenTransfer(address(token), recipient, 120e6);
        IntentTypesV2.Policy memory policyE = _transferPolicy(address(accountE), address(token), recipient, 120e6, 50e6);
        IntentTypesV2.ExecutionCall[] memory callsF = _tokenTransfer(address(token), recipient, 120e6);
        IntentTypesV2.Policy memory policyF = _transferPolicy(address(accountF), address(token), recipient, 120e6, 50e6);
        _trainTokenTransfer(accountE, token, callsE, policyE, recipient, 120e6);
        _trainTokenTransfer(accountF, token, callsF, policyF, recipient, 120e6);

        (bool okE,) = _executeControl(accountE, callsE, policyE, 2_019, "E_protected_balance");
        assertTrue(okE);
        assertEq(token.balanceOf(address(accountE)), 30e6);
        uint256 beforeF = token.balanceOf(address(accountF));
        (bool okF, bytes32 evidenceF) = _executeControl(accountF, callsF, policyF, 2_020, "F_protected_balance");
        assertFalse(okF);
        assertNotEq(evidenceF, bytes32(0));
        assertEq(token.balanceOf(address(accountF)), beforeF);
        (,, ICresnexIntentLockV2.ViolationCode code,,,,,,,) = accountF.violations(evidenceF);
        assertEq(uint8(code), uint8(ICresnexIntentLockV2.ViolationCode.ProtectedAssetLoss));
    }

    function testAllowanceExcessAversusC_PassesCalldataCheckThenOBERRollsBack() public {
        InstrumentedPathERC20 token = new InstrumentedPathERC20();
        token.setBehavior(InstrumentedPathERC20.Behavior.ExcessAllowance);
        ContractGuardControlFlowAccount armA = _newControlAccount(false, false, false);
        IntentTypesV2.ExecutionCall[] memory calls = _tokenApprove(address(token), SPENDER, 10e6);
        IntentTypesV2.Policy memory policyA = _approvalPolicy(address(token), SPENDER, 10e6);
        (bool okA,) = _executeControl(armA, calls, policyA, 2_011, "A_allowance");
        assertTrue(okA);
        assertEq(token.allowance(address(armA), SPENDER), 10e6 + 1);

        IntentTypesV2.Policy memory policyC = _approvalPolicy(address(token), SPENDER, 10e6);
        (bool okC, bytes32 evidenceC) = _executeV2(calls, policyC, 2_012);
        assertFalse(okC);
        assertNotEq(evidenceC, bytes32(0));
        assertEq(token.allowance(address(account), SPENDER), 0);
        (,, ICresnexIntentLockV2.ViolationCode code,,,,,,,) = account.violations(evidenceC);
        assertEq(uint8(code), uint8(ICresnexIntentLockV2.ViolationCode.AllowanceExceeded));
    }

    function testVaultShareShortfallAversusC_UsesExistingPolicyAndFixtureShape() public {
        InstrumentedPathERC20 asset = new InstrumentedPathERC20();
        InstrumentedPathERC4626Vault vault = new InstrumentedPathERC4626Vault(asset);
        ContractGuardControlFlowAccount armA = _newControlAccount(false, false, false);
        asset.mint(address(armA), 100e6);
        asset.mint(address(account), 100e6);
        vault.setBehavior(InstrumentedPathERC4626Vault.Behavior.TooFewShares);

        IntentTypesV2.ExecutionCall[] memory callsA = _depositCalls(asset, vault, address(armA), 100e6);
        IntentTypesV2.Policy memory policyA = _depositPolicy(address(armA), asset, vault, 100e6, 100e6);
        (bool okA,) = _executeControl(armA, callsA, policyA, 2_013, "A_vault");
        assertTrue(okA);
        assertEq(vault.balanceOf(address(armA)), 100e6 - 1);

        IntentTypesV2.ExecutionCall[] memory callsC = _depositCalls(asset, vault, address(account), 100e6);
        IntentTypesV2.Policy memory policyC = _depositPolicy(address(account), asset, vault, 100e6, 100e6);
        (bool okC, bytes32 evidenceC) = _executeV2(callsC, policyC, 2_014);
        assertFalse(okC);
        assertNotEq(evidenceC, bytes32(0));
        assertEq(vault.balanceOf(address(account)), 0);
        assertEq(asset.balanceOf(address(account)), 100e6);
        (,, ICresnexIntentLockV2.ViolationCode code,,,,,,,) = account.violations(evidenceC);
        assertEq(uint8(code), uint8(ICresnexIntentLockV2.ViolationCode.MinOutputNotMet));
    }

    function testInternalProfileCoversAllowanceAndVaultBranches() public {
        InstrumentedPathERC20 token = new InstrumentedPathERC20();
        ContractGuardControlFlowAccount allowanceAccount = _newInternalAccount(false);
        IntentTypesV2.ExecutionCall[] memory approval = _tokenApprove(address(token), SPENDER, 10e6);
        IntentTypesV2.Policy memory approvalPolicy = _approvalPolicy(address(token), SPENDER, 10e6);
        _trainTokenApprove(allowanceAccount, token, approval, approvalPolicy, SPENDER, 10e6);
        token.setBehavior(InstrumentedPathERC20.Behavior.ExcessAllowance);
        vm.recordLogs();
        (bool allowanceOk, bytes32 allowanceEvidence) =
            _executeControl(allowanceAccount, approval, approvalPolicy, 2_021, "E_allowance_path");
        Vm.Log[] memory allowanceLogs = vm.getRecordedLogs();
        assertFalse(allowanceOk);
        assertNotEq(allowanceEvidence, bytes32(0));
        assertTrue(
            _hasEvent(
                allowanceLogs, address(allowanceAccount), keccak256("ResearchInternalPathRejected(bytes32,bytes32)")
            )
        );
        assertEq(token.allowance(address(allowanceAccount), SPENDER), 0);

        InstrumentedPathERC20 asset = new InstrumentedPathERC20();
        InstrumentedPathERC4626Vault vault = new InstrumentedPathERC4626Vault(asset);
        ContractGuardControlFlowAccount vaultAccount = _newInternalAccount(true);
        asset.mint(address(vaultAccount), 100e6);
        IntentTypesV2.ExecutionCall[] memory deposit = _depositCalls(asset, vault, address(vaultAccount), 100e6);
        IntentTypesV2.Policy memory depositPolicy = _depositPolicy(address(vaultAccount), asset, vault, 100e6, 100e6);
        _trainDeposit(vaultAccount, asset, vault, deposit, depositPolicy, 100e6);
        vault.setBehavior(InstrumentedPathERC4626Vault.Behavior.TooFewShares);
        vm.recordLogs();
        (bool vaultOk, bytes32 vaultEvidence) =
            _executeControl(vaultAccount, deposit, depositPolicy, 2_022, "F_vault_internal_path");
        Vm.Log[] memory vaultLogs = vm.getRecordedLogs();
        assertFalse(vaultOk);
        assertNotEq(vaultEvidence, bytes32(0));
        assertTrue(
            _hasEvent(vaultLogs, address(vaultAccount), keccak256("ResearchInternalPathRejected(bytes32,bytes32)"))
        );
        assertEq(vault.balanceOf(address(vaultAccount)), 0);
        assertEq(asset.balanceOf(address(vaultAccount)), 100e6);
    }

    function _newControlAccount(bool oldGuard, bool internalGuard, bool outcomes)
        private
        returns (ContractGuardControlFlowAccount result)
    {
        result = new ContractGuardControlFlowAccount(owner, oldGuard, internalGuard, outcomes);
        usdc.mint(address(result), 1_000_000e6);
        vm.prank(owner);
        result.registerAgent(agent);
        vm.prank(address(result));
        usdc.approve(address(pathRouter), INPUT);
    }

    function _newInternalAccount(bool outcomes) private returns (ContractGuardControlFlowAccount) {
        return _newControlAccount(false, true, outcomes);
    }

    function _newCallContextAccount() private returns (ContractGuardComparativeAccount result) {
        result = new ContractGuardComparativeAccount(owner, true, false);
        usdc.mint(address(result), 1_000_000e6);
        vm.prank(owner);
        result.registerAgent(agent);
        vm.prank(address(result));
        usdc.approve(address(pathRouter), INPUT);
    }

    function _swapCalls(address target, uint256 minimum) private view returns (IntentTypesV2.ExecutionCall[] memory c) {
        InstrumentedUniswapV3Router.ExactInputSingleParams memory p = InstrumentedUniswapV3Router.ExactInputSingleParams(
            address(usdc), address(weth), 3000, recipient, block.timestamp + 1 hours, INPUT, minimum, 0
        );
        c = new IntentTypesV2.ExecutionCall[](1);
        c[0] = _call(
            target,
            abi.encodeWithSelector(
                bytes4(keccak256("exactInputSingle((address,address,uint24,address,uint256,uint256,uint256,uint160))")),
                p
            )
        );
    }

    function _phase1SwapCalls(address target, uint256 minimum)
        private
        view
        returns (IntentTypesV2.ExecutionCall[] memory c)
    {
        MockUniswapV3Router.ExactInputSingleParams memory p = MockUniswapV3Router.ExactInputSingleParams(
            address(usdc), address(weth), 3000, recipient, block.timestamp + 1 hours, INPUT, minimum, 0
        );
        c = new IntentTypesV2.ExecutionCall[](1);
        c[0] = _call(
            target,
            abi.encodeWithSelector(
                bytes4(keccak256("exactInputSingle((address,address,uint24,address,uint256,uint256,uint256,uint160))")),
                p
            )
        );
    }

    function _swapPolicy(address accountAddress, address routerAddress)
        private
        view
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Swap;
        p.assets = new IntentTypesV2.AssetConstraint[](2);
        p.assets[0] = IntentTypesV2.AssetConstraint(address(usdc), INPUT, accountAddress, 0, 0);
        p.assets[1] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, OUTPUT, 0);
        p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(usdc), routerAddress, 0);
        p.moduleData = abi.encode(routerAddress, address(usdc), address(weth), recipient);
    }

    function _trainInternal(
        ContractGuardControlFlowAccount a,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private {
        pathRouter.setBehavior(InstrumentedUniswapV3Router.Behavior.Normal);
        pathRouter.setOutputAmount(OUTPUT);
        uint256 snapshotId = vm.snapshotState();
        InstrumentedUniswapV3Router.ExactInputSingleParams memory p = InstrumentedUniswapV3Router.ExactInputSingleParams(
            address(usdc), address(weth), 3000, recipient, block.timestamp + 1 hours, INPUT, OUTPUT, 0
        );
        vm.prank(address(a));
        pathRouter.exactInputSingle(p);
        bytes32[] memory paths = new bytes32[](1);
        paths[0] = pathRouter.executionPath();
        assertTrue(paths[0] != bytes32(0));
        assertTrue(vm.revertToState(snapshotId));
        vm.startPrank(owner);
        a.addTrainingExecutionProfile(calls, policy, paths);
        a.freezeTrainingProfile();
        vm.stopPrank();
    }

    function _trainTokenTransfer(
        ContractGuardControlFlowAccount a,
        InstrumentedPathERC20 token,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        address to,
        uint256 amount
    ) private {
        uint256 snapshotId = vm.snapshotState();
        vm.prank(address(a));
        token.transfer(to, amount);
        bytes32[] memory paths = new bytes32[](1);
        paths[0] = token.executionPath();
        assertTrue(paths[0] != bytes32(0));
        assertTrue(vm.revertToState(snapshotId));
        vm.startPrank(owner);
        a.addTrainingExecutionProfile(calls, policy, paths);
        a.freezeTrainingProfile();
        vm.stopPrank();
    }

    function _trainTokenApprove(
        ContractGuardControlFlowAccount a,
        InstrumentedPathERC20 token,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        address spender,
        uint256 amount
    ) private {
        uint256 snapshotId = vm.snapshotState();
        vm.prank(address(a));
        token.approve(spender, amount);
        bytes32[] memory paths = new bytes32[](1);
        paths[0] = token.executionPath();
        assertTrue(paths[0] != bytes32(0));
        assertTrue(vm.revertToState(snapshotId));
        vm.startPrank(owner);
        a.addTrainingExecutionProfile(calls, policy, paths);
        a.freezeTrainingProfile();
        vm.stopPrank();
    }

    function _trainDeposit(
        ContractGuardControlFlowAccount a,
        InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 amount
    ) private {
        uint256 snapshotId = vm.snapshotState();
        vm.prank(address(a));
        asset.approve(address(vault), amount);
        vm.prank(address(a));
        vault.deposit(amount, address(a));
        bytes32[] memory paths = new bytes32[](2);
        paths[0] = asset.executionPath();
        paths[1] = vault.executionPath();
        assertTrue(paths[0] != bytes32(0) && paths[1] != bytes32(0));
        assertTrue(vm.revertToState(snapshotId));
        vm.startPrank(owner);
        a.addTrainingExecutionProfile(calls, policy, paths);
        a.freezeTrainingProfile();
        vm.stopPrank();
    }

    function _trainCallContext(
        ContractGuardComparativeAccount a,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy
    ) private {
        vm.startPrank(owner);
        a.addTrainingPath(calls, policy);
        a.freezeTrainingProfile();
        vm.stopPrank();
    }

    function _executeInternal(
        ContractGuardControlFlowAccount a,
        IntentTypesV2.ExecutionCall[] memory c,
        IntentTypesV2.Policy memory p,
        uint256 n,
        string memory label
    ) private returns (bool, bytes32) {
        return _executeControl(a, c, p, n, label);
    }

    function _executeControl(
        ContractGuardControlFlowAccount a,
        IntentTypesV2.ExecutionCall[] memory c,
        IntentTypesV2.Policy memory p,
        uint256 n,
        string memory label
    ) private returns (bool, bytes32) {
        IntentTypesV2.IntentManifest memory m =
            _controlManifest(address(a), a.hashCalls(c), a.hashPolicy(p), c.length, n);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, a.hashIntent(m));
        vm.startSnapshotGas("ContractGuardPhase2", label);
        vm.prank(agent);
        (bool ok, bytes32 evidence) = a.executeIntent(m, c, p, abi.encodePacked(r, s, v));
        vm.stopSnapshotGas();
        return (ok, evidence);
    }

    function _executeCallContext(
        ContractGuardComparativeAccount a,
        IntentTypesV2.ExecutionCall[] memory c,
        IntentTypesV2.Policy memory p,
        uint256 n
    ) private returns (bool, bytes32) {
        IntentTypesV2.IntentManifest memory m =
            _controlManifest(address(a), a.hashCalls(c), a.hashPolicy(p), c.length, n);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, a.hashIntent(m));
        vm.prank(agent);
        return a.executeIntent(m, c, p, abi.encodePacked(r, s, v));
    }

    function _executeV2(IntentTypesV2.ExecutionCall[] memory c, IntentTypesV2.Policy memory p, uint256 n)
        private
        returns (bool, bytes32)
    {
        IntentTypesV2.IntentManifest memory m =
            _controlManifest(address(account), account.hashCalls(c), account.hashPolicy(p), c.length, n);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(m));
        vm.startSnapshotGas("ContractGuardPhase2", string(abi.encodePacked("C_", _uintString(n))));
        vm.prank(agent);
        (bool ok, bytes32 evidence) = account.executeIntent(m, c, p, abi.encodePacked(r, s, v));
        vm.stopSnapshotGas();
        return (ok, evidence);
    }

    function _controlManifest(address a, bytes32 callsHash, bytes32 policyHash, uint256 callCount, uint256 n)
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
            callsHash,
            policyHash,
            n,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            callCount > 1,
            1
        );
    }

    function _tokenTransfer(address token, address to, uint256 amount)
        private
        pure
        returns (IntentTypesV2.ExecutionCall[] memory)
    {
        IntentTypesV2.ExecutionCall[] memory c = new IntentTypesV2.ExecutionCall[](1);
        c[0] = _call(token, abi.encodeCall(IERC20.transfer, (to, amount)));
        return c;
    }

    function _tokenApprove(address token, address spender, uint256 amount)
        private
        pure
        returns (IntentTypesV2.ExecutionCall[] memory)
    {
        IntentTypesV2.ExecutionCall[] memory c = new IntentTypesV2.ExecutionCall[](1);
        c[0] = _call(token, abi.encodeCall(IERC20.approve, (spender, amount)));
        return c;
    }

    function _transferPolicy(address, address token, address to, uint256 maximum, uint256 minimumBalance)
        private
        pure
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Transfer;
        p.assets = new IntentTypesV2.AssetConstraint[](1);
        p.assets[0] = IntentTypesV2.AssetConstraint(token, maximum, to, 0, minimumBalance);
        p.moduleData = abi.encode(token, to, maximum, false, token, IERC20.transfer.selector);
    }

    function _approvalPolicy(address token, address spender, uint256 maximum)
        private
        pure
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Approval;
        p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        p.allowances[0] = IntentTypesV2.AllowanceConstraint(token, spender, maximum);
        p.moduleData = abi.encode(token, spender, maximum, false);
    }

    function _depositCalls(
        InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        address beneficiary,
        uint256 amount
    ) private pure returns (IntentTypesV2.ExecutionCall[] memory c) {
        c = new IntentTypesV2.ExecutionCall[](2);
        c[0] = _call(address(asset), abi.encodeCall(IERC20.approve, (address(vault), amount)));
        c[1] = _call(address(vault), abi.encodeCall(vault.deposit, (amount, beneficiary)));
    }

    function _depositPolicy(
        address a,
        InstrumentedPathERC20 asset,
        InstrumentedPathERC4626Vault vault,
        uint256 maximum,
        uint256 minShares
    ) private pure returns (IntentTypesV2.Policy memory p) {
        p.module = IntentTypesV2.PolicyModule.DeFiDeposit;
        p.assets = new IntentTypesV2.AssetConstraint[](2);
        p.assets[0] = IntentTypesV2.AssetConstraint(address(asset), maximum, a, 0, 0);
        p.assets[1] = IntentTypesV2.AssetConstraint(address(vault), 0, a, minShares, 0);
        p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(asset), address(vault), 0);
        p.moduleData = abi.encode(address(vault), address(asset), a, maximum, minShares, uint256(0));
    }

    function _call(address target, bytes memory data) private pure returns (IntentTypesV2.ExecutionCall memory) {
        return IntentTypesV2.ExecutionCall(target, 0, data, IntentTypesV2.Operation.Call);
    }

    function _hasEvent(Vm.Log[] memory logs, address emitter, bytes32 topic) private pure returns (bool) {
        for (uint256 i; i < logs.length; ++i) {
            if (logs[i].emitter == emitter && logs[i].topics.length > 0 && logs[i].topics[0] == topic) return true;
        }
        return false;
    }

    function _uintString(uint256 value) private pure returns (string memory) {
        if (value == 0) return "0";
        uint256 n;
        uint256 x = value;
        while (x != 0) {
            ++n;
            x /= 10;
        }
        bytes memory b = new bytes(n);
        while (value != 0) {
            b[--n] = bytes1(uint8(48 + value % 10));
            value /= 10;
        }
        return string(b);
    }
}
