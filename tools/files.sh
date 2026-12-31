#!/usr/bin/env bash
# Печатает файлы airootfs, которые входят в пакет ИМЯ (список в pkgs/ИМЯ/files). tools/files.sh calisto
set -euo pipefail
src=$(dirname "$(dirname "$(realpath "$0")")"); cd "$src/airootfs"
mapfile -t want < <(grep -vE '^(#|- |$)' "$src/pkgs/$1/files"); grep '^- ' "$src/pkgs/$1/files" | cut -c3- > "/tmp/skip.$$" || true
for w in "${want[@]}"; do [[ -e $w ]] || { echo "нет $w" >&2; exit 1; }; done
find "${want[@]}" \( -type f -o -type l \) -not -path '*/__pycache__/*' | grep -vxFf "/tmp/skip.$$" | sort; rm -f "/tmp/skip.$$"
