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

## Partie 2 · Incident Inscriptions (décision à 12 h 40)

### Q4 · Première hypothèse et reproduction

- Rapport de garde : production, sauvegardes 3/3 OK, « Restauration Inscriptions : OK — INS-20261209-001 », décision GO.
- Première hypothèse : la preuve « OK » vient d'un autre environnement que la production (la recette), et elle a été comptée comme une preuve de production. Vérification prévue : rejouer le ticket sur la version du matin avec `production`, puis comparer les lignes de production et de recette pour le même identifiant.
- Résultat sur la version du matin (`livraison-matin`, `8a2e308`) :
  `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv`
  → « restauration inscriptions : ECHEC pour INS-20261209-001 (03:00) », « STOP : 3/3 sauvegardes OK (production) », code 1.
- Comparaison pour INS-20261209-001 :
  - `03:00  production  inscriptions  INS-20261209-001  ECHEC`
  - `03:25  recette     inscriptions  INS-20261209-001  OK`
- La ligne qui justifie la décision est celle de production à 03:00 : ECHEC. La ligne OK de recette ne prouve rien pour la production. Le GO du rapport de garde ne peut venir que de cette ligne de recette : notre contrôle du matin ne la retenait déjà pas.

### Q5 · Reprise du commit du matin

- Commit repris : `8a2e308` (fusion de la pull request #1 sur `main`), repéré par le tag `livraison-matin`. Branche de reprise : `git switch -c incident livraison-matin`.
- Commits sur `incident`, auteur `louisGit0` (travail individuel, voir README) :
  - `cd0a8e1` · ajout des journaux `restaurations-ticket.tsv` et `restaurations-temoin.tsv`.
  - `55dbf99` · problème 1, verdict fiable : `tests/test-incident.sh`. La sélection était déjà correcte (le script ne garde que les lignes où l'environnement vaut l'argument demandé) ; ce test le démontre sur le script du matin, sans le modifier : ticket → STOP code 1, témoin → GO code 0.
  - `7cd7a6c` · problème 2, rapport : fonction `afficher_rapport` dans `scripts/rapport.sh`, qui reçoit les quatre valeurs convenues (verdict, environnement de la preuve, identifiant, raison). `tests/test-rapport.sh` la teste directement avec un exemple GO et un exemple STOP.
  - `7dc7be0` · commit de reprise : le contrôle calcule les quatre valeurs et appelle `afficher_rapport`. Il affiche « Preuve retenue : environnement, identifiant » ou « Preuve manquante : identifiant », puis « Decision : verdict (raison) ».
- Ce qui change dans le contrôle (`scripts/verifier-sauvegardes.sh`) : chargement de `scripts/rapport.sh` ; l'awk calcule l'environnement de la preuve retenue (`-` si aucune), l'identifiant demandé et la raison, et les transmet sur sa dernière ligne ; le script affiche le rapport puis appelle la fonction. Verdicts et codes de sortie inchangés (0 GO, 1 STOP, 2 erreur).

### Q6 · Résultats et décision

- Code testé : `7dc7be0` (branche `incident`). Les quatre fichiers de test passent (`test-controle`, `test-restauration`, `test-incident`, `test-rapport` : code 0).

| Journal | Preuve retenue | Décision affichée | Code |
|---|---|---|---|
| `restaurations-ticket.tsv` | production, INS-20261209-001 | STOP (restauration ECHEC a 03:00) | 1 |
| `restaurations-temoin.tsv` | production, INS-20261209-001 | GO (restauration OK a 03:00) | 0 |

- Décision transmise à l'équipe de garde : **STOP, ne pas lancer la restauration d'Inscriptions en production sur la base de ce rapport.** Le seul essai de restauration de INS-20261209-001 en production a échoué (03:00). La réussite de 03:25 a eu lieu en recette et ne prouve pas que la restauration fonctionne en production.
- Prochaine action : comprendre l'échec de 03:00 en production, refaire un essai de restauration de INS-20261209-001 en production, puis relancer le contrôle avec le nouveau journal. GO seulement si une ligne `production … INS-20261209-001 … OK` est présente.
