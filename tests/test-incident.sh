#!/usr/bin/env bash
set -eu

controle=scripts/verifier-sauvegardes.sh
inventaire=config/services-production.txt
journal=journaux/nuit.tsv

# Ticket : ECHEC en production, OK seulement en recette -> STOP
code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-ticket.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 3/3 sauvegardes OK (production)'
printf 'OK : ticket -> STOP (code 1), la preuve de recette est ignoree.\n'

# Temoin : OK en production -> GO
code=0
resultat=$(bash "$controle" "$inventaire" "$journal" production journaux/restaurations-temoin.tsv) || code=$?
[[ "$code" -eq 0 ]]
printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK (production)'
printf 'OK : temoin -> GO (code 0).\n'
