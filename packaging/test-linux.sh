#!/bin/bash
set -euo pipefail
package=${1:?Pass installer path}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/Atlas User"
export XDG_DATA_HOME="$HOME/.local/share"
mkdir -p "$XDG_DATA_HOME/maple-field-atlas"
profile="$XDG_DATA_HOME/maple-field-atlas/profiles.sqlite"
echo "preserve this profile" > "$profile"
bash "$package" --check
test ! -e "$HOME/.local/opt/maple-field-atlas"
bash "$package" --install
exe="$HOME/.local/opt/maple-field-atlas/current/maple-field-atlas"
first=$(readlink -f "$exe")
bash "$package" --install
test "$first" = "$(readlink -f "$exe")"
grep -Fx "Exec=\"$exe\"" "$XDG_DATA_HOME/applications/maple-field-atlas.desktop"
"$HOME/.local/bin/maple-field-atlas" --check
if [[ ${2:-} == --ui ]]; then
  xvfb-run -a "$exe" --smoke
  xvfb-run -a "$exe" --preview
  test -s native-4.jpg
fi
grep -Fx 'preserve this profile' "$profile"
