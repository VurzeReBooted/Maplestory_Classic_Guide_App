#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")"
root=${VURZE_PATH:-"$HOME/vurze"}
export VURZE_PATH="$root" VURZE_HOME="$root"
if [[ -x "$root/vzc" ]]; then
    compiler=("$root/vzc")
elif [[ -f "$root/vurzec.py" ]]; then
    compiler=(python3 "$root/vurzec.py")
else
    echo "No Vurze compiler in $root. Set VURZE_PATH to your own Vurze checkout." >&2
    exit 1
fi
"${compiler[@]}" build source/main.vz --portable -o maple-field-atlas
./maple-field-atlas --html > Maple-Field-Atlas-R06.html
