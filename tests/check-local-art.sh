#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
[[ -x ./maple-field-atlas ]] || { echo 'Run bash build.sh first.' >&2; exit 2; }
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/pack"/{bestiary,characters,items}
# One tiny synthetic PNG; not game artwork.
png=iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a4d8AAAAASUVORK5CYII=
printf %s "$png" | base64 -d > "$work/pack/characters/magician.png"
cp "$work/pack/characters/magician.png" "$work/pack/bestiary/13.png"
cp "$work/pack/characters/magician.png" "$work/pack/bestiary/99999999.png"
printf '<svg onload="alert(1)">' > "$work/pack/bestiary/14.png"
cp "$work/pack/characters/magician.png" "$work/pack/bestiary/21.png"
truncate -s 262145 "$work/pack/bestiary/21.png"
cp "$work/pack/characters/magician.png" "$work/pack/items/1472016.png"
cp "$work/pack/bestiary/14.png" "$work/pack/items/1472017.png"
cp "$work/pack/characters/magician.png" "$work/pack/items/13.png"
./maple-field-atlas --html > "$work/default"
./maple-field-atlas --html-art "$work/pack" > "$work/personal"
[[ $(grep -oF 'data-snapshot=' "$work/default" | wc -l) -eq 3288 ]]
[[ $(grep -oF 'data-snapshot=' "$work/personal" | wc -l) -eq 3286 ]]
[[ $(grep -oF 'class="atlas-art atlas-local-portrait"' "$work/personal" | wc -l) -eq 5 ]]
[[ $(grep -oF 'class="bestiary-sprite"' "$work/personal" | wc -l) -eq 135 ]]
grep -qF "data-mob-art=\"13\" loading=\"lazy\" alt=\"\" src=\"data:image/png;base64,$png\"" "$work/personal"
! grep -qE 'data-mob-art="(14|21|99999999)"' "$work/personal"
! grep -qF 'onload=' "$work/personal"
! grep -qF "$work" "$work/personal"
[[ $(grep -oF data-item-art "$work/personal" | wc -l) -eq 1 ]]
grep -qF 'id="catalog-1472016"><summary><img class="item-sprite" data-item-art="1472016"' "$work/personal"
echo 'PASS: local class and exact-ID PNGs, fallbacks, byte limit, and bundled fallback'
