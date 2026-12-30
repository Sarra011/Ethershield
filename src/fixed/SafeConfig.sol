// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";
import { Ownable2Step } from "@openzeppelin/contracts/access/Ownable2Step.sol";

/// @notice Fixed configuration: owner-only setters and two-step ownership transfer.
contract SafeConfig is Ownable2Step {
    address public treasury;

    error ZeroAddress();
    error TransferFailed();

    event TreasuryChanged(address indexed previousTreasury, address indexed newTreasury);

    constructor() payable Ownable(msg.sender) {
        treasury = msg.sender;
    }

    function setTreasury(address newTreasury) external onlyOwner {
        if (newTreasury == address(0)) revert ZeroAddress();
        emit TreasuryChanged(treasury, newTreasury);
        treasury = newTreasury;
    }

    function sweep() external onlyOwner {
        (bool success,) = treasury.call{ value: address(this).balance }("");
        if (!success) revert TransferFailed();
    }
}
