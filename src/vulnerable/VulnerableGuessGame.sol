// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { GuessGameHost } from "./GuessGameHost.sol";

/// @notice Deliberately vulnerable teaching game.
/// The answer is public, so anyone can read it and take the prize by getting
/// their transaction included before the honest player's one.
contract VulnerableGuessGame is GuessGameHost {
    uint8 public immutable winningNumber;

    event Guessed(address indexed player, uint8 guess, bool correct);

    /// @dev The ETH sent at deployment is the prize.
    constructor(uint8 answer) payable {
        require(answer > 0 && answer <= 100, "Answer out of range");
        winningNumber = answer;
    }

    function guess(uint8 number) external {
        if (roundFinished) revert RoundAlreadyFinished();

        bool correct = number == winningNumber;
        emit Guessed(msg.sender, number, correct);

        if (correct) {
            roundFinished = true;
            winner = msg.sender;

            (bool success,) = payable(msg.sender).call{ value: address(this).balance }("");
            require(success, "Transfer failed");
        }
    }
}
