#!/usr/bin/env python3
"""Validate rack STL parts for printing on a Bambu Lab H2C.

Checks every ``stl/*.stl`` for watertightness, positive volume and whether its
bounding box fits the 330 x 320 x 320 mm build volume with a 5 mm safety margin
on every side. On first run the script creates ``.venv`` and installs the
packages from ``scripts/requirements.txt``.
"""

from __future__ import annotations

import argparse
import fnmatch
import json
import os
import subprocess
import sys
from pathlib import Path
from typing import List, Optional, Tuple

REPO_ROOT = Path(__file__).resolve().parent.parent
REQUIREMENTS = REPO_ROOT / "scripts" / "requirements.txt"
VENV_DIR = REPO_ROOT / ".venv"
# Host pass-through slots split these into four watertight shells.
EXPECTED_SHELLS = {"beam_l.stl": 4, "beam_r.stl": 4}


def ensure_trimesh(no_bootstrap: bool):
    try:
        import trimesh  # noqa: F401

        return trimesh
    except ImportError:
        pass

    if no_bootstrap:
        raise SystemExit(
            "trimesh is not installed. Run: python3 -m venv .venv && "
            ".venv/bin/pip install -r scripts/requirements.txt"
        )
    if os.environ.get("MESH_VALIDATOR_BOOTSTRAPPED") == "1":
        raise SystemExit("trimesh still missing after bootstrapping .venv")

    venv_python = VENV_DIR / "bin" / "python"
    if not venv_python.exists():
        print("Creating %s" % VENV_DIR, file=sys.stderr)
        subprocess.run([sys.executable, "-m", "venv", str(VENV_DIR)], check=True)

    probe = subprocess.run(
        [str(venv_python), "-c", "import trimesh"], capture_output=True
    )
    if probe.returncode != 0:
        print("Installing %s into .venv" % REQUIREMENTS.name, file=sys.stderr)
        subprocess.run(
            [str(venv_python), "-m", "pip", "install", "--quiet", "-r", str(REQUIREMENTS)],
            check=True,
            env=dict(os.environ, PIP_DISABLE_PIP_VERSION_CHECK="1"),
        )

    env = dict(os.environ, MESH_VALIDATOR_BOOTSTRAPPED="1")
    os.execve(str(venv_python), [str(venv_python), str(Path(__file__).resolve()), *sys.argv[1:]], env)


def parse_envelope(raw: str) -> Tuple[float, float, float]:
    parts = raw.lower().replace("×", "x").split("x")
    if len(parts) != 3:
        raise argparse.ArgumentTypeError("envelope must be XxYxZ, e.g. 330x320x320")
    try:
        values = tuple(float(part) for part in parts)
    except ValueError:
        raise argparse.ArgumentTypeError("envelope must contain numbers")
    if min(values) <= 0:
        raise argparse.ArgumentTypeError("envelope values must be positive")
    return values  # type: ignore[return-value]


def fmt(value: float, digits: int = 1) -> str:
    return ("%." + str(digits) + "f") % value


