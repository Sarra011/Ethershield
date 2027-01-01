# ES-03 : Reentrancy (sévérité critique)
- **Description :** `VulnerableVault.withdraw()` envoie l'ETH avant de remettre le solde à zéro.
- **Impact :** un attaquant qui dépose 1 ETH vide le coffre (6 ETH), dont les 5 ETH d'une autre utilisatrice.
- **Cause racine :** appel externe avant la mise à jour de l'état (ordre CEI non respecté).
- **Preuve :** `test_SameAttackSucceedsOnVulnerableAndFailsOnSafe` et `script/demo-reentrancy.sh`.
- **Correctif :** Checks-Effects-Interactions et `ReentrancyGuard` (`nonReentrant`) dans `SafeVault`.
- **Validation :** la même attaque est refusée ; `testFuzz_SafeVaultWithdraw` (256 exécutions) vérifie le retrait légitime.
- **Slither :** `reentrancy-eth` sur `VulnerableVault` (vrai positif), non signalé sur `SafeVault`. `low-level-calls` (les deux contrats) : appel voulu, résultat vérifié. `pragma` : écart avec OpenZeppelin (`^0.8.20`), accepté car la compilation utilise 0.8.24.
- **Limites :** `nonReentrant` ne protège que les fonctions qui le portent, dans ce contrat ; tests locaux uniquement (Anvil), sans audit externe.
