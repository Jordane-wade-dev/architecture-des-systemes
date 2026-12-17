#!/bin/bash
# Sur adm, sonder la page d'accueil toutes les 500 ms environ.
url=${1:-http://192.168.56.100/}
command -v curl >/dev/null || exit 1
trap 'exit 0' INT TERM
while true; do
    debut=$(date +%s%3N)
    code=$(curl --noproxy '*' -s -o /dev/null -w '%{http_code}' --max-time 0.4 "$url") || code=000
    printf '%s %s\n' "$(date -d "@$((debut/1000))" +%T).$(printf '%03d' "$((debut%1000))")" "$code"
    reste=$((500 - $(date +%s%3N) + debut))
    if (( reste > 0 )); then
        sleep "$(printf '0.%03d' "$reste")"
    fi
done
