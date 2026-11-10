// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {Test} from "forge-std/Test.sol";
import {ScopeV1PolicyValidator as PriorScopeValidator} from "../../research/scope-v1/ScopeV1PolicyValidator.sol";
import {Vm} from "forge-std/Vm.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV12} from "../../research/scope-v1_2/CresnexIntentLockAccountScopeV12.sol";
import {ScopeV12PolicyValidator} from "../../research/scope-v1_2/ScopeV12PolicyValidator.sol";
import {Phase4PolicyValidator} from "../../src/policies/Phase4PolicyValidator.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {MockDexRouter} from "../../src/mocks/MockDexRouter.sol";
import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";
import {ScopeInstrumentationValidationTest} from "./ScopeInstrumentationValidation.t.sol";

/// @notice Existing V2 security assertions, including quarantine, run on the actual SCOPE account.
contract ScopeV12InheritedSecurityTest is ScopeInstrumentationValidationTest {
    function setUp() public override {
        super.setUp();
        account = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV12(owner))));
        usdc.mint(address(account), 1_000_000e6);
        vm.prank(owner);
        account.registerAgent(agent);
    }
}

/// @notice Same-address, same-input differential tests; no RPC or live deployment.
contract ScopeV12DifferentialTest is CresnexIntentLockAccountV2Test {
    MockERC20 private filler;

    struct Observation {
        address deployedAccount;
        bytes32 inputHash;
        bytes32 preStateHash;
        bytes32 accountCodeHash;
        bytes32 validatorCodeHash;
        bytes32 decisionHash;
        bytes32 logsHash;
        bytes32 stateHash;
        uint256 callGas;
        int256 refund;
        bool outerSuccess;
        bool executionSuccess;
    }

    function _prepare(bool scope) private {
        account = scope
            ? CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV12(owner))))
            : new CresnexIntentLockAccountV2(owner);
        usdc = new MockERC20("Mock USDC", "mUSDC", 6);
        weth = new MockERC20("Mock WETH", "mWETH", 18);
        filler = new MockERC20("Scope filler", "FILL", 18);
        router = new MockDexRouter();
        usdc.mint(address(account), 1_000_000e6);
        vm.prank(owner);
        account.registerAgent(agent);
    }

    function _policy(uint256 n, bool early) private view returns (IntentTypesV2.Policy memory p) {
        p = _swapPolicy(100e6, 2 ether, recipient);
        p.assets = new IntentTypesV2.AssetConstraint[](n);
        for (uint256 i; i < n; ++i) {
            p.assets[i] = IntentTypesV2.AssetConstraint(address(filler), 0, recipient, 0, 0);
        }
        p.assets[early ? 0 : n - 2] = IntentTypesV2.AssetConstraint(address(usdc), 100e6, address(account), 0, 0);
        p.assets[early ? 1 : n - 1] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, 2 ether, 0);
    }

    function _invoke(bytes memory payload, address actor)
        private
        returns (bool outer, bytes memory returned, uint256 gasUsed, int256 refund)
    {
        address validator = address(account.phase4Validator());
        // cool resets both account and storage-slot warmth. Both arms forward exactly 5M gas.
        vm.cool(address(account));
        vm.cool(validator);
        vm.cool(address(usdc));
        vm.cool(address(weth));
        vm.cool(address(filler));
        vm.cool(address(router));
        vm.prank(actor);
        (outer, returned) = address(account).call{gas: 5_000_000}(payload);
        Vm.Gas memory measured = vm.lastCallGas();
        assertEq(measured.gasLimit, 5_000_000, "different forwarded gas");
        gasUsed = measured.gasTotalUsed;
        refund = measured.gasRefunded;
    }

    function _state(bytes32[] memory evidence) private view returns (bytes32 h) {
        h = keccak256(
            abi.encode(account.owner(), account.pendingOwner(), account.paused(), account.quarantineThreshold())
        );
        for (uint256 i; i < 32; ++i) {
            h = keccak256(abi.encode(h, vm.load(address(account), bytes32(i))));
        }
        (bool registered, bool quarantined, uint64 strikes) = account.agents(agent);
        h = keccak256(abi.encode(h, registered, quarantined, strikes, address(account).balance));
        for (uint256 i; i < 8; ++i) {
            h = keccak256(abi.encode(h, account.usedNonces(i)));
        }
        for (uint256 i; i < evidence.length; ++i) {
            (bool ok, bytes memory record) =
                address(account).staticcall(abi.encodeWithSignature("violations(bytes32)", evidence[i]));
            assertTrue(ok);
            h = keccak256(abi.encode(h, evidence[i], record));
        }
        address[4] memory actors = [address(account), recipient, thief, address(router)];
        MockERC20[3] memory tokens = [usdc, weth, filler];
        for (uint256 t; t < tokens.length; ++t) {
            h = keccak256(abi.encode(h, tokens[t].totalSupply()));
            for (uint256 i; i < actors.length; ++i) {
                h = keccak256(
                    abi.encode(h, tokens[t].balanceOf(actors[i]), tokens[t].allowance(actors[i], address(router)))
                );
            }
        }
    }

    function _observe(uint256 scenario, uint256 n, bool early) private returns (Observation memory o) {
        IntentTypesV2.Policy memory p = _policy(n, early);
        MockDexRouter.Behavior behavior = MockDexRouter.Behavior.Valid;
        uint256 approval = 100e6;
        if (scenario == 2) {
            behavior = MockDexRouter.Behavior.ExcessiveInput;
            approval++;
        }
        if (scenario == 3) behavior = MockDexRouter.Behavior.WrongRecipient;
        if (scenario == 5 || scenario == 7) behavior = MockDexRouter.Behavior.InsufficientOutput;
        if (scenario == 6) behavior = MockDexRouter.Behavior.RevertAfterInput;
        if (scenario == 12) approval *= 2;
        if (scenario == 13) p.assets[early ? 1 : n - 1].recipient = thief;
        if (scenario == 14) p.assets[early ? 0 : n - 2].token = address(filler);
        IntentTypesV2.ExecutionCall[] memory calls = _swapCalls(100e6, 2 ether, recipient, behavior, approval);
        if (scenario == 15) {
            p = _transferPolicy(address(usdc), recipient, 100e6);
            calls = _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 100e6)));
        }
        uint256 steps = scenario == 7 ? 4 : scenario == 4 || scenario == 10 ? 2 : 1;
        bytes32[] memory evidence = new bytes32[](steps);
        o.preStateHash = _state(new bytes32[](0));
        o.accountCodeHash = address(account).codehash;
        o.validatorCodeHash = address(account.phase4Validator()).codehash;
        vm.recordLogs();
        o.deployedAccount = address(account);
        for (uint256 i; i < steps; ++i) {
            if (scenario == 7 && i == 3) {
                calls = _swapCalls(100e6, 2 ether, recipient, MockDexRouter.Behavior.Valid, 100e6);
            }
            // A differently signed policy must not reuse an earlier true membership result.
            if (scenario == 10 && i == 1) p.assets[early ? 1 : n - 1].recipient = thief;
            uint256 nonce = scenario == 4 ? 1 : i + 1;
            IntentTypesV2.IntentManifest memory m = _manifest(calls, p, nonce);
            if (scenario == 1) m.chainId++;
            bytes memory signature = _sign(m);
            if (scenario == 16) {
                (uint8 v, bytes32 r, bytes32 ss) = vm.sign(OWNER_KEY + 1, account.hashIntent(m));
                signature = abi.encodePacked(r, ss, v);
            }
            if (scenario == 8) p.assets[early ? 1 : n - 1].minReceive++;
            if (scenario == 9) (calls[0], calls[1]) = (calls[1], calls[0]);
            bytes memory payload = abi.encodeCall(account.executeIntent, (m, calls, p, signature));
            o.inputHash = keccak256(abi.encode(o.inputHash, payload));
            bytes memory returned;
            (o.outerSuccess, returned, o.callGas, o.refund) = _invoke(payload, scenario == 11 ? thief : agent);
            o.decisionHash = keccak256(abi.encode(o.decisionHash, o.outerSuccess, returned));
            o.executionSuccess = false;
            if (o.outerSuccess) (o.executionSuccess, evidence[i]) = abi.decode(returned, (bool, bytes32));
            if (o.outerSuccess && !o.executionSuccess && scenario != 6) {
                (bool stored, bytes memory record) =
                    address(account).staticcall(abi.encodeWithSignature("violations(bytes32)", evidence[i]));
                assertTrue(stored);
                ICresnexIntentLockV2.ViolationRecord memory violation =
                    abi.decode(record, (ICresnexIntentLockV2.ViolationRecord));
                assertEq(violation.agent, agent);
                assertEq(violation.intentDigest, account.hashIntent(m));
                assertNotEq(violation.evidenceHash, bytes32(0));
                assertEq(violation.strikeCount, scenario == 7 ? i + 1 : 1);
                assertEq(violation.quarantined, scenario == 7 && i == 2);
            }
            if (scenario == 7 && i < 3) {
                (bool registered, bool quarantined, uint64 strikes) = account.agents(agent);
                assertTrue(registered);
                assertEq(strikes, i + 1);
                assertEq(quarantined, i == 2);
                assertTrue(account.usedNonces(nonce));
                assertNotEq(evidence[i], bytes32(0));
                assertEq(usdc.balanceOf(address(account)), 1_000_000e6);
                assertEq(weth.balanceOf(recipient), 0);
            }
        }
        o.logsHash = keccak256(abi.encode(vm.getRecordedLogs()));
        o.stateHash = _state(evidence);
        if (scenario == 0 || scenario == 15) {
            assertTrue(o.outerSuccess);
            assertTrue(o.executionSuccess);
            assertTrue(account.usedNonces(1));
            assertEq(usdc.balanceOf(address(account)), 1_000_000e6 - 100e6);
            assertEq(usdc.allowance(address(account), address(router)), 0);
            if (scenario == 0) assertEq(weth.balanceOf(recipient), 2 ether);
            else assertEq(usdc.balanceOf(recipient), 100e6);
        } else if (scenario == 2 || scenario == 3 || scenario == 5 || scenario == 7 || scenario == 12) {
            assertEq(usdc.balanceOf(address(account)), 1_000_000e6);
            assertEq(usdc.balanceOf(address(router)), 0);
            assertEq(weth.totalSupply(), 0);
            assertEq(usdc.allowance(address(account), address(router)), 0);
            assertTrue(account.usedNonces(1));
            if (scenario != 7) {
                assertTrue(o.outerSuccess);
                assertFalse(o.executionSuccess);
                (,, uint64 strikes) = account.agents(agent);
                assertEq(strikes, 1);
            } else {
                assertFalse(o.outerSuccess);
                assertFalse(account.usedNonces(4));
            }
        } else if (scenario == 6) {
            assertTrue(o.outerSuccess);
            assertFalse(o.executionSuccess);
            assertTrue(account.usedNonces(1));
            (,, uint64 strikes) = account.agents(agent);
            assertEq(strikes, 0);
            assertEq(usdc.balanceOf(address(account)), 1_000_000e6);
            assertEq(weth.totalSupply(), 0);
        } else {
            assertFalse(o.outerSuccess);
            if (scenario == 4 || scenario == 10) assertTrue(account.usedNonces(1));
            else assertFalse(account.usedNonces(1));
            if (scenario == 10) assertFalse(account.usedNonces(2));
        }
    }

    function _pair(string memory label, uint256 scenario, uint256 n, bool early) private {
        _paired(label, scenario, n, early, false);
    }

    function _paired(string memory label, uint256 scenario, uint256 n, bool early, bool scopeFirst) private {
        uint256 snapshot = vm.snapshotState();
        _prepare(scopeFirst);
        Observation memory first = _observe(scenario, n, early);
        assertTrue(vm.revertToState(snapshot));
        _prepare(!scopeFirst);
        Observation memory second = _observe(scenario, n, early);
        Observation memory original = scopeFirst ? second : first;
        Observation memory scope = scopeFirst ? first : second;
        assertEq(scope.deployedAccount, original.deployedAccount, "different address/domain");
        assertEq(scope.preStateHash, original.preStateHash, "initial protected state differs");
        assertNotEq(scope.accountCodeHash, original.accountCodeHash);
        assertNotEq(scope.validatorCodeHash, original.validatorCodeHash);
        assertEq(scope.inputHash, original.inputHash, "different signed inputs");
        assertEq(scope.decisionHash, original.decisionHash, "security decision/revert/evidence differs");
        assertEq(scope.logsHash, original.logsHash, "events differ");
        assertEq(scope.stateHash, original.stateHash, "protected state/storage differs");
        assertEq(scope.refund, original.refund, "refund differs");
        emit log_string(label);
        emit log_named_bytes32("signed-input-sequence hash", original.inputHash);
        emit log_named_bytes32("protected pre-state hash", original.preStateHash);
        emit log_named_bytes32("protected post-state hash", original.stateHash);
        emit log_named_bytes32("V2 runtime code hash", original.accountCodeHash);
        emit log_named_bytes32("SCOPE runtime code hash", scope.accountCodeHash);
        emit log_named_bytes32("V2 validator code hash", original.validatorCodeHash);
        emit log_named_bytes32("SCOPE validator code hash", scope.validatorCodeHash);
        emit log_named_uint("V2 account-call gas (not receipt gas)", original.callGas);
        emit log_named_uint("SCOPE account-call gas (not receipt gas)", scope.callGas);
        emit log_named_int("V2 minus SCOPE gas", int256(original.callGas) - int256(scope.callGas));
        emit log_named_int("Foundry last-call refund", original.refund);
    }

    function testScopeGasSwap2Fallback() public {
        _pair("swap-2-early-fallback", 0, 2, true);
    }

    function testScopeGasSwap4Late() public {
        _pair("swap-4-late", 0, 4, false);
    }

    function testScopeGasSwap8Late() public {
        _pair("swap-8-late", 0, 8, false);
    }

    function testScopeGasSwap4Early() public {
        _pair("swap-4-early", 0, 4, true);
    }

    function testScopeGasSwap8Early() public {
        _pair("swap-8-early", 0, 8, true);
    }

    function testScopeGasTransferFallback() public {
        _pair("transfer-fallback", 15, 2, true);
    }

    function testScopeInvalidAuthentication() public {
        _pair("wrong-chain", 1, 8, false);
    }

    function testScopeOverspendRollbackEvidence() public {
        _pair("overspend-rollback", 2, 8, false);
    }

    function testScopeWrongRecipientRollbackEvidence() public {
        _pair("wrong-recipient-rollback", 3, 8, false);
    }

    function testScopeReplay() public {
        _pair("nonce-replay", 4, 8, false);
    }

    function testScopePostconditionCannotReuseShapeDecision() public {
        _pair("postcondition-rollback", 5, 8, false);
    }

    function testScopeTargetFailure() public {
        _pair("ordinary-target-failure", 6, 8, false);
    }

    function testScopeQuarantineRetainsEvidenceAndDenies() public {
        _pair("quarantine-threshold-and-denial", 7, 8, false);
    }

    function testScopePolicySubstitutionRejected() public {
        _pair("policy-substitution", 8, 8, false);
    }

    function testScopeOrderedCallsRemainBound() public {
        _pair("ordered-call-substitution", 9, 8, false);
    }

    function testScopeNoReuseAcrossTransactionsOrPolicies() public {
        _pair("cross-transaction-policy-change", 10, 8, false);
    }

    function testScopeWrongOwnerSignature() public {
        _pair("invalid-owner-signature", 16, 8, false);
    }

    function testScopeGasSwap8LateReversedOrder() public {
        _paired("swap-8-late-reverse-order", 0, 8, false, true);
    }

    function testScopeUnauthorizedAgent() public {
        _pair("unauthorized-agent", 11, 8, false);
    }

    function testScopeAllowancePostconditionPreserved() public {
        _pair("residual-allowance", 12, 8, false);
    }

    function testScopeOutputTokenWithWrongRecipientCannotBeReused() public {
        _pair("shape-missing-output-recipient", 13, 8, false);
    }

    function testScopeMissingInputCannotReuseOutputMembership() public {
        _pair("shape-missing-input", 14, 8, false);
    }
}

