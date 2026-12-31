#!/usr/bin/env bash
# Сборка образа. Из Windows:  wsl -d calisto-build -u root -- bash /mnt/p/Linux/Calisto/src/build.sh
# CALISTO_ZSTD=3 даёт быстрый черновой образ (больше размером).
set -euo pipefail
export PATH=/usr/local/bin:/usr/bin
pacman -S --noconfirm --needed rsync >/dev/null 2>&1
src=$(dirname "$(realpath "$0")"); dst=$(dirname "$src"); w=/srv/build; repo=/srv/aur/repo; log=/srv/build.log
# После прерванной сборки остаются /dev и /proc внутри work: сначала размонтировать, иначе rm удалит чужое
mounts() { awk -v p="$w/" 'index($2, p) == 1 {print $2}' /proc/mounts | sort -r; }
for m in $(mounts); do umount "$m" || umount -l "$m"; done
[[ -z $(mounts) ]] || { echo "Не размонтировано: $(mounts)"; exit 1; }
mkdir -p $w; rm -rf $w/profile $w/work $w/out
# Свои программы и настройки идут в образ пакетом calisto: так установленная система получает их обновления
bash "$src/tools/pkg.sh" calisto & a=$!; bash "$src/tools/pkg.sh" calisto-wallpapers & b=$!; wait $a; wait $b
rm -f $repo/*-debug-*.pkg.tar.zst $repo/calisto.db* $repo/calisto.files*
repo-add -q $repo/calisto.db.tar.gz $repo/*.pkg.tar.zst
mkdir $w/profile; rsync -a --exclude .git --exclude .agent --exclude AGENTS.md --exclude CLAUDE.md --exclude tools --exclude test --exclude pkgs "$src/" $w/profile/
cd $w/profile
for p in calisto calisto-wallpapers; do bash "$src/tools/files.sh" $p | (cd airootfs && xargs -d '\n' rm -f); done; rm -rf airootfs/etc/skel; find airootfs -type d -empty -delete
find . -type d -exec chmod 755 {} +; find . -type f -exec chmod 644 {} +; chmod 755 airootfs/usr/local/bin/*
rm -f airootfs/etc/calamares/.keep
ln -sf /run/systemd/resolve/stub-resolv.conf airootfs/etc/resolv.conf
mkdir -p airootfs/opt/calisto/nvidia $w/nvidia; cp -l $w/nvidia/* airootfs/opt/calisto/nvidia/ 2>/dev/null || true
pacman -Sy >/dev/null
if ! mkarchiso -v -w $w/work -o $w/out . >$log 2>&1; then grep -iE 'error|failed|conflict|not found' $log | head -20; tail -8 $log; exit 1; fi
cp -n $w/work/x86_64/airootfs/opt/calisto/nvidia/*.zst $w/nvidia/ 2>/dev/null || true
iso=$(ls $w/out/*.iso)
[[ -n ${CALISTO_ZSTD:-} ]] && { echo "Черновик: $iso"; exit 0; }     # черновик не затирает готовый образ и не ждёт копирования
# сумма считается по ходу копирования: читать 3 ГБ обратно с диска Windows долго. Копию проверяет запись на флешку
n=$(basename "$iso"); s=$(tee "$dst/$n" < "$iso" | sha256sum); echo "${s%% *}  $n" > "$dst/$n.sha256"
[[ $(stat -c %s "$dst/$n") == $(stat -c %s "$iso") ]] || { echo "Копия образа неполная"; exit 1; }
cp "$src/GUIDE.md" "$dst/GUIDE.md"
ls -lh "$iso" | awk '{print "OK", $5, $9}'
grep -iE 'warning|error' $log | grep -viE 'deprecated|xattr' | sort | uniq -c | sort -rn | head -8 || true
