// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { SafeGuessGameHost } from "./GuessGameHost.sol";

/// @notice Commit-reveal game, in three phases:
/// 1. players commit a sealed guess, 2. the owner reveals the answer,
/// 3. players reveal their guess. Nobody can commit after phase 1.
contract SafeGuessGame is SafeGuessGameHost {
    bytes32 public immutable answerCommitment;
    uint256 public immutable commitDeadline;

    bool public answerRevealed;
    uint8 public winningNumber;
    mapping(address => bytes32) public commitments;

    error CommitPhaseClosed();
    error CommitPhaseOpen();
    error AlreadyCommitted();
    error InvalidCommitment();
    error AnswerNotRevealed();

    event GuessCommitted(address indexed player, bytes32 commitment);
    event AnswerRevealed(uint8 answer);
    event GuessRevealed(address indexed player, uint8 guess, bool correct);

    /// @dev answerCommitment_ is keccak256(abi.encode(answer, salt)).
    constructor(bytes32 answerCommitment_, uint256 commitBlocks) payable {
        answerCommitment = answerCommitment_;
        commitDeadline = block.number + commitBlocks;
    }

    /// @dev commitment is keccak256(abi.encode(player, guess, salt)).
    function commitGuess(bytes32 commitment) external {
        if (block.number > commitDeadline) revert CommitPhaseClosed();
        if (commitment == bytes32(0)) revert InvalidCommitment();
        if (commitments[msg.sender] != bytes32(0)) revert AlreadyCommitted();

        commitments[msg.sender] = commitment;
        emit GuessCommitted(msg.sender, commitment);
    }

    function revealAnswer(uint8 answer, bytes32 salt) external onlyGameOwner {
        if (block.number <= commitDeadline) revert CommitPhaseOpen();
        if (keccak256(abi.encode(answer, salt)) != answerCommitment) revert InvalidCommitment();

        answerRevealed = true;
        winningNumber = answer;
        emit AnswerRevealed(answer);
    }

    function revealGuess(uint8 guess, bytes32 salt) external {
        if (!answerRevealed) revert AnswerNotRevealed();
        if (roundFinished) revert RoundAlreadyFinished();
        if (keccak256(abi.encode(msg.sender, guess, salt)) != commitments[msg.sender]) {
            revert InvalidCommitment();
        }

        bool correct = guess == winningNumber;
        emit GuessRevealed(msg.sender, guess, correct);

        if (correct) {
            roundFinished = true;
            winner = msg.sender;

            (bool success,) = payable(msg.sender).call{ value: address(this).balance }("");
            require(success, "Transfer failed");
        }
    }
}
