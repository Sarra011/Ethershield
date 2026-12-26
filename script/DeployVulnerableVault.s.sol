// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { VulnerableVault } from "../src/vulnerable/VulnerableVault.sol";

contract DeployVulnerableVault is Script {
    function run() external returns (VulnerableVault vault) {
        vm.startBroadcast();
        vault = new VulnerableVault();
        vm.stopBroadcast();

        console2.log("VulnerableVault deployed at:", address(vault));
    }
}
