# ES-04 : Signature Replay (sévérité élevée)
- **Description :** le message signé ne contient que le destinataire et le montant.
- **Impact :** une autorisation de 1 ETH permet de vider les 5 ETH.
- **Cause racine :** aucun usage unique, aucune expiration, aucun lien au contrat ni à la chaîne.
- **Preuve :** `test_Exploit_SameSignatureDrainsVault`.
- **Correctif :** EIP-712, nonce et expiration.
- **Validation :** tests `Fix` (annulation, signature malléable), fuzzing du montant, `invariant_NeverPaysMoreThanAuthorized`.
- **Slither :** signale `arbitrary-send-eth` sans nommer le rejeu ; `timestamp` sur `SafeSigVault` est un faux positif.
- **Limites :** la clé du signataire reste critique ; l'annulation d'un bon peut être devancée par son utilisation (front-running) ; les signataires contrats (EIP-1271) ne sont pas gérés.