contract ScopeV12PureShapeDifferentialTest is CresnexIntentLockAccountV2Test {
    Phase4PolicyValidator private original;
    ScopeV12PolicyValidator private scope;

    function setUp() public override {
        super.setUp();
        original = new Phase4PolicyValidator();
        scope = new ScopeV12PolicyValidator();
    }

    function testFuzzSwapShapeEquivalence(bytes32 seed, uint8 count, uint8 inPosition, uint8 outPosition) public view {
        uint256 n = uint256(count) % 9;
        IntentTypesV2.Policy memory p = _swapPolicy(100, 0, recipient);
        p.assets = new IntentTypesV2.AssetConstraint[](n);
        for (uint256 i; i < n; ++i) {
            uint256 bits = uint256(keccak256(abi.encode(seed, i)));
            p.assets[i] = IntentTypesV2.AssetConstraint(
                address(uint160(1 + bits % 3)), bits, address(uint160(1 + (bits >> 8) % 3)), bits >> 16, bits >> 32
            );
        }
        p.moduleData = abi.encode(
            address(router),
            address(uint160(1 + inPosition % 3)),
            address(uint160(1 + outPosition % 3)),
            address(uint160(1 + uint256(seed) % 3))
        );
        bytes memory data = abi.encodeCall(original.validateShape, (p, address(account)));
        (bool a, bytes memory ar) = address(original).staticcall(data);
        (bool b, bytes memory br) = address(scope).staticcall(data);
        assertEq(a, b);
        assertEq(ar, br);
    }

    function testMalformedShapeFallbackEquivalence() public view {
        for (uint256 n; n <= 8; ++n) {
            IntentTypesV2.Policy memory p = _swapPolicy(100, 0, recipient);
            p.assets = new IntentTypesV2.AssetConstraint[](n);
            bytes memory data = abi.encodeCall(original.validateShape, (p, address(account)));
            (bool a, bytes memory ar) = address(original).staticcall(data);
            (bool b, bytes memory br) = address(scope).staticcall(data);
            assertEq(a, b);
            assertEq(ar, br);
        }
    }

    function testEverySwapMembershipPositionAndUintBoundaries() public view {
        for (uint256 n = 4; n <= 8; ++n) {
            for (uint256 inputIndex; inputIndex < n; ++inputIndex) {
                for (uint256 outputIndex; outputIndex < n; ++outputIndex) {
                    IntentTypesV2.Policy memory p = _swapPolicy(100, 0, recipient);
                    p.assets = new IntentTypesV2.AssetConstraint[](n);
                    for (uint256 j; j < n; ++j) {
                        p.assets[j] = IntentTypesV2.AssetConstraint(address(0x1234), 0, thief, 0, 0);
                    }
                    p.assets[inputIndex] = IntentTypesV2.AssetConstraint(address(usdc), 100, address(account), 0, 0);
                    p.assets[outputIndex] = IntentTypesV2.AssetConstraint(
                        address(weth), type(uint256).max, recipient, type(uint256).max, 0
                    );
                    bytes memory data = abi.encodeCall(original.validateShape, (p, address(account)));
                    (bool a, bytes memory ar) = address(original).staticcall(data);
                    (bool b, bytes memory br) = address(scope).staticcall(data);
                    assertEq(a, inputIndex != outputIndex);
                    assertEq(a, b);
                    assertEq(ar, br);
                }
            }
        }
    }

    function testEarlyMatchesCannotSkipLaterInvalidAssetShape() public view {
        IntentTypesV2.Policy memory p = _swapPolicy(100, 0, recipient);
        IntentTypesV2.AssetConstraint[] memory assets = new IntentTypesV2.AssetConstraint[](8);
        assets[0] = p.assets[0];
        assets[1] = p.assets[1];
        for (uint256 i = 2; i < 8; ++i) {
            assets[i] = p.assets[0];
        }
        assets[7].token = address(0);
        p.assets = assets;
        bytes memory data = abi.encodeCall(original.validateShape, (p, address(account)));
        (bool a, bytes memory ar) = address(original).staticcall(data);
        (bool b, bytes memory br) = address(scope).staticcall(data);
        assertFalse(a);
        assertEq(a, b);
        assertEq(ar, br);
    }

    function _rawPolicy() private view returns (IntentTypesV2.Policy memory p) {
        p = _swapPolicy(100, 0, recipient);
        IntentTypesV2.AssetConstraint memory input = p.assets[0];
        IntentTypesV2.AssetConstraint memory output = p.assets[1];
        p.assets = new IntentTypesV2.AssetConstraint[](8);
        for (uint256 i; i < 7; ++i) {
            p.assets[i] = input;
        }
        p.assets[7] = output;
    }

    function _word(bytes memory data, uint256 offset) private pure returns (uint256 value) {
        assembly ("memory-safe") { value := mload(add(add(data, 32), offset)) }
    }

    function _compareRaw(bytes memory data) private view {
        (bool a, bytes memory ar) = address(original).staticcall{gas: 5_000_000}(data);
        (bool b, bytes memory br) = address(scope).staticcall{gas: 5_000_000}(data);
        assertEq(a, b);
        assertEq(ar, br);
    }

    function testFuzzRawAssetWordEquivalence(uint8 element, uint8 field, uint256 replacement) public view {
        bytes memory data = abi.encodeCall(original.validateShape, (_rawPolicy(), address(account)));
        uint256 policyStart = 4 + _word(data, 4);
        uint256 arrayStart = policyStart + _word(data, policyStart + 32) + 32;
        uint256 offset = arrayStart + (uint256(element) % 8) * 160 + (uint256(field) % 5) * 32;
        assembly ("memory-safe") { mstore(add(add(data, 32), offset), replacement) }
        _compareRaw(data);
    }

    function testRawDirtyAddressesAndTruncatedEncodingEquivalent() public view {
        for (uint256 i; i < 8; ++i) {
            for (uint256 field; field < 2; ++field) {
                bytes memory data = abi.encodeCall(original.validateShape, (_rawPolicy(), address(account)));
                uint256 policyStart = 4 + _word(data, 4);
                uint256 arrayStart = policyStart + _word(data, policyStart + 32) + 32;
                uint256 offset = arrayStart + i * 160 + field * 64;
                uint256 dirty = _word(data, offset) | (uint256(1) << 200);
                assembly ("memory-safe") { mstore(add(add(data, 32), offset), dirty) }
                _compareRaw(data);
            }
        }
        bytes memory complete = abi.encodeCall(original.validateShape, (_rawPolicy(), address(account)));
        for (uint256 cut; cut < complete.length; cut += 31) {
            bytes memory data = new bytes(cut);
            for (uint256 j; j < cut; ++j) {
                data[j] = complete[j];
            }
            _compareRaw(data);
        }
    }

    function testPublicValidatorOversizedArrayFallbackEquivalent() public view {
        IntentTypesV2.Policy memory p = _rawPolicy();
        IntentTypesV2.AssetConstraint memory input = p.assets[0];
        IntentTypesV2.AssetConstraint memory output = p.assets[7];
        p.assets = new IntentTypesV2.AssetConstraint[](9);
        for (uint256 i; i < 8; ++i) {
            p.assets[i] = input;
        }
        p.assets[8] = output;
        _compareRaw(abi.encodeCall(original.validateShape, (p, address(account))));
    }
}

