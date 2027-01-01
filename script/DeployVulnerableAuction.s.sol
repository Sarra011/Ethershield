// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { VulnerableAuction } from "../src/vulnerable/VulnerableAuction.sol";

contract DeployVulnerableAuction is Script {
    function run() external returns (VulnerableAuction auction) {
        vm.startBroadcast();
        auction = new VulnerableAuction();
        vm.stopBroadcast();

        console2.log("VulnerableAuction deployed at:", address(auction));
    }
}
