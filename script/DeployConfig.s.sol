// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { VulnerableConfig } from "../src/vulnerable/VulnerableConfig.sol";
import { SafeConfig } from "../src/fixed/SafeConfig.sol";

/// @notice Local Anvil only.
contract DeployConfig is Script {
    function run() external {
        require(block.chainid == 31337, "Local Anvil only");
        vm.startBroadcast();
        VulnerableConfig vulnerable = new VulnerableConfig{ value: 5 ether }();
        SafeConfig safe = new SafeConfig{ value: 5 ether }();
        vm.stopBroadcast();

        console2.log("VulnerableConfig deployed at:", address(vulnerable));
        console2.log("SafeConfig deployed at:", address(safe));
    }
}
