// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { EtherShieldTest } from "./helpers/EtherShieldTest.sol";
import { VulnerableSigVault } from "../src/vulnerable/VulnerableSigVault.sol";
import { SafeSigVault } from "../src/fixed/SafeSigVault.sol";
import { ECDSA } from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import { MessageHashUtils } from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

contract SigVaultTest is EtherShieldTest {
    uint256 internal constant FUNDS = 5 ether;

    address internal signer;
    uint256 internal signerKey;

    function setUp() public override {
        super.setUp();
        (signer, signerKey) = makeAddrAndKey("signer");
    }

    function test_Exploit_SameSignatureDrainsVault() public {
        VulnerableSigVault vault = new VulnerableSigVault{ value: FUNDS }(signer);
        // The signer authorizes ONE payment of 1 ETH.
        bytes memory signature = _signLegacy(alice, 1 ether);

        vm.startPrank(alice);
        for (uint256 i; i < 5; i++) {
            vault.claim(1 ether, signature);
        }
        vm.stopPrank();

        assertEq(alice.balance, INITIAL_BALANCE + FUNDS);
        assertEq(address(vault).balance, 0);
    }

    function test_Fix_ReplayIsRejected() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = _sign(vault, alice, 1 ether, deadline);

        vm.startPrank(alice);
        vault.claim(1 ether, deadline, signature);
        vm.expectRevert(SafeSigVault.InvalidSignature.selector);
        vault.claim(1 ether, deadline, signature);
        vm.stopPrank();

        assertEq(address(vault).balance, FUNDS - 1 ether);
    }

    function test_Fix_ExpiredSignatureIsRejected() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = _sign(vault, alice, 1 ether, deadline);

        vm.warp(deadline + 1);
        vm.expectRevert(SafeSigVault.SignatureExpired.selector);
        vm.prank(alice);
        vault.claim(1 ether, deadline, signature);
    }

    function test_Fix_SignatureIsBoundToOneContract() public {
        SafeSigVault first = new SafeSigVault{ value: FUNDS }(signer);
        SafeSigVault second = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = _sign(first, alice, 1 ether, deadline);

        vm.expectRevert(SafeSigVault.InvalidSignature.selector);
        vm.prank(alice);
        second.claim(1 ether, deadline, signature);
    }

    function test_Fix_SignatureIsBoundToOneChain() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = _sign(vault, alice, 1 ether, deadline);

        vm.chainId(block.chainid + 1);
        vm.expectRevert(SafeSigVault.InvalidSignature.selector);
        vm.prank(alice);
        vault.claim(1 ether, deadline, signature);
    }

    function testFuzz_Fix_AmountCannotBeChanged(uint256 amount) public {
        vm.assume(amount != 1 ether);
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = _sign(vault, alice, 1 ether, deadline);

        vm.expectRevert(SafeSigVault.InvalidSignature.selector);
        vm.prank(alice);
        vault.claim(amount, deadline, signature);
    }

    function test_Fix_UnknownSignerIsRejected() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 digest = vault.claimDigest(attacker, 1 ether, 0, deadline);
        (, uint256 attackerKey) = makeAddrAndKey("forger");
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(attackerKey, digest);

        vm.expectRevert(SafeSigVault.InvalidSignature.selector);
        vm.prank(attacker);
        vault.claim(1 ether, deadline, abi.encodePacked(r, s, v));
    }

    function test_Fix_NewSignatureWorksAfterFirstClaim() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;

        vm.startPrank(alice);
        vault.claim(1 ether, deadline, _sign(vault, alice, 1 ether, deadline));
        vault.claim(1 ether, deadline, _sign(vault, alice, 1 ether, deadline));
        vm.stopPrank();

        assertEq(vault.nonces(alice), 2);
        assertEq(alice.balance, INITIAL_BALANCE + 2 ether);
    }

    function test_Fix_CancelledVoucherIsRejected() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes memory signature = _sign(vault, alice, 1 ether, deadline);

        vm.prank(signer);
        vault.cancelVouchers(alice);

        vm.expectRevert(SafeSigVault.InvalidSignature.selector);
        vm.prank(alice);
        vault.claim(1 ether, deadline, signature);
    }

    function test_Fix_OnlySignerCanCancel() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);

        vm.expectRevert(SafeSigVault.NotSigner.selector);
        vm.prank(attacker);
        vault.cancelVouchers(alice);
    }

    function test_Fix_VaultCanBeRefilled() public {
        SafeSigVault vault = new SafeSigVault(signer);

        vm.prank(bob);
        (bool success,) = address(vault).call{ value: 2 ether }("");

        assertTrue(success);
        assertEq(address(vault).balance, 2 ether);
    }

    function test_Fix_MalleableSignatureIsRejected() public {
        SafeSigVault vault = new SafeSigVault{ value: FUNDS }(signer);
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 digest = vault.claimDigest(alice, 1 ether, 0, deadline);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);

        // Second mathematically valid form of the same signature (secp256k1 order - s).
        uint256 order = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141;
        bytes32 otherS = bytes32(order - uint256(s));
        uint8 otherV = v == 27 ? 28 : 27;
        assertEq(ecrecover(digest, otherV, r, otherS), signer);

        vm.expectRevert(abi.encodeWithSelector(ECDSA.ECDSAInvalidSignatureS.selector, otherS));
        vm.prank(alice);
        vault.claim(1 ether, deadline, abi.encodePacked(r, otherS, otherV));
    }

    function _sign(SafeSigVault vault, address recipient, uint256 amount, uint256 deadline)
        internal
        view
        returns (bytes memory)
    {
        bytes32 digest = vault.claimDigest(recipient, amount, vault.nonces(recipient), deadline);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);
        return abi.encodePacked(r, s, v);
    }

    function _signLegacy(address recipient, uint256 amount) internal view returns (bytes memory) {
        bytes32 digest =
            MessageHashUtils.toEthSignedMessageHash(keccak256(abi.encode(recipient, amount)));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);
        return abi.encodePacked(r, s, v);
    }
}
