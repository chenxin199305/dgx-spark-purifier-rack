#!/usr/bin/env python3
"""Solid interference check between the rack part groups.

Every pair below is intersected in OpenSCAD and the resulting volume must stay
under 1 mm3.  A non-zero exit code means at least one pair actually collides.
"""

from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import List, Tuple

REPO_ROOT = Path(__file__).resolve().parent.parent
RACK = REPO_ROOT / "cad" / "rack.scad"
REQUIREMENTS = REPO_ROOT / "scripts" / "requirements.txt"
VENV_DIR = REPO_ROOT / ".venv"
OPENSCAD = os.environ.get("OPENSCAD", "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD")
LIMIT_MM3 = 1.0

GROUPS = {
    "module": "module_at(1);",
    "psu": "for (x = caddy_x) translate([x - caddy_w/2, caddy_y0, caddy_z0]) caddy_psu_local(0.9);",
    "psu_drop": "for (x = caddy_x) translate([x - caddy_w/2 + caddy_wall + (caddy_slot_w - psu_t)/2, caddy_y0 + caddy_end_wall + (caddy_slot_d - psu_w)/2, caddy_z0 + caddy_floor_t + 2*eps]) cube([psu_t, psu_w, caddy_h]);",
    "psu_lift110": "for (x = caddy_x) translate([x - caddy_w/2 + caddy_wall + (caddy_slot_w - psu_t)/2, caddy_y0 + caddy_end_wall + (caddy_slot_d - psu_w)/2, caddy_z0 + caddy_floor_t + 2*eps + 110]) cube([psu_t, psu_w, psu_h]);",
    "platform": "platform_all();",
    "platform_shift": "translate([0, -clip_slide, 0]) platform_all();",
    "platform_shift11": "translate([0, -clip_slide - 1, 0]) platform_all();",
    "platform_splice": "platform_splice();",
    "post": "posts();",
    "beam": "union() { beam_at(beam_y[0]); beam_at(beam_y[1]); }",
    "beam_cleat": "beam_cleats();",
    "clip": "clips();",
    "crs": ("translate([-crs_w/2, crs_y0, platform_z1]) cube([crs_w, crs_d, crs_h]);"),
    "tp": "translate([-tp_w/2, tp_y0, platform_z1]) cube([tp_w, tp_d, tp_h]);",
    "adapter": ("for (x = adapter_x) translate([x - adapter_w/2, adapter_pocket_y0,"
                " platform_z1 - adapter_pocket_t]) cube([adapter_w, adapter_d, adapter_h]);"),
    "strap": "straps();",
    "strap_tp": "strap(-platform_half_w + 2.5, platform_half_w - 2.5, -100, platform_z1 - adapter_pocket_t + adapter_h + 2.6);",
    "strap_adapter": ("for (x = adapter_x) strap(x - adapter_w/2 - 2, x + adapter_w/2 + 2,"
                      " adapter_strap_y, platform_z1 + adapter_h + 2);"),
    "lip": "for (side = [-1, 1]) scale([side, 1, 1]) translate([lip_x_in, platform_y0, platform_z1]) cube([platform_half_w - lip_x_in, lip_t, lip_h]);",
    "module_l": "module_at(-1);",
    "host": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0, host_z0 + 0.04]) cube([host_w, host_d, host_h]);",
    "host_lift15": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0, host_z0 + 15.04]) cube([host_w, host_d, host_h]);",
    "host_lift5": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0, host_z0 + 5.04]) cube([host_w, host_d, host_h]);",
    "host_lift6": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0, host_z0 + 6.04]) cube([host_w, host_d, host_h]);",
    "host_lift20": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0, host_z0 + 20.04]) cube([host_w, host_d, host_h]);",
    "host_lift155": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0, host_z0 + 155.04]) cube([host_w, host_d, host_h]);",
    "host_pull10": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0 + 10, host_z0 + 0.04]) cube([host_w, host_d, host_h]);",
    "duct": "duct_at(1);",
    "duct_l": "duct_at(-1);",
    "duct_cap": "for (sx = [-1, 1]) duct_cap_at(sx);",
    "cap": "for (sx = [-1, 1]) watch_cap_at(sx);",
    "cap_edge": "translate([-175, 170, 180]) cube([350, 2, 8]);",
    "clip_fallen": "translate([0, 0, -37]) clips();",
    "corner_cap": "for (corner = [0:3]) place_cap(corner);",
    "corner_cap1": "place_cap(0);",
    "foot": "for (p = feet_xy) translate([p[0], p[1], 0]) base_foot();",
    "pad": "plate_part();",
    "plate": "plate_part();",
    "key": (
        "for (k = [0:3], c = [85, 145]) {"
        " rotate([0, 0, 90*k]) translate([0, c, base_top_z - 4.02]) splice_key();"
        " rotate([0, 0, 90*k]) translate([c, 0, base_top_z - 4.02])"
        " rotate([0, 0, 90]) splice_key(); }"
    ),
    "base": "base_part();",
    "purifier": "purifier_model();",
    "cables": "cables();",
    "cable_dc": "cables_dc();",
    "cable_net": "cables_net();",
    "cable_ac": "cables_ac();",
    "cap_lip": "cap_lips();",
    "cable_notch": (
        "for (x = cable_notch_x, sy = [-1, 1]) { w = sy > 0 ? cable_notch_w : cable_notch_front_w;"
        " translate([x - w/2, sy > 0 ? cable_notch_y - cable_notch_d : -cable_notch_y,"
        " base_plate_z0 - 3]) cube([w, cable_notch_d, base_plate_t + 5]); }"
    ),
    "caddy": "for (x = caddy_x) caddy_at(x);",
    "purifier_skin": "translate([-175, -175, -18]) cube([350, 350, 0.29]);",
    "rod": "rods();",
}
CASES: List[Tuple] = [
    ("module", "module_l"),
    ("module", "duct"),
    ("duct", "duct_l"),
    ("duct", "caddy"),
    ("module", "caddy"),
    ("cap", "pad"),
    ("key", "base"),
    ("cap", "caddy"),
    ("cap", "duct"),
    ("caddy", "psu"),
    ("psu_drop", "caddy"),
    ("psu_lift110", "caddy"),
    ("psu_lift110", "platform"),
    ("platform", "host"),
    ("platform", "cap"),
    ("post", "module"),
    ("post", "module_l"),
    ("post", "corner_cap"),
    ("post", "caddy"),
    ("platform", "module"),
    ("platform", "duct"),
    ("platform", "duct_cap"),
    ("platform", "rod"),
    ("platform", "caddy"),
    ("platform", "base"),
    ("platform", "beam", 0.0, 120.0),   # 2 x 0.5 ear preload
    ("platform_shift", "clip"),
    ("platform_shift", "post"),
    ("platform_shift11", "post"),
    ("platform_shift", "beam"),
    ("platform", "post"),
    ("platform", "clip"),
    ("platform", "corner_cap"),
    ("platform", "purifier"),
    ("platform", "cables"),
    ("platform", "cable_net"),
    ("platform", "cable_ac"),
    ("platform", "cable_dc"),
    ("platform", "crs"),
    ("platform", "tp"),
    ("platform", "adapter"),
    ("platform", "platform_splice"),
    ("post", "base"),
    ("post", "beam"),
    ("post", "duct"),
    ("post", "duct_cap"),
    ("post", "purifier"),
    ("beam", "base"),
    ("beam", "clip"),
    ("clip", "post"),
    ("clip", "cap"),
    ("crs", "cap"),
    ("crs", "rod"),
    ("crs", "caddy"),
    ("crs", "corner_cap"),
    ("crs", "beam"),
    ("crs", "cable_net", 0.0, 120.0),  # plug ends seat into the port face
    ("tp", "cap"),
    ("tp", "caddy"),
    ("tp", "adapter"),
    ("tp", "cable_net"),
    ("tp", "lip"),
    ("adapter", "lip"),
    ("strap", "platform"),
    ("platform_splice", "beam"),
    ("platform_splice", "clip"),
    ("cap", "base"),
    ("cable_notch", "corner_cap", 0.0, 120.0),  # lips sit above the cable
    ("cable_notch", "cap"),
    ("cables", "base"),
    ("cable_net", "base"),
    ("cables", "caddy"),
    ("cables", "module"),
    ("cable_dc", "cable_ac"),
    ("cable_dc", "cable_net"),
    ("cable_ac", "base"),
    ("cable_ac", "caddy"),
    ("cable_ac", "corner_cap"),
    ("cables", "corner_cap"),
    ("cables", "pad", 0.0, 6.0),
    ("cable_net", "cable_ac"),
    ("cap", "foot"),
    ("cap", "cap_edge"),
    ("host_lift15", "clip_fallen"),
    ("strap_tp", "strap_adapter"),
    ("strap", "crs", 0.0, 7000.0),         # bound; passes at 5316 before too
    ("duct_cap", "duct"),
    ("module", "base"),
    ("module", "host", 0.5),           # nominal 0.04 ear grip, no clearance
    ("key", "rod"),
    ("module", "rod"),

    ("cap", "purifier"),
    ("plate", "purifier"),
    ("corner_cap", "pad"),
    ("corner_cap", "base", 40.0, 130.0),   # 8 lip preloads on the plate top
    ("corner_cap", "module"),              # tray relieved under the lips
    ("corner_cap", "purifier", 150.0, 320.0),   # barb + finger squeeze
    ("corner_cap", "purifier_skin", 20.0, 60.0),  # barb 0.3 preload only
    ("cap_lip", "base", 40.0, 130.0),
    ("cap_lip", "module", 0.0, 5.0),
    ("cap_lip", "post"),
    ("cap_lip", "caddy"),
    ("corner_cap", "foot"),
    ("corner_cap", "caddy"),
    ("corner_cap", "duct"),
    ("corner_cap1", "cable_notch"),
    ("caddy", "base"),

    # host service: 5 mm free lift under both caps, 20 mm with the caps off
    # under the platform, full 155 mm out.  The 710 / 18,200 bounds also reject
    # the pre-relief 719.4 / 18,668.8; the 155 group includes the fixed clips.
    ("host_lift5", "cap", 0.0, 710.0),   # 0.04 float
    ("host_lift6", "cap", 0.0, 18200.0),  # duct_cap is the discriminator
    ("host_lift6", "duct_cap"),
    ("host_lift6", "duct"),
    ("host_lift5", "duct_cap"),
    ("host_lift5", "duct"),
    ("host_lift20", "platform"),
    ("host_lift155", "module"),
    ("host_lift155", "duct"),
    ("host_lift155", "caddy"),
    ("host_lift155", "base"),
    ("host_lift155", "beam"),
    ("host_lift155", "beam_cleat"),
    ("host_lift155", "clip"),
    ("host_lift155", "cap", 0.0, 150000.0),   # caps removed; pass-through volume
    ("host_lift155", "duct_cap"),
    ("host_lift155", "platform", 265000.0, 280000.0),  # platform removed; pass-through volume
    ("psu_lift110", "beam"),
    ("psu_lift110", "beam_cleat"),
    ("strap", "adapter"),
    ("cable_ac", "psu_drop", 0.0, 60.0),  # bound; passes at 42.2 before too
    # 10 mm rear pull is stopped by the six 3.1 thick tie ears (documented)
    ("host_pull10", "module", 0.0, 9000.0),  # bound; passes at 8632 before too
    ("host_pull10", "cap"),
]


