#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
page=${1:-Maple-Field-Atlas-R12.html}
work=$(mktemp)
trap 'rm -f -- "$work"' EXIT
if [[ ! -f "$page" ]]; then
    gzip -dc -- "$page.gz" > "$work"
    page=$work
fi
card() { awk -v id="$1" 'BEGIN { RS="</details>" } index($0, "id=\"catalog-" id "\"") { k=index($0, "id=\"catalog-" id "\""); print substr($0,k); exit }' "$page"; }
enemy() { awk -v id="$1" 'BEGIN { RS="</tr>" } index($0, "id=\"enemy-" id "\"") { k=index($0, "id=\"enemy-" id "\""); print substr($0,k); exit }' "$page"; }
count() { grep -oF "$1" "$page" | wc -l; }
test "$(count 'class="estimated-drop"')" -eq 46
test "$(count 'class="recipe-locked"')" -eq 49
test "$(count 'Estimated reference: 0.0050%')" -eq 7 # Pan Lid four views; Tauromacis Steely three.
test "$(count 'not measured or official live odds')" -eq 46
pan=$(card 1092002)
[[ "$pan" == *'Green Mushroom #13'* && "$pan" == *'Estimated reference: 0.0050%'* && "$pan" == *'legacy MapleSEA'* ]]
[[ "$(enemy 13)" == *'Pan Lid #1092002'* && "$(enemy 13)" == *'0.0050%'* ]]
tobi=$(card 2070004)
[[ "$tobi" == *'Estimated reference: 0.0100%'* && "$tobi" == *'Estimated reference: 0.0500%'* ]]
[[ "$tobi" != *'Estimated reference: 0.0300%'* ]]
[[ "$(card 2070006)" == *'Rotten Mushmom #700003'* && "$(card 2070006)" == *'no supported numeric estimate'* ]]
[[ "$(enemy 700010)" != *'class="estimated-drop"'* ]]
cromi=$(card 1372007)
[[ "$cromi" == *'Recipe #334'* && "$cromi" == *'not currently craftable'* && "$cromi" == *'Malady #47'* ]]
arc=$(card 1382005)
[[ "$arc" == *'Recipe #378'* && "$arc" != *'not currently craftable'* ]]
echo 'PASS: scoped estimates, conflicting sources, no fake zeroes, 49 locked recipes'
