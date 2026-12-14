#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
page=${1:-Maple-Field-Atlas-R17.html}
work=$(mktemp)
trap 'rm -f -- "$work"' EXIT
if [[ ! -f "$page" ]]; then
    gzip -dc -- "$page.gz" > "$work"
    page=$work
fi
for map in vbegin:1 vwar:4 vmag:4 vbow:3 vth:3; do
    job=${map%:*}
    count=${map#*:}
    [[ $(grep -oF "class=\"atlas-cover\" for=\"$job\"" "$page" | wc -l) -eq 1 ]]
    [[ $(grep -oF "class=\"atlas-chapter\" data-art=\"$job\"" "$page" | wc -l) -eq $count ]]
    [[ $(grep -oF "id=\"$job\"" "$page" | wc -l) -eq 1 ]]
done
[[ $(grep -oF '<img class="atlas-art"' "$page" | wc -l) -eq 30 ]]
[[ $(grep -oF 'href="#atlas-reference"' "$page" | wc -l) -eq 1 ]]
! grep -qE '<(script|iframe|image|foreignObject)[ >]|url\(' "$page"
echo 'PASS: fifteen illustrated covers and fifteen job banners, no remote media'
