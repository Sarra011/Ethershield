// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { VulnerableWallet } from "../src/vulnerable/VulnerableWallet.sol";

contract DeployWallet is Script {
    uint256 internal constant WALLET_BALANCE = 5 ether;

    function run() external returns (VulnerableWallet vulnerableWallet) {
        vm.startBroadcast();
        // The account that deploys the wallet is also its owner.
        vulnerableWallet = new VulnerableWallet{ value: WALLET_BALANCE }(msg.sender);
        vm.stopBroadcast();

        console2.log("VulnerableWallet deployed at:", address(vulnerableWallet));
        console2.log("Wallet owner:", vulnerableWallet.owner());
        console2.log("Wallet balance, in wei:", address(vulnerableWallet).balance);
    }
}
