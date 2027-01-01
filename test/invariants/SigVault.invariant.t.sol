// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Test } from "forge-std/Test.sol";
import { SafeSigVault } from "../../src/fixed/SafeSigVault.sol";

contract SigVaultHandler is Test {
    SafeSigVault public immutable vault;
    uint256 private immutable signerKey;

    uint256 public authorized;
    bytes private lastSignature;
    uint256 private lastAmount;

    constructor(SafeSigVault vault_, uint256 signerKey_) {
        vault = vault_;
        signerKey = signerKey_;
    }

    receive() external payable { }

    function claimNewVoucher(uint96 seed) external {
        uint256 amount = bound(seed, 0, 1 ether);
        if (amount > address(vault).balance) return;
        bytes32 digest = vault.claimDigest(
            address(this), amount, vault.nonces(address(this)), type(uint256).max
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);
        lastSignature = abi.encodePacked(r, s, v);
        lastAmount = amount;
        authorized += amount;
        vault.claim(amount, type(uint256).max, lastSignature);
    }

    function replayLastVoucher() external {
        if (lastSignature.length == 0) return;
        try vault.claim(lastAmount, type(uint256).max, lastSignature) { } catch { }
    }
}

contract SigVaultInvariantTest is Test {
    uint256 internal constant FUNDS = 100 ether;
    SafeSigVault internal vault;
    SigVaultHandler internal handler;

    function setUp() public {
        (address signer, uint256 key) = makeAddrAndKey("signer");
        vault = new SafeSigVault{ value: FUNDS }(signer);
        handler = new SigVaultHandler(vault, key);
        targetContract(address(handler));
    }

    function invariant_NeverPaysMoreThanAuthorized() public view {
        assertEq(FUNDS - address(vault).balance, handler.authorized());
    }
}
