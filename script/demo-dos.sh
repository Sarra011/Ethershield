#!/usr/bin/env bash
# DoS demo on local Anvil only. Start "anvil" in another terminal first.
set -euo pipefail
cd "$(dirname "$0")/.."
export ETH_RPC_URL=http://127.0.0.1:8545
ALICE=0x70997970C51812dc3A010C7d01b50e0d17dc79C8    # Anvil account 1
ATTACKER=0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC # Anvil account 2
BOB=0x90F79bf6EB2c4f870365E785982E1f101E93b906      # Anvil account 3

deploy() { forge create "$@" | awk '/Deployed to:/{print $NF}'; }
bid() { cast send "$AUCTION" "bid()" --value "$1" --from "$2" --unlocked; }
leader() { cast call "$AUCTION" "highestBidder()(address)"; }

# Alice bids 1 ETH, then the attacker contract outbids her with 2 ETH.
prepare() {
    AUCTION=$(deploy "$1" --broadcast --unlocked --from "$ALICE")
    bid 1ether "$ALICE" > /dev/null
    DOS=$(deploy test/Auction.t.sol:DosAttacker --broadcast --unlocked --from "$ATTACKER")
    cast send "$DOS" "attack(address)" "$AUCTION" --value 2ether --from "$ATTACKER" --unlocked \
        > /dev/null
}

echo "== Enchère vulnérable"
prepare src/vulnerable/VulnerableAuction.sol:VulnerableAuction
if bid 3ether "$BOB" > /dev/null 2>&1; then
    echo "ERREUR : Bob a pu enchérir"
    exit 1
fi
echo "Offre de Bob (3 ETH) refusée"
echo "En tête : $(leader) (contrat attaquant : $DOS)"

echo "== Enchère corrigée"
prepare src/fixed/SafeAuction.sol:SafeAuction
bid 3ether "$BOB" > /dev/null
echo "Offre de Bob (3 ETH) acceptée"
echo "En tête : $(leader) (Bob : $BOB)"
