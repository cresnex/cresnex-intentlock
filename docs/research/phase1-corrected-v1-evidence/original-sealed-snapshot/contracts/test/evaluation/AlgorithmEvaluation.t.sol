// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV1} from "../../research/scope-v1/CresnexIntentLockAccountScopeV1.sol";
import {CresnexIntentLockAccountScopeV11} from "../../research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol";
import {CresnexIntentLockAccountScopeV12} from "../../research/scope-v1_2/CresnexIntentLockAccountScopeV12.sol";
import {SignatureOnlyAccount} from "../../src/baselines/SignatureOnlyAccount.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {MockDexRouter} from "../../src/mocks/MockDexRouter.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Vm} from "forge-std/Vm.sol";

contract EvaluationRevertingReceiver {
    receive() external payable {
        revert("ordinary target failure");
    }
}

/// @notice Controlled offline EVM research measurements. No transactions are broadcast.
contract AlgorithmEvaluationTest is CresnexIntentLockAccountV2Test {
    MockERC20 private filler;
    EvaluationRevertingReceiver private rejector;
    SignatureOnlyAccount private signatureOnly;

    struct Observation {
        bytes32 inputs;
        bytes32 decisions;
        bytes32 events;
        bytes32 state;
        uint256 gasUsed;
        int256 refund;
    }

    function _label(uint256 v) private pure returns (string memory) {
        if (v == 0) return "signature-only";
        if (v == 1) return "V2";
        if (v == 2) return "SCOPE-v1";
        if (v == 3) return "SCOPE-v1.1";
        return "SCOPE-v1.2-candidate";
    }

    function _name(uint256 s) private pure returns (string memory) {
        if (s == 0) return "token-transfer";
        if (s == 1) return "native-transfer";
        if (s == 2) return "erc20-approval";
        if (s == 3) return "swap-2-early";
        if (s == 4) return "swap-8-late";
        if (s == 5) return "swap-8-early";
        if (s == 6) return "ordered-batch";
        if (s == 7) return "invalid-signature";
        if (s == 8) return "nonce-replay";
        if (s == 9) return "overspend-rollback";
        if (s == 10) return "native-target-failure";
        if (s == 11) return "third-strike-quarantine";
        if (s == 12) return "post-quarantine-rejection";
        if (s == 13) return "wrong-recipient-rollback";
        if (s == 14) return "ordered-call-mutation";
        if (s == 15) return "policy-substitution";
        if (s == 16) return "wrong-chain";
        return "unsigned-recipient-mutation";
    }

    function _prepareArm(uint256 v) private {
        uint256 start = gasleft();
        if (v == 0) {
            signatureOnly = new SignatureOnlyAccount(owner);
            account = CresnexIntentLockAccountV2(payable(address(signatureOnly)));
        } else if (v == 1) {
            account = new CresnexIntentLockAccountV2(owner);
        } else if (v == 2) {
            account = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV1(owner))));
        } else if (v == 3) {
            account = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV11(owner))));
        } else {
            account = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV12(owner))));
        }
        uint256 createRegionGas = start - gasleft();
        emit log_string(string.concat("DEPLOY|", _label(v), "|", vm.toString(createRegionGas)));
        usdc = new MockERC20("Evaluation Input", "EIN", 6);
        weth = new MockERC20("Evaluation Output", "EOUT", 18);
        filler = new MockERC20("Evaluation Filler", "EFILL", 18);
        router = new MockDexRouter();
        rejector = new EvaluationRevertingReceiver();
        usdc.mint(address(account), 1_000_000e6);
        vm.deal(address(account), 2 ether);
        if (v != 0) {
            vm.prank(owner);
            account.registerAgent(agent);
        }
    }

    function _packet(uint256 scenario)
        private
        view
        returns (IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory p)
    {
        calls = _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 100e6)));
        p = _transferPolicy(address(usdc), recipient, 100e6);
        if (scenario == 1 || scenario == 10) {
            address target = scenario == 10 ? address(rejector) : recipient;
            calls = _one(target, 0.5 ether, "");
            p.module = IntentTypesV2.PolicyModule.Transfer;
            p.assets = new IntentTypesV2.AssetConstraint[](0);
            p.nativeConstraint = IntentTypesV2.NativeConstraint(0.5 ether, 1.5 ether);
            p.moduleData = abi.encode(address(0), target, 0.5 ether, true, target, bytes4(0));
        } else if (scenario == 2) {
            calls = _one(address(usdc), 0, abi.encodeCall(IERC20.approve, (address(router), 50e6)));
            p = _approvalPolicy(address(usdc), address(router), 50e6, false, 50e6);
        } else if (
            (scenario >= 3 && scenario <= 5) || scenario == 9 || scenario == 11 || scenario == 12 || scenario == 13
        ) {
            MockDexRouter.Behavior behavior = scenario == 9
                ? MockDexRouter.Behavior.ExcessiveInput
                : scenario == 13
                    ? MockDexRouter.Behavior.WrongRecipient
                    : scenario == 11 || scenario == 12
                        ? MockDexRouter.Behavior.InsufficientOutput
                        : MockDexRouter.Behavior.Valid;
            calls = _swapCalls(100e6, 2 ether, recipient, behavior, scenario == 9 ? 100e6 + 1 : 100e6);
            p = _swapPolicy(100e6, 2 ether, recipient);
            uint256 n = scenario == 3 ? 2 : 8;
            bool early = scenario == 3 || scenario == 5;
            p.assets = new IntentTypesV2.AssetConstraint[](n);
            for (uint256 i; i < n; ++i) {
                p.assets[i] = IntentTypesV2.AssetConstraint(address(filler), 0, recipient, 0, 0);
            }
            p.assets[early ? 0 : n - 2] = IntentTypesV2.AssetConstraint(address(usdc), 100e6, address(account), 0, 0);
            p.assets[early ? 1 : n - 1] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, 2 ether, 0);
        } else if (scenario == 6 || scenario == 14) {
            calls = new IntentTypesV2.ExecutionCall[](2);
            calls[0] = _call(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 60e6)));
            calls[1] = _call(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 40e6)));
            p = _batchPolicy(100e6, 100e6);
        }
    }

    function _payload(
        uint256 v,
        uint256 s,
        uint256 nonce,
        IntentTypesV2.ExecutionCall[] memory calls,
        IntentTypesV2.Policy memory p
    ) private view returns (bytes memory) {
        if (v == 0) {
            bytes32 digest = signatureOnly.authorizationHash(agent, nonce, uint48(block.timestamp + 3600));
            (uint8 vv, bytes32 r, bytes32 ss) = vm.sign(s == 7 ? OWNER_KEY + 1 : OWNER_KEY, digest);
            return abi.encodeCall(
                signatureOnly.execute,
                (
                    calls[0].target,
                    calls[0].value,
                    calls[0].data,
                    nonce,
                    uint48(block.timestamp + 3600),
                    abi.encodePacked(r, ss, vv)
                )
            );
        }
        IntentTypesV2.IntentManifest memory m = _manifest(calls, p, nonce);
        if (s == 16) m.chainId++;
        bytes memory signature;
        if (s == 7) {
            (uint8 vv, bytes32 r, bytes32 ss) = vm.sign(OWNER_KEY + 1, account.hashIntent(m));
            signature = abi.encodePacked(r, ss, vv);
        } else {
            signature = _sign(m);
        }
        if (s == 14) (calls[0], calls[1]) = (calls[1], calls[0]);
        if (s == 15) p.assets[0].minReceive++;
        if (s == 17) calls[0].data = abi.encodeCall(IERC20.transfer, (thief, 100e6));
        return abi.encodeCall(account.executeIntent, (m, calls, p, signature));
    }

    function _cool(uint256 v) private {
        vm.cool(address(account));
        if (v != 0) vm.cool(address(account.phase4Validator()));
        vm.cool(address(usdc));
        vm.cool(address(weth));
        vm.cool(address(filler));
        vm.cool(address(router));
        vm.cool(address(rejector));
        vm.cool(recipient);
        vm.cool(thief);
    }

    function _state(bytes32 evidence) private view returns (bytes32 h) {
        for (uint256 i; i < 32; ++i) {
            h = keccak256(abi.encode(h, vm.load(address(account), bytes32(i))));
        }
        for (uint256 i = 1; i <= 4; ++i) {
            h = keccak256(abi.encode(h, account.usedNonces(i)));
        }
        (bool registered, bool q, uint64 strikes) = account.agents(agent);
        h = keccak256(
            abi.encode(
                h, registered, q, strikes, address(account).balance, recipient.balance, address(rejector).balance
            )
        );
        address[5] memory holders = [address(account), recipient, thief, address(router), address(rejector)];
        MockERC20[3] memory tokens = [usdc, weth, filler];
        for (uint256 t; t < 3; ++t) {
            h = keccak256(abi.encode(h, tokens[t].totalSupply()));
            for (uint256 i; i < 5; ++i) {
                h = keccak256(
                    abi.encode(h, tokens[t].balanceOf(holders[i]), tokens[t].allowance(holders[i], address(router)))
                );
            }
        }
        (bool ok, bytes memory record) =
            address(account).staticcall(abi.encodeWithSignature("violations(bytes32)", evidence));
        assertTrue(ok);
        h = keccak256(abi.encode(h, record));
    }

    function runArm(uint256 v, uint256 s) external returns (Observation memory o) {
        _prepareArm(v);
        (IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory p) = _packet(s);
        uint256 nonce = s == 11 ? 3 : s == 12 ? 4 : 1;
        uint256 prep = s == 8 ? 1 : s == 11 ? 2 : s == 12 ? 3 : 0;
        for (uint256 i; i < prep; ++i) {
            bytes memory setupPayload = _payload(v, 0, s == 8 ? 1 : i + 1, calls, p);
            vm.prank(agent);
            (bool ok, bytes memory result) = address(account).call(setupPayload);
            assertTrue(ok);
            if (v != 0) {
                (bool success,) = abi.decode(result, (bool, bytes32));
                assertEq(success, s == 8);
            }
        }
        bytes memory payload = _payload(v, s, nonce, calls, p);
        // Baseline A intentionally does not bind calldata. Mutate after signing.
        if (v == 0 && s == 17) {
            bytes32 digest = signatureOnly.authorizationHash(agent, nonce, uint48(block.timestamp + 3600));
            (uint8 vv, bytes32 r, bytes32 ss) = vm.sign(OWNER_KEY, digest);
            payload = abi.encodeCall(
                signatureOnly.execute,
                (
                    address(usdc),
                    0,
                    abi.encodeCall(IERC20.transfer, (thief, 100e6)),
                    nonce,
                    uint48(block.timestamp + 3600),
                    abi.encodePacked(r, ss, vv)
                )
            );
        }
        o.inputs = keccak256(payload);
        vm.recordLogs();
        _cool(v);
        vm.prank(agent);
        (bool outer, bytes memory result) = address(account).call{gas: 5_000_000}(payload);
        Vm.Gas memory measured = vm.lastCallGas();
        assertEq(measured.gasLimit, 5_000_000);
        o.gasUsed = measured.gasTotalUsed;
        o.refund = measured.gasRefunded;
        o.decisions = keccak256(abi.encode(outer, result));
        o.events = keccak256(abi.encode(vm.getRecordedLogs()));
        bool success = outer;
        bytes32 evidence;
        if (v != 0 && outer) (success, evidence) = abi.decode(result, (bool, bytes32));
        uint64 strikes;
        bool q;
        if (v != 0) {
            (bool registered, bool quarantined, uint64 count) = account.agents(agent);
            assertTrue(registered);
            strikes = count;
            q = quarantined;
            o.state = _state(evidence);
            if (s == 9 || s == 13 || s == 11) {
                assertTrue(outer);
                assertFalse(success);
                assertEq(strikes, s == 11 ? 3 : 1);
                assertEq(q, s == 11);
                assertEq(usdc.balanceOf(address(account)), 1_000_000e6);
                assertEq(usdc.balanceOf(address(router)), 0);
                assertEq(weth.totalSupply(), 0);
                assertEq(usdc.allowance(address(account), address(router)), 0);
                assertTrue(account.usedNonces(nonce));
            } else if (s == 10) {
                assertTrue(outer);
                assertFalse(success);
                assertEq(strikes, 0);
                assertFalse(q);
                assertTrue(account.usedNonces(nonce));
                assertEq(address(account).balance, 2 ether);
            } else if (s == 7 || s == 8 || s == 12 || s >= 14) {
                assertFalse(outer);
                if (s != 8) assertFalse(account.usedNonces(nonce));
                assertEq(strikes, s == 12 ? 3 : 0);
                assertEq(q, s == 12);
            } else {
                assertTrue(outer);
                assertTrue(success);
                assertTrue(account.usedNonces(nonce));
                assertEq(strikes, 0);
                assertFalse(q);
            }
        } else {
            if (s == 7 || s == 8 || s == 10) assertFalse(outer);
            else assertTrue(outer);
            if (s == 10) assertFalse(signatureOnly.usedNonces(nonce));
            if (s == 17) assertEq(usdc.balanceOf(thief), 100e6);
        }
        emit log_string(string.concat(
                "ROW|",
                _label(v),
                "|",
                _name(s),
                "|",
                vm.toString(o.gasUsed),
                "|",
                vm.toString(o.refund),
                "|",
                vm.toString(outer),
                "|",
                vm.toString(success),
                "|",
                vm.toString(uint256(strikes)),
                "|",
                vm.toString(q)
            ));
    }

    function testAlgorithmMatrix() public {
        for (uint256 s; s < 18; ++s) {
            uint256 snapshot = vm.snapshotState();
            Observation memory control;
            for (uint256 v; v < 5; ++v) {
                if (v > 0) assertTrue(vm.revertToState(snapshot));
                if (v == 0 && !((s <= 2) || s == 7 || s == 8 || s == 10 || s == 17)) {
                    emit log_string(string.concat(
                            "NA|signature-only|", _name(s), "|interface-or-guarantee-not-comparable"
                        ));
                    continue;
                }
                Observation memory o = this.runArm(v, s);
                if (v == 1) {
                    control = o;
                } else if (v >= 2) {
                    assertEq(o.inputs, control.inputs, "identical signed calldata required");
                    assertEq(o.decisions, control.decisions, "decision or evidence mismatch");
                    assertEq(o.events, control.events, "event mismatch");
                    assertEq(o.state, control.state, "protected state mismatch");
                    assertEq(o.refund, control.refund, "refund mismatch");
                }
            }
            assertTrue(vm.revertToState(snapshot));
        }
    }
}
