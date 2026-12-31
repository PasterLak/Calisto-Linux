#!/usr/bin/env bash
# Собирает пакет из pkgs/ИМЯ в локальный репозиторий /srv/aur/repo. Запуск в WSL calisto-build от root: tools/pkg.sh ИМЯ
set -euo pipefail
export PATH=/usr/local/bin:/usr/bin
n=$1; src=$(dirname "$(dirname "$(realpath "$0")")"); w=/srv/aur/$n; log=/srv/$n.log
mkdir -p "$w"; cp "$src/pkgs/$n/"* "$w/"; chown -R build "$w"
cd "$w"; rm -f ./*.pkg.tar.zst
sudo -u build PKGDEST="$w" makepkg -f -C --nodeps --noconfirm >"$log" 2>&1 || { grep -iE 'error' "$log" | head -15; tail -5 "$log"; exit 1; }
rm -f /srv/aur/repo/"$n"-[0-9]*.pkg.tar.zst; for f in "$n"-[0-9]*.pkg.tar.zst; do case $f in *-debug-*) ;; *) cp "$f" /srv/aur/repo/; echo "OK $f";; esac; done
