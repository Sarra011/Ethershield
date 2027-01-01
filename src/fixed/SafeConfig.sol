// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {
    AccessControlDefaultAdminRules
} from "@openzeppelin/contracts/access/extensions/AccessControlDefaultAdminRules.sol";

/// @notice Fixed configuration: separate roles and a delayed two-step admin transfer.
/// The admin grants roles; each critical action needs its own role.
contract SafeConfig is AccessControlDefaultAdminRules {
    bytes32 public constant TREASURY_ROLE = keccak256("TREASURY_ROLE");
    bytes32 public constant SWEEPER_ROLE = keccak256("SWEEPER_ROLE");

    address public treasury;

    error ZeroAddress();
    error TransferFailed();

    event TreasuryChanged(address indexed previousTreasury, address indexed newTreasury);

    constructor() payable AccessControlDefaultAdminRules(1 days, msg.sender) {
        treasury = msg.sender;
        _grantRole(TREASURY_ROLE, msg.sender);
        _grantRole(SWEEPER_ROLE, msg.sender);
    }

    function setTreasury(address newTreasury) external onlyRole(TREASURY_ROLE) {
        if (newTreasury == address(0)) revert ZeroAddress();
        emit TreasuryChanged(treasury, newTreasury);
        treasury = newTreasury;
    }

    function sweep() external onlyRole(SWEEPER_ROLE) {
        (bool success,) = treasury.call{ value: address(this).balance }("");
        if (!success) revert TransferFailed();
    }
}
