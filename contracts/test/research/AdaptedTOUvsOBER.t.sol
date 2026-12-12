// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Test} from "forge-std/Test.sol";
import {CresnexIntentLockAccountV2} from "../../src/CresnexIntentLockAccountV2.sol";
import {IntentTypesV2} from "../../src/IntentTypesV2.sol";
import {MockERC20} from "../../src/mocks/MockERC20.sol";
import {AdaptedTOURuntimeGuard} from "../../research/AdaptedTOURuntimeGuard.sol";

/// @notice Minimal matched local proof of concept; no production contract is changed.
contract AdaptedTOUvsOBERTest is Test {
    uint256 private constant OWNER_KEY = 0xA11CE;
    uint256 private constant HISTORICAL_MAX = 100e6;
    address private owner;
    address private agent = address(0xB0B);
    address private recipient = address(0xCAFE);
    CresnexIntentLockAccountV2 private account;
    MockERC20 private usdc;
    MockERC20 private touToken;
    AdaptedTOURuntimeGuard private tou;

    event Observation(
        string scenario,
        string arm,
        bool blocked,
        uint256 amount,
        uint256 limit,
        uint256 sourceBefore,
        uint256 sourceAfter,
        uint256 recipientBefore,
        uint256 recipientAfter
    );

    function setUp() public {
        vm.warp(1_700_000_000);
        owner = vm.addr(OWNER_KEY);
        account = new CresnexIntentLockAccountV2(owner);
        usdc = new MockERC20("OBER research token", "rOBER", 6);
        usdc.mint(address(account), 1_000e6);
        vm.prank(owner);
        account.registerAgent(agent);
        touToken = new MockERC20("TOU research token", "rTOU", 6);
        touToken.mint(address(this), 1_000e6);
        tou = new AdaptedTOURuntimeGuard(owner, agent, HISTORICAL_MAX);
        touToken.transfer(address(tou), 1_000e6);
    }

    function testMatchedLimitEquivalenceFinancialViolation() public {
        _compare("matched_violation", 100e6, HISTORICAL_MAX, 101e6, true, true, 1001);
    }

    function testMatchedLimitEquivalenceCompliantControl() public {
        _compare("matched_compliant", 100e6, HISTORICAL_MAX, 75e6, false, false, 1002);
    }

    function testOwnerSignedLimitBelowHistoricalMaximum() public {
        // Owner-authorized limit below historical maximum: OBER rejects a transfer TOU allows.
        _compare("owner_limit_below_history", 80e6, HISTORICAL_MAX, 90e6, false, true, 1011);
    }

    function testOwnerSignedLimitAboveHistoricalMaximum() public {
        // Owner-authorized limit above historical maximum: OBER allows a transfer TOU rejects.
        _compare("owner_limit_above_history", 150e6, HISTORICAL_MAX, 125e6, true, false, 1012);
    }

    function _compare(
        string memory scenario,
        uint256 signedMaximum,
        uint256 historicalMaximum,
        uint256 amount,
        bool expectedTOUBlock,
        bool expectedOBERBlock,
        uint256 nonce
    ) private {
        require(historicalMaximum == tou.learnedMaximum(), "historical profile changed");
        uint256 touBefore = touToken.balanceOf(address(tou));
        uint256 touRecipientBefore = touToken.balanceOf(recipient);
        vm.prank(agent);
        try tou.executeTransfer(touToken, recipient, amount) {
            emit Observation(
                scenario,
                "adapted_tou",
                false,
                amount,
                historicalMaximum,
                touBefore,
                touToken.balanceOf(address(tou)),
                touRecipientBefore,
                touToken.balanceOf(recipient)
            );
            assertFalse(expectedTOUBlock, "unexpected TOU acceptance");
        } catch {
            emit Observation(
                scenario,
                "adapted_tou",
                true,
                amount,
                historicalMaximum,
                touBefore,
                touToken.balanceOf(address(tou)),
                touRecipientBefore,
                touToken.balanceOf(recipient)
            );
            assertTrue(expectedTOUBlock, "unexpected TOU rejection");
        }

        uint256 oberBefore = usdc.balanceOf(address(account));
        uint256 oberRecipientBefore = usdc.balanceOf(recipient);
        IntentTypesV2.Policy memory policy;
        policy.module = IntentTypesV2.PolicyModule.Transfer;
        policy.assets = new IntentTypesV2.AssetConstraint[](1);
        policy.assets[0] = IntentTypesV2.AssetConstraint(address(usdc), signedMaximum, recipient, 0, 0);
        policy.moduleData =
            abi.encode(address(usdc), recipient, signedMaximum, false, address(usdc), IERC20.transfer.selector);
        IntentTypesV2.ExecutionCall[] memory calls =
            _one(address(usdc), 0, abi.encodeCall(IERC20.transfer, (recipient, amount)));
        (bool ok,) = _executeOBER(calls, policy, nonce);
        bool oberBlocked = !ok;
        emit Observation(
            scenario,
            "ober",
            oberBlocked,
            amount,
            signedMaximum,
            oberBefore,
            usdc.balanceOf(address(account)),
            oberRecipientBefore,
            usdc.balanceOf(recipient)
        );
        assertEq(oberBlocked, expectedOBERBlock, "unexpected OBER verdict");

        // Blocking is judged by effects: rejected transfers leave source and recipient unchanged.
        assertEq(touToken.balanceOf(recipient), touRecipientBefore + (expectedTOUBlock ? 0 : amount));
        assertEq(usdc.balanceOf(recipient), oberRecipientBefore + (expectedOBERBlock ? 0 : amount));
        assertEq(touToken.balanceOf(address(tou)), touBefore - (expectedTOUBlock ? 0 : amount));
        assertEq(usdc.balanceOf(address(account)), oberBefore - (expectedOBERBlock ? 0 : amount));
    }

    function _one(address target, uint256 value, bytes memory data)
        private
        pure
        returns (IntentTypesV2.ExecutionCall[] memory calls)
    {
        calls = new IntentTypesV2.ExecutionCall[](1);
        calls[0] = IntentTypesV2.ExecutionCall(target, value, data, IntentTypesV2.Operation.Call);
    }

    function _executeOBER(IntentTypesV2.ExecutionCall[] memory calls, IntentTypesV2.Policy memory policy, uint256 nonce)
        private
        returns (bool, bytes32)
    {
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
            false,
            1
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(OWNER_KEY, account.hashIntent(manifest));
        vm.prank(agent);
        return account.executeIntent(manifest, calls, policy, abi.encodePacked(r, s, v));
    }
}
