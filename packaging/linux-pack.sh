#!/bin/bash
set -euo pipefail
export LC_ALL=C
dest=${1:?Pass output .run path}
sha256sum -c SHA256SUMS
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
mkdir "$stage/data"
cp maple-field-atlas atlas.db DROP-ESTIMATES.md DROP-EVIDENCE.md ENEMY-DATA.md ENEMY-DROP-LINKS.md FOUNDER-SAMPLES.md ITEM-CATALOG-EVIDENCE.md JOB-BUILD-EVIDENCE.md RARE-DROP-EVIDENCE.md README.md WORLD-DATA.md "$stage/"
cp data/canopy.jpg data/sim.db data/extra.db data/world.jpg data/community.tsv data/enemy-drop-links.tsv "$stage/data/"
cp packaging/maple-field-atlas.svg "$stage/"
(cd "$stage" && sha256sum maple-field-atlas atlas.db *.md data/* *.svg > SHA256SUMS)
cat packaging/linux-install.sh > "$dest"
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -C "$stage" -cf - . | xz -T1 -3 >> "$dest"
chmod +x "$dest"
