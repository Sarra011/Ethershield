// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { ECDSA } from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import { EIP712 } from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";

/// @notice Fixed vault: EIP-712 domain (chain id + contract), nonce and deadline.
contract SafeSigVault is EIP712 {
    bytes32 public constant CLAIM_TYPEHASH =
        keccak256("Claim(address recipient,uint256 amount,uint256 nonce,uint256 deadline)");

    address public immutable signer;
    mapping(address => uint256) public nonces;

    error InvalidSignature();
    error SignatureExpired();
    error TransferFailed();
    error NotSigner();

    event Claimed(address indexed recipient, uint256 amount, uint256 nonce);

    event VouchersCancelled(address indexed recipient, uint256 newNonce);

    event Funded(address indexed from, uint256 amount);

    constructor(address signer_) payable EIP712("EtherShield SigVault", "1") {
        require(signer_ != address(0), "Zero signer");
        signer = signer_;
    }

    receive() external payable {
        emit Funded(msg.sender, msg.value);
    }

    function claim(uint256 amount, uint256 deadline, bytes calldata signature) external {
        if (block.timestamp > deadline) revert SignatureExpired();

        uint256 nonce = nonces[msg.sender];
        if (ECDSA.recover(claimDigest(msg.sender, amount, nonce, deadline), signature) != signer) {
            revert InvalidSignature();
        }

        // Effects before interaction: the voucher is consumed first.
        nonces[msg.sender] = nonce + 1;
        emit Claimed(msg.sender, amount, nonce);

        (bool success,) = payable(msg.sender).call{ value: amount }("");
        if (!success) revert TransferFailed();
    }

    /// @notice Lets the signer revoke every unused voucher of one recipient.
    function cancelVouchers(address recipient) external {
        if (msg.sender != signer) revert NotSigner();
        uint256 newNonce = ++nonces[recipient];
        emit VouchersCancelled(recipient, newNonce);
    }

    function claimDigest(address recipient, uint256 amount, uint256 nonce, uint256 deadline)
        public
        view
        returns (bytes32)
    {
        return _hashTypedDataV4(
            keccak256(abi.encode(CLAIM_TYPEHASH, recipient, amount, nonce, deadline))
        );
    }
}
