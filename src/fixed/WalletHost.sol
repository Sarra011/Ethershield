// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @notice Same minimal host as the vulnerable version: owner, balance, transfer helper.
/// SafeWallet decides who is allowed to withdraw.
abstract contract SafeWalletHost {
    address public immutable owner;

    error NotAuthorized();
    error TransferFailed();

    constructor(address initialOwner) {
        require(initialOwner != address(0), "Zero owner");
        owner = initialOwner;
    }

    receive() external payable { }

    function _send(address payable recipient, uint256 amount) internal {
        (bool success,) = recipient.call{ value: amount }("");
        if (!success) revert TransferFailed();
    }
}
