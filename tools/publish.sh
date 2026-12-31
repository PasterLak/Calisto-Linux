#!/usr/bin/env bash
set -euo pipefail
src=$(dirname "$(dirname "$(realpath "$0")")"); repo=$(dirname "$src")/repo; url=$(git -C "$src" remote get-url origin)
[[ -f $repo/calisto.db && -f $repo/calisto.db.sig ]] || { echo "Нет выпуска в $repo: сначала tools/release.sh"; exit 1; }
for f in "$repo"/*.pkg.tar.zst; do [[ -f $f.sig ]] || { echo "Без подписи: $f"; exit 1; }; done
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
cp "$repo"/calisto* "$t/"; cd "$t"
git init -q -b packages; git config core.autocrlf false; git config user.name "$(git -C "$src" config user.name)"; git config user.email "$(git -C "$src" config user.email)"
git add -A; git commit -q -m "Calisto $(cat "$src/VERSION")"; git push -q --force "$url" packages:packages
echo "OK $(git ls-files | wc -l) файлов, Calisto $(cat "$src/VERSION")"
