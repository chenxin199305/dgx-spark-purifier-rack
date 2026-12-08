#!/usr/bin/env python3
"""Build per-plate BambuStudio 3MF projects for the DGX Spark rack.

The H2C build plate is 330 x 320 mm. The plate plan keeps every printed part
inside that envelope:

  plate 1      base plate
  plates 2-9   one 4-slot Spark module each
  plates 10-11 outboard PSU side caddy (x2 sides)
  plates 12-13 top cable bay + feet + 2 corner caps (x2 towers)
  plates 14-15 cable-bay lid + 2 corner caps (x2 towers)
  plates 16-17 top cap + 4 cable clips (x2 towers)
  plates 18-19 ballast tray (x2 towers)

Each 3MF is exported with the flattened H2C 0.4 mm profile, arranged by
BambuStudio, then patched so ``curr_bed_type`` is Textured PEI Plate.
"""

from __future__ import annotations

import argparse
import fnmatch
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

SCRIPT_DIR = Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

import flatten_profiles as fp  # noqa: E402

BAMBU_DEFAULT = "/Applications/BambuStudio.app/Contents/MacOS/BambuStudio"
BED_TYPE = fp.BED_TYPE
# BambuStudio arranges the 300 mm base at x=25 on the H2C, which puts its 5 mm
# brim exactly on the 330 mm plate edge and outside the 325 mm single-nozzle
# area. x=10 keeps 5 mm clearance on both sides in single-left-nozzle mode.
BASE_X_MM = 10.0

ROLE_PATTERNS: Dict[str, List[str]] = {
    "base": ["base_print.stl"],
    "module": ["module*.stl", "*_module.stl"],
    "tray": ["*tray*.stl"],
    "post": ["*post*.stl"],
    "cap": ["cap.stl"],
    "caddy": ["*caddy*.stl", "*psu*.stl"],
    "side_caddy": ["side_caddy*.stl"],
    "feet": ["caddy_feet*.stl", "feet*.stl"],
    "lid": ["caddy_lid_print.stl"],
    "corner_cap": ["corner_cap_print.stl"],
    "ballast_tray": ["ballast_tray.stl"],
    "clip": ["*clip*.stl"],
}
OPTIONAL_ROLES = {"clip"}
REQUIRED_ROLES = ["base", "cap", "caddy", "side_caddy", "feet", "lid", "corner_cap", "ballast_tray"]


def display_path(path: Path) -> str:
    try:
        return str(path.relative_to(SCRIPT_DIR.parent))
    except ValueError:
        return str(path)


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def bambu_version(bambu: Path) -> str:
    try:
        with tempfile.TemporaryDirectory(prefix="bambu-version-") as tmp:
            result = subprocess.run(
                [str(bambu), "--help"],
                capture_output=True,
                text=True,
                timeout=30,
                cwd=tmp,
            )
    except (OSError, subprocess.TimeoutExpired):
        return "unknown"
    match = re.search(r"BambuStudio-([\d.]+):", result.stdout + result.stderr)
    return match.group(1) if match else "unknown"


def resolve_roles(stl_dir: Path, overrides: Dict[str, Path]) -> Dict[str, Path]:
    files = sorted(
        path for path in stl_dir.iterdir() if path.is_file() and path.suffix.lower() == ".stl"
    )
    resolved: Dict[str, Path] = {}
    for role, patterns in ROLE_PATTERNS.items():
        if role in overrides:
            explicit = overrides[role]
            if not explicit.is_file():
                raise SystemExit("Role %s points at missing file: %s" % (role, explicit))
            resolved[role] = explicit
            continue

        matches: List[Path] = []
        for pattern in patterns:
            for path in files:
                if role == "caddy" and (
                    "lid" in path.name.lower()
                    or "feet" in path.name.lower()
                    or "corner_cap" in path.name.lower()
                    or "side_caddy" in path.name.lower()
                ):
                    continue

                if role == "module" and ("tray" in path.name.lower() or "post" in path.name.lower()):
                    continue
                if fnmatch.fnmatch(path.name.lower(), pattern.lower()) and path not in matches:
                    matches.append(path)

        if len(matches) == 1:
            resolved[role] = matches[0]
        elif len(matches) > 1:
            listing = "\n  ".join(str(path) for path in matches)
            raise SystemExit(
                "Role %s matches more than one STL; choose one with --role %s=PATH:\n  %s"
                % (role, role, listing)
            )
    return resolved


def missing_required(resolved: Dict[str, Path]) -> List[str]:
    missing = [role for role in REQUIRED_ROLES if role not in resolved]
    if "module" not in resolved:
        missing.extend(role for role in ("tray", "post") if role not in resolved)
    return missing


