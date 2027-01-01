# ES-06 : tx.origin (sévérité élevée)
- **Description :** `VulnerableWallet.withdraw()` identifie le propriétaire avec `tx.origin`, c'est-à-dire le compte qui a lancé la transaction.
- **Impact :** si le propriétaire appelle un contrat piégé, celui-ci vide le portefeuille (5 ETH).
- **Cause racine :** `tx.origin` ne dit pas qui appelle le contrat ; il reste égal au propriétaire même quand un autre contrat fait l'appel.
- **Preuve :** `test_Exploit_TxOriginAllowsMaliciousRelay` (faux cadeau `claimGift()`).
- **Correctif :** `SafeWallet` vérifie `msg.sender`, donc l'appelant direct.
- **Validation :** tests `Fix` (même attaque refusée, retrait direct du propriétaire accepté) et deux tests de fuzzing (256 exécutions chacun).
- **Slither :** `tx-origin` sur `VulnerableWallet` (vrai positif, niveau Medium), non signalé sur `SafeWallet`. `low-level-calls` (les deux versions) : appel voulu, résultat vérifié.
- **Limites :** le propriétaire peut toujours signer lui-même un mauvais retrait ; si sa clé est volée, le portefeuille est perdu (un multisig réduirait ce risque).
