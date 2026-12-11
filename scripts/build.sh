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
rm -f stl/*.stl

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
for k in 0 1; do emit duct "stl/duct_$k.stl"; done
for k in 0 1; do emit duct_cap "stl/duct_cap_$k.stl"; done
emit cap stl/cap.stl
emit caddy_r stl/caddy_r.stl
emit caddy_l stl/caddy_l.stl
emit thumb_nut stl/thumb_nut.stl
emit corner_cap_print stl/corner_cap_print.stl
emit base_foot stl/base_foot.stl
emit splice_key stl/splice_key.stl
emit post stl/post.stl
emit beam_l stl/beam_l.stl
emit beam_r stl/beam_r.stl
emit platform_l stl/platform_l.stl
emit platform_r stl/platform_r.stl
emit platform_splice stl/platform_splice.stl
emit beam_cleat stl/beam_cleat.stl
emit clip stl/clip.stl
emit purifier ref/purifier.stl
emit check stl/check_gauge.stl

echo "==> ref/pad_template.dxf"
"$OPENSCAD" -D 'part="pad_template"' -o ref/pad_template.dxf cad/rack.scad >/dev/null

echo "==> renders/assembly.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1700 \
  --camera=0,20,40,72,0,200,3400 -o renders/assembly.png cad/rack.scad >/dev/null

echo "==> renders/assembly-rear.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1700 \
  --camera=0,20,40,72,0,180,3400 -o renders/assembly-rear.png cad/rack.scad >/dev/null

echo "==> renders/assembly-front.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1700 \
  --camera=0,20,120,72,0,42,3400 -o renders/assembly-front.png cad/rack.scad >/dev/null

echo "==> renders/assembly-top.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="top"' --render --projection=o --imgsize=1400,1400 \
  --camera=0,0,10,0,0,0,1500 -o renders/assembly-top.png cad/rack.scad >/dev/null

echo "==> renders/airflow.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="air"' --render --projection=o --imgsize=1400,1400 \
  --camera=0,0,10,0,0,0,1500 -o renders/airflow.png cad/rack.scad >/dev/null

echo "==> renders/airflow-iso.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="air_iso"' --render --imgsize=1400,1400 \
  --camera=0,20,-120,42,0,200,2200 -o renders/airflow-iso.png cad/rack.scad >/dev/null

echo "==> renders/airflow-section.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="air_section"' --render --imgsize=1600,1200 \
  --camera=0,0,110,76,0,90,820 -o renders/airflow-section.png cad/rack.scad >/dev/null

echo "==> renders/cable.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="cable"' --render --projection=o --imgsize=1600,1600 \
  --camera=0,0,10,0,0,0,2000 -o renders/cable.png cad/rack.scad >/dev/null

echo "==> renders/detail-base.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="base"' --render --imgsize=1600,1200 \
  --camera=0,0,30,55,0,25,1000 -o renders/detail-base.png cad/rack.scad >/dev/null

echo "==> renders/detail-corner.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="corner"' --render --imgsize=1600,1200 \
  --camera=165,165,-5,112,0,45,340 -o renders/detail-corner.png cad/rack.scad >/dev/null

echo "==> renders/detail-duct.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="duct"' --render --imgsize=1600,1200 \
  --camera=83,-10,95,60,0,200,650 -o renders/detail-duct.png cad/rack.scad >/dev/null

echo "==> renders/detail-module.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="module"' --render --imgsize=1600,1200 \
  --camera=83,97,80,55,0,20,850 -o renders/detail-module.png cad/rack.scad >/dev/null

echo "==> renders/detail-caddy.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="caddy"' --render --imgsize=1600,1200 \
  --camera=135,-96,110,60,0,20,750 -o renders/detail-caddy.png cad/rack.scad >/dev/null

echo "==> renders/detail-platform.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="platform"' --render --imgsize=1600,1200 \
  --camera=0,-60,120,50,0,0,1000 -o renders/detail-platform.png cad/rack.scad >/dev/null

echo "==> fit check"
python3 scripts/check_fits.py

echo "Done. STLs in stl/, renders in renders/." 
