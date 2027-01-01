# ES-02 : Access Control (sévérité élevée)
- **Description :** les fonctions critiques sont publiques sans contrôle.
- **Impact :** prise de contrôle et vol des 5 ETH.
- **Cause racine :** aucune vérification de `msg.sender`.
- **Preuve :** `test_Exploit_AnyoneTakesOwnershipAndFunds`.
- **Correctif :** rôles séparés (`TREASURY_ROLE`, `SWEEPER_ROLE`) et `AccessControlDefaultAdminRules`.
- **Validation :** tests `Fix`, fuzzing des intrus, `invariant_IntrudersChangeNothing`.
- **Slither :** signale seulement l'absence de test d'adresse zéro, pas la faille critique.
- **Limites :** l'administrateur peut s'attribuer tous les rôles ; il reste un point de confiance (un multisig réduirait ce risque).
