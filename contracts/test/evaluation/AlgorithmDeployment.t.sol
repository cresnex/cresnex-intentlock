// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {Test} from "forge-std/Test.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {CresnexIntentLockAccountScopeV1} from "../../research/scope-v1/CresnexIntentLockAccountScopeV1.sol";
import {CresnexIntentLockAccountScopeV11} from "../../research/scope-v1_1/CresnexIntentLockAccountScopeV11.sol";
import {CresnexIntentLockAccountScopeV12} from "../../research/scope-v1_2/CresnexIntentLockAccountScopeV12.sol";
import {SignatureOnlyAccount} from "../../src/baselines/SignatureOnlyAccount.sol";

/// @notice gasleft-defined CREATE region; excludes transaction intrinsic gas.
contract AlgorithmDeploymentTest is Test {
    function deployA(address owner) external returns (address deployed, uint256 used) {
        uint256 start = gasleft();
        deployed = address(new SignatureOnlyAccount(owner));
        used = start - gasleft();
    }

    function deployV2(address owner) external returns (address deployed, uint256 used) {
        uint256 start = gasleft();
        deployed = address(new CresnexIntentLockAccountV2(owner));
        used = start - gasleft();
    }

    function deployV1(address owner) external returns (address deployed, uint256 used) {
        uint256 start = gasleft();
        deployed = address(new CresnexIntentLockAccountScopeV1(owner));
        used = start - gasleft();
    }

    function deployV11(address owner) external returns (address deployed, uint256 used) {
        uint256 start = gasleft();
        deployed = address(new CresnexIntentLockAccountScopeV11(owner));
        used = start - gasleft();
    }

    function deployV12(address owner) external returns (address deployed, uint256 used) {
        uint256 start = gasleft();
        deployed = address(new CresnexIntentLockAccountScopeV12(owner));
        used = start - gasleft();
    }

    function testDeploymentMeasurements() public {
        uint256 snapshot = vm.snapshotState();
        address owner = address(0xA11CE);
        (address a, uint256 ga) = this.deployA(owner);
        assertGt(a.code.length, 0);
        emit log_named_uint("CREATE|signature-only", ga);
        assertTrue(vm.revertToState(snapshot));
        (address b, uint256 gb) = this.deployV2(owner);
        assertGt(b.code.length, 0);
        emit log_named_uint("CREATE|V2", gb);
        assertTrue(vm.revertToState(snapshot));
        (address c, uint256 gc) = this.deployV1(owner);
        assertGt(c.code.length, 0);
        emit log_named_uint("CREATE|SCOPE-v1", gc);
        assertTrue(vm.revertToState(snapshot));
        (address d, uint256 gd) = this.deployV11(owner);
        assertGt(d.code.length, 0);
        emit log_named_uint("CREATE|SCOPE-v1.1", gd);
        assertTrue(vm.revertToState(snapshot));
        (address e, uint256 ge) = this.deployV12(owner);
        assertGt(e.code.length, 0);
        emit log_named_uint("CREATE|SCOPE-v1.2-candidate", ge);
    }
}
