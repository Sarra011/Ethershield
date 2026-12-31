# Access Control

## Le problème
Dans `VulnerableConfig`, `setOwner` et `setTreasury` ne vérifient pas qui appelle. Un inconnu devient propriétaire et vide le contrat.

## La correction (`SafeConfig`)
| Rôle | Ce qu'il peut faire |
|---|---|
| Administrateur (`DEFAULT_ADMIN_ROLE`) | donner et retirer les rôles |
| `TREASURY_ROLE` | changer la trésorerie |
| `SWEEPER_ROLE` | envoyer les fonds à la trésorerie |

Le changement d'administrateur se fait en deux étapes avec un délai d'un jour (`AccessControlDefaultAdminRules`). L'adresse zéro est refusée pour la trésorerie.

## Vérifier
```bash
forge test --match-path "test/Config.t.sol" -vv
forge test --match-path "test/invariants/Config.invariant.t.sol"
bash script/demo-access-control.sh   # avec anvil lancé
```
