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

fichiers=("$inventaire" "$journal")
if [[ -n "$restaurations" ]]; then
    fichiers+=("$restaurations")
fi

awk -F '\t' -v environnement="$environnement" \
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

        # Preuve de restauration exigee si le service est attendu
        restauration_ok = 1
        if (service_restaure in attendu) {
            restauration_ok = 0
            if (avec_restaurations != "1") {
                printf "restauration %s : NON VERIFIEE (journal des restaurations non fourni)\n", service_restaure
            } else if (!(service_restaure in statut) || statut[service_restaure] != "OK") {
                printf "restauration %s : NON VERIFIEE (aucune sauvegarde OK)\n", service_restaure
            } else {
                id = identifiant[service_restaure]
                if (!(id in r_statut)) {
                    printf "restauration %s : ABSENTE pour %s\n", service_restaure, id
                } else if (r_statut[id] == "OK") {
                    printf "restauration %s : OK pour %s (%s)\n", service_restaure, id, r_heure[id]
                    restauration_ok = 1
                } else {
                    printf "restauration %s : %s pour %s (%s)\n", service_restaure, r_statut[id], id, r_heure[id]
                }
            }
        }

        go = (succes == nombre && restauration_ok)
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            go ? "GO" : "STOP", succes, nombre, environnement
        exit (go ? 0 : 1)
    }
' "${fichiers[@]}"
