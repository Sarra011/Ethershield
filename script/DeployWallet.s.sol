// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { SafeWallet } from "../src/fixed/SafeWallet.sol";
import { VulnerableWallet } from "../src/vulnerable/VulnerableWallet.sol";

contract DeployWallet is Script {
    uint256 internal constant WALLET_BALANCE = 5 ether;

    function run() external returns (VulnerableWallet vulnerableWallet, SafeWallet safeWallet) {
        vm.startBroadcast();
        // The account that deploys the wallets is also their owner.
        vulnerableWallet = new VulnerableWallet{ value: WALLET_BALANCE }(msg.sender);
        safeWallet = new SafeWallet{ value: WALLET_BALANCE }(msg.sender);
        vm.stopBroadcast();

        console2.log("VulnerableWallet deployed at:", address(vulnerableWallet));
        console2.log("SafeWallet deployed at:", address(safeWallet));
        console2.log("Wallet owner:", vulnerableWallet.owner());
        console2.log("Balance of each wallet, in wei:", WALLET_BALANCE);
    }
}
