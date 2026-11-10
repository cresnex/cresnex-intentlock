// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;
import {MockERC20} from "../../src/mocks/MockERC20.sol";

/// @notice Formal-scene fixtures only; no account implementation is changed.
contract FormalInputToken is MockERC20 {
    constructor() MockERC20("Formal Input", "FIN", 6) {}
}

contract FormalOutputToken is MockERC20 {
    constructor() MockERC20("Formal Output", "FOUT", 18) {}
}
