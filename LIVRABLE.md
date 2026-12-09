# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public : https://github.com/louisGit0/sauvegardes-equipe
- Participant 1 · Nom : Soudy · Prénom : Louis · Compte GitHub : louisGit0
- Participant 2 · Aucun (travail individuel, arrivée en retard)

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA

- Consigne donnée : ajouter Inscriptions aux services et accepter un quatrième argument facultatif (journal des restaurations). GO seulement si la restauration de l'identifiant exact de la dernière sauvegarde d'Inscriptions a réussi ; STOP si la preuve manque, concerne un autre identifiant ou indique un échec.
- Contraintes à préserver : garder les trois arguments existants, ne pas casser les tests de Portail et Connexion, garder les codes de sortie 0 / 1 / 2.
- Proposition retenue après relecture du diff : le script mémorise l'identifiant de la dernière sauvegarde d'Inscriptions, puis cherche une restauration de cet identifiant dans le même environnement. Sans journal des restaurations, le contrôle répond STOP (preuve manquante) au lieu de GO.
- Tests exécutés : `bash tests/test-controle.sh` → 3 OK, code 0 ; `bash tests/test-restauration.sh` → 3 OK, code 0. Le même test de restauration échouait sur la base fournie (code 1).

### Q2 · Commits et pull request

- Travail individuel (voir README) : les deux rôles ont été tenus par `louisGit0`.
  - `7775d0b` · ajout de `tests/test-restauration.sh` (trois cas : ok → GO code 0, absentes → STOP code 1, echec → STOP code 1). Commit séparé pour montrer d'abord le comportement attendu et l'échec sur la base.
  - `66e76e0` · `config/services-production.txt` (+ inscriptions) et `scripts/verifier-sauvegardes.sh` (4e argument facultatif, contrôle de restauration). Commit séparé car c'est le changement de code qui fait passer les tests.
- Lien de la pull request : https://github.com/louisGit0/sauvegardes-equipe/pull/1
- Contrôle rejoué en revue (commentaire dans la pull request #1) : sur `7a6542d`, `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-absentes.tsv` → « restauration inscriptions : ABSENTE pour INS-20261209-001 », « STOP : 3/3 sauvegardes OK (production) », code 1. Conforme : la seule preuve concerne INS-20261208-001.

### Q3 · Décision de livraison

- SHA du code testé : `66e76e0`
- Commande : `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production JOURNAL`

| Journal des restaurations | Ligne de restauration | Verdict | Code |
|---|---|---|---|
| `restaurations-ok.tsv` | OK pour INS-20261209-001 (03:06) | GO : 3/3 | 0 |
| `restaurations-absentes.tsv` | ABSENTE pour INS-20261209-001 (seule preuve : INS-20261208-001) | STOP : 3/3 | 1 |
| `restaurations-echec.tsv` | ECHEC pour INS-20261209-001 (03:06) | STOP : 3/3 | 1 |

- Décision : GO uniquement avec `restaurations-ok.tsv`, seule preuve d'une restauration réussie de la sauvegarde INS-20261209-001. Avec les deux autres journaux, STOP : la preuve manque pour cet identifiant (celle fournie concerne la sauvegarde de la veille) ou la restauration a échoué.
