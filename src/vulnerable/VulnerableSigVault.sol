// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { ECDSA } from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import { MessageHashUtils } from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

/// @notice INTENTIONALLY VULNERABLE: a signed voucher can be used again and again.
/// The signed message has no nonce, no deadline, no chain id and no contract address.
contract VulnerableSigVault {
    address public immutable signer;

    error InvalidSignature();
    error TransferFailed();

    constructor(address signer_) payable {
        signer = signer_;
    }

    function claim(uint256 amount, bytes calldata signature) external {
        bytes32 digest =
            MessageHashUtils.toEthSignedMessageHash(keccak256(abi.encode(msg.sender, amount)));
        if (ECDSA.recover(digest, signature) != signer) revert InvalidSignature();

        (bool success,) = payable(msg.sender).call{ value: amount }("");
        if (!success) revert TransferFailed();
    }
}
