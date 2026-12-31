// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Test } from "forge-std/Test.sol";
import { SafeConfig } from "../../src/fixed/SafeConfig.sol";

contract ConfigHandler is Test {
    SafeConfig public immutable config;

    constructor(SafeConfig config_) {
        config = config_;
    }

    function attack(address intruder, uint8 action) external {
        // Nobody holds a key for address(0), so it cannot send a real transaction.
        if (intruder == address(0) || intruder == config.owner()) return;
        vm.prank(intruder);
        if (action % 4 == 0) {
            try config.beginDefaultAdminTransfer(intruder) { } catch { }
        } else if (action % 4 == 1) {
            try config.setTreasury(intruder) { } catch { }
        } else if (action % 4 == 2) {
            try config.sweep() { } catch { }
        } else {
            try config.acceptDefaultAdminTransfer() { } catch { }
        }
    }
}

contract ConfigInvariantTest is Test {
    SafeConfig internal config;
    ConfigHandler internal handler;

    function setUp() public {
        config = new SafeConfig{ value: 5 ether }();
        handler = new ConfigHandler(config);
        targetContract(address(handler));
    }

    function invariant_IntrudersChangeNothing() public view {
        assertEq(config.owner(), address(this));
        assertEq(config.treasury(), address(this));
        (address pendingAdmin,) = config.pendingDefaultAdmin();
        assertEq(pendingAdmin, address(0));
        assertEq(address(config).balance, 5 ether);
    }
}
