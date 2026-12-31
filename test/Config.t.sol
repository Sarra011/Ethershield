// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { SafeConfig } from "../src/fixed/SafeConfig.sol";
import { IAccessControl } from "@openzeppelin/contracts/access/IAccessControl.sol";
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

        _expectDenied(intruder, config.TREASURY_ROLE());
        vm.prank(intruder);
        config.setTreasury(intruder);

        _expectDenied(intruder, config.SWEEPER_ROLE());
        vm.prank(intruder);
        config.sweep();

        assertEq(config.treasury(), owner);
        assertEq(address(config).balance, FUNDS);
    }

    function test_Fix_OwnershipNeedsAcceptance() public {
        vm.prank(owner);
        SafeConfig config = new SafeConfig();

        vm.prank(owner);
        config.beginDefaultAdminTransfer(alice);
        assertEq(config.owner(), owner);

        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(alice);
        config.acceptDefaultAdminTransfer();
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

    function test_Fix_RolesAreSeparated() public {
        vm.prank(owner);
        SafeConfig config = new SafeConfig{ value: FUNDS }();
        bytes32 sweeper = config.SWEEPER_ROLE();
        vm.prank(owner);
        config.grantRole(sweeper, bob);

        _expectDenied(bob, config.TREASURY_ROLE());
        vm.prank(bob);
        config.setTreasury(bob);

        vm.prank(bob);
        config.sweep();
        assertEq(owner.balance, INITIAL_BALANCE); // paid at deployment, received back
    }

    function test_Fix_RevokedRoleLosesAccess() public {
        vm.prank(owner);
        SafeConfig config = new SafeConfig();
        bytes32 sweeper = config.SWEEPER_ROLE();
        vm.prank(owner);
        config.revokeRole(sweeper, owner);

        _expectDenied(owner, sweeper);
        vm.prank(owner);
        config.sweep();
    }

    function test_Fix_AdminCannotRenounceInOneStep() public {
        vm.prank(owner);
        SafeConfig config = new SafeConfig();
        bytes32 admin = config.DEFAULT_ADMIN_ROLE();

        vm.expectRevert();
        vm.prank(owner);
        config.renounceRole(admin, owner);
        assertEq(config.owner(), owner);
    }

    function _expectDenied(address account, bytes32 role) internal {
        vm.expectRevert(
            abi.encodeWithSelector(
                IAccessControl.AccessControlUnauthorizedAccount.selector, account, role
            )
        );
    }
}
