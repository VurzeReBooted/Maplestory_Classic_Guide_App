#!/usr/bin/env bash
# Run from the repository root. Only read data from the external checkout.
set -euo pipefail
export LC_ALL=C
api=${1:?Pass the OSMS data/api/v1 directory}
tmp=$(realpath "$(mktemp -d)")
trap 'rm -rf -- "$tmp"' EXIT
(
  cd "$api"
  echo 'dddc180e43a30fddbaedf305c951d3d2d98525d33e434a584e681c81a83f2f7f  meta.json' | sha256sum -c -
  sqlite3 -bail :memory: "select json_extract(value,'$.sha256')||'  '||key from json_each(cast(readfile('meta.json') as text),'$.files')" | sha256sum -c -
)
cat data/atlas.xz.* | xz -dc > "$tmp/atlas.db"
grep '  atlas.db$' SHA256SUMS | (cd "$tmp"; sha256sum -c -)
grep "  data/extra.db$" SHA256SUMS | sha256sum -c -
cp tests/simulator.sql "$tmp/"
(cd "$api"; sqlite3 -bail "$tmp/expected-sim.db" < "$tmp/simulator.sql")
grep "  data/sim.db$" SHA256SUMS | sha256sum -c -
cp tests/extra.sql "$tmp/"
(cd "$api"; sqlite3 -bail "$tmp/expected.db" < "$tmp/extra.sql")
# Replay the same SQL the Vurze app runs. Stop before the route session begins.
{
  echo "attach 'atlas.db' as atlas;"
  sed -n 's/^  execute("\(create temp table hunting as .*\)")$/\1;/p' source/dashboard.vz
  sed -n '/^fn build_connections()/,/^}/s/^  execute("\(.*\)")$/\1;/p' source/connections.vz
} > "$tmp/setup.sql"
ln -s "$(realpath "$api")" "$tmp/api"
ln -s "$PWD/data" "$tmp/data"
cp tests/audit.sql "$tmp/"
(cd "$tmp"; sqlite3 -bail :memory: < audit.sql)
