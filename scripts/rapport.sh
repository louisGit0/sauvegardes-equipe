#!/usr/bin/env bash
# Affiche la decision de restauration a partir de quatre valeurs :
# verdict (GO ou STOP), environnement de la preuve retenue (- si aucune),
# identifiant de la sauvegarde (- si non concerne) et raison.

afficher_rapport() {
    local verdict=$1 environnement=$2 identifiant=$3 raison=$4

    if [[ "$identifiant" == "-" ]]; then
        printf 'Preuve de restauration : non requise\n'
    elif [[ "$environnement" == "-" ]]; then
        printf 'Preuve manquante : %s\n' "$identifiant"
    else
        printf 'Preuve retenue : %s, %s\n' "$environnement" "$identifiant"
    fi
    printf 'Decision : %s (%s)\n' "$verdict" "$raison"
}
