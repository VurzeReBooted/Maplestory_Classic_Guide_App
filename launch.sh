#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")"
if [[ -x ./maple-field-atlas ]] && ./maple-field-atlas --check-ui >/dev/null 2>&1; then
    exec ./maple-field-atlas
fi
exec xdg-open "$PWD/Maple-Field-Atlas-R01.html"
