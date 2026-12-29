// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract SafeVault is ReentrancyGuard {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external nonReentrant {
        uint256 amount = balances[msg.sender];

        require(amount > 0, "Insufficient balance");

        // Effects: update the state before transferring ETH.
        balances[msg.sender] = 0;

        // Interaction: transfer ETH after updating the state.
        (bool success,) = payable(msg.sender).call{ value: amount }("");

        require(success, "Transfer failed");
    }
}

