#!/usr/bin/env bash
# Render every STL and the README/detail PNGs from cad/rack.scad.
set -euo pipefail

# Single-threaded CSG keeps the PNGs (depth peeling) and STL triangle order
# byte-stable between runs.
export OPENSCAD_NUM_THREADS=1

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

# Caddy exports come back in a different triangle order and with coplanar
# quads re-triangulated either way between runs.  Canonicalise: flip coplanar
# quad diagonals to the lexicographically smaller split, then sort triangles
# (identical geometry, stable bytes for the manifest).
canon_stl() {
  python3 - "$1" <<'PY'
import math, struct, sys

path = sys.argv[1]
raw = open(path, "rb").read()
count = struct.unpack_from("<I", raw, 80)[0]
recs = [struct.unpack_from("<12f", raw, 84 + i*50) for i in range(count)]

keys, verts, index = {}, [], {}
def vindex(k):
    if k not in index:
        index[k] = len(verts)
        verts.append(k)
    return index[k]

faces = []
for rec in recs:
    faces.append([vindex(tuple(round(v, 4) for v in rec[3:6])),
                  vindex(tuple(round(v, 4) for v in rec[6:9])),
                  vindex(tuple(round(v, 4) for v in rec[9:12]))])

def normal(f):
    ax, ay, az = verts[f[0]]
    bx, by, bz = verts[f[1]]
    cx, cy, cz = verts[f[2]]
    ux, uy, uz = bx-ax, by-ay, bz-az
    vx, vy, vz = cx-ax, cy-ay, cz-az
    nx, ny, nz = uy*vz-uz*vy, uz*vx-ux*vz, ux*vy-uy*vx
    l = math.sqrt(nx*nx+ny*ny+nz*nz) or 1.0
    return nx/l, ny/l, nz/l

def dot(p, q):
    return p[0]*q[0]+p[1]*q[1]+p[2]*q[2]

def tkey(f):
    return tuple(sorted(verts[k] for k in f))

for _ in range(40):
    edges = {}
    for i, f in enumerate(faces):
        for j in range(3):
            a, b = f[j], f[(j+1)%3]
            edges.setdefault((min(a, b), max(a, b)), []).append((i, a, b))
    touched, changed = set(), False
    for e in sorted(edges):
        pair = edges[e]
        if len(pair) != 2:
            continue
        (i, a, b), (j, c, d) = pair
        if not (a == d and b == c) or i in touched or j in touched:
            continue
        if len(set(faces[i]) | set(faces[j])) != 4:
            continue
        ni, nj = normal(faces[i]), normal(faces[j])
        if dot(ni, nj) < 0.9999:
            continue
        x = [k for k in faces[i] if k not in (a, b)][0]
        y = [k for k in faces[j] if k not in (a, b)][0]
        alts = [([x, y, a], [y, x, b]), ([y, x, a], [x, y, b])]
        alt = None
        for cand in alts:
            if dot(normal(cand[0]), ni) > 0.9999 and dot(normal(cand[1]), ni) > 0.9999:
                alt = cand
                break
        if alt is None:
            continue
        cur_key = tuple(sorted([tkey(faces[i]), tkey(faces[j])]))
        alt_key = tuple(sorted([tkey(alt[0]), tkey(alt[1])]))
        if alt_key < cur_key:
            faces[i], faces[j] = alt[0], alt[1]
            touched.update((i, j))
            changed = True
    if not changed:
        break

out = []
for f in faces:
    # rotate so the smallest vertex key starts the record (winding unchanged)
    rots = [(f[k], f[(k+1) % 3], f[(k+2) % 3]) for k in range(3)]
    f = min(rots, key=lambda t: (verts[t[0]], verts[t[1]], verts[t[2]]))
    n = normal(f)
    out.append(struct.pack("<12f", *n, *verts[f[0]], *verts[f[1]], *verts[f[2]]) + b"\0\0")
out.sort(key=lambda tri: struct.unpack("<12f", tri[:48]))
open(path, "wb").write(raw[:80] + struct.pack("<I", count) + b"".join(out))
PY
}

for k in 0 1 2 3; do emit base_quad_print "stl/base_quad_$k.stl" "$k"; done
emit module stl/module.stl
for k in 0 1; do emit duct "stl/duct_$k.stl"; done
for k in 0 1; do emit duct_cap "stl/duct_cap_$k.stl"; done
emit cap stl/cap.stl
emit caddy_r stl/caddy_r.stl
emit caddy_l stl/caddy_l.stl
canon_stl stl/caddy_r.stl
canon_stl stl/caddy_l.stl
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

# Airflow render.  Seal areas for the docs (M9): grille 26,452 mm2; pad window
# 216^2 = 46,656 (100% inside the wall, 0% outside); wall inner 332^2 =
# 110,224; the 3 mm strip outside the wall is 4,164 dead area (8.9% of the
# window, 31.2% of the 13,360 slot); the 12 pass gaps are 3,024 (22.6% of the
# slot, before foam refill); the 12 strap holes (576 mm2) also cross the plate
# (adapter holes inside the wall, rim slots outside); slot / window = 28.6%,
# the main restriction.  Platform stays
# ghosted and the duct caps are omitted; the IN arrows sit on the deck at the
# duct windows (under-deck arrows get lost in the transparent sort).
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
  --camera=0,-60,150,55,0,0,900 -o renders/detail-platform.png cad/rack.scad >/dev/null

echo "==> fit check"
python3 scripts/check_fits.py

echo "Done. STLs in stl/, renders in renders/." 
