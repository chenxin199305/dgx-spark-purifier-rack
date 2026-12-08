#!/usr/bin/env bash
# Render every STL and the README/detail PNGs from cad/rack.scad.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPENSCAD="${OPENSCAD:-/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD}"
cd "$ROOT"

if [[ ! -x "$OPENSCAD" ]]; then
  echo "OpenSCAD not found at $OPENSCAD (set OPENSCAD=...)" >&2
  exit 1
fi

mkdir -p stl renders ref print/tmp

emit() {
  local part="$1" out="$2" k="${3:-}"
  echo "==> $out"
  if [[ -n "$k" ]]; then
    "$OPENSCAD" -D "part=\"$part\"" -D "kpart=$k" -o "$out" --export-format binstl cad/rack.scad >/dev/null
  else
    "$OPENSCAD" -D "part=\"$part\"" -o "$out" --export-format binstl cad/rack.scad >/dev/null
  fi
}

for k in 0 1 2 3; do emit base_quad_print "stl/base_quad_$k.stl" "$k"; done
emit module stl/module.stl
emit hub stl/hub.stl
emit caddy stl/caddy.stl
emit cap stl/cap.stl
emit hub_cap stl/hub_cap.stl
emit hub_cap_print stl/hub_cap_print.stl
emit corner_cap stl/corner_cap.stl
emit corner_cap_print stl/corner_cap_print.stl
emit clip stl/clip.stl
emit splice_key stl/splice_key.stl
emit base_foot stl/base_foot.stl
emit ballast_tray stl/ballast_tray.stl
emit purifier ref/purifier.stl
emit check stl/check_gauge.stl

echo "==> renders/assembly.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1700 \
  --camera=0,0,-150,50,0,35,3300 -o renders/assembly.png cad/rack.scad >/dev/null

echo "==> renders/assembly-rear.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1700 \
  --camera=0,0,-150,50,0,145,3300 -o renders/assembly-rear.png cad/rack.scad >/dev/null

echo "==> renders/assembly-top.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1400 \
  --camera=0,0,-150,0,0,0,1800 -o renders/assembly-top.png cad/rack.scad >/dev/null

echo "==> renders/airflow.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="air"' --render --imgsize=1400,1400 \
  --camera=0,0,-150,0,0,0,2200 -o renders/airflow.png cad/rack.scad >/dev/null

echo "==> renders/detail-base.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="base"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,25,1000 -o renders/detail-base.png cad/rack.scad >/dev/null

echo "==> renders/detail-hub.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="hub"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,35,700 -o renders/detail-hub.png cad/rack.scad >/dev/null

echo "==> renders/detail-caddy.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="caddy"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,205,800 -o renders/detail-caddy.png cad/rack.scad >/dev/null

echo "==> renders/detail-module.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="module"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,25,520 -o renders/detail-module.png cad/rack.scad >/dev/null

echo "Done. STLs in stl/, renders in renders/."
