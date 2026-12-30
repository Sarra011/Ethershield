# Access Control

## Le problème
Dans `VulnerableConfig`, `setOwner` et `setTreasury` ne vérifient pas qui appelle. Un inconnu devient propriétaire et vide le contrat.

## La correction (`SafeConfig`)
- `onlyOwner` : seules les actions du propriétaire sont acceptées.
- `Ownable2Step` : le nouveau propriétaire doit accepter, ce qui évite un transfert vers une mauvaise adresse.
- Refus de l'adresse zéro pour la trésorerie.

## Vérifier
```bash
forge test --match-path "test/Config.t.sol" -vv
forge test --match-path "test/invariants/Config.invariant.t.sol"
bash script/demo-access-control.sh   # avec anvil lancé
```
