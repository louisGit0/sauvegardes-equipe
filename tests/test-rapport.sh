#!/usr/bin/env bash
set -eu

source scripts/rapport.sh

# Exemple GO
sortie=$(afficher_rapport GO production INS-20261209-001 "restauration OK a 03:00")
printf '%s\n' "$sortie" | grep -Fxq 'Preuve retenue : production, INS-20261209-001'
printf '%s\n' "$sortie" | grep -Fxq 'Decision : GO (restauration OK a 03:00)'
printf 'OK : exemple GO affiche la preuve retenue.\n'

# Exemple STOP, preuve manquante
sortie=$(afficher_rapport STOP - INS-20261209-001 "aucune restauration de cet identifiant en production")
printf '%s\n' "$sortie" | grep -Fxq 'Preuve manquante : INS-20261209-001'
printf '%s\n' "$sortie" | grep -Fxq 'Decision : STOP (aucune restauration de cet identifiant en production)'
printf 'OK : exemple STOP affiche la preuve manquante.\n'

# Sortie du controle complet sur le ticket et le temoin
sortie=$(bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv) || true
printf '%s\n' "$sortie" | grep -Fxq 'Preuve retenue : production, INS-20261209-001'
printf '%s\n' "$sortie" | grep -Fxq 'Decision : STOP (restauration ECHEC a 03:00)'
printf 'OK : ticket affiche la preuve de production en ECHEC.\n'

sortie=$(bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-temoin.tsv)
printf '%s\n' "$sortie" | grep -Fxq 'Preuve retenue : production, INS-20261209-001'
printf '%s\n' "$sortie" | grep -Fxq 'Decision : GO (restauration OK a 03:00)'
printf 'OK : temoin affiche la preuve de production OK.\n'