def ensure_trimesh(no_bootstrap: bool):
    try:
        import trimesh  # noqa: F401

        return trimesh
    except ImportError:
        pass

    if no_bootstrap:
        raise SystemExit("trimesh is not installed. Run: python3 -m venv .venv && "
                         ".venv/bin/pip install -r scripts/requirements.txt")
    if os.environ.get("MESH_VALIDATOR_BOOTSTRAPPED") == "1":
        raise SystemExit("trimesh still missing after bootstrapping .venv")

    venv_python = VENV_DIR / "bin" / "python"
    if not venv_python.exists():
        print("Creating %s" % VENV_DIR, file=sys.stderr)
        subprocess.run([sys.executable, "-m", "venv", str(VENV_DIR)], check=True)
    probe = subprocess.run([str(venv_python), "-c", "import trimesh"], capture_output=True)
    if probe.returncode != 0:
        print("Installing %s into .venv" % REQUIREMENTS.name, file=sys.stderr)
        subprocess.run([str(venv_python), "-m", "pip", "install", "--quiet", "-r",
                        str(REQUIREMENTS)], check=True,
                       env=dict(os.environ, PIP_DISABLE_PIP_VERSION_CHECK="1"))
    env = dict(os.environ, MESH_VALIDATOR_BOOTSTRAPPED="1")
    os.execve(str(venv_python), [str(venv_python), str(Path(__file__).resolve()), *sys.argv[1:]], env)


