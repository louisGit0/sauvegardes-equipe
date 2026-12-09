#!/usr/bin/env bash
set -eu

controle=scripts/verifier-sauvegardes.sh
inventaire=config/services-production.txt
journal=journaux/nuit.tsv

# Cas 1 : restauration reussie pour le bon identifiant -> GO, code 0
code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-ok.tsv) || code=$?
[[ "$code" -eq 0 ]]
printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK (production)'
printf 'OK : restauration reussie pour INS-20261209-001 -> GO (code 0).\n'

# Cas 2 : aucune preuve pour cet identifiant -> STOP, code 1
code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-absentes.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : preuve absente pour INS-20261209-001 -> STOP (code 1).\n'

# Cas 3 : essai de restauration en echec -> STOP, code 1
code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-echec.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : restauration en echec -> STOP (code 1).\n'
