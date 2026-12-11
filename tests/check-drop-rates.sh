#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
page=${1:-Maple-Field-Atlas-R13.html}
work=$(mktemp)
trap 'rm -f -- "$work"' EXIT
if [[ ! -f "$page" ]]; then
    gzip -dc -- "$page.gz" > "$work"
    page=$work
fi
count() { grep -oF -- "$1" "$page" | wc -l; }
test "$(count 'class="block dropmatch measured"')" -eq 118
test "$(count 'class="founder-item-row"')" -eq 86
test "$(count 'class="founder-item-list"')" -eq 47
test "$(count '<strong>Official current odds:</strong> unknown in this atlas.')" -eq 135
# Use a direct, unique rendered card boundary, not arbitrary intermediate details elements.
# Full HTML is emitted as one line. Extract only the intended details card.
card() { awk -v id="$1" 'BEGIN { RS="</details>" } index($0, "id=\"catalog-" id "\"") { k=index($0, "id=\"catalog-" id "\""); print substr($0,k); exit }' "$page"; }
one() { grep -oF "$2" <<< "$1" | wc -l; }
wood=$(card 1372000)
test "$(one "$wood" '0.48% observed')" -eq 1
blue=$(card 2000003)
test "$(one "$blue" ' · Rate unavailable')" -eq 10
[[ "$blue" != *'620 kills'* ]]
elixir=$(card 2000004)
[[ "$elixir" == *'Shade #700006'* && "$(one "$elixir" ' · Rate unavailable')" -eq 1 ]]
scroll=$(card 2040512)
[[ "$scroll" == *'Taurospear #53'* && "$(one "$scroll" ' · Rate unavailable')" -eq 1 ]]
for id in 2000008 2000011 2040522 2000000 2000007 2040800 2040816; do
    c=$(card "$id")
    [[ -n "$c" && "$c" != *'class="catalog-loot"'* && "$c" != *'class="founder-item-list"'* ]]
done
echo 'PASS: 118 historical samples, 86 uniquely matched item rows, 12 exact-ID reports, no variant leaks'
