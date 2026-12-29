// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { VulnerableGuessGame } from "../src/vulnerable/VulnerableGuessGame.sol";

contract DeployGuessGame is Script {
    uint8 internal constant ANSWER = 42;
    uint256 internal constant PRIZE = 5 ether;

    function run() external returns (VulnerableGuessGame vulnerableGame) {
        vm.startBroadcast();
        vulnerableGame = new VulnerableGuessGame{ value: PRIZE }(ANSWER);
        vm.stopBroadcast();

        console2.log("VulnerableGuessGame deployed at:", address(vulnerableGame));
        console2.log("Prize in wei:", address(vulnerableGame).balance);
    }
}