def display_path(path: Path) -> str:
    try:
        return str(path.relative_to(REPO_ROOT))
    except ValueError:
        return str(path)


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stl-dir", default=str(REPO_ROOT / "stl"), help="directory containing part STLs")
    parser.add_argument("--envelope", type=parse_envelope, default=(330.0, 320.0, 320.0))
    parser.add_argument("--margin", type=float, default=5.0, help="required clearance per side (mm)")
    parser.add_argument("--json-out", default=str(REPO_ROOT / "print" / "mesh-validation.json"))
    parser.add_argument(
        "--exclude",
        action="append",
        default=["assembly*.stl"],
        metavar="GLOB",
        help="skip diagnostic meshes (default: assembly*.stl; repeatable)",
    )
    parser.add_argument("--no-bootstrap", action="store_true", help="do not create .venv")
    args = parser.parse_args(argv)

    trimesh = ensure_trimesh(args.no_bootstrap)

    stl_dir = Path(args.stl_dir).expanduser().resolve()
    if not stl_dir.is_dir():
        print("STL directory does not exist: %s" % stl_dir, file=sys.stderr)
        return 2
    files = sorted(
        path for path in stl_dir.iterdir() if path.is_file() and path.suffix.lower() == ".stl"
    )
    skipped = [
        path
        for path in files
        if any(fnmatch.fnmatch(path.name.lower(), pattern.lower()) for pattern in args.exclude)
    ]
    files = [path for path in files if path not in skipped]
    if skipped:
        print("Skipping diagnostic mesh(es): %s" % ", ".join(path.name for path in skipped))
    if not files:
        print("No STL files found in %s" % stl_dir, file=sys.stderr)
        return 2

    limits = tuple(envelope - 2 * args.margin for envelope in args.envelope)
    print(
        "Build envelope: %.1f x %.1f x %.1f mm; margin %.1f mm/side; max part %.1f x %.1f x %.1f mm"
        % (*args.envelope, args.margin, *limits)
    )

    rows: List[dict] = []
    failures = 0
    header = "%-26s %8s %10s %12s %7s %-24s %s" % (
        "part",
        "tris",
        "watertight",
        "volume cm3",
        "shells",
        "bbox X x Y x Z (mm)",
        "fits",
    )
    print(header)
    print("-" * len(header))

    for path in files:
        try:
            loaded = trimesh.load(str(path), force="mesh")
        except Exception as exc:  # noqa: BLE001 - report per-file load errors
            print("%-26s  LOAD ERROR: %s" % (path.name, exc))
            rows.append({"part": path.name, "error": str(exc), "fits": False})
            failures += 1
            continue

        if isinstance(loaded, trimesh.Scene):
            mesh = loaded.dump(concatenate=True)
        else:
            mesh = loaded

        watertight = bool(mesh.is_watertight)
        winding = bool(mesh.is_winding_consistent)
        volume = float(mesh.volume)
        shells = len([body for body in mesh.split(only_watertight=False) if len(body.faces)])
        expected_shells = EXPECTED_SHELLS.get(path.name, 1)
        extents = [float(value) for value in mesh.extents]
        bounds = [[float(value) for value in mesh.bounds[0]], [float(value) for value in mesh.bounds[1]]]
        fit = all(extents[index] <= limits[index] + 1e-6 for index in range(3))

        problems = []
        if not watertight:
            problems.append("not watertight")
        if not winding:
            problems.append("inconsistent winding")
        if volume <= 1e-3:
            problems.append("non-positive volume")
        if shells != expected_shells:
            problems.append("%d shells (expected %d)" % (shells, expected_shells))
        if not fit:
            over = [
                "%s %.1f > %.1f" % (axis, extents[i], limits[i])
                for i, axis in enumerate("XYZ")
                if extents[i] > limits[i] + 1e-6
            ]
            problems.append("over envelope: " + ", ".join(over))

        status = "yes" if fit and not problems else "NO"
        if problems:
            failures += 1
        print(
            "%-26s %8d %10s %12.2f %7s %-24s %s%s"
            % (
                path.name,
                len(mesh.faces),
                "yes" if watertight and winding else "no",
                volume / 1000.0,
                str(shells),
                "%s x %s x %s" % (fmt(extents[0]), fmt(extents[1]), fmt(extents[2])),
                status,
                "" if not problems else "  [" + "; ".join(problems) + "]",
            )
        )
        rows.append(
            {
                "part": path.name,
                "file": display_path(path),
                "triangles": int(len(mesh.faces)),
                "watertight": watertight,
                "winding_consistent": winding,
                "volume_mm3": round(volume, 3),
                "shells": shells,
                "extents_mm": [round(value, 3) for value in extents],
                "bbox_min_mm": [round(value, 3) for value in bounds[0]],
                "bbox_max_mm": [round(value, 3) for value in bounds[1]],
                "fits_envelope": bool(fit and not problems),
                "problems": problems,
            }
        )

    result = {
        "stl_dir": display_path(stl_dir),
        "envelope_mm": list(args.envelope),
        "margin_mm": args.margin,
        "limits_mm": [round(value, 3) for value in limits],
        "parts": rows,
        "failures": failures,
    }
    json_out = Path(args.json_out).expanduser()
    json_out.parent.mkdir(parents=True, exist_ok=True)
    json_out.write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("\n%d part(s), %d failure(s); wrote %s" % (len(rows), failures, json_out))
    return 0 if failures == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