def plate_specs(resolved: Dict[str, Path]) -> List[Dict[str, object]]:
    plates: List[Dict[str, object]] = [
        {"number": 1, "slug": "base", "parts": [("base", 1)], "brim": "outer"}
    ]
    for index in range(1, 9):
        if "module" in resolved:
            parts: List[Tuple[str, int]] = [("module", 1)]
        else:
            parts = [("tray", 1), ("post", 4)]
        plates.append(
            {"number": index + 1, "slug": "module_%d" % index, "parts": parts, "brim": "outer"}
        )
    for i in range(2):
        n = 10 + i
        plates.append(
            {"number": n, "slug": "side_caddy_%d" % (i+1), "parts": [("side_caddy", 1)], "brim": "outer"}
        )
    for i in range(2):
        n = 12 + i
        plates.append(
            {"number": n, "slug": "caddy_%d" % (i+1), "parts": [("caddy", 1), ("feet", 1), ("corner_cap", 2)], "brim": "none"}
        )
    for i in range(2):
        n = 14 + i
        plates.append(
            {"number": n, "slug": "lid_%d" % (i+1), "parts": [("lid", 1), ("corner_cap", 2)], "brim": "none"}
        )
    for i in range(2):
        n = 16 + i
        plates.append(
            {"number": n, "slug": "cap_%d" % (i+1), "parts": [("cap", 1)], "brim": "none"}
        )
    for i in range(2):
        n = 18 + i
        plates.append({"number": n, "slug": "tray_%d" % (i+1), "parts": [("ballast_tray", 1)], "brim": "none"})
    return plates


def plate_parts(spec: Dict[str, object], resolved: Dict[str, Path]) -> List[Tuple[str, int]]:
    parts = list(spec["parts"])  # type: ignore[arg-type]
    if spec["slug"].startswith("cap") and "clip" in resolved:
        parts.append(("clip", 4))
    return [(role, count) for role, count in parts if role in resolved]


def patch_project_settings(path: Path, updates: Dict[str, object]) -> dict:
    with zipfile.ZipFile(path, "r") as archive:
        entries = [(info, archive.read(info.filename)) for info in archive.infolist()]

    patched: Dict[str, object] = {}
    temp_path = path.with_suffix(path.suffix + ".tmp")
    with zipfile.ZipFile(temp_path, "w", zipfile.ZIP_DEFLATED) as out:
        for info, data in entries:
            if info.filename == "Metadata/project_settings.config":
                settings = json.loads(data.decode("utf-8"))
                settings.update(updates)
                patched = dict(settings)
                data = json.dumps(settings, indent=4, ensure_ascii=False).encode("utf-8")
            out.writestr(info, data)
    temp_path.replace(path)
    return patched


def _attribute(tag: str, name: str) -> Optional[str]:
    match = re.search(r'\b%s="([^"]*)"' % re.escape(name), tag)
    return match.group(1) if match else None


def _transform_values(raw: Optional[str], what: str) -> List[float]:
    if not raw:
        return [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0]
    values = [float(value) for value in raw.replace(",", " ").split()]
    if len(values) != 12:
        raise RuntimeError("%s transform has %d values, expected 12" % (what, len(values)))
    identity = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0]
    if any(abs(a - b) > 1e-6 for a, b in zip(values[:9], identity)):
        raise RuntimeError("%s is rotated; automatic X shift is unsafe" % what)
    return values


