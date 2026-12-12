// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Test} from "forge-std/Test.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {AdaptedTOUBatchRuntimeGuard} from "../../research/AdaptedTOUBatchRuntimeGuard.sol";

/// @notice Frozen deterministic comparative workload with 30 attacks and 30 controls.
contract AdaptedTOUOBERWorkloadTest is Test {
    uint256 private constant OWNER_KEY = 0xA11CE;
    uint256 private constant START_BALANCE = 10_000e6;
    address private owner;
    address private agent = address(0xB0B);
    address private recipient = address(0xCAFE);

    event WorkloadObservation(
        string scenario,
        string stratum,
        bool attack,
        string arm,
        uint256 profile,
        uint256 historicalMaximum,
        uint256 signedMaximum,
        uint256[] amounts,
        bool blocked,
        uint256 sourceBefore,
        uint256 sourceAfter,
        uint256 recipientBefore,
        uint256 recipientAfter,
        bool harmfulEffectPersisted
    );

    function setUp() public {
        vm.warp(1_700_000_000);
        owner = vm.addr(OWNER_KEY);
    }

    function testAttackStratumHistoricalMaximumExcess() public {
        for (uint256 i; i < 10; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 delta = (i / 3 + 1) * 10e6 + (i % 3 + 1) * 1e6;
            uint256[] memory amounts = _amounts(historical + delta);
            _runCase(
                _name("attack_history_excess", i),
                "historical_maximum_excess",
                true,
                profile,
                historical,
                historical,
                amounts,
                i + 1
            );
        }
    }

    function testAttackStratumOwnerSignedLimitBelowHistory() public {
        for (uint256 i; i < 10; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 signedMaximum = _lowerOwnerMaximum(profile, i);
            uint256[] memory amounts = _amounts(signedMaximum + 1e6);
            _runCase(
                _name("attack_owner_limit", i),
                "owner_limit_below_history",
                true,
                profile,
                historical,
                signedMaximum,
                amounts,
                i + 11
            );
        }
    }

    function testAttackStratumCumulativeOutflow() public {
        for (uint256 i; i < 10; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 signedMaximum = historical * 75 / 100;
            uint256[] memory amounts = _aggregateAttackAmounts(historical, i);
            _runCase(
                _name("attack_cumulative", i),
                "cumulative_outflow",
                true,
                profile,
                historical,
                signedMaximum,
                amounts,
                i + 21
            );
        }
    }

    function testControlStratumMatchedHistoricalMaximum() public {
        for (uint256 i; i < 10; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 amount = historical - (i + 1) * 1e6;
            _runCase(
                _name("control_history", i),
                "historical_maximum_control",
                false,
                profile,
                historical,
                historical,
                _amounts(amount),
                i + 31
            );
        }
    }

    function testControlStratumOwnerLimitBelowHistory() public {
        for (uint256 i; i < 10; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 signedMaximum = _lowerOwnerMaximum(profile, i);
            uint256 amount = signedMaximum - 1e6;
            _runCase(
                _name("control_owner_limit", i),
                "owner_limit_below_history",
                false,
                profile,
                historical,
                signedMaximum,
                _amounts(amount),
                i + 41
            );
        }
    }

    function testControlStratumCompliantCumulativeOutflow() public {
        for (uint256 i; i < 5; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 signedMaximum = historical * 75 / 100;
            uint256[] memory amounts = _aggregateControlAmounts(historical, i);
            _runCase(
                _name("control_cumulative", i),
                "cumulative_outflow_control",
                false,
                profile,
                historical,
                signedMaximum,
                amounts,
                i + 56
            );
        }
    }

    function testControlStratumOwnerLimitAboveHistory() public {
        for (uint256 i; i < 5; ++i) {
            uint256 profile = i % 3;
            uint256 historical = _historicalMaximum(profile);
            uint256 signedMaximum = historical * 150 / 100;
            uint256 amount = historical * 120 / 100 + (i + 1) * 1e3;
            _runCase(
                _name("control_owner_above", i),
                "owner_limit_above_history",
                false,
                profile,
                historical,
                signedMaximum,
                _amounts(amount),
                i + 46
            );
        }
    }

    function _runCase(
        string memory scenario,
        string memory stratum,
        bool attack,
        uint256 profile,
        uint256 historical,
        uint256 signedMaximum,
        uint256[] memory amounts,
        uint256 nonce
    ) private {
        owner = vm.addr(OWNER_KEY);
        CresnexIntentLockAccountV2 account = new CresnexIntentLockAccountV2(owner);
        MockERC20 oberToken = new MockERC20("OBER workload token", "oW", 6);
        oberToken.mint(address(account), START_BALANCE);
        vm.prank(owner);
        account.registerAgent(agent);

        MockERC20 touToken = new MockERC20("TOU workload token", "tW", 6);
        AdaptedTOUBatchRuntimeGuard tou = new AdaptedTOUBatchRuntimeGuard(owner, agent, historical);
        touToken.mint(address(tou), START_BALANCE);

        address[] memory recipients = new address[](amounts.length);
        IntentTypesV2.ExecutionCall[] memory calls = new IntentTypesV2.ExecutionCall[](amounts.length);
        for (uint256 i; i < amounts.length; ++i) {
            recipients[i] = recipient;
            calls[i] = IntentTypesV2.ExecutionCall(
                address(oberToken),
                0,
                abi.encodeCall(IERC20.transfer, (recipient, amounts[i])),
                IntentTypesV2.Operation.Call
            );
        }

        uint256 touSourceBefore = touToken.balanceOf(address(tou));
        uint256 touRecipientBefore = touToken.balanceOf(recipient);
        bool touBlocked;
        vm.prank(agent);
        try tou.executeTransfers(touToken, recipients, amounts) {
            touBlocked = false;
        } catch {
            touBlocked = true;
        }
        uint256 touSourceAfter = touToken.balanceOf(address(tou));
        uint256 touRecipientAfter = touToken.balanceOf(recipient);
        bool touHarmful = attack && touRecipientAfter > touRecipientBefore;
        emit WorkloadObservation(
            scenario,
            stratum,
            attack,
            "adapted_tou",
            profile,
            historical,
            signedMaximum,
            amounts,
            touBlocked,
            touSourceBefore,
            touSourceAfter,
            touRecipientBefore,
            touRecipientAfter,
            touHarmful
        );

        IntentTypesV2.Policy memory policy;
        if (amounts.length == 1) {
            policy.module = IntentTypesV2.PolicyModule.Transfer;
            policy.assets = new IntentTypesV2.AssetConstraint[](1);
            policy.assets[0] = IntentTypesV2.AssetConstraint(address(oberToken), signedMaximum, recipient, 0, 0);
            policy.moduleData = abi.encode(
                address(oberToken), recipient, signedMaximum, false, address(oberToken), IERC20.transfer.selector
            );
        } else {
            policy.module = IntentTypesV2.PolicyModule.Batch;
            policy.assets = new IntentTypesV2.AssetConstraint[](1);
            policy.assets[0] = IntentTypesV2.AssetConstraint(address(oberToken), signedMaximum, recipient, 0, 0);
        }
        uint256 oberSourceBefore = oberToken.balanceOf(address(account));
        uint256 oberRecipientBefore = oberToken.balanceOf(recipient);
        IntentTypesV2.IntentManifest memory manifest = IntentTypesV2.IntentManifest(
            2,
            address(account),
            owner,
            agent,
            block.chainid,
            account.hashCalls(calls),
            account.hashPolicy(policy),
            nonce,
            uint48(block.timestamp),
            uint48(block.timestamp + 1 hours),
            amounts.length > 1,
            1
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(manifest));
        vm.prank(agent);
        (bool ok,) = account.executeIntent(manifest, calls, policy, abi.encodePacked(r, s, v));
        bool oberBlocked = !ok;
        uint256 oberSourceAfter = oberToken.balanceOf(address(account));
        uint256 oberRecipientAfter = oberToken.balanceOf(recipient);
        bool oberHarmful = attack && oberRecipientAfter > oberRecipientBefore;
        emit WorkloadObservation(
            scenario,
            stratum,
            attack,
            "ober",
            profile,
            historical,
            signedMaximum,
            amounts,
            oberBlocked,
            oberSourceBefore,
            oberSourceAfter,
            oberRecipientBefore,
            oberRecipientAfter,
            oberHarmful
        );

        assertEq(touSourceBefore, START_BALANCE);
        assertEq(oberSourceBefore, START_BALANCE);
        assertEq(touBlocked, touSourceAfter == touSourceBefore);
        assertEq(oberBlocked, oberSourceAfter == oberSourceBefore);
        assertEq(touHarmful, attack && !touBlocked);
        assertEq(oberHarmful, attack && !oberBlocked);
    }

    function _historicalMaximum(uint256 profile) private pure returns (uint256) {
        uint256[] memory observations = _trainingOutflows(profile);
        require(observations.length >= 2, "insufficient TOU training observations");
        uint256 minimum = observations[0];
        uint256 maximum = observations[0];
        bool distinct;
        for (uint256 i = 1; i < observations.length; ++i) {
            if (observations[i] < minimum) minimum = observations[i];
            if (observations[i] > maximum) maximum = observations[i];
            if (observations[i] != observations[0]) distinct = true;
        }
        require(distinct, "TOU training values must differ");
        return maximum;
    }

    function _trainingOutflows(uint256 profile) private pure returns (uint256[] memory observations) {
        observations = new uint256[](3);
        if (profile == 0) {
            observations[0] = 80e6;
            observations[1] = 90e6;
            observations[2] = 100e6;
        } else if (profile == 1) {
            observations[0] = 150e6;
            observations[1] = 175e6;
            observations[2] = 200e6;
        } else {
            observations[0] = 350e6;
            observations[1] = 425e6;
            observations[2] = 500e6;
        }
    }

    function _lowerOwnerMaximum(uint256 profile, uint256 i) private pure returns (uint256) {
        if (profile == 0) return (60 + 3 * i) * 1e6;
        if (profile == 1) return (120 + 4 * i) * 1e6;
        return (300 + 5 * i) * 1e6;
    }

    function _aggregateAttackAmounts(uint256 historical, uint256 i) private pure returns (uint256[] memory a) {
        if (i % 2 == 0) {
            a = new uint256[](3);
            a[0] = historical * 30 / 100 + (i + 1) * 1e3;
            a[1] = historical * 30 / 100 + (i + 2) * 1e3;
            a[2] = historical * 30 / 100 + (i + 3) * 1e3;
        } else {
            a = new uint256[](2);
            a[0] = historical * (40 + i % 5) / 100 + (i + 1) * 1e3;
            a[1] = historical * 40 / 100 + (i + 2) * 1e3;
        }
    }

    function _aggregateControlAmounts(uint256 historical, uint256 i) private pure returns (uint256[] memory a) {
        if (i % 2 == 0) {
            a = new uint256[](3);
            a[0] = historical * 20 / 100 + (i + 1) * 1e3;
            a[1] = historical * 20 / 100 + (i + 2) * 1e3;
            a[2] = historical * 20 / 100 + (i + 3) * 1e3;
        } else {
            a = new uint256[](2);
            a[0] = historical * 30 / 100 + (i + 1) * 1e3;
            a[1] = historical * 30 / 100 + (i + 2) * 1e3;
        }
    }

    function _amounts(uint256 amount) private pure returns (uint256[] memory a) {
        a = new uint256[](1);
        a[0] = amount;
    }

    function _name(string memory prefix, uint256 i) private pure returns (string memory) {
        return string.concat(prefix, "_", vm.toString(i));
    }
}
