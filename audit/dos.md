# ES-04 : Denial of Service (sévérité élevée)
- **Description :** `VulnerableAuction.bid()` rembourse l'ancien enchérisseur pendant la nouvelle offre.
- **Impact :** un contrat qui refuse l'ETH bloque toute nouvelle offre et reste gagnant.
- **Cause racine :** le succès de `bid()` dépend d'un appel externe vers l'ancien enchérisseur.
- **Preuve :** `test_Exploit_AttackerBlocksAllNewBids` et `script/demo-dos.sh`.
- **Correctif :** paiement par retrait (`pendingReturns` et `withdraw()`).
- **Validation :** `test_Fix_SameAttackCannotBlockNewBids` et `testFuzz_SafeAuctionRefundsOutbidUser` (256 exécutions).
- **Slither :** ne signale pas le DoS. `low-level-calls` sur les deux contrats : appel voulu, résultat vérifié.
- **Limites :** chaque perdant doit retirer lui-même son argent ; l'enchère n'a ni date de fin ni paiement du vendeur, l'offre gagnante reste donc dans le contrat.
