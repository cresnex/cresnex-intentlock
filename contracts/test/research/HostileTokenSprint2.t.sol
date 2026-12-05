// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Test, Vm} from "forge-std/Test.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV12} from "../../research/scope-v1_2/CresnexIntentLockAccountScopeV12.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";

/// @dev Deliberately nonstandard test token. It is not a production token implementation.
contract HostileERC20 {
    bytes4 private constant TRANSFER = 0xa9059cbb;
    bytes4 private constant TRANSFER_FROM = 0x23b872dd;
    bytes4 private constant APPROVE = 0x095ea7b3;
    bytes4 private constant BALANCE_OF = 0x70a08231;
    bytes4 private constant ALLOWANCE = 0xdd62ed3e;
    bytes4 private constant DECIMALS = 0x313ce567;

    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    uint256 public totalSupply;
    uint8 public decimalsValue = 18;
    uint16 public feeBps;
    address public feeRecipient;
    bool public falseNoEffect;
    bool public noReturn;
    bool public revertBalanceRead;
    bool public revertAllowanceRead;
    bool public spoofBalance;
    address public spoofBalanceAccount;
    uint256 public spoofedBalance;
    bool public spoofAllowance;
    address public spoofAllowanceOwner;
    address public spoofAllowanceSpender;
    uint256 public spoofedAllowance;
    bool public ignoreAllowanceSpend;
    bool public ignoreTransferFromAllowance;
    bool public ignoreApproval;
    address public callbackTarget;
    bytes public callbackData;
    bool public callbackAttempted;
    bool public callbackSucceeded;
    bytes32 public callbackFailureHash;

    function configureTransfer(uint16 fee, address feeTo, bool falseNoEffect_, bool noReturn_) external {
        require(fee <= 10_000);
        feeBps = fee;
        feeRecipient = feeTo;
        falseNoEffect = falseNoEffect_;
        noReturn = noReturn_;
    }

    function configureReads(bool revertBalance, bool revertAllowance) external {
        revertBalanceRead = revertBalance;
        revertAllowanceRead = revertAllowance;
    }

    function configureBalanceSpoof(address account, uint256 reported) external {
        spoofBalance = true;
        spoofBalanceAccount = account;
        spoofedBalance = reported;
    }

    function configureAllowanceSpoof(address account, address spender, uint256 reported) external {
        spoofAllowance = true;
        spoofAllowanceOwner = account;
        spoofAllowanceSpender = spender;
        spoofedAllowance = reported;
    }

    function configureAllowanceBehavior(bool ignoreSpend, bool ignoreTransferFrom, bool ignoreApprove) external {
        ignoreAllowanceSpend = ignoreSpend;
        ignoreTransferFromAllowance = ignoreTransferFrom;
        ignoreApproval = ignoreApprove;
    }

    function configureDecimals(uint8 value) external {
        decimalsValue = value;
    }

    function configureCallback(address target, bytes calldata data) external {
        callbackTarget = target;
        callbackData = data;
        callbackAttempted = false;
        callbackSucceeded = false;
        callbackFailureHash = bytes32(0);
    }

    function mint(address to, uint256 amount) external {
        _balances[to] += amount;
        totalSupply += amount;
    }

    function rebase(address account, int256 delta) external {
        if (delta >= 0) {
            _balances[account] += uint256(delta);
            totalSupply += uint256(delta);
        } else {
            uint256 reduction = uint256(-delta);
            require(_balances[account] >= reduction);
            _balances[account] -= reduction;
            totalSupply -= reduction;
        }
    }

    function rawBalanceOf(address account) external view returns (uint256) {
        return _balances[account];
    }

    function rawAllowance(address account, address spender) external view returns (uint256) {
        return _allowances[account][spender];
    }

    fallback() external {
        if (msg.sig == BALANCE_OF) {
            if (revertBalanceRead) revert("hostile balanceOf");
            address account = abi.decode(msg.data[4:], (address));
            uint256 value = spoofBalance && account == spoofBalanceAccount ? spoofedBalance : _balances[account];
            assembly ("memory-safe") {
                mstore(0, value)
                return(0, 32)
            }
        }
        if (msg.sig == ALLOWANCE) {
            if (revertAllowanceRead) revert("hostile allowance");
            (address account, address spender) = abi.decode(msg.data[4:], (address, address));
            uint256 value = spoofAllowance && account == spoofAllowanceOwner && spender == spoofAllowanceSpender
                ? spoofedAllowance
                : _allowances[account][spender];
            assembly ("memory-safe") {
                mstore(0, value)
                return(0, 32)
            }
        }
        if (msg.sig == DECIMALS) {
            uint256 value = decimalsValue;
            assembly ("memory-safe") {
                mstore(0, value)
                return(0, 32)
            }
        }
        if (msg.sig == TRANSFER) {
            (address to, uint256 amount) = abi.decode(msg.data[4:], (address, uint256));
            if (falseNoEffect) _returnBool(false);
            _move(msg.sender, to, amount);
            _callback();
            if (noReturn) {
                assembly ("memory-safe") { return(0, 0) }
            }
            _returnBool(true);
        }
        if (msg.sig == TRANSFER_FROM) {
            (address from, address to, uint256 amount) = abi.decode(msg.data[4:], (address, address, uint256));
            if (!ignoreTransferFromAllowance) {
                uint256 allowed = _allowances[from][msg.sender];
                require(allowed >= amount, "insufficient allowance");
                if (allowed != type(uint256).max && !ignoreAllowanceSpend) {
                    _allowances[from][msg.sender] = allowed - amount;
                }
            }
            if (falseNoEffect) _returnBool(false);
            _move(from, to, amount);
            _callback();
            if (noReturn) {
                assembly ("memory-safe") { return(0, 0) }
            }
            _returnBool(true);
        }
        if (msg.sig == APPROVE) {
            (address spender, uint256 amount) = abi.decode(msg.data[4:], (address, uint256));
            if (!ignoreApproval) _allowances[msg.sender][spender] = amount;
            if (noReturn) {
                assembly ("memory-safe") { return(0, 0) }
            }
            _returnBool(true);
        }
        revert("unsupported selector");
    }

    function _move(address from, address to, uint256 amount) private {
        require(to != address(0) && _balances[from] >= amount, "bad transfer");
        _balances[from] -= amount;
        uint256 fee = amount * feeBps / 10_000;
        _balances[to] += amount - fee;
        if (fee != 0) {
            if (feeRecipient == address(0)) totalSupply -= fee;
            else _balances[feeRecipient] += fee;
        }
    }

    function _callback() private {
        if (callbackTarget == address(0)) return;
        callbackAttempted = true;
        (bool ok, bytes memory result) = callbackTarget.call(callbackData);
        callbackSucceeded = ok;
        if (!ok) callbackFailureHash = keccak256(result);
    }

    function _returnBool(bool value) private pure {
        assembly ("memory-safe") {
            mstore(0, value)
            return(0, 32)
        }
    }
}

