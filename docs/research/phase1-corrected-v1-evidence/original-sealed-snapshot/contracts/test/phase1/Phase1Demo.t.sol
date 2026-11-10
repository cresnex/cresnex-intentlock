// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV12} from "../../research/scope-v1_2/CresnexIntentLockAccountScopeV12.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {MockDexRouter} from "../../src/mocks/MockDexRouter.sol";

/// @notice Offline EVM demo. No RPC, wallet credentials or broadcast required.
contract Phase1DemoTest is CresnexIntentLockAccountV2Test {
    function testPhase1DemoV2() public {
        _demo("V2");
    }

    function testPhase1DemoCandidate() public {
        account = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV12(owner))));
        usdc.mint(address(account), 1_000_000e6);
        vm.prank(owner);
        account.registerAgent(agent);
        _demo("SCOPE-v1.2");
    }

    function _record(bytes32 key) private view returns (ICresnexIntentLockV2.ViolationRecord memory) {
        (bool ok, bytes memory data) = address(account).staticcall(abi.encodeWithSignature("violations(bytes32)", key));
        require(ok);
        return abi.decode(data, (ICresnexIntentLockV2.ViolationRecord));
    }

    function _demo(string memory variant) private {
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 100e6)));
        IntentTypesV2.Policy memory p = _transferPolicy(address(usdc), recipient, 100e6);
        (bool success,) = _execute(calls, p, 1);
        assertTrue(success);
        assertTrue(account.usedNonces(1));
        assertEq(usdc.balanceOf(recipient), 100e6);
        emit log_string(string.concat("DEMO|", variant, "|ALLOW|nonce=1|recipient=100000000"));
        IntentTypesV2.IntentManifest memory m = _manifest(calls, p, 2);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(0xBAD, account.hashIntent(m));
        vm.expectRevert(CresnexIntentLockAccountV2.InvalidOwnerSignature.selector);
        vm.prank(agent);
        account.executeIntent(m, calls, p, abi.encodePacked(r, s, v));
        assertFalse(account.usedNonces(2));
        emit log_string(string.concat("DEMO|", variant, "|BLOCK|invalid-owner-signature|nonce-unused"));
        uint256 protectedBalance = usdc.balanceOf(address(account));
        calls = _swapCalls(100e6, 2 ether, recipient, MockDexRouter.Behavior.InsufficientOutput, 100e6);
        p = _swapPolicy(100e6, 2 ether, recipient);
        bytes32[3] memory keys;
        for (uint256 i; i < 3; ++i) {
            (success, keys[i]) = _execute(calls, p, 3 + i);
            assertFalse(success);
            assertTrue(account.usedNonces(3 + i));
            assertEq(usdc.balanceOf(address(account)), protectedBalance);
            assertEq(usdc.balanceOf(address(router)), 0);
            assertEq(weth.totalSupply(), 0);
            assertEq(usdc.allowance(address(account), address(router)), 0);
            ICresnexIntentLockV2.ViolationRecord memory record = _record(keys[i]);
            assertNotEq(record.intentDigest, bytes32(0));
            assertEq(record.agent, agent);
            assertEq(uint8(record.code), uint8(ICresnexIntentLockV2.ViolationCode.MinOutputNotMet));
            assertEq(record.strikeCount, i + 1);
            assertEq(record.quarantined, i == 2);
            if (i == 0) {
                emit log_string(string.concat(
                        "DEMO|", variant, "|ROLLBACK|nonce=3|strike=1|balances-and-allowance-restored"
                    ));
            }
        }
        (, bool quarantined, uint64 strikes) = account.agents(agent);
        assertTrue(quarantined);
        assertEq(strikes, 3);
        calls = _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 1)));
        p = _transferPolicy(address(usdc), recipient, 1);
        m = _manifest(calls, p, 6);
        bytes memory signature = _sign(m);
        vm.expectRevert(CresnexIntentLockAccountV2.AgentQuarantinedError.selector);
        vm.prank(agent);
        account.executeIntent(m, calls, p, signature);
        assertFalse(account.usedNonces(6));
        assertEq(usdc.balanceOf(address(account)), protectedBalance);
        for (uint256 i; i < 3; ++i) {
            assertEq(_record(keys[i]).strikeCount, i + 1);
        }
        emit log_string(string.concat("DEMO|", variant, "|QUARANTINE|strikes=3|next-intent-blocked|evidence-retained"));
    }

    function testSdkCanonicalVector() public {
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 100e6)));
        IntentTypesV2.Policy memory p = _transferPolicy(address(usdc), recipient, 100e6);
        IntentTypesV2.IntentManifest memory m = _manifest(calls, p, 42);
        bytes memory signature = _sign(m);
        emit log_named_bytes(
            "SDK_VECTOR_EXECUTE_CALLDATA", abi.encodeCall(account.executeIntent, (m, calls, p, signature))
        );
        emit log_named_bytes32("SDK_VECTOR_CALLS_HASH", account.hashCalls(calls));
        emit log_named_bytes32("SDK_VECTOR_POLICY_HASH", account.hashPolicy(p));
        emit log_named_bytes32("SDK_VECTOR_INTENT_DIGEST", account.hashIntent(m));
        assertEq(m.callsHash, account.hashCalls(calls));
        assertEq(m.policyHash, account.hashPolicy(p));
    }
}
