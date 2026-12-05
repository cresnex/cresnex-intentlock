// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Vm} from "forge-std/Vm.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {MockUniswapV3Router, MockFeeOnTransferToken} from "../../src/mocks/MockUniswapV3Router.sol";
import {CresnexIntentLockAccountV2Test} from "./CresnexIntentLockAccountV2.t.sol";

contract IntentLockV2UniswapTest is CresnexIntentLockAccountV2Test {
    uint256 private constant INPUT = 100e6;
    uint256 private constant OUTPUT = 2 ether;
    bytes32 private constant INTENT_VIOLATION_TOPIC =
        keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)");

    function testExactInputSingleExecutesWithinSignedBounds() public {
        _seedAllowance(INPUT);
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        IntentTypesV2.ExecutionCall[] memory calls =
            _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT, block.timestamp + 1 hours);
        assertEq(uint32(bytes4(calls[0].data)), uint32(0x414bf389));

        (bool success,) = _execute(calls, policy, 700);

        assertTrue(success);
        assertTrue(account.usedNonces(700));
        assertEq(usdc.balanceOf(address(account)), 1_000_000e6 - INPUT);
        assertEq(weth.balanceOf(recipient), OUTPUT);
    }

    function testSwapRouter02ExactInputSingleExecutesWithinSignedBounds() public {
        _seedAllowance(INPUT);
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        IntentTypesV2.ExecutionCall[] memory calls =
            _swapRouter02Call(address(usdc), address(weth), recipient, INPUT, OUTPUT);
        assertEq(uint32(bytes4(calls[0].data)), uint32(0x04e45aaf));

        (bool success,) = _execute(calls, policy, 715);

        assertTrue(success);
        assertTrue(account.usedNonces(715));
        assertEq(usdc.balanceOf(address(account)), 1_000_000e6 - INPUT);
        assertEq(weth.balanceOf(recipient), OUTPUT);
    }

    function testSwapRouter02RejectsWrongTokensAndRecipient() public {
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        _assertContainedViolation(
            _swapRouter02Call(thief, address(weth), recipient, INPUT, OUTPUT),
            policy,
            716,
            ICresnexIntentLockV2.ViolationCode.UnauthorizedCall
        );
        _assertContainedViolation(
            _swapRouter02Call(address(usdc), thief, recipient, INPUT, OUTPUT),
            policy,
            717,
            ICresnexIntentLockV2.ViolationCode.UnauthorizedCall
        );
        _assertContainedViolation(
            _swapRouter02Call(address(usdc), address(weth), thief, INPUT, OUTPUT),
            policy,
            718,
            ICresnexIntentLockV2.ViolationCode.WrongRecipient
        );
    }

    function testSwapRouter02EnforcesInputAndOutputBounds() public {
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        _assertContainedViolation(
            _swapRouter02Call(address(usdc), address(weth), recipient, INPUT + 1, OUTPUT),
            policy,
            719,
            ICresnexIntentLockV2.ViolationCode.MaxSpendExceeded
        );
        _assertContainedViolation(
            _swapRouter02Call(address(usdc), address(weth), recipient, INPUT, OUTPUT - 1),
            policy,
            720,
            ICresnexIntentLockV2.ViolationCode.MinOutputNotMet
        );
    }

    function testWrongRouterSelectorAndCalldataLengthArePolicyViolations() public {
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        IntentTypesV2.ExecutionCall[] memory calls =
            _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT, block.timestamp + 1 hours);
        calls[0].target = thief;
        _assertContainedViolation(calls, policy, 701, ICresnexIntentLockV2.ViolationCode.UnauthorizedCall);

        calls = _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT, block.timestamp + 1 hours);
        calls[0].data[0] = 0xde;
        calls[0].data[1] = 0xad;
        calls[0].data[2] = 0xbe;
        calls[0].data[3] = 0xef;
        _assertContainedViolation(calls, policy, 702, ICresnexIntentLockV2.ViolationCode.UnauthorizedCall);

        calls = _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT, block.timestamp + 1 hours);
        calls[0].data = bytes.concat(calls[0].data, hex"00");
        _assertContainedViolation(calls, policy, 703, ICresnexIntentLockV2.ViolationCode.UnauthorizedCall);
    }

    function testWrongTokensRecipientAndExpiredDeadlineArePolicyViolations() public {
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        _assertContainedViolation(
            _swapCall(thief, address(weth), recipient, INPUT, OUTPUT, block.timestamp + 1 hours),
            policy,
            704,
            ICresnexIntentLockV2.ViolationCode.UnauthorizedCall
        );
        _assertContainedViolation(
            _swapCall(address(usdc), thief, recipient, INPUT, OUTPUT, block.timestamp + 1 hours),
            policy,
            705,
            ICresnexIntentLockV2.ViolationCode.UnauthorizedCall
        );
        _assertContainedViolation(
            _swapCall(address(usdc), address(weth), thief, INPUT, OUTPUT, block.timestamp + 1 hours),
            policy,
            706,
            ICresnexIntentLockV2.ViolationCode.WrongRecipient
        );
        _assertContainedViolation(
            _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT, block.timestamp - 1),
            policy,
            707,
            ICresnexIntentLockV2.ViolationCode.PolicyModuleFailure
        );
    }

    function testInputAndOutputMinimumAreBoundedByPolicy() public {
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        _assertContainedViolation(
            _swapCall(address(usdc), address(weth), recipient, INPUT + 1, OUTPUT, block.timestamp + 1 hours),
            policy,
            708,
            ICresnexIntentLockV2.ViolationCode.MaxSpendExceeded
        );
        _assertContainedViolation(
            _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT - 1, block.timestamp + 1 hours),
            policy,
            709,
            ICresnexIntentLockV2.ViolationCode.MinOutputNotMet
        );
    }

    function testUnderDeliveryWrongPathAndWrongRecipientRollbackRouterEffects() public {
        _seedAllowance(INPUT);
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        IntentTypesV2.ExecutionCall[] memory calls =
            _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT, block.timestamp + 1 hours);

        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.UnderDeliver);
        uniswapRouter.setOutputAmount(OUTPUT);
        _assertContainedViolation(calls, policy, 710, ICresnexIntentLockV2.ViolationCode.MinOutputNotMet);

        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.WrongPath);
        uniswapRouter.setWrongOutputToken(address(usdc));
        _assertContainedViolation(calls, policy, 711, ICresnexIntentLockV2.ViolationCode.MinOutputNotMet);

        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.WrongRecipient);
        _assertContainedViolation(calls, policy, 712, ICresnexIntentLockV2.ViolationCode.MinOutputNotMet);
    }

    function testFeeOnTransferOutputMustMeetRecipientBalanceFloor() public {
        MockFeeOnTransferToken feeToken = new MockFeeOnTransferToken(1_000);
        _seedAllowance(INPUT);
        IntentTypesV2.Policy memory policy = _swapPolicyFor(address(feeToken), INPUT, OUTPUT, recipient);
        IntentTypesV2.ExecutionCall[] memory calls =
            _swapCall(address(usdc), address(feeToken), recipient, INPUT, OUTPUT, block.timestamp + 1 hours);
        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.FeeOnTransfer);
        uniswapRouter.setOutputAmount(OUTPUT);

        _assertContainedViolation(calls, policy, 713, ICresnexIntentLockV2.ViolationCode.MinOutputNotMet);
        assertEq(feeToken.balanceOf(address(uniswapRouter)), 0);
    }

    function testRouterCannotSpendMoreThanTheMeasuredInputBound() public {
        _seedAllowance(INPUT + 1);
        IntentTypesV2.Policy memory policy = _uniswapPolicy(INPUT, OUTPUT, recipient);
        IntentTypesV2.ExecutionCall[] memory calls =
            _swapCall(address(usdc), address(weth), recipient, INPUT, OUTPUT, block.timestamp + 1 hours);
        uniswapRouter.setBehavior(MockUniswapV3Router.Behavior.ExcessiveInput);
        uniswapRouter.setOutputAmount(OUTPUT);

        _assertContainedViolation(calls, policy, 714, ICresnexIntentLockV2.ViolationCode.MaxSpendExceeded);
    }

    function _assertContainedViolation(
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory policy,
        uint256 nonce,
        ICresnexIntentLockV2.ViolationCode expectedCode
    ) private {
        uint256 accountInputBefore = usdc.balanceOf(address(account));
        address outputToken = policy.assets[1].token;
        uint256 recipientOutputBefore = IERC20(outputToken).balanceOf(recipient);
        IntentTypesV2.IntentManifest memory manifest = _manifest(calls, policy, nonce);
        bytes memory signature = _sign(manifest);

        vm.recordLogs();
        vm.prank(agent);
        (bool success, bytes32 evidence) = account.executeIntent(manifest, calls, policy, signature);
        Vm.Log[] memory logs = vm.getRecordedLogs();

        assertFalse(success);
        assertNotEq(evidence, bytes32(0));
        assertTrue(account.usedNonces(nonce));
        assertEq(usdc.balanceOf(address(account)), accountInputBefore);
        assertEq(IERC20(outputToken).balanceOf(recipient), recipientOutputBefore);
        assertTrue(_hasViolationLog(logs, manifest, evidence, expectedCode));

        (,, uint64 strikes) = account.agents(agent);
        if (strikes >= account.quarantineThreshold()) {
            vm.startPrank(owner);
            account.unquarantineAgent(agent);
            account.resetAgentStrikes(agent);
            vm.stopPrank();
        }
    }

    function _hasViolationLog(
        Vm.Log[] memory logs,
        IntentTypesV2.IntentManifest memory manifest,
        bytes32 evidence,
        ICresnexIntentLockV2.ViolationCode expectedCode
    ) private view returns (bool) {
        for (uint256 i; i < logs.length; ++i) {
            Vm.Log memory entry = logs[i];
            if (
                entry.emitter != address(account) || entry.topics.length != 3
                    || entry.topics[0] != INTENT_VIOLATION_TOPIC
            ) {
                continue;
            }
            assertEq(entry.topics[1], account.hashIntent(manifest));
            assertEq(entry.topics[2], bytes32(uint256(uint160(agent))));
            (uint8 code, uint8 module, bytes32 emittedEvidence,,) =
                abi.decode(entry.data, (uint8, uint8, bytes32, uint256, bool));
            assertEq(code, uint8(expectedCode));
            assertEq(module, uint8(IntentTypesV2.PolicyModule.Swap));
            assertEq(emittedEvidence, evidence);
            return true;
        }
        return false;
    }

    function _seedAllowance(uint256 amount) private {
        vm.prank(address(account));
        usdc.approve(address(uniswapRouter), amount);
    }

    function _swapPolicyFor(address output, uint256 maxInput, uint256 minOutput, address receiver)
        private
        view
        returns (IntentTypesV2.Policy memory policy)
    {
        policy.module = IntentTypesV2.PolicyModule.Swap;
        policy.assets = new IntentTypesV2.AssetConstraint[](2);
        policy.assets[0] = IntentTypesV2.AssetConstraint(address(usdc), maxInput, address(account), 0, 0);
        policy.assets[1] = IntentTypesV2.AssetConstraint(output, 0, receiver, minOutput, 0);
        policy.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        policy.allowances[0] = IntentTypesV2.AllowanceConstraint(address(usdc), address(uniswapRouter), 0);
        policy.moduleData = abi.encode(address(uniswapRouter), address(usdc), output, receiver);
    }

    function _swapCall(
        address tokenIn,
        address tokenOut,
        address receiver,
        uint256 amountIn,
        uint256 amountOutMinimum,
        uint256 deadline
    ) private view returns (IntentTypesV2.ExecutionCall[] memory calls) {
        MockUniswapV3Router.ExactInputSingleParams memory params =
            MockUniswapV3Router.ExactInputSingleParams({
                tokenIn: tokenIn,
                tokenOut: tokenOut,
                fee: 3_000,
                recipient: receiver,
                deadline: deadline,
                amountIn: amountIn,
                amountOutMinimum: amountOutMinimum,
                sqrtPriceLimitX96: 0
            });
        calls = _one(address(uniswapRouter), 0, abi.encodeWithSelector(bytes4(0x414bf389), params));
    }

    function _swapRouter02Call(
        address tokenIn,
        address tokenOut,
        address receiver,
        uint256 amountIn,
        uint256 amountOutMinimum
    ) private view returns (IntentTypesV2.ExecutionCall[] memory calls) {
        MockUniswapV3Router.ExactInputSingleParams02 memory params =
            MockUniswapV3Router.ExactInputSingleParams02({
                tokenIn: tokenIn,
                tokenOut: tokenOut,
                fee: 3_000,
                recipient: receiver,
                amountIn: amountIn,
                amountOutMinimum: amountOutMinimum,
                sqrtPriceLimitX96: 0
            });
        calls = _one(address(uniswapRouter), 0, abi.encodeWithSelector(bytes4(0x04e45aaf), params));
    }

    function _uniswapPolicy(uint256 maxInput, uint256 minOutput, address receiver)
        private
        view
        returns (IntentTypesV2.Policy memory)
    {
        return _swapPolicyFor(address(weth), maxInput, minOutput, receiver);
    }
}
