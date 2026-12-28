// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @notice Minimal shared game state. The intentionally unsafe disclosure is in
/// VulnerableGuessGame, not in this host.
abstract contract GuessGameHost {
    address public immutable gameOwner;
    bool public roundFinished;
    address public winner;

    error OnlyGameOwner();
    error RoundAlreadyFinished();

    constructor() {
        gameOwner = msg.sender;
    }

    modifier onlyGameOwner() {
        if (msg.sender != gameOwner) revert OnlyGameOwner();
        _;
    }
}
