// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {Test} from "forge-std/Test.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {Phase4PolicyValidator} from "../../src/policies/Phase4PolicyValidator.sol";
import {ScopeV12PolicyValidator} from "../../research/scope-v1_2/ScopeV12PolicyValidator.sol";

contract ScopeV12EncodingPriorityTest is Test {
    function _word(bytes memory b, uint256 offset) private pure returns (uint256 x) {
        assembly ("memory-safe") { x := mload(add(add(b, 32), offset)) }
    }

    function testZeroTokenWithDirtyRecipientPreservesOriginalRevertPriority() public {
        Phase4PolicyValidator original = new Phase4PolicyValidator();
        ScopeV12PolicyValidator candidate = new ScopeV12PolicyValidator();
        IntentTypesV2.Policy memory p;
        p.module = IntentTypesV2.PolicyModule.Swap;
        p.assets = new IntentTypesV2.AssetConstraint[](2);
        p.assets[0] = IntentTypesV2.AssetConstraint(address(0), 0, address(3), 0, 0);
        p.assets[1] = IntentTypesV2.AssetConstraint(address(2), 0, address(3), 0, 0);
        p.moduleData = abi.encode(address(4), address(1), address(2), address(3));
        bytes memory data = abi.encodeCall(original.validateShape, (p, address(7)));
        uint256 policyStart = 4 + _word(data, 4);
        uint256 recipientWord = policyStart + _word(data, policyStart + 32) + 32 + 64;
        uint256 dirty = (uint256(1) << 200) | 3;
        assembly ("memory-safe") { mstore(add(add(data, 32), recipientWord), dirty) }
        (bool a, bytes memory ar) = address(original).staticcall(data);
        (bool b, bytes memory br) = address(candidate).staticcall(data);
        assertFalse(a);
        assertEq(ar, abi.encodeWithSelector(Phase4PolicyValidator.InvalidPolicy.selector));
        assertEq(a, b);
        assertEq(ar, br, "candidate changed malformed-input error priority");
    }
}
