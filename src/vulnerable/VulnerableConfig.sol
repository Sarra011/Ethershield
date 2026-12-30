// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @notice INTENTIONALLY VULNERABLE: critical setters have no permission check.
contract VulnerableConfig {
    address public owner;
    address public treasury;

    error OnlyOwner();
    error TransferFailed();

    constructor() payable {
        owner = msg.sender;
        treasury = msg.sender;
    }

    /// @dev Missing check: anyone can become the owner.
    function setOwner(address newOwner) external {
        owner = newOwner;
    }

    /// @dev Missing check: anyone can redirect the funds.
    function setTreasury(address newTreasury) external {
        treasury = newTreasury;
    }

    function sweep() external {
        if (msg.sender != owner) revert OnlyOwner();
        (bool success,) = treasury.call{ value: address(this).balance }("");
        if (!success) revert TransferFailed();
    }
}
