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
card() { awk -v id="$1" 'BEGIN { RS="</details>" } index($0, "id=\"catalog-" id "\"") { k=index($0, "id=\"catalog-" id "\""); print substr($0,k); exit }' "$page"; }
enemy() { awk -v id="$1" 'BEGIN { RS="</tr>" } index($0, "id=\"enemy-" id "\"") { k=index($0, "id=\"enemy-" id "\""); print substr($0,k); exit }' "$page"; }
test "$(grep -oF 'class="rare-report"' "$page" | wc -l)" -eq 105
test "$(grep -oF 'class="catalog-rare"' "$page" | wc -l)" -eq 31
grep -qF 'Rare gear &amp; other drops' "$page"
grep -qF 'No Global v3.0 drop source verified' "$page"
for entry in '1372007:47:Cromi' '1372007:61:Cromi' '1472018:48:Steel Slain' '2070004:49:Tobi Throwing Stars' '2070005:52:Steely Throwing Knives' '2070006:700003:Ilbi Throwing Stars' '4031256:900003:Red-Nose Gift Box'; do
    IFS=: read -r iid mid title <<< "$entry"
    [[ "$(enemy "$mid")" == *"$title #$iid"* ]]
    [[ "$(card "$iid")" == *"#$mid ·"* ]]
done
[[ "$(enemy 700010)" != *'class="rare-report"'* ]]
[[ "$(enemy 19)" != *'633 kills'* && "$(enemy 800013)" != *'633 kills'* ]]
[[ "$(card 4000019)" == *'Horny Mushroom (variant unverified)'* && "$(card 4000019)" == *'290 occurrences / 633 kills'* ]]
[[ "$(card 4000019)" != *'Horny Mushroom #19'* ]]
test "$(grep -oF 'variant unverified)</p>' "$page" | wc -l)" -eq 22
echo 'PASS: 35 reported pairs in all three views; region, encounter and historical variant guards'
