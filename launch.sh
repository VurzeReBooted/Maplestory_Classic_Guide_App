#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ -x ./maple-field-atlas ]] && ./maple-field-atlas --html | grep -F 'R13 • Dec 9 patch' >/dev/null && ./maple-field-atlas --check-ui >/dev/null 2>&1; then
    exec ./maple-field-atlas
fi
guide=Maple-Field-Atlas-R13.html
if [[ ! -f "$guide" ]]; then
    tmp=$(mktemp -- "${guide}.XXXXXX")
    trap 'rm -f -- "$tmp"' EXIT
    gzip -dc -- "$guide.gz" > "$tmp"
    # Never replace a local guide produced by a concurrent build.
    ln -- "$tmp" "$guide" 2>/dev/null || test -f "$guide"
    rm -f -- "$tmp"
    trap - EXIT
fi
exec xdg-open "$PWD/$guide"
