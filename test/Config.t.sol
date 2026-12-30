// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { SafeConfig } from "../src/fixed/SafeConfig.sol";
import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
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

    function testFuzz_Fix_NonOwnerCannotChangeAnything(address intruder) public {
        vm.assume(intruder != owner);
        vm.prank(owner);
        SafeConfig config = new SafeConfig{ value: FUNDS }();
        bytes memory denied =
            abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, intruder);

        vm.startPrank(intruder);
        vm.expectRevert(denied);
        config.transferOwnership(intruder);
        vm.expectRevert(denied);
        config.setTreasury(intruder);
        vm.expectRevert(denied);
        config.sweep();
        vm.stopPrank();

        assertEq(config.owner(), owner);
        assertEq(config.treasury(), owner);
        assertEq(address(config).balance, FUNDS);
    }

    function test_Fix_OwnershipNeedsAcceptance() public {
        vm.prank(owner);
        SafeConfig config = new SafeConfig();

        vm.prank(owner);
        config.transferOwnership(alice);
        assertEq(config.owner(), owner);

        vm.prank(alice);
        config.acceptOwnership();
        assertEq(config.owner(), alice);
    }

    function test_Fix_OwnerCanSweepToTreasury() public {
        vm.prank(owner);
        SafeConfig config = new SafeConfig{ value: FUNDS }();

        vm.startPrank(owner);
        config.setTreasury(alice);
        config.sweep();
        vm.stopPrank();

        assertEq(alice.balance, INITIAL_BALANCE + FUNDS);
    }

    function test_Fix_ZeroTreasuryIsRejected() public {
        SafeConfig config = new SafeConfig();

        vm.expectRevert(SafeConfig.ZeroAddress.selector);
        config.setTreasury(address(0));
    }
}