/// @notice Opcode histograms and actual frame gas for the two original regressions. Not primary PEC.
contract ScopeV12OpcodeTraceTest is Test {
    function _trace(string memory label, address target, bytes memory data) private {
        vm.cool(target);
        vm.startDebugTraceRecording();
        (bool ok, bytes memory result) = target.staticcall{gas: 5_000_000}(data);
        Vm.Gas memory gas = vm.lastCallGas();
        Vm.DebugStep[] memory steps = vm.stopAndReturnDebugTraceRecording();
        uint256[256] memory counts;
        for (uint256 i; i < steps.length; ++i) {
            if (steps[i].contractAddr == target) {
                assertFalse(steps[i].isOutOfGas);
                counts[steps[i].opcode]++;
            }
        }
        emit log_string(label);
        emit log_named_uint("validateShape frame gas", gas.gasTotalUsed);
        emit log_named_uint("success", ok ? 1 : 0);
        emit log_named_bytes("return-data", result);
        emit log_named_bytes32("runtime-hash", target.codehash);
        emit log_named_bytes("opcode-counts-0-255", abi.encode(counts));
    }

    function testOpcodeTraceOriginalRegressions() public {
        // Opcode capture is opt-in; ordinary test runs need no tracing inspector.
        if (!vm.envOr("SCOPE_V12_OPCODE_TRACE", false)) {
            vm.skip(true);
            return;
        }
        Phase4PolicyValidator original = new Phase4PolicyValidator();
        PriorScopeValidator v1 = new PriorScopeValidator();
        ScopeV12PolicyValidator v11 = new ScopeV12PolicyValidator();
        for (uint256 trial; trial < 2; ++trial) {
            uint256 n = trial == 0 ? 2 : 8;
            IntentTypesV2.Policy memory p;
            p.module = IntentTypesV2.PolicyModule.Swap;
            p.assets = new IntentTypesV2.AssetConstraint[](n);
            for (uint256 i; i < n; ++i) {
                p.assets[i] = IntentTypesV2.AssetConstraint(address(3), 0, address(0xCAFE), 0, 0);
            }
            p.assets[n - 2] =
                IntentTypesV2.AssetConstraint(trial == 0 ? address(1) : address(3), 100e6, address(0xABCD), 0, 0);
            p.assets[n - 1] = IntentTypesV2.AssetConstraint(address(2), 0, address(0xCAFE), 2 ether, 0);
            p.allowances = new IntentTypesV2.AllowanceConstraint[](1);
            p.allowances[0] = IntentTypesV2.AllowanceConstraint(address(1), address(4), 0);
            p.moduleData = abi.encode(address(4), address(1), address(2), address(0xCAFE));
            bytes memory data = abi.encodeCall(original.validateShape, (p, address(0xABCD)));
            _trace(trial == 0 ? "short/V2" : "missing-input/V2", address(original), data);
            _trace(trial == 0 ? "short/V1" : "missing-input/V1", address(v1), data);
            _trace(trial == 0 ? "short/V1.1" : "missing-input/V1.1", address(v11), data);
        }
    }
}
