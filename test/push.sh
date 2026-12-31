#!/usr/bin/env bash
# Кладёт текущие файлы airootfs и пакеты в запущенную тестовую машину (vm.py start), без сборки ISO. Запуск в WSL от root.
# FAST=1: только файлы, без перезапуска сеанса.  push.sh [ИМЯ_ПАКЕТА ...]   затем перезапускается сеанс Hyprland пользователя live
set -euo pipefail
FAST=${FAST:-}
here=$(dirname "$(realpath "$0")"); src=$(dirname "$here"); t=$(mktemp -d); trap 'kill $web 2>/dev/null; rm -rf "$t"' EXIT
mkdir "$t/r"; cp -r "$src/airootfs/usr" "$t/r/"; mkdir -p "$t/r/etc"; cp -r "$src"/airootfs/etc/{skel,xdg,firefox,gtk-3.0} "$t/r/etc/"
find "$t/r" -type f -exec chmod 644 {} +; find "$t/r" -type d -exec chmod 755 {} +; chmod 755 "$t"/r/usr/local/bin/* "$t"/r/usr/local/lib/calisto/system-setup
cp "$src"/GUIDE*.md "$t/r/usr/share/calisto/"; tar -C "$t/r" --owner=0 --group=0 -cf "$t/root.tar" .; for p in "$@"; do cp /srv/aur/repo/"$p"-[0-9]*.pkg.tar.zst "$t/$p.pkg.tar.zst"; done
(cd "$t" && exec python3 -m http.server 8642 >/dev/null 2>&1) & web=$!; for _ in {1..100}; do curl -sfo /dev/null http://127.0.0.1:8642/ && break; sleep .1; done
T=100 python3 "$here/vm.py" sh "set -e; cd /tmp; curl -sf http://10.0.2.2:8642/root.tar | tar -xf - -C / --no-same-owner
for p in $*; do curl -sfO http://10.0.2.2:8642/\$p.pkg.tar.zst; pacman -U --noconfirm \$p.pkg.tar.zst 2>&1 | grep -iE '^error' || true; done
rm -f /etc/skel/.config/calisto/theme.json; XDG_CONFIG_HOME=/etc/skel/.config python3 /usr/local/bin/calisto-theme calisto --files
cp /etc/skel/.config/calisto/qt-colors.conf /usr/share/calisto/
sed -i 's|/etc/skel/.config/calisto/qt-colors.conf|/usr/share/calisto/qt-colors.conf|' /etc/skel/.config/qt6ct/qt6ct.conf
cp -r /etc/skel/. /home/live/; chown -R live:live /home/live; [ -n '$FAST' ] && { echo pushed; exit 0; }; rm -f /run/greetd*.run; systemctl restart greetd; echo pushed"
