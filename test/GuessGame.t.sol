// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { SafeGuessGame } from "../src/fixed/SafeGuessGame.sol";
import { GuessGameHost } from "../src/vulnerable/GuessGameHost.sol";
import { VulnerableGuessGame } from "../src/vulnerable/VulnerableGuessGame.sol";

contract GuessGameTest is EtherShieldTest {
    uint8 internal constant ANSWER = 42;
    uint256 internal constant PRIZE = 5 ether;
    uint256 internal constant COMMIT_BLOCKS = 10;
    bytes32 internal constant ANSWER_SALT = keccak256("answer salt");
    bytes32 internal constant ALICE_SALT = keccak256("alice salt");

    function test_Exploit_PublicAnswerAllowsFrontRunnerToWinFirst() public {
        VulnerableGuessGame game = new VulnerableGuessGame{ value: PRIZE }(ANSWER);

        // Alice's correct guess is still pending. The attacker reads the answer
        // and gets a transaction included before hers.
        uint8 observedAnswer = game.winningNumber();

        vm.prank(attacker);
        game.guess(observedAnswer);

        // Alice's transaction is executed second: she is too late.
        vm.expectRevert(GuessGameHost.RoundAlreadyFinished.selector);
        vm.prank(alice);
        game.guess(ANSWER);

        assertEq(game.winner(), attacker);
        assertEq(attacker.balance, INITIAL_BALANCE + PRIZE);
        assertEq(alice.balance, INITIAL_BALANCE);
        assertEq(address(game).balance, 0);
    }

    function test_Fix_CommitmentIsBoundToPlayerAndCannotBeCopied() public {
        SafeGuessGame game = _deploySafeGame();
        bytes32 aliceCommitment = _commitment(alice, ANSWER, ALICE_SALT);

        // The attacker copies Alice's pending commitment and goes first.
        vm.prank(attacker);
        game.commitGuess(aliceCommitment);
        vm.prank(alice);
        game.commitGuess(aliceCommitment);

        _revealAnswer(game);

        // The attacker copies Alice's pending reveal and goes first: refused.
        vm.expectRevert(SafeGuessGame.InvalidCommitment.selector);
        vm.prank(attacker);
        game.revealGuess(ANSWER, ALICE_SALT);

        vm.prank(alice);
        game.revealGuess(ANSWER, ALICE_SALT);

        assertEq(game.winner(), alice);
        assertEq(alice.balance, INITIAL_BALANCE + PRIZE);
        assertEq(attacker.balance, INITIAL_BALANCE);
        assertEq(address(game).balance, 0);
    }

    function test_Fix_CannotCommitAfterAnswerIsKnown() public {
        SafeGuessGame game = _deploySafeGame();

        _revealAnswer(game);

        uint8 observedAnswer = game.winningNumber();
        assertEq(observedAnswer, ANSWER);

        vm.expectRevert(SafeGuessGame.CommitPhaseClosed.selector);
        vm.prank(attacker);
        game.commitGuess(_commitment(attacker, observedAnswer, "attacker salt"));

        assertFalse(game.roundFinished());
        assertEq(address(game).balance, PRIZE);
    }

    function testFuzz_FixedGameRejectsWrongGuess(uint8 guess, bytes32 salt) public {
        vm.assume(guess != ANSWER);
        SafeGuessGame game = _deploySafeGame();

        vm.prank(alice);
        game.commitGuess(_commitment(alice, guess, salt));

        _revealAnswer(game);

        vm.prank(alice);
        game.revealGuess(guess, salt);

        assertFalse(game.roundFinished());
        assertEq(game.winner(), address(0));
        assertEq(address(game).balance, PRIZE);
    }

    function testFuzz_FixedCommitmentCannotBeRevealedByAnotherAddress(
        address impostor,
        uint8 guess,
        bytes32 salt
    ) public {
        vm.assume(impostor != alice);
        SafeGuessGame game = _deploySafeGame();

        // The impostor copies Alice's commitment, then her reveal.
        vm.prank(impostor);
        game.commitGuess(_commitment(alice, guess, salt));

        _revealAnswer(game);

        vm.expectRevert(SafeGuessGame.InvalidCommitment.selector);
        vm.prank(impostor);
        game.revealGuess(guess, salt);

        assertFalse(game.roundFinished());
        assertEq(address(game).balance, PRIZE);
    }

    function _deploySafeGame() internal returns (SafeGuessGame) {
        bytes32 answerCommitment = keccak256(abi.encode(ANSWER, ANSWER_SALT));
        return new SafeGuessGame{ value: PRIZE }(answerCommitment, COMMIT_BLOCKS);
    }

    function _commitment(address player, uint8 guess, bytes32 salt)
        internal
        pure
        returns (bytes32)
    {
        return keccak256(abi.encode(player, guess, salt));
    }

    /// @dev Moves past the commit deadline, then publishes the answer.
    function _revealAnswer(SafeGuessGame game) internal {
        vm.roll(game.commitDeadline() + 1);
        game.revealAnswer(ANSWER, ANSWER_SALT);
    }
}
