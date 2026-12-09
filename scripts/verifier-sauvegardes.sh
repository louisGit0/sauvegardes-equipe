#!/usr/bin/env bash
set -u

if [[ $# -lt 3 || $# -gt 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
restaurations=${4-}
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi
if [[ -n "$restaurations" && ! -r "$restaurations" ]]; then
    printf 'Journal des restaurations illisible.\n' >&2
    exit 2
fi

source "$(dirname "$0")/rapport.sh"

fichiers=("$inventaire" "$journal")
if [[ -n "$restaurations" ]]; then
    fichiers+=("$restaurations")
fi

sortie=$(awk -F '\t' -v environnement="$environnement" \
    -v avec_restaurations="${restaurations:+1}" \
    -v service_restaure="inscriptions" '
    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    FILENAME == ARGV[3] {
        # Restaurations : heure, environnement, service, identifiant, statut
        if ($2 == environnement && $3 == service_restaure) {
            if (!($4 in r_heure) || $1 >= r_heure[$4]) {
                r_heure[$4] = $1
                r_statut[$4] = $5
            }
        }
        next
    }

    $3 in attendu && $2 == environnement {
        if (!($3 in heure) || $1 >= heure[$3]) {
            heure[$3] = $1
            statut[$3] = $4
            identifiant[$3] = $5
        }
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (statut[service] == "OK") {
                    succes++
                }
            } else {
                printf "%s : ABSENT\n", service
            }
        }

        # Preuve de restauration exigee si le service est attendu.
        # Seule une preuve du meme environnement et du meme identifiant compte.
        restauration_ok = 1
        r_env = "-"
        id = "-"
        raison = "restauration non requise"
        if (service_restaure in attendu) {
            restauration_ok = 0
            id = (service_restaure in identifiant) ? identifiant[service_restaure] : "inconnu"
            if (avec_restaurations != "1") {
                raison = "journal des restaurations non fourni"
            } else if (!(service_restaure in statut) || statut[service_restaure] != "OK") {
                raison = "aucune sauvegarde OK pour " service_restaure
            } else {
                if (!(id in r_statut)) {
                    raison = "aucune restauration de cet identifiant en " environnement
                } else {
                    r_env = environnement
                    raison = "restauration " r_statut[id] " a " r_heure[id]
                    restauration_ok = (r_statut[id] == "OK")
                }
            }
        }

        go = (succes == nombre && restauration_ok)
        if (succes != nombre) {
            raison = "sauvegardes OK : " succes + 0 "/" nombre "; " raison
        }
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            go ? "GO" : "STOP", succes, nombre, environnement
        printf "%s\t%s\t%s\t%s\n", go ? "GO" : "STOP", r_env, id, raison
        exit (go ? 0 : 1)
    }
' "${fichiers[@]}")
code=$?

# Rapport des sauvegardes, puis les quatre valeurs transmises a l'affichage
printf '%s\n' "$sortie" | sed '$d'
IFS=$'\t' read -r verdict env_preuve id_preuve raison <<< "$(printf '%s\n' "$sortie" | tail -n 1)"
if [[ $code -le 1 ]]; then
    afficher_rapport "$verdict" "$env_preuve" "$id_preuve" "$raison"
fi
exit "$code"
