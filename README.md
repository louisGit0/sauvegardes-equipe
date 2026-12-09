# Contrôle des sauvegardes

Ce dépôt contient le contrôle des sauvegardes des services Linux du campus.
Les services, identifiants et journaux sont fictifs. Lancer les commandes
depuis la racine du dépôt, dans Git Bash sous Windows.

- `config/services-production.txt` liste un identifiant de service par ligne.
- `journaux/` contient les résultats d’exploitation de l’exercice.
- `scripts/` contient les scripts de l’équipe.
- `tests/test-controle.sh` rejoue les contrôles historiques.
- `.gitlab-ci.yml` configure les commandes effectivement lancées dans le pipeline.

Les contrôles historiques emploient leurs propres données, dans `tests/fixtures/`.
Le rapport historique renvoie le code 0 si tous les services attendus sont OK,
1 si un service manque ou échoue et 2 en cas d’erreur d’utilisation ou de lecture.

## Lire le journal des sauvegardes

Le journal est un TSV sans en-tête, séparé par des tabulations. Les colonnes
sont, dans l’ordre, heure au format HH:MM, environnement, service, statut
(`OK` ou `ECHEC`), puis identifiant de la sauvegarde. Les heures concernent la
même nuit. Les lignes ne sont pas forcément classées par heure.

## Lire les journaux des restaurations

Ce sont des TSV sans en-tête. Les cinq colonnes sont, dans l’ordre, heure au
format HH:MM, environnement, service, identifiant de sauvegarde, statut
(`OK` ou `ECHEC`). L’identifiant se lit dans le journal des sauvegardes.

Les trois journaux d’exemple sont indépendants. Chacun représente un état à
utiliser séparément pour vérifier le contrôle ajouté pendant le TP.

## Travail réalisé en individuel (TP du 9 décembre)

Ce TP est prévu en binôme. Arrivé en retard, je l'ai réalisé seul, avec
l'accord du formateur. J'ai donc assuré les deux rôles prévus par le sujet,
dans deux commits distincts, tous signés avec mon compte GitHub `louisGit0`.

### Répartition des deux tâches

| Tâche | Fichiers | Commit |
|---|---|---|
| Tests : les trois cas de restauration et leurs verdicts attendus | `tests/test-restauration.sh` | `7775d0b` |
| Contrôle : vérification de la restauration pour le bon identifiant | `scripts/verifier-sauvegardes.sh`, `config/services-production.txt` | `66e76e0` |

J'ai d'abord ajouté le test et constaté qu'il échouait sur la base fournie
(le script refusait un quatrième argument, code 1). J'ai ensuite modifié le
contrôle et rejoué les deux fichiers de test : tous les cas passent (code 0).

### Ce que fait le contrôle modifié

- `inscriptions` est ajouté à la liste des services de production.
- Les trois arguments existants sont conservés. Un quatrième argument
  facultatif donne le journal des restaurations.
- Le script retient l'identifiant de la dernière sauvegarde d'Inscriptions
  dans le journal de nuit, puis cherche une restauration de cet identifiant
  exact, dans le même environnement.
- GO seulement si toutes les sauvegardes sont OK et si cette restauration
  est OK. Sinon STOP, avec la raison écrite dans le rapport : journal non
  fourni, restauration ABSENTE pour cet identifiant, ou ECHEC.
- Codes de sortie inchangés : 0 pour GO, 1 pour STOP, 2 pour une erreur
  d'utilisation ou un fichier illisible.

### Relancer les vérifications

```
bash tests/test-controle.sh
bash tests/test-restauration.sh
bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ok.tsv
```

### Revue

Sans partenaire, la relecture a été faite par moi-même dans la pull request :
j'ai rejoué un cas après publication de la branche et consigné le résultat
en commentaire de la pull request.

## Partie 2 · Incident Inscriptions (travail individuel)

Reprise depuis la version du matin (tag `livraison-matin`) sur la branche
`incident`. J'ai tenu seul les deux rôles prévus pour le binôme :

| Problème | Fichiers | Commit |
|---|---|---|
| Journaux du ticket et du témoin | `journaux/restaurations-ticket.tsv`, `journaux/restaurations-temoin.tsv` | `cd0a8e1` |
| Le verdict est-il fiable ? Test prouvant que seule la preuve de production compte | `tests/test-incident.sh` | `55dbf99` |
| Le rapport justifie-t-il la décision ? Fonction d'affichage séparée et son test | `scripts/rapport.sh`, `tests/test-rapport.sh` | `7cd7a6c` |
| Réunion : le contrôle appelle la fonction | `scripts/verifier-sauvegardes.sh` | `7dc7be0` |

Le contrôle transmet quatre valeurs à `afficher_rapport` : verdict,
environnement de la preuve retenue, identifiant de la sauvegarde et raison.

```
bash tests/test-incident.sh
bash tests/test-rapport.sh
bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv
```

Résultat : ticket → STOP (restauration ECHEC en production à 03:00), témoin → GO.
