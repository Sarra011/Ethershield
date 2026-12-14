// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Test } from "forge-std/Test.sol";

abstract contract EtherShieldTest is Test {
    address internal owner;
    address internal alice;
    address internal bob;
    address internal attacker;

    uint256 internal constant INITIAL_BALANCE = 100 ether;

    function setUp() public virtual {
        owner = makeAddr("owner");
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        attacker = makeAddr("attacker");

        vm.deal(owner, INITIAL_BALANCE);
        vm.deal(alice, INITIAL_BALANCE);
        vm.deal(bob, INITIAL_BALANCE);
        vm.deal(attacker, INITIAL_BALANCE);
    }
}
