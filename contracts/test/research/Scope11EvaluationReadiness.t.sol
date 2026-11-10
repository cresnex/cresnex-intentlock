// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV11} from "../../research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol";
import {Phase4PolicyValidator} from "../../src/policies/Phase4PolicyValidator.sol";
import {ScopeV11PolicyValidator} from "../../research/scope-v1_1/ScopeV11PolicyValidator.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {MockDexRouter} from "../../src/mocks/MockDexRouter.sol";

contract Scope11ReadinessABI is CresnexIntentLockAccountV2Test {
    Phase4PolicyValidator private original;
    ScopeV11PolicyValidator private candidate;

    function setUp() public override {
        super.setUp();
        original = new Phase4PolicyValidator();
        candidate = new ScopeV11PolicyValidator();
    }

    function _word(bytes memory b, uint256 offset) private pure returns (uint256 v) {
        assembly ("memory-safe") { v := mload(add(add(b, 32), offset)) }
    }

    function _set(bytes memory b, uint256 offset, uint256 v) private pure {
        assembly ("memory-safe") { mstore(add(add(b, 32), offset), v) }
    }

    function _check(bytes memory b) private view {
        (bool a, bytes memory x) = address(original).staticcall{gas: 5_000_000}(b);
        (bool c, bytes memory y) = address(candidate).staticcall{gas: 5_000_000}(b);
        assertEq(a, c);
        assertEq(x, y);
    }

    function _encoded(uint256 n) private view returns (bytes memory) {
        IntentTypesV2.Policy memory p = _swapPolicy(100e6, 2 ether, recipient);
        IntentTypesV2.AssetConstraint memory a = p.assets[0];
        IntentTypesV2.AssetConstraint memory b = p.assets[1];
        p.assets = new IntentTypesV2.AssetConstraint[](n);
        for (uint256 i; i < n; ++i) {
            p.assets[i] = a;
        }
        if (n > 0) p.assets[n - 1] = b;
        return abi.encodeCall(original.validateShape, (p, address(account)));
    }

    function testABIStaticLayoutAndBoundaryCuts() public view {
        IntentTypesV2.AssetConstraint memory a = IntentTypesV2.AssetConstraint(address(usdc), 123, recipient, 456, 789);
        bytes memory item = abi.encode(a);
        assertEq(item.length, 160);
        assertEq(address(uint160(_word(item, 0))), address(usdc));
        assertEq(address(uint160(_word(item, 64))), recipient);
        bytes memory full = _encoded(8);
        uint256 base = 4 + _word(full, 4);
        uint256 arr = base + _word(full, base + 32);
        uint256 mod = base + _word(full, base + 160);
        uint256[6] memory anchors = [uint256(4), base, arr, arr + 32, mod, full.length];
        for (uint256 i; i < anchors.length; ++i) {
            for (uint256 d; d < 3; ++d) {
                uint256 cut = anchors[i] + d;
                if (cut > 0) cut--;
                if (cut > full.length) continue;
                bytes memory b = new bytes(cut);
                for (uint256 j; j < cut; ++j) {
                    b[j] = full[j];
                }
                _check(b);
            }
        }
        for (uint256 i; i < 8; ++i) {
            for (uint256 field; field < 4; ++field) {
                for (uint256 d; d < 3; ++d) {
                    uint256 cut =
                        arr + 32 + i * 160 + (field == 0 ? 32 : field == 1 ? 64 : field == 2 ? 96 : 160) + d - 1;
                    if (cut > full.length) continue;
                    bytes memory b = new bytes(cut);
                    for (uint256 j; j < cut; ++j) {
                        b[j] = full[j];
                    }
                    _check(b);
                }
            }
        }
    }

    function testMalformedOffsetsLengthsAndAliasing() public view {
        bytes memory full = _encoded(8);
        uint256 base = 4 + _word(full, 4);
        uint256[7] memory values = [uint256(0), 31, 32, 33, 160, 192, type(uint256).max];
        for (uint256 i; i < values.length; ++i) {
            bytes memory b = _encoded(8);
            _set(b, 4, values[i]);
            _check(b);
            for (uint256 field; field < 3; ++field) {
                b = _encoded(8);
                _set(b, base + (field == 0 ? 32 : field == 1 ? 64 : 160), values[i]);
                _check(b);
            }
        }
        for (uint256 field; field < 3; ++field) {
            for (uint256 other; other < 3; ++other) {
                bytes memory b = _encoded(8);
                _set(
                    b,
                    base + (field == 0 ? 32 : field == 1 ? 64 : 160),
                    _word(full, base + (other == 0 ? 32 : other == 1 ? 64 : 160))
                );
                _check(b);
            }
        }
        uint256 arr = base + _word(full, base + 32);
        uint256[5] memory lengths = [uint256(0), 1, 8, 9, type(uint256).max];
        for (uint256 i; i < lengths.length; ++i) {
            bytes memory b = _encoded(8);
            _set(b, arr, lengths[i]);
            _check(b);
        }
    }

    function testCanonicalAddressesAllWords() public view {
        bytes memory full = _encoded(8);
        uint256 base = 4 + _word(full, 4);
        uint256 arr = base + _word(full, base + 32) + 32;
        uint256 mod = base + _word(full, base + 160) + 32;
        uint256[4] memory bits = [uint256(160), 191, 200, 255];
        for (uint256 i; i < 20; ++i) {
            uint256 offset = i < 16 ? arr + (i / 2) * 160 + (i % 2) * 64 : mod + (i - 16) * 32;
            for (uint256 k; k < bits.length; ++k) {
                for (uint256 zero; zero < 2; ++zero) {
                    bytes memory b = _encoded(8);
                    _set(b, offset, (_word(full, offset) * (1 - zero)) | (uint256(1) << bits[k]));
                    _check(b);
                }
            }
        }
    }

    function testFallbackCardinalitiesAndMissingWitnesses() public view {
        uint256[8] memory counts = [uint256(0), 1, 2, 3, 4, 8, 9, 16];
        for (uint256 j; j < counts.length; ++j) {
            bytes memory b = _encoded(counts[j]);
            _check(b);
            if (counts[j] > 0) {
                uint256 base = 4 + _word(b, 4);
                uint256 arr = base + _word(b, base + 32) + 32;
                for (uint256 i; i < counts[j]; ++i) {
                    _set(b, arr + i * 160, uint160(address(weth)));
                }
                _check(b);
            }
        }
    }
}

