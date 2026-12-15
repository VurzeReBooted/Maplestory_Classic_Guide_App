#!/bin/bash
set -euo pipefail
export LC_ALL=C
case ${1:-} in
  --help) echo "Run with --check to verify only, --install to install without opening, or no arguments to install and launch."; exit 0 ;;
  --check|--install|"") ;;
  *) echo "Unknown option. Try --help." >&2; exit 2 ;;
esac
[[ $(uname -sm) == "Linux x86_64" ]] || { echo "Linux x86-64 required." >&2; exit 1; }
root="$HOME/.local/opt/maple-field-atlas"
apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
if [[ ${1:-} == --check ]]; then
  base=${TMPDIR:-/tmp}
else
  mkdir -p "$root" "$apps" "$HOME/.local/bin"
  base=$root
fi
stage=$(mktemp -d "$base/atlas.XXXXXXXX")
trap 'if [[ -n $stage ]]; then rm -rf -- "$stage"; fi' EXIT
line=$(awk '/^__ATLAS_PAYLOAD__$/ {print NR+1;exit}' "$0")
tail -n +"$line" "$0" | tar -xJf - -C "$stage"
(cd "$stage" && sha256sum -c SHA256SUMS && ./maple-field-atlas --check) || {
  echo "Verification failed. Check GTK 3 and SQLite (Arch: sudo pacman -S --needed gtk3 sqlite)." >&2
  exit 1
}
if [[ ${1:-} == --check ]]; then exit 0; fi
# Swap only our own application link. Never write into the profile directory.
version="$root/$(sha256sum "$stage/SHA256SUMS" | cut -c1-32)"
if [[ -d $version ]] && cmp -s "$stage/SHA256SUMS" "$version/SHA256SUMS" && (cd "$version" && sha256sum --quiet -c SHA256SUMS); then
  rm -rf -- "$stage"
elif [[ ! -e $version ]]; then
  mv -T "$stage" "$version"
else
  version=$stage
fi
next=$stage.next
stage=""
ln -s "$version" "$next"
mv -Tf "$next" "$root/current"
stage=""
launcher="$HOME/.local/bin/maple-field-atlas"
if [[ ! -e $launcher && ! -L $launcher ]] || [[ $(readlink "$launcher" || true) == "$root/current/maple-field-atlas" ]]; then
  ln -sfn "$root/current/maple-field-atlas" "$launcher"
fi
exe=$(printf '%s' "$root/current/maple-field-atlas" | sed 's/[\\"$`]/\\\\&/g;s/%/%%/g')
cat > "$apps/maple-field-atlas.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Maple Field Atlas
Comment=Offline MapleStory Classic guide and character planner
Exec="$exe"
Icon=$root/current/maple-field-atlas.svg
Terminal=false
Categories=Game;Utility;
DESKTOP
if command -v update-desktop-database >/dev/null; then update-desktop-database "$apps" || true; fi
echo "Installed Maple Field Atlas. Open it from your application launcher."
if [[ $# == 0 && -n ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]]; then exec "$root/current/maple-field-atlas"; fi
exit 0
__ATLAS_PAYLOAD__
