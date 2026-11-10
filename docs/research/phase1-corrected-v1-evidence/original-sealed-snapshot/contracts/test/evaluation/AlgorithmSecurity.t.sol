// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV1} from "../../research/scope-v1/CresnexIntentLockAccountScopeV1.sol";
import {CresnexIntentLockAccountScopeV11} from "../../research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol";
import {CresnexIntentLockAccountScopeV12} from "../../research/scope-v1_2/CresnexIntentLockAccountScopeV12.sol";
import {Phase4PolicyValidator} from "../../src/policies/Phase4PolicyValidator.sol";
import {ScopeV12PolicyValidator} from "../../research/scope-v1_2/ScopeV12PolicyValidator.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AlgorithmSecurityTest is CresnexIntentLockAccountV2Test {
    function _account(uint256 v) private returns (CresnexIntentLockAccountV2 a) {
        if (v == 0) a = new CresnexIntentLockAccountV2(owner);
        else if (v == 1) a = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV1(owner))));
        else if (v == 2) a = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV11(owner))));
        else a = CresnexIntentLockAccountV2(payable(address(new CresnexIntentLockAccountScopeV12(owner))));
        usdc.mint(address(a), 1_000_000e6);
        vm.prank(owner);
        a.registerAgent(agent);
    }

    function testAllVariantsBindDomainAndPreserveQuarantineOnReregistration() public {
        for (uint256 v; v < 4; ++v) {
            this.exerciseDomainAndAdmin(v);
        }
    }

    function exerciseDomainAndAdmin(uint256 v) external {
        account = _account(v);
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 1)));
        IntentTypesV2.Policy memory p = _transferPolicy(address(usdc), recipient, 1);
        IntentTypesV2.IntentManifest memory m = _manifest(calls, p, 81001);
        bytes memory signature = _sign(m);
        uint256 oldChain = block.chainid;
        vm.chainId(oldChain + 1);
        vm.expectRevert(CresnexIntentLockAccountV2.WrongChain.selector);
        vm.prank(agent);
        account.executeIntent(m, calls, p, signature);
        assertFalse(account.usedNonces(m.nonce));
        m.chainId = block.chainid;
        vm.expectRevert(CresnexIntentLockAccountV2.InvalidOwnerSignature.selector);
        vm.prank(agent);
        account.executeIntent(m, calls, p, signature);
        vm.chainId(oldChain);
        m.chainId = oldChain;
        CresnexIntentLockAccountV2 other = _account(v);
        vm.expectRevert(CresnexIntentLockAccountV2.WrongAccount.selector);
        vm.prank(agent);
        other.executeIntent(m, calls, p, signature);
        m.account = address(other);
        vm.expectRevert(CresnexIntentLockAccountV2.InvalidOwnerSignature.selector);
        vm.prank(agent);
        other.executeIntent(m, calls, p, signature);
        assertFalse(other.usedNonces(m.nonce));
        vm.prank(owner);
        account.emergencyRevokeAgent(agent);
        vm.prank(owner);
        account.registerAgent(agent);
        (bool registered, bool q, uint64 strikes) = account.agents(agent);
        assertTrue(registered);
        assertTrue(q);
        assertEq(strikes, 0);
        vm.prank(owner);
        account.resetAgentStrikes(agent);
        m = _manifest(calls, p, 81002);
        signature = _sign(m);
        vm.expectRevert(CresnexIntentLockAccountV2.AgentQuarantinedError.selector);
        vm.prank(agent);
        account.executeIntent(m, calls, p, signature);
        assertFalse(account.usedNonces(m.nonce));
        vm.expectRevert();
        vm.prank(thief);
        account.unquarantineAgent(agent);
        vm.prank(owner);
        account.unquarantineAgent(agent);
        vm.prank(agent);
        (bool success,) = account.executeIntent(m, calls, p, signature);
        assertTrue(success);
        assertTrue(account.usedNonces(m.nonce));
    }

    function testAllVariantsHonorInclusiveValidityEndpointsAndRejectMalformedSignature() public {
        for (uint256 v; v < 4; ++v) {
            this.exerciseWindows(v);
        }
    }

    function exerciseWindows(uint256 v) external {
        account = _account(v);
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 1)));
        IntentTypesV2.Policy memory p = _transferPolicy(address(usdc), recipient, 1);
        IntentTypesV2.IntentManifest memory m = _manifest(calls, p, 82001);
        m.validAfter = uint48(block.timestamp);
        m.validUntil = uint48(block.timestamp + 100);
        bytes memory signature = _sign(m);
        vm.expectRevert();
        vm.prank(agent);
        account.executeIntent(m, calls, p, hex"00");
        assertFalse(account.usedNonces(m.nonce));
        vm.prank(agent);
        (bool success,) = account.executeIntent(m, calls, p, signature);
        assertTrue(success);
        vm.warp(m.validUntil);
        m.nonce = 82002;
        signature = _sign(m);
        vm.prank(agent);
        (success,) = account.executeIntent(m, calls, p, signature);
        assertTrue(success);
        vm.warp(uint256(m.validUntil) + 1);
        m.nonce = 82003;
        signature = _sign(m);
        vm.expectRevert(CresnexIntentLockAccountV2.IntentExpired.selector);
        vm.prank(agent);
        account.executeIntent(m, calls, p, signature);
        assertFalse(account.usedNonces(m.nonce));
        m.validAfter = m.validUntil;
        m.nonce = 82004;
        signature = _sign(m);
        vm.expectRevert(CresnexIntentLockAccountV2.InvalidValidityWindow.selector);
        vm.prank(agent);
        account.executeIntent(m, calls, p, signature);
        assertFalse(account.usedNonces(m.nonce));
    }

    function _word(bytes memory b, uint256 offset) private pure returns (uint256 x) {
        assembly ("memory-safe") { x := mload(add(add(b, 32), offset)) }
    }

    function testFuzzCandidateModuleAndAllowanceMalformedEquivalence(uint8 which, uint256 replacement, bool poisonAsset)
        public
    {
        Phase4PolicyValidator baseline = new Phase4PolicyValidator();
        ScopeV12PolicyValidator candidate = new ScopeV12PolicyValidator();
        IntentTypesV2.Policy memory p = _swapPolicy(100, 0, recipient);
        p.assets[0].maxSpend = type(uint256).max;
        p.assets[1].minReceive = type(uint256).max;
        bytes memory payload = abi.encodeCall(baseline.validateShape, (p, address(account)));
        uint256 policyStart = 4 + _word(payload, 4);
        uint256 offset;
        if (which % 2 == 0) offset = policyStart + _word(payload, policyStart + 160) + 32 + (uint256(which) % 4) * 32;
        else offset = policyStart + _word(payload, policyStart + 64) + 32 + (uint256(which) % 3) * 32;
        assembly ("memory-safe") { mstore(add(add(payload, 32), offset), replacement) }
        if (poisonAsset) {
            uint256 assetStart = policyStart + _word(payload, policyStart + 32) + 32;
            assembly ("memory-safe") { mstore(add(add(payload, 32), assetStart), 0) }
        }
        (bool a, bytes memory ar) = address(baseline).staticcall{gas: 5_000_000}(payload);
        (bool b, bytes memory br) = address(candidate).staticcall{gas: 5_000_000}(payload);
        assertEq(a, b);
        assertEq(ar, br);
    }
}
