# Signature Replay

## Le problème
Le signataire signe un bon : « Alice peut recevoir 1 ETH ». `VulnerableSigVault` vérifie la signature mais ne note jamais qu'elle a servi. Alice la présente cinq fois et reçoit 5 ETH.

## La correction (`SafeSigVault`)
| Protection | Rôle |
|---|---|
| Nonce | le bon ne sert qu'une fois |
| Deadline | le bon expire |
| Domaine EIP-712 | le bon ne vaut que sur ce contrat et cette chaîne |

Le signataire peut aussi annuler les bons non utilisés avec `cancelVouchers`, et le coffre peut être rechargé.

## Vérifier
```bash
forge test --match-path "test/SigVault.t.sol" -vv
forge test --match-path "test/invariants/SigVault.invariant.t.sol"
bash script/demo-signature-replay.sh   # avec anvil lancé
```