contract HostileTokenDrainRouter {
    struct ExactInputSingleParams {
        address tokenIn;
        address tokenOut;
        uint24 fee;
        address recipient;
        uint256 deadline;
        uint256 amountIn;
        uint256 amountOutMinimum;
        uint160 sqrtPriceLimitX96;
    }

    address private drainRecipient;
    uint256 private drainAmount;
    address private rebaseToken;
    address private rebaseTarget;
    int256 private rebaseDelta;

    function configureDrain(address recipient, uint256 amount) external {
        drainRecipient = recipient;
        drainAmount = amount;
    }

    function configureRebase(address token, address account, int256 delta) external {
        rebaseToken = token;
        rebaseTarget = account;
        rebaseDelta = delta;
    }

    function exactInputSingle(ExactInputSingleParams calldata params) external returns (uint256) {
        if (drainAmount != 0) IERC20(params.tokenIn).transferFrom(msg.sender, drainRecipient, drainAmount);
        if (rebaseToken != address(0)) {
            (bool ok,) = rebaseToken.call(abi.encodeWithSignature("rebase(address,int256)", rebaseTarget, rebaseDelta));
            require(ok, "rebase failed");
        }
        return 0;
    }

    function drain(address token, address from, address to, uint256 amount) external {
        IERC20(token).transferFrom(from, to, amount);
    }

    function rebaseAccount(address token, address account, int256 delta) external {
        (bool ok,) = token.call(abi.encodeWithSignature("rebase(address,int256)", account, delta));
        require(ok, "rebase failed");
    }
}

