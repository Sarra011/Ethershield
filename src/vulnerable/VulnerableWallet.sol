// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { WalletHost } from "./WalletHost.sol";

/// @notice Deliberately vulnerable: tx.origin is still the owner when the owner
/// is tricked into calling a malicious contract, which then calls this wallet.
contract VulnerableWallet is WalletHost {
    constructor(address initialOwner) payable WalletHost(initialOwner) { }

    function withdraw(address payable recipient, uint256 amount) external {
        if (tx.origin != owner) revert NotAuthorized();

        _send(recipient, amount);
    }
}
