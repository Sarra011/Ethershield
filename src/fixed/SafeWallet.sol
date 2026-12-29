// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { SafeWalletHost } from "./WalletHost.sol";

/// @notice Fixed wallet: only a direct call from the owner is accepted.
/// A malicious contract in the middle becomes msg.sender and is refused.
contract SafeWallet is SafeWalletHost {
    constructor(address initialOwner) payable SafeWalletHost(initialOwner) { }

    function withdraw(address payable recipient, uint256 amount) external {
        if (msg.sender != owner) revert NotAuthorized();

        _send(recipient, amount);
    }
}
