#!/usr/bin/env bash
# Reentrancy demo on local Anvil only. Start "anvil" in another terminal first.
set -euo pipefail
cd "$(dirname "$0")/.."
export ETH_RPC_URL=http://127.0.0.1:8545
ALICE=0x70997970C51812dc3A010C7d01b50e0d17dc79C8    # Anvil account 1
ATTACKER=0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC # Anvil account 2

deploy() { forge create "$@" | awk '/Deployed to:/{print $NF}'; }
balance() { cast balance "$1" --ether; }

# Deploy a vault, let Alice deposit 5 ETH, then deploy an attacker contract.
prepare() {
    VAULT=$(deploy "$1" --broadcast --unlocked --from "$ALICE")
    cast send "$VAULT" "deposit()" --value 5ether --from "$ALICE" --unlocked > /dev/null
    THIEF=$(deploy test/Reentrancy.t.sol:ReentrantAttacker --broadcast --unlocked \
        --from "$ATTACKER" --constructor-args "$VAULT")
}

attack() { cast send "$THIEF" "attack()" --value 1ether --from "$ATTACKER" --unlocked; }

echo "== Contrat vulnérable"
prepare src/vulnerable/VulnerableVault.sol:VulnerableVault
echo "Avant : coffre $(balance "$VAULT") ETH"
attack > /dev/null
echo "Après : coffre $(balance "$VAULT") ETH, attaquant $(balance "$THIEF") ETH"

echo "== Contrat corrigé"
prepare src/fixed/SafeVault.sol:SafeVault
echo "Avant : coffre $(balance "$VAULT") ETH"
if attack > /dev/null 2>&1; then
    echo "ERREUR : l'attaque a réussi"
    exit 1
fi
echo "Attaque refusée : coffre $(balance "$VAULT") ETH"