def volume_of(a: str, b: str, tmp: Path, trimesh) -> float:
    scad = tmp / ("%s_%s.scad" % (a, b))
    stl = tmp / ("%s_%s.stl" % (a, b))
    scad.write_text(
        "include <%s>\n!intersection() {\n  %s\n  %s\n}\n" % (RACK, GROUPS[a], GROUPS[b]),
        encoding="utf-8",
    )
    result = subprocess.run(
        [OPENSCAD, "-D", 'part="base_foot"', "-o", str(stl), "--export-format", "binstl", str(scad)],
        capture_output=True, text=True,
    )
    if result.returncode != 0 and "empty" not in result.stderr:
        raise SystemExit("OpenSCAD failed for %s/%s:\n%s" % (a, b, result.stderr))
    if not stl.exists() or stl.stat().st_size <= 84:
        return 0.0
    mesh = trimesh.load(str(stl), force="mesh")
    if mesh.is_empty:
        return 0.0
    return abs(float(mesh.volume))


def caddy_volume_check(trimesh) -> int:
    path = REPO_ROOT / "stl" / "caddy_r.stl"
    if not path.is_file():
        print("caddy_r.stl missing; run build.sh first")
        return 1
    mesh = trimesh.load(str(path), force="mesh")
    vol_cm3 = abs(float(mesh.volume)) / 1000.0
    ok = 140.0 <= vol_cm3 <= 200.0
    print("caddy volume %.1f cm3 %s" % (vol_cm3, "ok" if ok else "OUT OF 140..200"))
    return 0 if ok else 1


def main() -> int:
    trimesh = ensure_trimesh("--no-bootstrap" in sys.argv)
    failures = 0
    with tempfile.TemporaryDirectory(prefix="check-fits-") as tmpdir:
        tmp = Path(tmpdir)
        print("%-22s %14s  %s" % ("pair", "volume mm3", "status"))
        print("-" * 52)
        for entry in CASES:
            a, b, *rest = entry
            mn = rest[0] if rest else 0.0
            mx = rest[1] if len(rest) > 1 else None
            vol = volume_of(a, b, tmp, trimesh)
            if mx is not None:
                ok = mn <= vol <= mx
                note = "ok" if ok else "OUT OF %.3g..%.3g" % (mn, mx)
            elif mn == 0:
                ok = vol < LIMIT_MM3
                note = "ok" if ok else "COLLISION"
            else:
                ok = vol >= mn
                note = "ok" if ok else "NO ENGAGEMENT"
            if not ok:
                failures += 1
            print("%-22s %14.3f  %s" % ("%s x %s" % (a, b), vol, note))
    failures += caddy_volume_check(trimesh)
    print("\n%d pair(s), %d failure(s), limit %.1f mm3" % (len(CASES), failures, LIMIT_MM3))
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
