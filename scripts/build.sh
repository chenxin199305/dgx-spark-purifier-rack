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

mkdir -p stl renders ref

# Assembly/reference variants plus the print-oriented variants.
parts=(base base_print module cap caddy side_caddy caddy_feet caddy_lid caddy_lid_print corner_cap corner_cap_print clip ballast_tray)
for part in "${parts[@]}"; do
  echo "==> $part.stl"
  "$OPENSCAD" -D "part=\"$part\"" -o "stl/$part.stl" \
    --export-format binstl cad/rack.scad >/dev/null
done

echo "==> ref/purifier.stl"
"$OPENSCAD" -D 'part="purifier"' -o ref/purifier.stl \
  --export-format binstl cad/rack.scad >/dev/null

echo "==> renders/assembly.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1900 \
  --camera=0,0,-150,50,0,20,5000 \
  -o renders/assembly.png cad/rack.scad >/dev/null

echo "==> renders/assembly-rear.png"
"$OPENSCAD" -D 'part="assembly"' --render --imgsize=1400,1900 \
  --camera=0,0,-150,50,0,202,5000 \
  -o renders/assembly-rear.png cad/rack.scad >/dev/null

echo "==> renders/detail-base.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="base"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,25,520 \
  -o renders/detail-base.png cad/rack.scad >/dev/null

echo "==> renders/detail-module.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="module"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,25,460 \
  -o renders/detail-module.png cad/rack.scad >/dev/null

echo "==> renders/detail-caddy.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="caddy"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,205,620 \
  -o renders/detail-caddy.png cad/rack.scad >/dev/null

echo "==> renders/detail-side.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="side"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,205,720 \
  -o renders/detail-side.png cad/rack.scad >/dev/null

echo "==> renders/detail-front.png"
"$OPENSCAD" -D 'part="assembly"' -D 'detail="module"' --render --imgsize=1600,1200 \
  --viewall --autocenter --camera=0,0,0,55,0,25,430 \
  -o renders/detail-front.png cad/rack.scad >/dev/null

echo "==> stl/check_gauge.stl"
"$OPENSCAD" -D 'part="check"' -o stl/check_gauge.stl \
  --export-format binstl cad/rack.scad >/dev/null

echo "Done. STLs in stl/, renders in renders/."
