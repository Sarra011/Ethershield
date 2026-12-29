// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @notice Minimal wallet host: an owner, a balance and a transfer helper.
/// Each wallet version decides who is allowed to withdraw.
abstract contract WalletHost {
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
