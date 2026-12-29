// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { VulnerableVault } from "../src/vulnerable/VulnerableVault.sol";
import { SafeVault } from "../src/fixed/SafeVault.sol";

interface IVault {
    function deposit() external payable;
    function withdraw() external;
}

contract ReentrantAttacker {
    IVault private immutable vault;

    uint256 private reentries;
    uint256 private constant MAX_REENTRIES = 2;

    constructor(IVault vault_) {
        vault = vault_;
    }

    function attack() external payable {
        vault.deposit{ value: msg.value }();
        vault.withdraw();
    }

    receive() external payable {
        if (reentries < MAX_REENTRIES && address(vault).balance >= 1 ether) {
            reentries++;
            vault.withdraw();
        }
    }
}

contract ReentrancyTest is EtherShieldTest {
    function test_SameAttackSucceedsOnVulnerableAndFailsOnSafe() public {
        vm.deal(address(this), 10 ether);

        VulnerableVault vulnerableVault = new VulnerableVault();

        vm.prank(alice);
        vulnerableVault.deposit{ value: 5 ether }();

        ReentrantAttacker vulnerableAttacker =
            new ReentrantAttacker(IVault(address(vulnerableVault)));

        vulnerableAttacker.attack{ value: 1 ether }();

        assertEq(address(vulnerableAttacker).balance, 3 ether);
        assertEq(address(vulnerableVault).balance, 3 ether);
        assertEq(vulnerableVault.balances(address(vulnerableAttacker)), 0);

        SafeVault safeVault = new SafeVault();

        vm.prank(alice);
        safeVault.deposit{ value: 5 ether }();

        ReentrantAttacker safeAttacker = new ReentrantAttacker(IVault(address(safeVault)));

        vm.expectRevert();
        safeAttacker.attack{ value: 1 ether }();

        assertEq(address(safeAttacker).balance, 0);
        assertEq(address(safeVault).balance, 5 ether);
        assertEq(safeVault.balances(address(safeAttacker)), 0);
    }

    function testFuzz_SafeVaultWithdraw(uint256 depositAmount) public {
        depositAmount = bound(depositAmount, 1 wei, 10 ether);

        SafeVault safeVault = new SafeVault();

        uint256 initialAliceBalance = alice.balance;

        vm.prank(alice);
        safeVault.deposit{ value: depositAmount }();

        assertEq(safeVault.balances(alice), depositAmount);
        assertEq(address(safeVault).balance, depositAmount);

        vm.prank(alice);
        safeVault.withdraw();

        assertEq(safeVault.balances(alice), 0);
        assertEq(address(safeVault).balance, 0);
        assertEq(alice.balance, initialAliceBalance);
    }
}
