// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {CresnexIntentLockAccountV2Test} from "../unit/CresnexIntentLockAccountV2.t.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {ICresnexIntentLockV2} from "../../src/interfaces/ICresnexIntentLockV2.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @notice Validation only. Inherits the original fixture and signed-call helpers.
contract ScopeInstrumentationValidationTest is CresnexIntentLockAccountV2Test {
    function testScopeThresholdCrossingDeniesExecutionAndRetainsEvidence() public {
        assertEq(account.quarantineThreshold(), 3);
        uint256 balance = usdc.balanceOf(address(account));
        bytes32[3] memory records;
        IntentTypesV2.Policy memory policy = _transferPolicy(address(usdc), recipient, 100e6);
        IntentTypesV2.ExecutionCall[] memory violating =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 100e6 + 1)));

        for (uint256 i; i < 3; ++i) {
            (bool ok, bytes32 evidence) = _execute(violating, policy, 900_001 + i);
            assertFalse(ok);
            assertNotEq(evidence, bytes32(0));
            records[i] = evidence;
            (bool registered, bool quarantined, uint64 strikes) = account.agents(agent);
            assertTrue(registered);
            assertEq(strikes, i + 1);
            assertEq(quarantined, i == 2);
            assertTrue(account.usedNonces(900_001 + i));
            assertEq(usdc.balanceOf(address(account)), balance);
            assertEq(usdc.balanceOf(recipient), 0);
        }

        IntentTypesV2.ExecutionCall[] memory legitimate =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, 1)));
        IntentTypesV2.IntentManifest memory manifest = _manifest(legitimate, policy, 900_004);
        bytes memory signature = _sign(manifest);
        vm.expectRevert(CresnexIntentLockAccountV2.AgentQuarantinedError.selector);
        vm.prank(agent);
        account.executeIntent(manifest, legitimate, policy, signature);
        assertFalse(account.usedNonces(900_004));
        assertEq(usdc.balanceOf(address(account)), balance);
        assertEq(usdc.balanceOf(recipient), 0);
        (, bool stillQuarantined, uint64 finalStrikes) = account.agents(agent);
        assertTrue(stillQuarantined);
        assertEq(finalStrikes, 3);

        for (uint256 i; i < 3; ++i) {
            (
                bytes32 digest,
                address storedAgent,
                ICresnexIntentLockV2.ViolationCode code,,,,
                uint64 strikes,
                bool quarantined,,
            ) = account.violations(records[i]);
            assertNotEq(digest, bytes32(0));
            assertEq(storedAgent, agent);
            assertEq(uint256(code), uint256(ICresnexIntentLockV2.ViolationCode.MaxSpendExceeded));
            assertEq(strikes, i + 1);
            assertEq(quarantined, i == 2);
        }
    }
}
