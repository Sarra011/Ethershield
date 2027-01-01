// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { VulnerableAuction } from "../src/vulnerable/VulnerableAuction.sol";
import { SafeAuction } from "../src/fixed/SafeAuction.sol";

// No receive() function: this contract rejects every ETH refund.
contract DosAttacker {
    function attack(VulnerableAuction auction) external payable {
        auction.bid{ value: msg.value }();
    }
}

contract AuctionTest is EtherShieldTest {
    function test_Exploit_AttackerBlocksAllNewBids() public {
        VulnerableAuction auction = new VulnerableAuction();

        vm.prank(alice);
        auction.bid{ value: 1 ether }();

        DosAttacker dos = new DosAttacker();
        vm.prank(attacker);
        dos.attack{ value: 2 ether }(auction);

        // Bob offers more, but the refund to the attacker fails.
        vm.prank(bob);
        vm.expectRevert(bytes("Refund failed"));
        auction.bid{ value: 3 ether }();

        assertEq(auction.highestBidder(), address(dos));
        assertEq(auction.highestBid(), 2 ether);
        assertEq(bob.balance, INITIAL_BALANCE);
    }

    function test_Fix_SameAttackCannotBlockNewBids() public {
        SafeAuction auction = new SafeAuction();

        vm.prank(alice);
        auction.bid{ value: 1 ether }();

        DosAttacker dos = new DosAttacker();
        vm.prank(attacker);
        dos.attack{ value: 2 ether }(VulnerableAuction(address(auction)));

        // Bob can now outbid the attacker.
        vm.prank(bob);
        auction.bid{ value: 3 ether }();

        assertEq(auction.highestBidder(), bob);
        assertEq(auction.highestBid(), 3 ether);
        assertEq(auction.pendingReturns(address(dos)), 2 ether);

        // Alice collects her own refund.
        vm.prank(alice);
        auction.withdraw();

        assertEq(alice.balance, INITIAL_BALANCE);
        assertEq(auction.pendingReturns(alice), 0);
    }

    function testFuzz_SafeAuctionRefundsOutbidUser(uint256 first, uint256 second) public {
        first = bound(first, 1 wei, 10 ether);
        second = bound(second, first + 1, 20 ether);

        SafeAuction auction = new SafeAuction();

        vm.prank(alice);
        auction.bid{ value: first }();

        vm.prank(bob);
        auction.bid{ value: second }();

        assertEq(auction.highestBidder(), bob);
        assertEq(auction.pendingReturns(alice), first);
        assertEq(address(auction).balance, first + second);

        vm.prank(alice);
        auction.withdraw();

        assertEq(alice.balance, INITIAL_BALANCE);
        assertEq(address(auction).balance, second);
    }
}
