# ES-05 : Front-running / MEV (sévérité élevée)
- **Description :** `VulnerableGuessGame.guess()` paie le premier joueur qui envoie la bonne réponse, visible par tous avant d'être incluse dans un bloc.
- **Impact :** l'attaquant copie la réponse d'Alice, paie plus de frais, passe avant elle et prend les 5 ETH.
- **Cause racine :** le gain dépend de l'ordre des transactions et une réponse copiée reste valable ; de plus, `winningNumber` est publique.
- **Preuve :** `test_Exploit_PublicAnswerAllowsFrontRunnerToWinFirst` et `script/demo-front-running.sh`.
- **Correctif :** commit-reveal dans `SafeGuessGame` ; le hash contient l'adresse du joueur et les engagements ferment avant la publication de la réponse.
- **Validation :** tests `Fix` (copie refusée, engagement tardif refusé) et deux tests de fuzzing (256 exécutions chacun).
- **Slither :** ne signale pas le front-running. `arbitrary-send-eth` sur `VulnerableGuessGame` : faux positif, le contrat doit payer le gagnant. `low-level-calls` (les deux contrats) : appel voulu, résultat vérifié.
- **Limites :** simulation sur un seul nœud local ; si deux joueurs ont la bonne réponse, le premier qui la révèle gagne ; la cagnotte reste bloquée si personne ne gagne ou si le propriétaire ne révèle rien.