def shift_first_object_x(path: Path, new_x: float) -> None:
    """Shift the first build item so its world-space minimum X equals ``new_x``.

    BambuStudio stores the placement either as a corner offset or as a centre
    offset depending on the mesh coordinates, so the shift is computed from the
    3MF's own vertices and component transform instead of assuming one.
    """
    with zipfile.ZipFile(path, "r") as archive:
        entries = [(info, archive.read(info.filename)) for info in archive.infolist()]
    files = {info.filename: data for info, data in entries}

    model = files["3D/3dmodel.model"].decode("utf-8")
    item_tags = re.findall(r"<item\b[^>]*>", model)
    if len(item_tags) != 1:
        raise RuntimeError("expected one build item in %s, found %d" % (path.name, len(item_tags)))
    item_tag = item_tags[0]
    object_id = _attribute(item_tag, "objectid")
    item_values = _transform_values(_attribute(item_tag, "transform"), "build item")

    object_match = re.search(
        r'<object\b[^>]*\bid="%s"[^>]*>(.*?)</object>' % re.escape(object_id or ""),
        model,
        re.S,
    )
    if not object_match:
        raise RuntimeError("object %s not found in %s" % (object_id, path.name))
    component_tags = re.findall(r"<component\b[^>]*>", object_match.group(1))
    if not component_tags:
        raise RuntimeError("object %s in %s has no components" % (object_id, path.name))

    component_minima = []
    for component_tag in component_tags:
        component_path = (_attribute(component_tag, "p:path") or "").lstrip("/")
        if component_path not in files:
            raise RuntimeError("missing component mesh %s in %s" % (component_path, path.name))
        component_values = _transform_values(
            _attribute(component_tag, "transform"), "component"
        )
        mesh = files[component_path].decode("utf-8")
        x_values = []
        for vertex_tag in re.findall(r"<vertex\b[^>]*>", mesh):
            value = _attribute(vertex_tag, "x")
            if value is not None:
                x_values.append(float(value))
        if not x_values:
            raise RuntimeError("no vertices in %s" % component_path)
        component_minima.append(min(x_values) + component_values[9])

    world_min_x = min(component_minima)
    item_values[9] = new_x - world_min_x
    old_transform = _attribute(item_tag, "transform") or ""
    new_transform = " ".join("%g" % value for value in item_values)
    patched_tag = item_tag.replace(
        'transform="%s"' % old_transform, 'transform="%s"' % new_transform, 1
    )
    model = model.replace(item_tag, patched_tag, 1)
    files["3D/3dmodel.model"] = model.encode("utf-8")

    temp_path = path.with_suffix(path.suffix + ".tmp")
    with zipfile.ZipFile(temp_path, "w", zipfile.ZIP_DEFLATED) as out:
        for info, _ in entries:
            out.writestr(info, files[info.filename])
    temp_path.replace(path)


def check_settings(settings: dict, preset: str) -> List[str]:
    problems: List[str] = []
    filament_type = settings.get("filament_type") or []
    if filament_type[:1] != ["PETG"]:
        problems.append("filament_type=%r (expected PETG)" % (filament_type,))
    try:
        height = float(settings.get("printable_height", 0))
    except (TypeError, ValueError):
        height = 0.0
    if height < 320:
        problems.append("printable_height=%r (expected >= 320)" % settings.get("printable_height"))
    nozzle = settings.get("nozzle_diameter") or []
    if not nozzle or nozzle[0] != "0.4":
        problems.append("nozzle_diameter=%r (expected 0.4)" % (nozzle,))
    printer = str(settings.get("printer_model", ""))
    expected_printer = "Bambu Lab H2C" if preset == "h2c" else "Bambu Lab H2S"
    if expected_printer not in printer:
        problems.append("printer_model=%r (expected %s)" % (printer, expected_printer))
    if settings.get("curr_bed_type") != BED_TYPE:
        problems.append("curr_bed_type=%r (expected %s)" % (settings.get("curr_bed_type"), BED_TYPE))
    return problems