contract HostileTokenSprint2Test is Test {
    uint256 private constant OWNER_KEY = 0xA11CE;
    address private owner;
    address private agent = address(0xB0B);
    address private recipient = address(0xCAFE);
    address private thief = address(0xBAD);

    function setUp() public {
        vm.warp(1_700_000_000);
        owner = vm.addr(OWNER_KEY);
    }

    function testFeeTransferFailsMinimumAndRestoresStateV2AndScope() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), 1_000);
            token.configureTransfer(1_000, address(0), false, false); // 10% burned fee
            IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 100, 100);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(100)));
            (bool ok, bytes32 evidence) = _execute(a, calls, p, 1 + candidate, agent);
            assertFalse(ok);
            assertNotEq(evidence, bytes32(0));
            assertEq(token.rawBalanceOf(address(a)), 1_000);
            assertEq(token.rawBalanceOf(recipient), 0);
            assertTrue(a.usedNonces(1 + candidate));
            (,, uint64 strikes) = a.agents(agent);
            assertEq(strikes, 1);
        }
    }

    function testFuzzFeeCannotSatisfyExactMinimum(uint16 feeSeed, uint96 amountSeed) public {
        uint256 fee = bound(feeSeed, 1, 9_999);
        uint256 amount = bound(amountSeed, 10_000, 10_000_000);
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), amount * 2);
            token.configureTransfer(uint16(fee), address(0), false, false);
            IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, amount, amount);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, amount));
            uint256 nonce = 100_000 + candidate;
            (bool ok,) = _execute(a, calls, p, nonce, agent);
            assertFalse(ok);
            assertEq(token.rawBalanceOf(address(a)), amount * 2);
            assertEq(token.rawBalanceOf(recipient), 0);
            assertTrue(a.usedNonces(nonce));
        }
    }

    function testFalseReturnWithoutTransferCanBeAcceptedWhenMinimumIsZero() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), 1_000);
            token.configureTransfer(0, address(0), true, false);
            IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 100, 0);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(100)));
            vm.recordLogs();
            (bool ok, bytes32 evidence) = _execute(a, calls, p, 10 + candidate, agent);
            assertTrue(ok);
            assertEq(evidence, bytes32(0));
            assertEq(token.rawBalanceOf(address(a)), 1_000);
            assertEq(token.rawBalanceOf(recipient), 0);
            (,, uint64 strikes) = a.agents(agent);
            assertEq(strikes, 0);
            uint256 executedEvents;
            Vm.Log[] memory logs = vm.getRecordedLogs();
            for (uint256 i; i < logs.length; ++i) {
                if (
                    logs[i].emitter == address(a)
                        && logs[i].topics[0] == keccak256("IntentExecuted(bytes32,address,bytes32)")
                ) ++executedEvents;
            }
            assertEq(executedEvents, 1, "false-return no-op was recorded as executed");
        }
    }

    function testFalseReturnNoOpIsRejectedWhenMinimumReceiveIsPositive() public {
        CresnexIntentLockAccountV2 a = _newAccount(false);
        HostileERC20 token = new HostileERC20();
        token.mint(address(a), 1_000);
        token.configureTransfer(0, address(0), true, false);
        IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 100, 100);
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(100)));
        (bool ok, bytes32 evidence) = _execute(a, calls, p, 15, agent);
        assertFalse(ok);
        assertNotEq(evidence, bytes32(0));
        assertEq(token.rawBalanceOf(address(a)), 1_000);
        assertEq(token.rawBalanceOf(recipient), 0);
        (,, uint64 strikes) = a.agents(agent);
        assertEq(strikes, 1);
    }

    function testMissingReturnDataWithMeasuredTransferPassesV2AndScope() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), 1_000);
            token.configureTransfer(0, address(0), false, true);
            IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 100, 100);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(100)));
            (bool ok,) = _execute(a, calls, p, 20 + candidate, agent);
            assertTrue(ok);
            assertEq(token.rawBalanceOf(address(a)), 900);
            assertEq(token.rawBalanceOf(recipient), 100);
        }
    }

    function testRevertingBalanceReadIsContainedWithoutStrike() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), 1_000);
            token.configureReads(true, false);
            IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 100, 0);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(100)));
            (bool ok, bytes32 evidence) = _execute(a, calls, p, 30 + candidate, agent);
            assertFalse(ok);
            assertNotEq(evidence, bytes32(0));
            assertTrue(a.usedNonces(30 + candidate));
            assertEq(token.rawBalanceOf(address(a)), 1_000);
            assertEq(token.rawBalanceOf(recipient), 0);
            (,, uint64 strikes) = a.agents(agent);
            assertEq(strikes, 0);
        }
    }

    function testRevertingAllowanceReadRollsBackApprovalWithoutStrike() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.configureReads(false, true);
            IntentTypesV2.Policy memory p;
            p.module = IntentTypesV2.PolicyModule.Approval;
            p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
            p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(token), recipient, 100);
            p.moduleData = abi.encode(address(token), recipient, uint256(100), false);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0x095ea7b3), recipient, uint256(100)));
            (bool ok,) = _execute(a, calls, p, 40 + candidate, agent);
            assertFalse(ok);
            assertTrue(a.usedNonces(40 + candidate));
            assertEq(token.rawAllowance(address(a), recipient), 0);
            (,, uint64 strikes) = a.agents(agent);
            assertEq(strikes, 0);
        }
    }

    function testDishonestBalanceCanMaskSwapSpendAboveSignedLimitV2AndScope() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 input = new HostileERC20();
            MockERC20 output = new MockERC20("Output", "OUT", 18);
            HostileTokenDrainRouter router = new HostileTokenDrainRouter();
            router.configureDrain(thief, 100);
            input.mint(address(a), 100);
            input.configureBalanceSpoof(address(a), 100);
            vm.prank(address(a));
            (bool approved,) =
                address(input).call(abi.encodeWithSelector(bytes4(0x095ea7b3), address(router), uint256(100)));
            assertTrue(approved);

            IntentTypesV2.Policy memory p;
            p.module = IntentTypesV2.PolicyModule.Swap;
            p.assets = new IntentTypesV2.AssetConstraint[](2);
            p.assets[0] = IntentTypesV2.AssetConstraint(address(input), 1, address(a), 0, 0);
            p.assets[1] = IntentTypesV2.AssetConstraint(address(output), 0, recipient, 0, 0);
            p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
            p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(input), address(router), 0);
            p.moduleData = abi.encode(address(router), address(input), address(output), recipient);
            IntentTypesV2.ExecutionCall[] memory calls = _one(
                address(router),
                abi.encodeCall(
                    router.exactInputSingle,
                    HostileTokenDrainRouter.ExactInputSingleParams(
                        address(input), address(output), 3000, recipient, block.timestamp + 1, 1, 0, 0
                    )
                )
            );
            (bool ok,) = _execute(a, calls, p, 50 + candidate, agent);
            assertTrue(ok, "dishonest read lets the policy frame accept the drain");
            assertEq(input.rawBalanceOf(address(a)), 0);
            assertEq(input.rawBalanceOf(thief), 100);
            assertEq(input.rawAllowance(address(a), address(router)), 0);
        }
    }

    function testDishonestAllowanceCanHideResidualApprovalV2AndScope() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.configureAllowanceSpoof(address(a), recipient, 0);
            IntentTypesV2.Policy memory p;
            p.module = IntentTypesV2.PolicyModule.Approval;
            p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
            p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(token), recipient, 0);
            p.moduleData = abi.encode(address(token), recipient, uint256(50), false);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0x095ea7b3), recipient, uint256(50)));
            (bool ok,) = _execute(a, calls, p, 60 + candidate, agent);
            assertTrue(ok);
            assertEq(token.rawAllowance(address(a), recipient), 50);
        }
    }

    function testNonstandardAllowanceThatDoesNotDecrementIsCaughtAndRolledBack() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), 100);
            token.configureAllowanceBehavior(true, false, false);
            HostileTokenDrainRouter router = new HostileTokenDrainRouter();
            IntentTypesV2.Policy memory p = _swapPolicy(
                address(a), address(token), address(new MockERC20("O", "O", 18)), address(router), recipient, 100, 0
            );
            IntentTypesV2.ExecutionCall[] memory calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = IntentTypesV2.ExecutionCall(
                address(token),
                0,
                abi.encodeWithSelector(bytes4(0x095ea7b3), address(router), uint256(100)),
                IntentTypesV2.Operation.Call
            );
            calls[1] = IntentTypesV2.ExecutionCall(
                address(router),
                0,
                abi.encodeCall(router.drain, (address(token), address(a), thief, uint256(100))),
                IntentTypesV2.Operation.Call
            );
            (bool ok,) = _execute(a, calls, p, 70 + candidate, agent);
            assertFalse(ok);
            assertEq(token.rawBalanceOf(address(a)), 100);
            assertEq(token.rawBalanceOf(thief), 0);
            assertEq(token.rawAllowance(address(a), address(router)), 0);
        }
    }

    function testUnusualDecimalsAreNotConsultedAndRebaseIsAnExternalStateChange() public {
        HostileERC20 token = new HostileERC20();
        token.configureDecimals(36);
        token.mint(address(0x1234), 100);
        assertEq(uint256(abi.decode(_static(address(token), abi.encodeWithSelector(bytes4(0x313ce567))), (uint8))), 36);
        token.rebase(address(0x1234), -10);
        assertEq(token.rawBalanceOf(address(0x1234)), 90);
        // Account does not normalize token units: a raw-unit transfer remains subject to signed raw-unit bounds.
        CresnexIntentLockAccountV2 a = _newAccount(false);
        token.mint(address(a), 100);
        IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 10, 10);
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(10)));
        (bool ok,) = _execute(a, calls, p, 80, agent);
        assertTrue(ok);
        assertEq(token.rawBalanceOf(recipient), 10);
    }

    function testTransferFromIgnoringAllowanceStillGetsCaughtByBalanceDelta() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 input = new HostileERC20();
            MockERC20 output = new MockERC20("Output", "OUT", 18);
            HostileTokenDrainRouter router = new HostileTokenDrainRouter();
            input.mint(address(a), 100);
            input.configureAllowanceBehavior(false, true, false);
            IntentTypesV2.Policy memory p =
                _swapPolicy(address(a), address(input), address(output), address(router), recipient, 0, 0);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(router), abi.encodeCall(router.drain, (address(input), address(a), thief, uint256(1))));
            (bool ok,) = _execute(a, calls, p, 75 + candidate, agent);
            assertFalse(ok);
            assertEq(input.rawBalanceOf(address(a)), 100);
            assertEq(input.rawBalanceOf(thief), 0);
        }
    }

    function testReflectionSideEffectUsesNetBalanceAndRecipientConstraints() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), 1_000);
            // 10% fee is reflected back to the account; recipient gets the net 90 units.
            token.configureTransfer(1_000, address(a), false, false);
            IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 100, 90);
            p.assets[0].maxSpend = 90;
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(100)));
            (bool ok,) = _execute(a, calls, p, 90 + candidate, agent);
            assertTrue(ok);
            assertEq(token.rawBalanceOf(address(a)), 910);
            assertEq(token.rawBalanceOf(recipient), 90);
        }
    }

    function testRebaseDuringSignedSwapCanAccumulateStrikesAndQuarantine() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 input = new HostileERC20();
            MockERC20 output = new MockERC20("Output", "OUT", 18);
            HostileTokenDrainRouter router = new HostileTokenDrainRouter();
            router.configureRebase(address(input), address(a), -10);
            input.mint(address(a), 100);
            IntentTypesV2.Policy memory p =
                _swapPolicy(address(a), address(input), address(output), address(router), recipient, 1, 0);
            IntentTypesV2.ExecutionCall[] memory calls = _one(
                address(router),
                abi.encodeCall(
                    router.exactInputSingle,
                    HostileTokenDrainRouter.ExactInputSingleParams(
                        address(input), address(output), 3000, recipient, block.timestamp + 1, 1, 0, 0
                    )
                )
            );
            for (uint256 attempt; attempt < 3; ++attempt) {
                uint256 nonce = 95 + candidate * 10 + attempt;
                vm.recordLogs();
                (bool ok, bytes32 evidence) = _execute(a, calls, p, nonce, agent);
                assertFalse(ok);
                assertNotEq(evidence, bytes32(0));
                assertEq(input.rawBalanceOf(address(a)), 100, "inner rebase must roll back");
                assertTrue(a.usedNonces(nonce));
                uint256 violations;
                Vm.Log[] memory logs = vm.getRecordedLogs();
                for (uint256 i; i < logs.length; ++i) {
                    if (
                        logs[i].emitter == address(a)
                            && logs[i].topics[0]
                                == keccak256("IntentViolation(bytes32,address,uint8,uint8,bytes32,uint256,bool)")
                    ) {
                        (
                            ICresnexIntentLockV2.ViolationCode code,,
                            bytes32 evidenceKey,
                            uint256 eventStrikes,
                            bool eventQuarantined
                        ) = abi.decode(
                            logs[i].data,
                            (ICresnexIntentLockV2.ViolationCode, IntentTypesV2.PolicyModule, bytes32, uint256, bool)
                        );
                        assertEq(uint256(code), uint256(ICresnexIntentLockV2.ViolationCode.MaxSpendExceeded));
                        assertNotEq(evidenceKey, bytes32(0));
                        assertEq(eventStrikes, attempt + 1);
                        assertEq(eventQuarantined, attempt == 2);
                        ++violations;
                    }
                }
                assertEq(violations, 1, "one durable violation event per completed outer call");
                (,, uint64 agentStrikes) = a.agents(agent);
                assertEq(agentStrikes, attempt + 1, "external-token outcome is attributed as a policy strike");
            }
            (, bool agentQuarantined, uint64 finalStrikes) = a.agents(agent);
            assertTrue(agentQuarantined);
            assertEq(finalStrikes, 3);
            IntentTypesV2.IntentManifest memory blocked = _manifest(a, calls, p, 200 + candidate, agent);
            bytes memory blockedSignature = _sign(a, blocked);
            vm.expectRevert(CresnexIntentLockAccountV2.AgentQuarantinedError.selector);
            vm.prank(agent);
            a.executeIntent(blocked, calls, p, blockedSignature);
            assertFalse(a.usedNonces(200 + candidate));
        }
    }

    function testTokenCallbackCannotReenterAccountV2AndScope() public {
        for (uint256 candidate; candidate < 2; ++candidate) {
            CresnexIntentLockAccountV2 a = _newAccount(candidate == 1);
            HostileERC20 token = new HostileERC20();
            token.mint(address(a), 100);
            vm.prank(owner);
            a.registerAgent(address(token));
            IntentTypesV2.Policy memory p = _transferPolicy(address(token), recipient, 10, 10);
            IntentTypesV2.ExecutionCall[] memory calls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), recipient, uint256(10)));
            IntentTypesV2.ExecutionCall[] memory nestedCalls =
                _one(address(token), abi.encodeWithSelector(bytes4(0xa9059cbb), thief, uint256(1)));
            IntentTypesV2.IntentManifest memory nested = _manifest(a, nestedCalls, p, 99 + candidate, address(token));
            bytes memory nestedSignature = _sign(a, nested);
            token.configureCallback(
                address(a), abi.encodeCall(a.executeIntent, (nested, nestedCalls, p, nestedSignature))
            );
            (bool ok,) = _execute(a, calls, p, 98 + candidate, agent);
            assertTrue(ok);
            assertTrue(token.callbackAttempted());
            assertFalse(token.callbackSucceeded());
            assertEq(token.rawBalanceOf(thief), 0);
        }
    }

    function _newAccount(bool scope) private returns (CresnexIntentLockAccountV2 a) {
        if (scope) {
            a = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV12(owner))));
        } else {
            a = new CresnexIntentLockAccountV2(owner);
        }
        vm.prank(owner);
        a.registerAgent(agent);
    }

    function _transferPolicy(address token, address to, uint256 maximum, uint256 minimum)
        private
        pure
        returns (IntentTypesV2.Policy memory p)
    {
        p.module = IntentTypesV2.PolicyModule.Transfer;
        p.assets = new IntentTypesV2.AssetConstraint[](1);
        p.assets[0] = IntentTypesV2.AssetConstraint(token, maximum, to, minimum, 0);
        p.moduleData = abi.encode(token, to, maximum, false, token, IERC20.transfer.selector);
    }

    function _swapPolicy(
        address account,
        address input,
        address output,
        address router,
        address to,
        uint256 maxSpend,
        uint256 minReceive
    ) private pure returns (IntentTypesV2.Policy memory p) {
        p.module = IntentTypesV2.PolicyModule.Swap;
        p.assets = new IntentTypesV2.AssetConstraint[](2);
        p.assets[0] = IntentTypesV2.AssetConstraint(input, maxSpend, account, 0, 0);
        p.assets[1] = IntentTypesV2.AssetConstraint(output, 0, to, minReceive, 0);
        p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
        p.allowances[0] = IntentTypesV2.AllowanceConstraint(input, router, 0);
        p.moduleData = abi.encode(router, input, output, to);
    }

    function _manifest(
        CresnexIntentLockAccountV2 a,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory p,
        uint256 nonce,
        address intentAgent
    ) private view returns (IntentTypesV2.IntentManifest memory m) {
        m = IntentTypesV2.IntentManifest(
            2,
            address(a),
            owner,
            intentAgent,
            block.chainid,
            a.hashCalls(calls),
            a.hashPolicy(p),
            nonce,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            calls.length > 1,
            1
        );
    }

    function _sign(CresnexIntentLockAccountV2 a, IntentTypesV2.IntentManifest memory m)
        private
        view
        returns (bytes memory signature)
    {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, a.hashIntent(m));
        signature = abi.encodePacked(r, s, v);
    }

    function _execute(
        CresnexIntentLockAccountV2 a,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory p,
        uint256 nonce,
        address intentAgent
    ) private returns (bool ok, bytes32 evidence) {
        IntentTypesV2.IntentManifest memory m = _manifest(a, calls, p, nonce, intentAgent);
        bytes memory signature = _sign(a, m);
        vm.prank(intentAgent);
        return a.executeIntent(m, calls, p, signature);
    }

    function _one(address target, bytes memory data) private pure returns (IntentTypesV2.ExecutionCall[] memory calls) {
        calls = new IntentTypesV2.ExecutionCall[](1);
        calls[0] = IntentTypesV2.ExecutionCall(target, 0, data, IntentTypesV2.Operation.Call);
    }

    function _static(address target, bytes memory data) private view returns (bytes memory result) {
        (bool ok, bytes memory returned) = target.staticcall(data);
        assertTrue(ok);
        return returned;
    }
}
