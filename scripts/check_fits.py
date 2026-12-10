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

ARMS = "for (k = [0:2]) rotate([0, 0, 120*k])"
GROUPS = {
    "module": "module_at(1);",
    "module_l": "module_at(-1);",
    "host": "for (sx = [-1, 1], x = host_x) translate([sx*x - host_w/2, mod_y0 + 0.04, host_z0 + 0.04]) cube([host_w, host_d, host_h]);",
    "duct": "duct_at(1);",
    "duct_l": "duct_at(-1);",
    "duct_cap": "for (sx = [-1, 1]) duct_cap_at(sx);",
    "cap": "for (sx = [-1, 1]) watch_cap_at(sx);",
    "pad": "plate_part();",
    "key": (
        "for (k = [0:3], c = [85, 145]) {"
        " rotate([0, 0, 90*k]) translate([0, c, base_top_z - 4.02]) splice_key();"
        " rotate([0, 0, 90*k]) translate([c, 0, base_top_z - 4.02])"
        " rotate([0, 0, 90]) splice_key(); }"
    ),
    "base": "base_part();",
    "caddy": "for (x = caddy_x) caddy_at(x);",
}
CASES: List[Tuple[str, str]] = [
    ("module", "module_l"),
    ("module", "duct"),
    ("duct", "duct_l"),
    ("duct", "caddy"),
    ("module", "caddy"),
    ("cap", "pad"),
    ("key", "base"),
    ("cap", "caddy"),
    ("cap", "duct"),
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


def main() -> int:
    trimesh = ensure_trimesh("--no-bootstrap" in sys.argv)
    failures = 0
    with tempfile.TemporaryDirectory(prefix="check-fits-") as tmpdir:
        tmp = Path(tmpdir)
        print("%-22s %14s  %s" % ("pair", "volume mm3", "status"))
        print("-" * 52)
        for a, b in CASES:
            vol = volume_of(a, b, tmp, trimesh)
            ok = vol < LIMIT_MM3
            if not ok:
                failures += 1
            print("%-22s %14.3f  %s" % ("%s x %s" % (a, b), vol, "ok" if ok else "COLLISION"))
    print("\n%d pair(s), %d collision(s), limit %.1f mm3" % (len(CASES), failures, LIMIT_MM3))
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
