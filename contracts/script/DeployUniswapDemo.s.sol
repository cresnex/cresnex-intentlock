// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {CresnexIntentLockAccountV2} from "../src/CresnexIntentLockAccountV2.sol";
import {MockERC20} from "../src/mocks/MockERC20.sol";
import {MockUniswapV3Router} from "../src/mocks/MockUniswapV3Router.sol";

contract DeployUniswapDemo is Script {
    function run() external {
        address owner = vm.envAddress("OWNER_ADDRESS");

        vm.startBroadcast();
        CresnexIntentLockAccountV2 account = new CresnexIntentLockAccountV2(owner);
        MockERC20 usdc = new MockERC20("Demo USDC", "dUSDC", 6);
        MockERC20 weth = new MockERC20("Demo WETH", "dWETH", 18);
        MockUniswapV3Router router = new MockUniswapV3Router();
        usdc.mint(address(account), 1_000_000e6);
        weth.mint(address(account), 10 ether);
        vm.stopBroadcast();

        console2.log("accountV2", address(account));
        console2.log("phase4Validator", address(account.phase4Validator()));
        console2.log("usdc", address(usdc));
        console2.log("weth", address(weth));
        console2.log("uniswapV3RouterMock", address(router));
    }
}
