// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { SafeGuessGame } from "../src/fixed/SafeGuessGame.sol";
import { VulnerableGuessGame } from "../src/vulnerable/VulnerableGuessGame.sol";

contract DeployGuessGame is Script {
    uint8 internal constant ANSWER = 42;
    uint256 internal constant PRIZE = 5 ether;

    // Local demo only: a real salt must stay secret until the answer is revealed.
    bytes32 internal constant ANSWER_SALT = keccak256("EtherShield local demo salt");
    uint256 internal constant COMMIT_BLOCKS = 10;

    function run() external returns (VulnerableGuessGame vulnerableGame, SafeGuessGame safeGame) {
        bytes32 answerCommitment = keccak256(abi.encode(ANSWER, ANSWER_SALT));

        vm.startBroadcast();
        vulnerableGame = new VulnerableGuessGame{ value: PRIZE }(ANSWER);
        safeGame = new SafeGuessGame{ value: PRIZE }(answerCommitment, COMMIT_BLOCKS);
        vm.stopBroadcast();

        console2.log("VulnerableGuessGame deployed at:", address(vulnerableGame));
        console2.log("SafeGuessGame deployed at:", address(safeGame));
        console2.log("Prize in each game, in wei:", PRIZE);
    }
}
