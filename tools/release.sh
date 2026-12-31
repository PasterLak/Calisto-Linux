#!/usr/bin/env bash
# Собирает и подписывает репозиторий пакетов в ../repo. Его содержимое целиком выкладывается на сервер обновлений.
# Запуск в WSL calisto-build от root: tools/release.sh [ПАКЕТ…]   без имён собираются calisto и calisto-wallpapers, остальные берутся готовыми
# Перед выпуском подними номер в VERSION. Ключ подписи: ../signing (не в git, без него новые выпуски не примет ни одна система).
set -euo pipefail
export PATH=/usr/local/bin:/usr/bin
src=$(dirname "$(dirname "$(realpath "$0")")"); out=$(dirname "$src")/repo; key=$(dirname "$src")/signing/calisto-private.asc; pub=$src/airootfs/usr/share/pacman/keyrings
export GNUPGHOME=/srv/gnupg-calisto
if [[ ! -s $key ]]; then
  [[ ! -s $pub/calisto-trusted ]] || { echo "Ключ $key потерян, а системы уже доверяют старому. Верни его из копии."; exit 1; }
  rm -rf $GNUPGHOME; mkdir -p -m 700 $GNUPGHOME "$(dirname "$key")" "$pub"
  gpg --batch --quiet --passphrase '' --quick-gen-key 'Calisto packages <calisto@localhost>' ed25519 sign never
  gpg --batch --quiet --armor --export-secret-keys > "$key"
  fpr=$(gpg --with-colons --list-keys | awk -F: '$1 == "fpr" {print $10; exit}')
  gpg --batch --export > "$pub/calisto.gpg"; echo "$fpr:4:" > "$pub/calisto-trusted"; : > "$pub/calisto-revoked"; echo "Новый ключ $fpr. Сделай копию папки signing."
fi
[[ -d $GNUPGHOME ]] || { mkdir -m 700 $GNUPGHOME; gpg --batch --quiet --import "$key"; }
[[ ${1:-} == --key ]] && exit 0
(($#)) || set -- calisto calisto-wallpapers
pids=(); for p in "$@"; do bash "$src/tools/pkg.sh" "$p" & pids+=($!); done; for i in "${pids[@]}"; do wait "$i"; done
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
cp /srv/aur/repo/calisto{,-icons,-qt-style,-hyprbars,-wallpapers}-[0-9]*.pkg.tar.zst "$w/"; cd "$w"
for f in *.zst; do gpg --batch --quiet --detach-sign "$f"; done
repo-add -q --sign calisto.db.tar.gz ./*.zst
for x in db files; do cp --remove-destination calisto.$x.tar.gz calisto.$x; cp --remove-destination calisto.$x.tar.gz.sig calisto.$x.sig; done; rm -f ./*.tar.gz ./*.tar.gz.sig ./*.old*
# Тот же номер с другим содержимым системы не увидят: pacman сравнивает только номера. FORCE=1, если старый выпуск никуда не выкладывали
sum() { bsdtar -xOf "$1" --exclude .BUILDINFO --exclude .PKGINFO --exclude .MTREE | sha256sum; }
needs() { bsdtar -xOf "$1" .PKGINFO | grep -E '^(depend|conflict|replaces|provides) ' | sort | sha256sum; }
for f in *.zst; do
  name=${f%-*-*-*}; new=${f#"$name"-}; new=${new%-*}
  for o in "$out/$name"-[0-9]*.zst; do
    [[ -f $o ]] || continue; was=${o##*/}; was=${was#"$name"-}; was=${was%-*}
    [[ $(vercmp "$new" "$was") -ge 0 || -n ${FORCE:-} ]] || { echo "СТОП: $name $new старше выпущенного $was."; exit 1; }
  done
  [[ ! -f $out/$f || -n ${FORCE:-} || $(sum "$f")$(needs "$f") == $(sum "$out/$f")$(needs "$out/$f") ]] || { echo "СТОП: $f изменился, а номер прежний. Подними VERSION (или pkgrel в его PKGBUILD)."; exit 1; }
done
mkdir -p "$out"; rm -f "$out"/calisto*; cp ./* "$out/"; du -sh "$out"; ls "$out"
