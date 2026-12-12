#!/usr/bin/env python3
"""Build per-plate BambuStudio 3MF projects for the DGX Spark rack.

The H2C build plate is 330 x 320 mm, but the single-nozzle usable area is
325 x 320 mm. Every printed part must stay inside that area with a 2 mm edge
margin (plus the brim where one is used). The 19-plate plan is:

  plates 1-4   base quadrant 0..3, one per plate
  plates 5-6   module, one per plate
  plates 7-8   cap, one per plate
  plates 9-10  duct 0/1, one per plate
  plates 11-12 duct cap 0/1, one per plate
  plates 13-14 caddy left/right, three per plate
  plate 15     platform left half
  plate 16     platform right half
  plate 17     beams, cleats, posts, clips, thumb nuts, platform splice
  plate 18     corner cap x8 + base foot x4 + splice key x8
  plate 19     check gauge

Each 3MF is exported with the flattened H2C 0.4 mm profile, arranged by
BambuStudio, then patched so ``curr_bed_type`` is Textured PEI Plate. The
resulting build items are re-measured and shifted as a group if the automatic
arrangement leaves any part outside the 325 x 320 mm usable area.  The two
platform halves are flipped 180 degrees in the item transform (deck face and
hole mouths toward the bed, lip and hang ears hanging down) and printed on
build-plate tree supports.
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
# The H2C single-nozzle usable area is the first ``extruder_printable_area``
# entry in the flattened machine profile: 0x0,325x0,325x320,0x320.
# The base quadrant is 175 mm wide. Centre it in the usable X range:
# (325 - 175) / 2 = 75 mm. The 5 mm brim still clears the 2 mm margin.
BASE_X_MM = 75.0
BASE_Y_MM = 75.0
USABLE_X_MM = 325.0
USABLE_Y_MM = 320.0
EDGE_MARGIN_MM = 2.0
BRIM_MM = 5.0
BASE_PLATES = {1, 2, 3, 4}
PLATFORM_PLATES = {15, 16}
SUPPORT_PLATES = {13, 14, 15, 16, 17}

ROLE_PATTERNS: Dict[str, List[str]] = {
    "base0": ["base_quad_0.stl"],
    "base1": ["base_quad_1.stl"],
    "base2": ["base_quad_2.stl"],
    "base3": ["base_quad_3.stl"],
    "module": ["module.stl"],
    "cap": ["cap.stl"],
    "duct0": ["duct_0.stl"],
    "duct1": ["duct_1.stl"],
    "duct_cap0": ["duct_cap_0.stl"],
    "duct_cap1": ["duct_cap_1.stl"],
    "caddy_l": ["caddy_l.stl"],
    "caddy_r": ["caddy_r.stl"],
    "platform_l": ["platform_l.stl"],
    "platform_r": ["platform_r.stl"],
    "platform_splice": ["platform_splice.stl"],
    "beam_l": ["beam_l.stl"],
    "beam_r": ["beam_r.stl"],
    "beam_cleat": ["beam_cleat.stl"],
    "post": ["post.stl"],
    "clip": ["clip.stl"],
    "thumb_nut": ["thumb_nut.stl"],
    "corner_cap": ["corner_cap_print.stl"],
    "foot": ["base_foot.stl"],
    "key": ["splice_key.stl"],
    "gauge": ["check_gauge.stl"],
}
REQUIRED_ROLES = [
    "base0",
    "base1",
    "base2",
    "base3",
    "module",
    "cap",
    "duct0",
    "duct1",
    "duct_cap0",
    "duct_cap1",
    "caddy_l",
    "caddy_r",
    "platform_l",
    "platform_r",
    "platform_splice",
    "beam_l",
    "beam_r",
    "beam_cleat",
    "post",
    "clip",
    "thumb_nut",
    "corner_cap",
    "foot",
    "key",
    "gauge",
]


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
    return missing


def plate_specs(resolved: Dict[str, Path]) -> List[Dict[str, object]]:
    plates: List[Dict[str, object]] = []
    for i in range(4):
        plates.append({"number": i + 1, "slug": "base_%d" % (i + 1),
                       "parts": [("base%d" % i, 1)], "brim": "outer"})
    for i in range(2):
        plates.append({"number": 5 + i, "slug": "module_%d" % (i + 1),
                       "parts": [("module", 1)], "brim": "outer"})
    for i in range(2):
        plates.append({"number": 7 + i, "slug": "cap_%d" % (i + 1),
                       "parts": [("cap", 1)], "brim": "none"})
    for i in range(2):
        plates.append({"number": 9 + i, "slug": "duct_%d" % (i + 1),
                       "parts": [("duct%d" % i, 1)], "brim": "outer"})
    for i in range(2):
        plates.append({"number": 11 + i, "slug": "duct_cap_%d" % (i + 1),
                       "parts": [("duct_cap%d" % i, 1)], "brim": "none"})
    for i in range(2):
        plates.append({"number": 13 + i, "slug": "caddy_%d" % (i + 1),
                       "parts": [("caddy_l" if i == 0 else "caddy_r", 3)], "brim": "outer"})
    plates.append({"number": 15, "slug": "platform_l",
                   "parts": [("platform_l", 1)], "brim": "outer"})
    plates.append({"number": 16, "slug": "platform_r",
                   "parts": [("platform_r", 1)], "brim": "outer"})
    plates.append({"number": 17, "slug": "platform_hardware",
                   "parts": [("beam_l", 2), ("beam_r", 2), ("beam_cleat", 2),
                             ("post", 4), ("clip", 2), ("thumb_nut", 3),
                             ("platform_splice", 1)], "brim": "outer"})
    plates.append({"number": 18, "slug": "corner_caps_feet_keys",
                   "parts": [("corner_cap", 8), ("foot", 4), ("key", 8)], "brim": "outer"})
    plates.append({"number": 19, "slug": "gauge",
                   "parts": [("gauge", 1)], "brim": "none"})
    return plates


def plate_parts(spec: Dict[str, object], resolved: Dict[str, Path]) -> List[Tuple[str, int]]:
    parts = list(spec["parts"])  # type: ignore[arg-type]
    return [(role, count) for role, count in parts if role in resolved and count]


def read_3mf(path: Path) -> Tuple[List[zipfile.ZipInfo], Dict[str, bytes]]:
    with zipfile.ZipFile(path, "r") as archive:
        entries = [(info, archive.read(info.filename)) for info in archive.infolist()]
    return entries, {info.filename: data for info, data in entries}


def write_3mf(path: Path, entries: List[zipfile.ZipInfo], files: Dict[str, bytes]) -> None:
    temp_path = path.with_suffix(path.suffix + ".tmp")
    with zipfile.ZipFile(temp_path, "w", zipfile.ZIP_DEFLATED) as out:
        for info, _ in entries:
            out.writestr(info, files[info.filename])
    temp_path.replace(path)


def patch_project_settings(path: Path, updates: Dict[str, object]) -> dict:
    entries, files = read_3mf(path)
    settings = json.loads(files["Metadata/project_settings.config"].decode("utf-8"))
    settings.update(updates)
    files["Metadata/project_settings.config"] = json.dumps(
        settings, indent=4, ensure_ascii=False
    ).encode("utf-8")
    write_3mf(path, entries, files)
    return settings


def _attribute(tag: str, name: str) -> Optional[str]:
    match = re.search(r'\b%s="([^"]*)"' % re.escape(name), tag)
    return match.group(1) if match else None


def _transform_values(raw: Optional[str], what: str) -> List[float]:
    if not raw:
        return [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0]
    values = [float(value) for value in raw.replace(",", " ").split()]
    if len(values) != 12:
        raise RuntimeError("%s transform has %d values, expected 12" % (what, len(values)))
    return values


def _split_transform(values: List[float]) -> Tuple[List[List[float]], List[float]]:
    # 3MF stores a row-vector 4x3 affine matrix: translation lives in 9..11.
    rotation = [values[0:3], values[3:6], values[6:9]]
    translation = values[9:12]
    return rotation, translation


def _compose_outer(outer, inner):
    """Compose two (rotation, translation) pairs: apply ``inner``, then ``outer``."""
    outer_rotation, outer_translation = outer
    inner_rotation, inner_translation = inner
    rotation = [
        [
            sum(inner_rotation[row][k] * outer_rotation[k][col] for k in range(3))
            for col in range(3)
        ]
        for row in range(3)
    ]
    translation = [
        sum(inner_translation[k] * outer_rotation[k][col] for k in range(3))
        + outer_translation[col]
        for col in range(3)
    ]
    return rotation, translation


def _item_meshes(model: str, item_tag: str, files: Dict[str, bytes], path: Path):
    object_id = _attribute(item_tag, "objectid")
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

    meshes = []
    for component_tag in component_tags:
        component_path = (_attribute(component_tag, "p:path") or "").lstrip("/")
        if component_path not in files:
            raise RuntimeError("missing component mesh %s in %s" % (component_path, path.name))
        component_values = _transform_values(
            _attribute(component_tag, "transform"), "component"
        )
        mesh = files[component_path].decode("utf-8")
        meshes.append((mesh, component_values))
    return meshes


def plate_bounds(path: Path) -> Tuple[float, float, float, float, float, float]:
    """Return world min/max X, Y and Z over every build item and mesh vertex."""
    _, files = read_3mf(path)
    model = files["3D/3dmodel.model"].decode("utf-8")
    item_tags = re.findall(r"<item\b[^>]*>", model)
    if not item_tags:
        raise RuntimeError("no build items in %s" % path.name)

    min_x = min_y = min_z = float("inf")
    max_x = max_y = max_z = float("-inf")
    for item_tag in item_tags:
        item_transform = _split_transform(
            _transform_values(_attribute(item_tag, "transform"), "build item")
        )
        for mesh, component_values in _item_meshes(model, item_tag, files, path):
            component_transform = _split_transform(component_values)
            rotation, translation = _compose_outer(item_transform, component_transform)
            for vertex_tag in re.findall(r"<vertex\b[^>]*>", mesh):
                x_value = _attribute(vertex_tag, "x")
                y_value = _attribute(vertex_tag, "y")
                z_value = _attribute(vertex_tag, "z")
                if x_value is None or y_value is None or z_value is None:
                    continue
                x = float(x_value)
                y = float(y_value)
                z = float(z_value)
                world_x = x * rotation[0][0] + y * rotation[1][0] + z * rotation[2][0] + translation[0]
                world_y = x * rotation[0][1] + y * rotation[1][1] + z * rotation[2][1] + translation[1]
                world_z = x * rotation[0][2] + y * rotation[1][2] + z * rotation[2][2] + translation[2]
                min_x = min(min_x, world_x)
                max_x = max(max_x, world_x)
                min_y = min(min_y, world_y)
                max_y = max(max_y, world_y)
                min_z = min(min_z, world_z)
                max_z = max(max_z, world_z)
    if min_x == float("inf"):
        raise RuntimeError("no vertices in %s" % path.name)
    return min_x, min_y, min_z, max_x, max_y, max_z


def shift_all_items(path: Path, dx: float, dy: float, dz: float = 0.0) -> None:
    entries, files = read_3mf(path)
    model = files["3D/3dmodel.model"].decode("utf-8")
    for item_tag in re.findall(r"<item\b[^>]*>", model):
        values = _transform_values(_attribute(item_tag, "transform"), "build item")
        values[9] += dx
        values[10] += dy
        values[11] += dz
        old_transform = _attribute(item_tag, "transform") or ""
        new_transform = " ".join("%g" % value for value in values)
        patched_tag = item_tag.replace(
            'transform="%s"' % old_transform, 'transform="%s"' % new_transform, 1
        )
        model = model.replace(item_tag, patched_tag, 1)
    files["3D/3dmodel.model"] = model.encode("utf-8")
    write_3mf(path, entries, files)


def merge_extra_plates(path: Path) -> None:
    """Fold every extra plate's instances into plate 1 and drop those plates.

    BambuStudio spills items onto a second plate when its arrange overflows; a
    multi-plate 3MF then slices only plate 1 and reports "nothing to be
    sliced" for the rest.
    """
    entries, files = read_3mf(path)
    name = "Metadata/model_settings.config"
    text = files[name].decode("utf-8")
    blocks = re.findall(r"<plate>.*?</plate>", text, re.S)
    if len(blocks) < 2:
        return
    merged = blocks[0]
    for block in blocks[1:]:
        instances = re.findall(r"<model_instance>.*?</model_instance>", block, re.S)
        if instances:
            merged = merged.replace("</plate>", "  " + "  ".join(instances) + "  </plate>", 1)
    text = text.replace(blocks[0], merged, 1)
    for block in blocks[1:]:
        text = text.replace(block, "", 1)
    files[name] = text.encode("utf-8")
    write_3mf(path, entries, files)


def place_single_item(path: Path, x: float, y: float) -> None:
    """Shift the only build item so its world-space minimum corner is (x, y)."""
    min_x, min_y, _, _, _, _ = plate_bounds(path)
    shift_all_items(path, x - min_x, y - min_y)


def center_single_item(path: Path) -> None:
    """Centre the only build item in the usable X/Y area and rest it on the bed."""
    min_x, min_y, min_z, max_x, max_y, _ = plate_bounds(path)
    dx = (USABLE_X_MM - (max_x - min_x)) / 2.0 - min_x
    dy = (USABLE_Y_MM - (max_y - min_y)) / 2.0 - min_y
    shift_all_items(path, dx, dy, -min_z)


def rotate_items_180(path: Path, axis: str = "x") -> None:
    """Flip every build item 180 degrees about a world axis, then bed it.

    The platform halves are modelled deck-up with the front lip and hang ears
    on the deck side.  Flipping them puts the deck face (and every hole mouth)
    toward the bed, with the lip and ears hanging down; the slicer is not asked
    to auto-orient, so the flip is baked into the item transforms here.
    """
    if axis == "x":
        matrix = [[1.0, 0.0, 0.0], [0.0, -1.0, 0.0], [0.0, 0.0, -1.0]]
    elif axis == "y":
        matrix = [[-1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, -1.0]]
    else:
        raise ValueError("axis must be x or y")

    entries, files = read_3mf(path)
    model = files["3D/3dmodel.model"].decode("utf-8")
    for item_tag in re.findall(r"<item\b[^>]*>", model):
        rotation, translation = _split_transform(
            _transform_values(_attribute(item_tag, "transform"), "build item")
        )
        new_rotation, new_translation = _compose_outer(
            (matrix, [0.0, 0.0, 0.0]), (rotation, translation)
        )
        values = [value for row in new_rotation for value in row] + new_translation
        old_transform = _attribute(item_tag, "transform") or ""
        new_transform = " ".join("%g" % value for value in values)
        patched_tag = item_tag.replace(
            'transform="%s"' % old_transform, 'transform="%s"' % new_transform, 1
        )
        model = model.replace(item_tag, patched_tag, 1)
    files["3D/3dmodel.model"] = model.encode("utf-8")
    write_3mf(path, entries, files)

    _, _, min_z, _, _, _ = plate_bounds(path)
    shift_all_items(path, 0.0, 0.0, -min_z)


PLATE17_LAYOUT = {
    # role -> [(min_x, min_y, lay_flat), ...]
    "beam": [(7.0, 7.0, False), (7.0, 45.0, False), (7.0, 83.0, False), (7.0, 121.0, False)],
    "post": [(7.0, 158.0, True), (7.0, 176.0, True), (240.0, 7.0, False), (256.0, 7.0, False)],
    "cleat": [(7.0, 196.0, False), (71.0, 196.0, False)],
    "nut": [(240.0, 230.0, False), (261.0, 230.0, False), (282.0, 230.0, False)],
    "clip": [(240.0, 255.0, False, False), (265.0, 255.0, False, True)],
    "splice": [(240.0, 271.0, False)],
}
# Rotate a post on its side: local +Z becomes world +X, local +X becomes world -Z.
POST_LAY_ROTATION = [[0.0, 0.0, -1.0], [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]]
PLATE17_DIMS = {
    "beam": (225.0, 28.0, 20.0),
    "post": (12.0, 12.0, 213.0),
    "cleat": (5.0, 28.0, 5.0),
    "nut": (19.0, 19.0, 8.0),
    "clip": (21.4, 10.0, 14.0),
    "splice": (60.0, 40.0, 4.0),
}


def _classify_plate17_item(extents: Sequence[float]) -> str:
    dims = sorted(round(value, 1) for value in extents)
    for role, ref in PLATE17_DIMS.items():
        if all(abs(value - expected) < 0.5 for value, expected in zip(dims, sorted(ref))):
            return role
    raise RuntimeError("plate 17: cannot classify item with extents %r" % (dims,))


def place_plate_17(path: Path) -> None:
    """Lay plate 17 out deterministically.

    BambuStudio arranges the four 225 mm beams diagonally and spills the rest
    onto a second plate once the slot and clip changes widen the beams.  This
    packs every beam axis-aligned in four shelves, lays two posts beside them,
    and puts two upright posts plus the small hardware in the right-hand
    column.  The second clip is X-mirrored: its nose must sit at y 116...124
    like the right clip, which a 180-degree spin would move to 107...115.
    """
    entries, files = read_3mf(path)
    model = files["3D/3dmodel.model"].decode("utf-8")
    item_tags = re.findall(r"<item\b[^>]*>", model)

    pending = {role: list(targets) for role, targets in PLATE17_LAYOUT.items()}
    placements = []
    for item_tag in item_tags:
        components = _item_meshes(model, item_tag, files, path)
        if len(components) != 1:
            raise RuntimeError("plate 17: item with %d components" % len(components))
        mesh, component_values = components[0]
        component_rotation, component_translation = _split_transform(component_values)

        vertices = [
            (float(_attribute(vertex, "x")), float(_attribute(vertex, "y")),
             float(_attribute(vertex, "z")))
            for vertex in re.findall(r"<vertex\b[^>]*>", mesh)
        ]
        local = [
            (
                x * component_rotation[0][0] + y * component_rotation[1][0]
                + z * component_rotation[2][0] + component_translation[0],
                x * component_rotation[0][1] + y * component_rotation[1][1]
                + z * component_rotation[2][1] + component_translation[1],
                x * component_rotation[0][2] + y * component_rotation[1][2]
                + z * component_rotation[2][2] + component_translation[2],
            )
            for x, y, z in vertices
        ]
        role = _classify_plate17_item(
            [max(point[i] for point in local) - min(point[i] for point in local) for i in range(3)]
        )
        if not pending[role]:
            raise RuntimeError("plate 17: more %s items than layout slots" % role)
        slot = pending[role].pop(0)
        target_x, target_y, lay_flat, mirror_x = (list(slot) + [False])[:4]

        rotation = POST_LAY_ROTATION if lay_flat else [[1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0]]
        rotation, translation = _compose_outer(
            (rotation, [0.0, 0.0, 0.0]), (component_rotation, component_translation)
        )
        if mirror_x:
            for row in rotation:
                row[0] = -row[0]
            translation[0] = -translation[0]
        rotated = [
            (
                x * rotation[0][0] + y * rotation[1][0] + z * rotation[2][0] + translation[0],
                x * rotation[0][1] + y * rotation[1][1] + z * rotation[2][1] + translation[1],
                x * rotation[0][2] + y * rotation[1][2] + z * rotation[2][2] + translation[2],
            )
            for x, y, z in vertices
        ]
        min_x = min(point[0] for point in rotated)
        min_y = min(point[1] for point in rotated)
        min_z = min(point[2] for point in rotated)
        values = [value for row in rotation for value in row]
        values += [target_x - min_x, target_y - min_y, -min_z]
        placements.append((item_tag, values))

    for role, targets in pending.items():
        if targets:
            raise RuntimeError("plate 17: %d unused %s slot(s)" % (len(targets), role))

    for item_tag, values in placements:
        old_transform = _attribute(item_tag, "transform") or ""
        new_transform = " ".join("%g" % value for value in values)
        patched_tag = item_tag.replace(
            'transform="%s"' % old_transform, 'transform="%s"' % new_transform, 1
        )
        model = model.replace(item_tag, patched_tag, 1)
    files["3D/3dmodel.model"] = model.encode("utf-8")
    write_3mf(path, entries, files)


def check_plate_bounds(path: Path, brim: str, number: int) -> Tuple[float, float, float, float, float, float]:
    """Fit the plate inside the usable area with margin, then verify it.

    The automatic arrangement may leave a brim close to the edge; shift the
    whole plate group as one block when that happens.
    """
    margin = EDGE_MARGIN_MM + (BRIM_MM if brim == "outer" else 0.0)
    low = margin
    high_x = USABLE_X_MM - margin
    high_y = USABLE_Y_MM - margin

    min_x, min_y, _, max_x, max_y, _ = plate_bounds(path)
    if max_x - min_x > high_x - low or max_y - min_y > high_y - low:
        raise RuntimeError(
            "plate %d is %.1f x %.1f mm, larger than the %.1f x %.1f mm usable area"
            % (number, max_x - min_x, max_y - min_y, high_x - low, high_y - low)
        )

    dx = 0.0
    dy = 0.0
    if max_x > high_x:
        dx = high_x - max_x
    elif min_x < low:
        dx = low - min_x
    if max_y > high_y:
        dy = high_y - max_y
    elif min_y < low:
        dy = low - min_y
    if dx or dy:
        shift_all_items(path, dx, dy)

    bounds = plate_bounds(path)
    min_x, min_y, _, max_x, max_y, _ = bounds
    if (
        min_x < low - 1e-3
        or min_y < low - 1e-3
        or max_x > high_x + 1e-3
        or max_y > high_y + 1e-3
    ):
        raise RuntimeError(
            "plate %d exceeds %.1f x %.1f mm with %.1f mm margin: "
            "X %.2f..%.2f, Y %.2f..%.2f"
            % (number, USABLE_X_MM, USABLE_Y_MM, margin, min_x, max_x, min_y, max_y)
        )
    return bounds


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
    if not selected and not args.dry_run:
        for stale in out_dir.glob("plate_*.3mf"):
            stale.unlink()
    manifest_path = out_dir / "manifest.json"
    plate_records: Dict[int, dict] = {}
    if selected and manifest_path.is_file():
        try:
            existing = json.loads(manifest_path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            existing = {}
        for record in existing.get("plates", []):
            if not isinstance(record, dict) or not isinstance(record.get("number"), int):
                continue
            if (out_dir / str(record.get("file", ""))).is_file():
                plate_records[int(record["number"])] = record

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

        support = number in SUPPORT_PLATES
        overrides = (
            {
                "enable_support": "1",
                "support_type": "tree(auto)",
                "support_on_build_plate_only": "1",
                "support_critical_regions_only": "1",
            }
            if support else None
        )
        flattened, chains = fp.build_preset(
            args.preset, profile_root, brim=brim, process_overrides=overrides)
        fp.write_preset(profiles_dir, flattened, chains, args.preset, brim,
                        profile_root, overrides)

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

        merge_extra_plates(out_path)

        if number == 17:
            try:
                place_plate_17(out_path)
            except RuntimeError as exc:
                print("Plate 17 layout failed: %s" % exc, file=sys.stderr)
                return 1

        settings = patch_project_settings(
            out_path,
            {
                "curr_bed_type": BED_TYPE,
                "brim_type": fp.BRIM_OVERRIDES[brim]["brim_type"],
                "brim_width": fp.BRIM_OVERRIDES[brim]["brim_width"],
                "brim_object_gap": "0.1",
                # caddy plates: the suspended floor is bolted (printed) 6 mm
                # above the bed on the two hook feet; platform plates: the deck
                # is 35.2 mm above the bed on the flipped hang-ear tips.  Tree
                # supports grow from the build plate only and only where the
                # overhang checker demands them.
                "enable_support": "1" if number in SUPPORT_PLATES else "0",
                "support_type": "tree(auto)",
                "support_on_build_plate_only": "1" if number in SUPPORT_PLATES else "0",
                "support_critical_regions_only": "1" if number in SUPPORT_PLATES else "0",
            },
        )
        problems = check_settings(settings, args.preset)
        if problems:
            print("Invalid project settings in plate %d: %s" % (number, "; ".join(problems)), file=sys.stderr)
            return 1

        try:
            if number in BASE_PLATES:
                place_single_item(out_path, BASE_X_MM, BASE_Y_MM)
            elif number in PLATFORM_PLATES:
                rotate_items_180(out_path)
                center_single_item(out_path)
            bounds = check_plate_bounds(out_path, brim, number)
        except RuntimeError as exc:
            print("Boundary check failed for plate %d: %s" % (number, exc), file=sys.stderr)
            return 1

        plate_records[number] = (
            {
                "number": number,
                "slug": slug,
                "file": out_path.name,
                "sha256": sha256_file(out_path),
                "brim": brim,
                "bounds_mm": {
                    "min_x": round(bounds[0], 2),
                    "min_y": round(bounds[1], 2),
                    "max_x": round(bounds[3], 2),
                    "max_y": round(bounds[4], 2),
                    "margin_required": EDGE_MARGIN_MM + (BRIM_MM if brim == "outer" else 0.0),
                },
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
        print(
            "           -> %s (%d bytes, X %.1f..%.1f Y %.1f..%.1f)"
            % (out_path.name, out_path.stat().st_size, bounds[0], bounds[3], bounds[1], bounds[4])
        )

    if args.dry_run:
        return 0

    ordered_records = [plate_records[number] for number in sorted(plate_records)]
    manifest = {
        "bambu_version": bambu_version(bambu),
        "preset": args.preset,
        "profile_root": str(profile_root),
        "bed_type": BED_TYPE,
        "usable_area_mm": [USABLE_X_MM, USABLE_Y_MM],
        "edge_margin_mm": EDGE_MARGIN_MM,
        "plates": ordered_records,
    }
    manifest_path = out_dir / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote %s (%d plates)" % (manifest_path, len(ordered_records)))
    return 0 if ordered_records else 2


if __name__ == "__main__":
    sys.exit(main())
