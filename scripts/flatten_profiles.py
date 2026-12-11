#!/usr/bin/env python3
"""Flatten BambuStudio system presets into complete, CLI-loadable JSON files.

BambuStudio's CLI only reads the leaf overrides of a preset file; it does not
resolve the ``inherits`` chain itself. Loading a stock leaf profile therefore
leaves values such as ``printable_height`` at the built-in default (100 mm) and
``filament_type`` at PLA. This tool walks the inheritance chain, merges parents
into children, applies the rack's print settings, and writes complete machine,
process and filament JSON files that the CLI can load directly.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

DEFAULT_PROFILE_ROOT = (
    Path.home() / "Library/Application Support/BambuStudio/system/BBL"
)
APP_PROFILE_ROOT = Path("/Applications/BambuStudio.app/Contents/Resources/profiles/BBL")
KINDS = ("machine", "process", "filament")
BED_TYPE = "Textured PEI Plate"

PRESETS: Dict[str, Dict[str, str]] = {
    "h2c": {
        "machine": "Bambu Lab H2C 0.4 nozzle",
        "process": "0.20mm Standard @BBL H2C",
        "filament": "Bambu PETG Basic @BBL H2C 0.4 nozzle",
        "description": "Bambu Lab H2C 0.4 mm, stock dual-nozzle profile",
    },
    "h2s-proxy": {
        "machine": "Bambu Lab H2S 0.4 nozzle",
        "process": "0.20mm Standard @BBL H2S",
        "filament": "Bambu PETG Basic @BBL H2S",
        "description": "Bambu Lab H2S 0.4 mm, single-nozzle slicing proxy",
    },
}

PROCESS_OVERRIDES: Dict[str, str] = {
    "layer_height": "0.2",
    "initial_layer_print_height": "0.2",
    "wall_loops": "4",
    "top_shell_layers": "5",
    "bottom_shell_layers": "4",
    "sparse_infill_density": "25%",
    "sparse_infill_pattern": "gyroid",
    "enable_support": "0",
    "brim_object_gap": "0.1",
    "brim_width": "5",
}

BRIM_OVERRIDES: Dict[str, Dict[str, str]] = {
    "outer": {"brim_type": "outer_only", "brim_width": "5"},
    "none": {"brim_type": "no_brim", "brim_width": "0"},
}


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def find_profile_root(explicit: Optional[str] = None) -> Path:
    candidates: List[Path] = []
    if explicit:
        candidates.append(Path(explicit).expanduser())
    elif os.environ.get("BAMBU_PROFILE_ROOT"):
        candidates.append(Path(os.environ["BAMBU_PROFILE_ROOT"]).expanduser())
    else:
        candidates.extend([DEFAULT_PROFILE_ROOT, APP_PROFILE_ROOT])

    for candidate in candidates:
        if all((candidate / kind).is_dir() for kind in KINDS):
            return candidate
    checked = ", ".join(str(c) for c in candidates)
    raise SystemExit(
        "BambuStudio system profile root not found (checked: %s). "
        "Pass --profile-root." % checked
    )


def preset_path(root: Path, kind: str, name: str) -> Path:
    filename = name if name.endswith(".json") else name + ".json"
    return root / kind / filename


def resolve_chain(root: Path, kind: str, name: str) -> List[Tuple[Path, dict]]:
    chain: List[Tuple[Path, dict]] = []
    seen = set()
    current: Optional[str] = name
    while current:
        path = preset_path(root, kind, current)
        if not path.is_file():
            raise SystemExit("Missing %s preset: %s" % (kind, path))
        if path in seen:
            raise SystemExit("Inheritance cycle in %s preset chain at %s" % (kind, path))
        seen.add(path)
        data = json.loads(path.read_text(encoding="utf-8"))
        chain.append((path, data))
        current = data.get("inherits") or None
    return chain


def flatten(root: Path, kind: str, name: str) -> Tuple[dict, List[Path]]:
    chain = resolve_chain(root, kind, name)
    merged: dict = {}
    for _, data in reversed(chain):
        merged.update(data)
    merged.pop("inherits", None)
    return merged, [path for path, _ in chain]


def parse_override(raw: str) -> Tuple[str, object]:
    if "=" not in raw:
        raise argparse.ArgumentTypeError("override must be KEY=VALUE: %r" % raw)
    key, value = raw.split("=", 1)
    key = key.strip()
    if not key:
        raise argparse.ArgumentTypeError("empty override key: %r" % raw)
    if value[:1] in "[{":
        return key, json.loads(value)
    return key, value


def build_preset(
    preset: str,
    profile_root: Path,
    brim: str = "outer",
    machine: Optional[str] = None,
    process: Optional[str] = None,
    filament: Optional[str] = None,
    machine_overrides: Optional[Dict[str, object]] = None,
    process_overrides: Optional[Dict[str, object]] = None,
    filament_overrides: Optional[Dict[str, object]] = None,
) -> Tuple[Dict[str, dict], Dict[str, List[Path]]]:
    if preset not in PRESETS:
        raise SystemExit("Unknown preset %r (choose from %s)" % (preset, ", ".join(PRESETS)))
    spec = PRESETS[preset]
    names = {
        "machine": machine or spec["machine"],
        "process": process or spec["process"],
        "filament": filament or spec["filament"],
    }

    flattened: Dict[str, dict] = {}
    chains: Dict[str, List[Path]] = {}
    for kind in KINDS:
        data, chain = flatten(profile_root, kind, names[kind])
        flattened[kind] = data
        chains[kind] = chain

    process_cfg = flattened["process"]
    process_cfg.update(PROCESS_OVERRIDES)
    process_cfg.update(BRIM_OVERRIDES[brim])
    if process_overrides:
        process_cfg.update(process_overrides)

    machine_cfg = flattened["machine"]
    machine_cfg["curr_bed_type"] = BED_TYPE
    if machine_overrides:
        machine_cfg.update(machine_overrides)

    filament_cfg = flattened["filament"]
    if filament_overrides:
        filament_cfg.update(filament_overrides)

    return flattened, chains


def write_preset(
    out_dir: Path,
    flattened: Dict[str, dict],
    chains: Dict[str, List[Path]],
    preset: str,
    brim: str,
    root: Path,
    process_overrides: Optional[Dict[str, object]] = None,
) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    outputs = {}
    for kind in KINDS:
        target = out_dir / (kind + ".json")
        target.write_text(
            json.dumps(flattened[kind], indent=1, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        outputs[kind] = {
            "file": target.name,
            "sha256": sha256_file(target),
            "chain": [str(path.relative_to(root)) for path in chains[kind]],
        }

    provenance = {
        "preset": preset,
        "description": PRESETS[preset]["description"],
        "profile_root": str(root),
        "brim": brim,
        "bed_type": BED_TYPE,
        "outputs": outputs,
        "process_overrides": {**PROCESS_OVERRIDES, **(process_overrides or {})},
    }
    (out_dir / "provenance.json").write_text(
        json.dumps(provenance, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )


def summarise(flattened: Dict[str, dict], brim: str, out_dir: Path) -> None:
    machine = flattened["machine"]
    process = flattened["process"]
    filament = flattened["filament"]
    nozzle = machine.get("nozzle_diameter", [])
    print("[machine]  %s" % machine.get("name"))
    print(
        "           printable_area=%s  printable_height=%s  nozzle=%s"
        % (" ".join(machine.get("printable_area", [])), machine.get("printable_height"), "/".join(nozzle))
    )
    print(
        "[process]  %s  layer=%s  walls=%s  infill=%s %s  support=%s  brim=%s"
        % (
            process.get("name"),
            process.get("layer_height"),
            process.get("wall_loops"),
            process.get("sparse_infill_density"),
            process.get("sparse_infill_pattern"),
            process.get("enable_support"),
            process.get("brim_type"),
        )
    )
    print(
        "[filament] %s  type=%s  bed=%s"
        % (filament.get("name"), "/".join(filament.get("filament_type", [])), machine.get("curr_bed_type"))
    )
    print("wrote      %s" % out_dir)


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preset", choices=sorted(PRESETS), default="h2c")
    parser.add_argument("--profile-root", help="override BambuStudio system/BBL path")
    parser.add_argument("--machine", help="machine preset stem (overrides --preset)")
    parser.add_argument("--process", help="process preset stem (overrides --preset)")
    parser.add_argument("--filament", help="filament preset stem (overrides --preset)")
    parser.add_argument("--brim", choices=sorted(BRIM_OVERRIDES), default="outer")
    parser.add_argument("--support", choices=["0", "1"], default="0",
                        help="enable tree supports in the flattened process profile")
    parser.add_argument("--out-dir", required=True, help="directory for flattened JSON")
    parser.add_argument(
        "--machine-override", action="append", default=[], type=parse_override, metavar="KEY=VALUE"
    )
    parser.add_argument(
        "--process-override", action="append", default=[], type=parse_override, metavar="KEY=VALUE"
    )
    parser.add_argument(
        "--filament-override", action="append", default=[], type=parse_override, metavar="KEY=VALUE"
    )
    args = parser.parse_args(argv)

    root = find_profile_root(args.profile_root)
    process_overrides = dict(args.process_override)
    if args.support == "1":
        process_overrides.setdefault("enable_support", "1")
        process_overrides.setdefault("support_type", "tree(auto)")
    flattened, chains = build_preset(
        args.preset,
        root,
        brim=args.brim,
        machine=args.machine,
        process=args.process,
        filament=args.filament,
        machine_overrides=dict(args.machine_override),
        process_overrides=process_overrides,
        filament_overrides=dict(args.filament_override),
    )
    out_dir = Path(args.out_dir).expanduser().resolve()
    write_preset(out_dir, flattened, chains, args.preset, args.brim, root,
                 process_overrides)
    summarise(flattened, args.brim, out_dir)
    return 0


if __name__ == "__main__":
    sys.exit(main())