def run_export(
    bambu: Path,
    machine: Path,
    process: Path,
    filament: Path,
    files: Sequence[Path],
    counts: Sequence[int],
    out_path: Path,
) -> subprocess.CompletedProcess:
    command = [
        str(bambu),
        "--load-settings",
        "%s;%s" % (process, machine),
        "--load-filaments",
        str(filament),
        "--arrange",
        "1",
        "--orient",
        "0",
        "--ensure-on-bed",
    ]
    if any(count != 1 for count in counts):
        command.extend(["--clone-objects", ",".join(str(count) for count in counts)])
    command.extend(["--export-3mf", str(out_path)])
    command.extend(str(path) for path in files)
    result = subprocess.run(
        command, capture_output=True, text=True, timeout=600, cwd=str(out_path.parent)
    )
    stray = out_path.parent / "result.json"
    if stray.exists():
        stray.unlink()
    return result


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stl-dir", default=str(SCRIPT_DIR.parent / "stl"), help="directory containing part STLs")
    parser.add_argument("--out-dir", default=str(SCRIPT_DIR.parent / "print" / "3mf"), help="directory for per-plate 3MF files")
    parser.add_argument("--preset", choices=sorted(fp.PRESETS), default="h2c")
    parser.add_argument("--profile-root", help="BambuStudio system/BBL directory")
    parser.add_argument("--bambu", default=BAMBU_DEFAULT, help="BambuStudio executable")
    parser.add_argument(
        "--role", action="append", default=[], metavar="ROLE=PATH", help="explicit STL for a role"
    )
    parser.add_argument("--only", help="comma-separated plate numbers")
    parser.add_argument("--dry-run", action="store_true", help="print the plan without exporting")
    args = parser.parse_args(argv)

    stl_dir = Path(args.stl_dir).expanduser().resolve()
    out_dir = Path(args.out_dir).expanduser().resolve()
    bambu = Path(args.bambu).expanduser()

    if not stl_dir.is_dir():
        print("STL directory does not exist: %s" % stl_dir, file=sys.stderr)
        return 2
    if not bambu.is_file():
        print("BambuStudio executable not found: %s" % bambu, file=sys.stderr)
        return 2

    overrides: Dict[str, Path] = {}
    for item in args.role:
        if "=" not in item:
            print("--role expects ROLE=PATH, got %r" % item, file=sys.stderr)
            return 2
        role, raw_path = item.split("=", 1)
        overrides[role.strip()] = Path(raw_path).expanduser().resolve()

    try:
        resolved = resolve_roles(stl_dir, overrides)
    except SystemExit as exc:
        print(str(exc), file=sys.stderr)
        return 2

    missing = missing_required(resolved)
    if missing:
        print("Missing required STL roles: %s" % ", ".join(missing), file=sys.stderr)
        print("Files found in %s: %s" % (stl_dir, ", ".join(p.name for p in sorted(stl_dir.glob("*.stl"))) or "(none)"))
        print("Use --role ROLE=PATH to map files explicitly.", file=sys.stderr)
        return 2

    selected: List[int] = []
    if args.only:
        try:
            selected = [int(value) for value in args.only.split(",") if value.strip()]
        except ValueError:
            print("--only expects comma-separated plate numbers", file=sys.stderr)
            return 2

    profile_root = fp.find_profile_root(args.profile_root)
    out_dir.mkdir(parents=True, exist_ok=True)
    plate_records: List[dict] = []

    for spec in plate_specs(resolved):
        number = int(spec["number"])
        if selected and number not in selected:
            continue
        parts = plate_parts(spec, resolved)
        if not parts:
            continue

        files = [resolved[role] for role, _ in parts]
        counts = [count for _, count in parts]
        brim = str(spec["brim"])
        slug = str(spec["slug"])
        out_path = out_dir / ("plate_%d_%s.3mf" % (number, slug))
        profiles_dir = out_dir.parent / "tmp" / "profiles" / ("%s_plate_%d" % (args.preset, number))

        print(
            "plate %d %-9s brim=%-5s  %s"
            % (number, slug, brim, ", ".join("%dx %s" % (count, role) for role, count in parts))
        )
        if args.dry_run:
            continue

        flattened, chains = fp.build_preset(args.preset, profile_root, brim=brim)
        fp.write_preset(profiles_dir, flattened, chains, args.preset, brim, profile_root)

        result = run_export(
            bambu,
            profiles_dir / "machine.json",
            profiles_dir / "process.json",
            profiles_dir / "filament.json",
            files,
            counts,
            out_path,
        )
        if not out_path.is_file() or out_path.stat().st_size < 1024:
            print("Export failed for plate %d" % number, file=sys.stderr)
            print((result.stdout + result.stderr)[-2500:], file=sys.stderr)
            return 1

        settings = patch_project_settings(
            out_path,
            {
                "curr_bed_type": BED_TYPE,
                "brim_type": fp.BRIM_OVERRIDES[brim]["brim_type"],
                "brim_width": fp.BRIM_OVERRIDES[brim]["brim_width"],
                "brim_object_gap": "0.1",
            },
        )
        problems = check_settings(settings, args.preset)
        if problems:
            print("Invalid project settings in plate %d: %s" % (number, "; ".join(problems)), file=sys.stderr)
            return 1

        if number == 1:
            shift_first_object_x(out_path, BASE_X_MM)

        plate_records.append(
            {
                "number": number,
                "slug": slug,
                "file": out_path.name,
                "sha256": sha256_file(out_path),
                "brim": brim,
                "objects": [
                    {"role": role, "count": count, "stl": display_path(resolved[role])}
                    for role, count in parts
                ],
                "printer_model": settings.get("printer_model"),
                "printer_preset": settings.get("printer_settings_id"),
                "process_name": settings.get("print_settings_id"),
                "filament_preset": settings.get("filament_settings_id"),
                "filament_type": settings.get("filament_type"),
                "bed_type": settings.get("curr_bed_type"),
                "printable_area": settings.get("printable_area"),
                "printable_height": settings.get("printable_height"),
            }
        )
        print("           -> %s (%d bytes)" % (out_path.name, out_path.stat().st_size))

    if args.dry_run:
        return 0

    manifest = {
        "bambu_version": bambu_version(bambu),
        "preset": args.preset,
        "profile_root": str(profile_root),
        "bed_type": BED_TYPE,
        "plates": plate_records,
    }
    manifest_path = out_dir / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote %s (%d plates)" % (manifest_path, len(plate_records)))
    return 0 if plate_records else 2


if __name__ == "__main__":
    sys.exit(main())
