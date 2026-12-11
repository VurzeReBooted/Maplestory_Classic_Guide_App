#!/usr/bin/env bash
set -euo pipefail
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")"
root=${VURZE_PATH:-"$HOME/vurze"}
compiler=${VZC:-"$root/vzc"}
export VURZE_PATH="$root" VURZE_HOME="$root"
if [[ -x "$compiler" ]]; then
    cmd=("$compiler")
elif [[ -f "$root/vurzec.py" ]]; then
    cmd=(python3 "$root/vurzec.py")
else
    printf 'Vurze compiler not found. Set VZC and VURZE_PATH to your own compiler and checkout.\n' >&2
    exit 1
fi
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
"${cmd[@]}" obj atlas-windows.vz --target x86_64-pc-windows-msvc --freestanding -o "$work/atlas-windows.o"
"${PE_LD:-ld}" -m i386pep --subsystem windows --major-subsystem-version 6 --minor-subsystem-version 0 \
    --dynamicbase --nxcompat --high-entropy-va --no-insert-timestamp -s -e atlas_windows_start \
    -o Maple-Field-Atlas.exe "$work/atlas-windows.o" atlas-windows.def
