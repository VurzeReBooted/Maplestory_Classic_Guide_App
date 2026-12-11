#!/usr/bin/env bash
# A separate Android WebView shell for the HTML emitted by Maple Field Atlas.
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
sdk=${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}
: "${sdk:?Set ANDROID_SDK_ROOT to your Android SDK}"
tools=${ANDROID_BUILD_TOOLS:-"$sdk/build-tools/34.0.0"}
platform=${ANDROID_PLATFORM_JAR:-"$sdk/platforms/android-34/android.jar"}
: "${ATLAS_KEYSTORE:?Set ATLAS_KEYSTORE to the path of your own signing keystore}"
: "${ATLAS_SIGN_ALIAS:?Set ATLAS_SIGN_ALIAS to the alias in that private keystore}"
: "${ATLAS_SIGN_PASSWORD:?Set/export ATLAS_SIGN_PASSWORD in your shell; do not commit it}"
export ATLAS_SIGN_PASSWORD
if [[ -n "${ATLAS_KEY_PASSWORD:-}" ]]; then export ATLAS_KEY_PASSWORD; fi
guide=${1:-"$here/../../Maple-Field-Atlas-R06.html"}
out=${2:-"$PWD/Maple-Field-Atlas-Android-R06.apk"}
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/classes" "$work/dex" "$work/assets"
cp -- "$guide" "$work/assets/Maple-Field-Atlas-R06.html"
javac -source 8 -target 8 -classpath "$platform" -d "$work/classes" \
  "$here/java/org/vurze/maplefieldatlas/AtlasActivity.java"
mapfile -d '' classes < <(find "$work/classes" -name '*.class' -print0)
"$tools/d8" --min-api 23 --lib "$platform" --output "$work/dex" "${classes[@]}"
"$tools/aapt" package -f -I "$platform" -M "$here/AndroidManifest.xml" -S "$here/res" \
  -A "$work/assets" -F "$work/raw.apk"
(cd "$work/dex" && zip -q "$work/raw.apk" classes.dex)
"$tools/zipalign" -f 4 "$work/raw.apk" "$work/aligned.apk"
extra=()
if [[ -n "${ATLAS_KEY_PASSWORD:-}" ]]; then extra=(--key-pass env:ATLAS_KEY_PASSWORD); fi
"$tools/apksigner" sign --ks "$ATLAS_KEYSTORE" --ks-key-alias "$ATLAS_SIGN_ALIAS" \
  --ks-pass env:ATLAS_SIGN_PASSWORD "${extra[@]}" --v4-signing-enabled false \
  --out "$out" "$work/aligned.apk"
"$tools/zipalign" -c 4 "$out"
"$tools/apksigner" verify --verbose "$out"
printf 'Built and verified: %s\n' "$out"
