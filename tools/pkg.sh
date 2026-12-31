#!/usr/bin/env bash
# Собирает пакет из pkgs/ИМЯ в локальный репозиторий /srv/aur/repo. Запуск в WSL calisto-build от root: tools/pkg.sh ИМЯ
# Если рядом с PKGBUILD лежит список files, исходники берутся из airootfs (calisto, calisto-wallpapers). Номер версии: файл VERSION.
set -euo pipefail
export PATH=/usr/local/bin:/usr/bin
n=$1; src=$(dirname "$(dirname "$(realpath "$0")")"); w=/srv/aur/$n; log=/srv/$n.log
mkdir -p "$w"; cp "$src/pkgs/$n/"* "$src/VERSION" "$w/"
if [[ -f $src/pkgs/$n/files ]]; then
  t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
  bash "$src/tools/files.sh" "$n" > "$t/list"; mkdir "$t/r"; rsync -a --files-from="$t/list" "$src/airootfs/" "$t/r/"
  if [[ $n == calisto ]]; then rsync -a "$src/airootfs/etc/skel/" "$t/r/usr/share/calisto/skel/"; cp "$src"/GUIDE*.md "$t/r/usr/share/calisto/"; fi
  tar -C "$t/r" --owner=0 --group=0 --sort=name -cf "$w/files.tar" .
fi
chown -R build "$w"; cd "$w"; rm -f ./*.pkg.tar.zst
sudo -u build PKGDEST="$w" makepkg -f -C --nodeps --noconfirm >"$log" 2>&1 || { grep -iE 'error' "$log" | head -15; tail -5 "$log"; exit 1; }
rm -f /srv/aur/repo/"$n"-[0-9]*.pkg.tar.zst*; for f in "$n"-[0-9]*.pkg.tar.zst; do case $f in *-debug-*) ;; *) cp "$f" /srv/aur/repo/; echo "OK $f";; esac; done