contract Scope11ReadinessSecurity is CresnexIntentLockAccountV2Test {
    function _prepare(bool scope) private {
        account = scope
            ? CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV11(owner))))
            : new CresnexIntentLockAccountV2(owner);
        usdc = new MockERC20("Input", "IN", 6);
        weth = new MockERC20("Output", "OUT", 18);
        router = new MockDexRouter();
        usdc.mint(address(account), 1_000_000e6);
        vm.prank(owner);
        account.registerAgent(agent);
    }

    function _policy(uint256 n, uint256 inputIndex, uint256 outputIndex, uint256 kind)
        private
        view
        returns (IntentTypesV2.Policy memory p)
    {
        p = _swapPolicy(100e6, 2 ether, recipient);
        p.assets = new IntentTypesV2.AssetConstraint[](n);
        for (uint256 i; i < n; ++i) {
            p.assets[i] = IntentTypesV2.AssetConstraint(address(weth), 0, thief, 0, 0);
        }
        p.assets[inputIndex] = IntentTypesV2.AssetConstraint(address(usdc), 100e6, address(account), 0, 0);
        p.assets[outputIndex] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, 2 ether, 0);
        if (kind == 1) {
            p.assets[0] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, 0, 0);
            p.assets[1] = IntentTypesV2.AssetConstraint(address(weth), 0, recipient, 2 ether + 1, 0);
        }
        if (kind == 2) {
            p.assets[0] = IntentTypesV2.AssetConstraint(address(usdc), 100e6, address(account), 0, 0);
            p.assets[1] = IntentTypesV2.AssetConstraint(address(usdc), 50e6, address(account), 0, 0);
        }
        if (kind == 3) {
            for (uint256 i; i < n - 1; ++i) {
                p.assets[i] = IntentTypesV2.AssetConstraint(address(usdc), 100e6, address(account), 0, 0);
            }
        }
    }

    function _run(uint256 n, uint256 a, uint256 b, uint256 kind) private returns (bytes32 result) {
        IntentTypesV2.Policy memory p = _policy(n, a, b, kind);
        IntentTypesV2.ExecutionCall[] memory calls =
            _swapCalls(100e6, 2 ether, recipient, MockDexRouter.Behavior.Valid, 100e6);
        IntentTypesV2.IntentManifest memory m = _manifest(calls, p, 41001);
        bytes memory signature = _sign(m);
        bytes memory payload = abi.encodeCall(account.executeIntent, (m, calls, p, signature));
        if (kind == 4) {
            uint256 policyStart;
            assembly ("memory-safe") { policyStart := add(4, mload(add(payload, 452))) }
            // The manifest is 12 static words; policy offset is the word after the calls offset.
            uint256 assetsRel;
            assembly ("memory-safe") { assetsRel := mload(add(add(payload, 32), add(policyStart, 32))) }
            uint256 tokenOffset = policyStart + assetsRel + 32;
            assembly ("memory-safe") {
                let ptr := add(add(payload, 32), tokenOffset)
                mstore(ptr, or(mload(ptr), shl(200, 1)))
            }
        }
        vm.recordLogs();
        vm.prank(agent);
        (bool outer, bytes memory returned) = address(account).call{gas: 5_000_000}(payload);
        bytes32 logs = keccak256(abi.encode(vm.getRecordedLogs()));
        bool success;
        bytes32 evidence;
        if (outer) (success, evidence) = abi.decode(returned, (bool, bytes32));
        (bool registered, bool quarantined, uint64 strikes) = account.agents(agent);
        assertTrue(registered);
        assertFalse(quarantined);
        if (n > 8 || kind == 4) {
            assertFalse(outer);
            assertFalse(account.usedNonces(41001));
            assertEq(strikes, 0);
        } else if (kind == 1 || kind == 2) {
            assertTrue(outer);
            assertFalse(success);
            assertTrue(account.usedNonces(41001));
            assertEq(strikes, 1);
            assertNotEq(evidence, bytes32(0));
            assertEq(weth.totalSupply(), 0);
            assertEq(usdc.balanceOf(address(account)), 1_000_000e6);
        } else {
            assertTrue(outer);
            assertTrue(success);
            assertTrue(account.usedNonces(41001));
            assertEq(strikes, 0);
            assertEq(weth.balanceOf(recipient), 2 ether);
            assertEq(usdc.balanceOf(address(account)), 1_000_000e6 - 100e6);
        }
        assertEq(usdc.allowance(address(account), address(router)), 0);
        assertEq(weth.balanceOf(thief), 0);
        (bool read, bytes memory record) =
            address(account).staticcall(abi.encodeWithSignature("violations(bytes32)", evidence));
        assertTrue(read);
        result = keccak256(
            abi.encode(
                payload,
                outer,
                returned,
                logs,
                record,
                registered,
                quarantined,
                strikes,
                account.usedNonces(41001),
                usdc.balanceOf(address(account)),
                usdc.balanceOf(address(router)),
                weth.totalSupply(),
                weth.balanceOf(recipient),
                usdc.allowance(address(account), address(router))
            )
        );
        for (uint256 i; i < 32; ++i) {
            result = keccak256(abi.encode(result, vm.load(address(account), bytes32(i))));
        }
    }

    function _pair(uint256 n, uint256 a, uint256 b, uint256 kind) private {
        uint256 id = vm.snapshotState();
        _prepare(false);
        bytes32 x = _run(n, a, b, kind);
        assertTrue(vm.revertToState(id));
        _prepare(true);
        assertEq(x, _run(n, a, b, kind));
    }

    function testFullAccountWitnessOrdering() public {
        uint256[4] memory n = [uint256(2), 3, 4, 8];
        for (uint256 i; i < n.length; ++i) {
            _pair(n[i], 0, n[i] - 1, 0);
            _pair(n[i], n[i] - 1, 0, 0);
        }
    }

    function testRepeatedMatchesKeepEveryFinancialPostcondition() public {
        _pair(4, 2, 3, 1);
        _pair(4, 0, 3, 2);
        _pair(8, 0, 7, 3);
        _pair(8, 6, 7, 0);
    }

    function testAccountRejectsOversizedAndDirtyAddressABI() public {
        _pair(9, 0, 8, 0);
        _pair(16, 0, 15, 0);
        _pair(8, 6, 7, 4);
    }
}
