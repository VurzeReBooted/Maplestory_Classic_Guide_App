#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
page=${1:-Maple-Field-Atlas-R16.html}
work=$(mktemp)
trap 'rm -f -- "$work"' EXIT
if [[ ! -f "$page" ]]; then
    gzip -dc -- "$page.gz" > "$work"
    page=$work
fi
count() { grep -oE -- "$1" "$page" | sort -u | wc -l; }
test "$(count 'id="catalog-[0-9]+"')" -eq 2451
test "$(count 'id="enemy-[0-9]+"')" -eq 135
test "$(count 'id="item-[0-9]+"')" -eq 63
test "$(grep -o 'class="drop-evidence"' "$page" | wc -l)" -eq 135
if grep -oE '(href|src|srcset|action|poster)="[^"]*"' "$page" | grep -Ev '^(href="#[a-z0-9-]+"|src="data:image/(png|webp);base64,[A-Za-z0-9+/]+=*")$' > /dev/null; then
    echo 'Unexpected external or non-document destination' >&2
    exit 1
fi
echo 'PASS: offline destinations and item/enemy counts'
