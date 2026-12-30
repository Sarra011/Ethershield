// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Script } from "forge-std/Script.sol";
import { console2 } from "forge-std/console2.sol";
import { VulnerableSigVault } from "../src/vulnerable/VulnerableSigVault.sol";
import { SafeSigVault } from "../src/fixed/SafeSigVault.sol";

/// @notice Local Anvil only. The deployer is also the voucher signer.
contract DeploySigVault is Script {
    function run() external {
        require(block.chainid == 31337, "Local Anvil only");
        vm.startBroadcast();
        VulnerableSigVault vulnerable = new VulnerableSigVault{ value: 5 ether }(msg.sender);
        SafeSigVault safe = new SafeSigVault{ value: 5 ether }(msg.sender);
        vm.stopBroadcast();

        console2.log("VulnerableSigVault deployed at:", address(vulnerable));
        console2.log("SafeSigVault deployed at:", address(safe));
    }
}
