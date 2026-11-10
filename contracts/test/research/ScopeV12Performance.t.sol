// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ScopeV11PolicyValidator} from "../../research/scope-v1_1/ScopeV11PolicyValidator.sol";
import {ScopeV12PolicyValidator} from "../../research/scope-v1_2/ScopeV12PolicyValidator.sol";

contract ScopeV12PerformanceTest is Test {
    function testLateEightAssetScanReducesGas() public {
        ScopeV11PolicyValidator old = new ScopeV11PolicyValidator();
        ScopeV12PolicyValidator candidate = new ScopeV12PolicyValidator();
        IntentTypesV2.Policy memory p;
        p.module = IntentTypesV2.PolicyModule.Swap;
        p.assets = new IntentTypesV2.AssetConstraint[](8);
        for (uint256 i; i < 6; ++i) {
            p.assets[i] = IntentTypesV2.AssetConstraint(address(9), 0, address(8), 0, 0);
        }
        p.assets[6] = IntentTypesV2.AssetConstraint(address(1), 100, address(7), 0, 0);
        p.assets[7] = IntentTypesV2.AssetConstraint(address(2), 0, address(3), 2, 0);
        p.moduleData = abi.encode(address(4), address(1), address(2), address(3));
        bytes memory payload = abi.encodeCall(old.validateShape, (p, address(7)));
        vm.cool(address(old));
        (bool a, bytes memory ar) = address(old).staticcall{gas: 5_000_000}(payload);
        Vm.Gas memory gOld = vm.lastCallGas();
        vm.cool(address(candidate));
        (bool b, bytes memory br) = address(candidate).staticcall{gas: 5_000_000}(payload);
        Vm.Gas memory gNew = vm.lastCallGas();
        assertTrue(a);
        assertEq(a, b);
        assertEq(ar, br);
        emit log_named_uint("v1.1 validateShape frame gas", gOld.gasTotalUsed);
        emit log_named_uint("candidate validateShape frame gas", gNew.gasTotalUsed);
        assertLt(gNew.gasTotalUsed, gOld.gasTotalUsed, "candidate must improve this declared workload");
    }
}
