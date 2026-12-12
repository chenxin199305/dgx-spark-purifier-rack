#!/usr/bin/env bash
# Slice the rack plates with Bambu Studio 02.08 and collect print statistics.
#
# The stock H2C CLI profile fails with "No valid nozzle found" (the same happens
# with H2D), so each plate is first tried on H2C and then sliced with a flattened
# H2S 0.4 single-nozzle profile as the documented proxy. The H2C 3MF files remain
# the deliverable; the H2S gcode is only for validation and time estimates.
#
# Usage:
#   scripts/slice_h2c.sh                 # slice every plate in print/3mf
#   scripts/slice_h2c.sh --rebuild       # regenerate 3MF files first
#   scripts/slice_h2c.sh --only 1,2      # subset
#   scripts/slice_h2c.sh --engine h2s    # skip the expected H2C failure
#   scripts/slice_h2c.sh --self-test     # 20 mm cube pipeline test

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BAMBU="${BAMBU:-/Applications/BambuStudio.app/Contents/MacOS/BambuStudio}"
PYTHON="${PYTHON:-python3}"
TMP_DIR="$ROOT_DIR/print/tmp"
GCODE_DIR="$TMP_DIR/gcode"
LOG_DIR="$TMP_DIR/logs"
PROFILE_DIR="$TMP_DIR/profiles"
THREEMF_DIR="$ROOT_DIR/print/3mf"
BED_TYPE="Textured PEI Plate"

SELF_TEST=0
REBUILD=0
ONLY=""
ENGINE="auto"

while [ "$#" -gt 0 ]; do
    case "$1" in
        --self-test) SELF_TEST=1 ;;
        --rebuild) REBUILD=1 ;;
        --only)
            shift
            ONLY="${1:-}"
            ;;
        --engine)
            shift
            ENGINE="${1:-auto}"
            ;;
        -h|--help)
            sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 2
            ;;
    esac
    shift
done

case "$ENGINE" in
    auto|h2c|h2s) ;;
    *) echo "Unknown --engine $ENGINE (auto|h2c|h2s)" >&2; exit 2 ;;
esac

if [ ! -x "$BAMBU" ]; then
    echo "BambuStudio not executable: $BAMBU" >&2
    exit 2
fi

mkdir -p "$TMP_DIR" "$GCODE_DIR" "$LOG_DIR" "$PROFILE_DIR"

bambu_version() {
    ( cd "$TMP_DIR" && "$BAMBU" --help 2>&1 ) | sed -n 's/^BambuStudio-\([0-9.]*\):.*/\1/p' | head -1
}

flatten() {
    local preset="$1" brim="$2" out="$3" support="${4:-0}"
    "$PYTHON" "$ROOT_DIR/scripts/flatten_profiles.py" \
        --preset "$preset" --brim "$brim" --support "$support" \
        --process-override "support_on_build_plate_only=$support" \
        --process-override "support_critical_regions_only=$support" \
        --out-dir "$out" >/dev/null
}

slice_attempt() {
    local process="$1" machine="$2" filament="$3" input="$4" outdir="$5" log="$6"
    mkdir -p "$outdir"
    rm -f "$outdir/plate_1.gcode"
    (
        cd "$outdir"
        "$BAMBU" --debug 2 \
            --load-settings "$process;$machine" \
            --load-filaments "$filament" \
            --slice 0 --outputdir "$outdir" "$input"
    ) >"$log" 2>&1 || true
    [ -f "$outdir/plate_1.gcode" ]
}

write_stats() {
    local gcode="$1" result="$2" engine="$3" plate="$4" out="$5"
    "$PYTHON" - "$gcode" "$result" "$engine" "$plate" "$out" "$ROOT_DIR" <<'PY'
import json
import os
import re
import sys

gcode, result, engine, plate, out, root = sys.argv[1:7]
text = open(gcode, encoding="utf-8", errors="replace").read(30000)
header = text.split("; CONFIG_BLOCK_START")[0]


def number(pattern, default=None):
    match = re.search(pattern, header)
    if not match:
        return default
    try:
        return float(match.group(1))
    except ValueError:
        return default


def time_seconds(value):
    if not value:
        return None
    total = 0
    for amount, unit in re.findall(r"(\d+)\s*([dhms])", value):
        total += int(amount) * {"d": 86400, "h": 3600, "m": 60, "s": 1}[unit]
    return total


match = re.search(r"model printing time:\s*([^;]+);\s*total estimated time:\s*([^\n]+)", header)
model_time = match.group(1).strip() if match else None
total_time = match.group(2).strip() if match else None

stats = {
    "plate": int(plate),
    "engine": engine,
    "gcode": os.path.relpath(gcode, root),
    "model_time": model_time,
    "total_time": total_time,
    "model_time_s": time_seconds(model_time),
    "total_time_s": time_seconds(total_time),
    "layers": number(r"total layer number:\s*(\d+)"),
    "filament_length_mm": number(r"total filament length \[mm\]\s*:\s*([\d.]+)"),
    "filament_weight_g": number(r"total filament weight \[g\]\s*:\s*([\d.]+)"),
    "max_z_mm": number(r"max_z_height:\s*([\d.]+)"),
}

try:
    payload = json.load(open(result, encoding="utf-8"))
    plates = payload.get("sliced_plates") or []
    if plates:
        sliced = plates[0]
        stats["sliced_prediction_s"] = sliced.get("total_predication")
        stats["slice_seconds"] = sliced.get("sliced_time")
        stats["objects"] = [
            {"name": item.get("name"), "bbox": item.get("bbox")} for item in sliced.get("objects", [])
        ]
    stats["result_return_code"] = payload.get("return_code")
except Exception as exc:  # noqa: BLE001
    stats["result_error"] = str(exc)

with open(out, "w", encoding="utf-8") as handle:
    json.dump(stats, handle, indent=2, ensure_ascii=False)
    handle.write("\n")
PY
}

generate_cube() {
    local target="$1"
    mkdir -p "$(dirname "$target")"
    "$PYTHON" - "$target" <<'PY'
import sys

size = 10.0
vertices = [
    (-size, -size, 0), (size, -size, 0), (size, size, 0), (-size, size, 0),
    (-size, -size, 2 * size), (size, -size, 2 * size), (size, size, 2 * size), (-size, size, 2 * size),
]
faces = [
    (0, 2, 1), (0, 3, 2), (4, 5, 6), (4, 6, 7),
    (0, 1, 5), (0, 5, 4), (1, 2, 6), (1, 6, 5),
    (2, 3, 7), (2, 7, 6), (3, 0, 4), (3, 4, 7),
]
lines = ["solid cube"]
for a, b, c in faces:
    u = [vertices[b][i] - vertices[a][i] for i in range(3)]
    w = [vertices[c][i] - vertices[a][i] for i in range(3)]
    normal = (
        u[1] * w[2] - u[2] * w[1],
        u[2] * w[0] - u[0] * w[2],
        u[0] * w[1] - u[1] * w[0],
    )
    length = sum(value * value for value in normal) ** 0.5 or 1.0
    normal = [value / length for value in normal]
    lines.append(
        "facet normal %f %f %f\n outer loop\n  vertex %f %f %f\n  vertex %f %f %f\n  vertex %f %f %f\n endloop\nendfacet"
        % (normal[0], normal[1], normal[2], *vertices[a], *vertices[b], *vertices[c])
    )
lines.append("endsolid cube")
open(sys.argv[1], "w", encoding="utf-8").write("\n".join(lines) + "\n")
PY
}

patch_bed() {
    local input="$1"
    "$PYTHON" - "$ROOT_DIR/scripts" "$input" "$BED_TYPE" <<'PY'
import sys
from pathlib import Path

sys.path.insert(0, sys.argv[1])
import make_3mf

settings = make_3mf.patch_project_settings(
    Path(sys.argv[2]), {"curr_bed_type": sys.argv[3]}
)
if settings.get("curr_bed_type") != sys.argv[3]:
    raise SystemExit("failed to patch curr_bed_type")
PY
}

run_self_test() {
    local base="$TMP_DIR/selftest"
    local stl_dir="$base/stl"
    local out_dir="$base/gcode"
    local log="$LOG_DIR/selftest.log"
    local cube="$stl_dir/cube20.stl"
    local project="$base/cube20_h2c.3mf"

    rm -rf "$base"
    mkdir -p "$stl_dir" "$out_dir"
    generate_cube "$cube"

    flatten h2c none "$base/profiles_h2c"
    flatten h2s-proxy none "$base/profiles_h2s"

    (
        cd "$base"
        "$BAMBU" --debug 2 \
            --load-settings "$base/profiles_h2c/process.json;$base/profiles_h2c/machine.json" \
            --load-filaments "$base/profiles_h2c/filament.json" \
            --arrange 1 --orient 0 --ensure-on-bed \
            --export-3mf "$project" "$cube"
    ) >"$LOG_DIR/selftest_export.log" 2>&1 || true

    if [ ! -f "$project" ]; then
        echo "SELF-TEST FAIL: 3MF export failed" >&2
        tail -20 "$LOG_DIR/selftest_export.log" >&2
        return 1
    fi
    patch_bed "$project"

    local engine=""
    if [ "$ENGINE" != "h2s" ]; then
        if slice_attempt "$base/profiles_h2c/process.json" "$base/profiles_h2c/machine.json" \
            "$base/profiles_h2c/filament.json" "$project" "$out_dir/h2c" "$LOG_DIR/selftest_h2c.log"; then
            engine="h2c"
        elif ! grep -q "No valid nozzle found" "$LOG_DIR/selftest_h2c.log"; then
            echo "SELF-TEST: H2C failed for an unexpected reason:" >&2
            grep -E "error|Error" "$LOG_DIR/selftest_h2c.log" | tail -5 >&2
        fi
    fi

    if [ -z "$engine" ]; then
        if [ "$ENGINE" = "h2c" ]; then
            echo "SELF-TEST FAIL: H2C slicing failed and fallback is disabled" >&2
            return 1
        fi
        if ! slice_attempt "$base/profiles_h2s/process.json" "$base/profiles_h2s/machine.json" \
            "$base/profiles_h2s/filament.json" "$project" "$out_dir/h2s" "$LOG_DIR/selftest_h2s.log"; then
            echo "SELF-TEST FAIL: H2S proxy slicing failed" >&2
            tail -20 "$LOG_DIR/selftest_h2s.log" >&2
            return 1
        fi
        engine="h2s-proxy"
    fi

    local gcode="$out_dir/h2c/plate_1.gcode"
    [ "$engine" = "h2s-proxy" ] && gcode="$out_dir/h2s/plate_1.gcode"
    write_stats "$gcode" "$(dirname "$gcode")/result.json" "$engine" 0 "$base/stats.json"
    echo "SELF-TEST PASS: engine=$engine"
    "$PYTHON" - "$base/stats.json" <<'PY'
import json
import sys

stats = json.load(open(sys.argv[1], encoding="utf-8"))
print(
    "  layers=%s  time=%s  filament=%.2f g"
    % (stats.get("layers"), stats.get("total_time"), stats.get("filament_weight_g") or 0.0)
)
PY
}

if [ "$SELF_TEST" -eq 1 ]; then
    run_self_test
    exit $?
fi

if [ "$REBUILD" -eq 1 ] || [ -z "$(ls -A "$THREEMF_DIR" 2>/dev/null)" ]; then
    echo "Generating per-plate 3MF files..."
    if ! "$PYTHON" "$ROOT_DIR/scripts/make_3mf.py" \
        --stl-dir "$ROOT_DIR/stl" --out-dir "$THREEMF_DIR"; then
        echo "No 3MF files available; add STLs to stl/ and rerun." >&2
        exit 2
    fi
fi

if [ ! -f "$THREEMF_DIR/manifest.json" ]; then
    echo "Missing $THREEMF_DIR/manifest.json; run scripts/make_3mf.py first." >&2
    exit 2
fi

echo "BambuStudio $(bambu_version); engine=$ENGINE"

RUN_LIST="$TMP_DIR/run-plates.txt"
: > "$RUN_LIST"

failures=0
while IFS='|' read -r number brim file; do
    [ -z "$number" ] && continue
    if [ -n "$ONLY" ]; then
        case ",$ONLY," in
            *",$number,"*) ;;
            *) continue ;;
        esac
    fi

    echo "$number" >> "$RUN_LIST"
    input="$THREEMF_DIR/$file"
    outdir="$GCODE_DIR/plate_$number"
    rm -rf "$outdir"
    mkdir -p "$outdir"

    support=0
    case "$number" in 13|14|15|16|17) support=1 ;; esac
    flatten h2c "$brim" "$PROFILE_DIR/h2c_plate_$number" "$support"
    flatten h2s-proxy "$brim" "$PROFILE_DIR/h2s_plate_$number" "$support"

    engine=""
    unexpected=0
    if [ "$ENGINE" != "h2s" ]; then
        if slice_attempt "$PROFILE_DIR/h2c_plate_$number/process.json" \
            "$PROFILE_DIR/h2c_plate_$number/machine.json" \
            "$PROFILE_DIR/h2c_plate_$number/filament.json" \
            "$input" "$outdir/h2c" "$LOG_DIR/plate_${number}_h2c.log"; then
            engine="h2c"
        elif ! grep -q "No valid nozzle found" "$LOG_DIR/plate_${number}_h2c.log"; then
            unexpected=1
            echo "plate $number: H2C failed for an unexpected reason" >&2
            grep -E "error|Error" "$LOG_DIR/plate_${number}_h2c.log" | tail -3 >&2
        fi
    fi

    if [ -z "$engine" ]; then
        if [ "$ENGINE" = "h2c" ] || [ "$unexpected" -eq 1 ]; then
            echo "plate $number: H2C slicing failed; not falling back to H2S" >&2
            failures=$((failures + 1))
            continue
        fi
        if slice_attempt "$PROFILE_DIR/h2s_plate_$number/process.json" \
            "$PROFILE_DIR/h2s_plate_$number/machine.json" \
            "$PROFILE_DIR/h2s_plate_$number/filament.json" \
            "$input" "$outdir/h2s" "$LOG_DIR/plate_${number}_h2s.log"; then
            engine="h2s-proxy"
        else
            echo "plate $number: H2S proxy slicing failed" >&2
            grep -E "error|Error" "$LOG_DIR/plate_${number}_h2s.log" | tail -3 >&2
            failures=$((failures + 1))
            continue
        fi
    fi

    gcode="$outdir/$([ "$engine" = "h2c" ] && echo h2c || echo h2s)/plate_1.gcode"
    write_stats "$gcode" "$(dirname "$gcode")/result.json" "$engine" "$number" "$outdir/stats.json"
    echo "plate $number: sliced with $engine -> $gcode"
done < <("$PYTHON" - "$THREEMF_DIR/manifest.json" <<'PY'
import json
import sys

manifest = json.load(open(sys.argv[1], encoding="utf-8"))
for plate in manifest.get("plates", []):
    print("%d|%s|%s" % (plate["number"], plate["brim"], plate["file"]))
PY
)

if [ ! -s "$RUN_LIST" ]; then
    echo "No plates selected; check --only and $THREEMF_DIR/manifest.json" >&2
    exit 2
fi

"$PYTHON" - "$TMP_DIR" "$ROOT_DIR/print" "$failures" "$RUN_LIST" <<'PY'
import json
import sys
from pathlib import Path

tmp = Path(sys.argv[1])
out_dir = Path(sys.argv[2])
failures = int(sys.argv[3])
wanted = {int(value) for value in Path(sys.argv[4]).read_text(encoding="utf-8").split() if value.strip()}
plates = []
for stats_path in sorted(tmp.glob("gcode/plate_*/stats.json")):
    stats = json.loads(stats_path.read_text(encoding="utf-8"))
    if int(stats.get("plate", -1)) in wanted:
        plates.append(stats)

summary = {"plates": plates, "failures": failures}
summary_path = out_dir / "slice-stats.json"
summary_path.write_text(
    json.dumps(summary, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
)

if plates:
    print("\n%-6s %-10s %-7s %-12s %-12s %10s" % ("plate", "engine", "layers", "time", "filament", "gcode"))
    print("-" * 68)
    for item in plates:
        print(
            "%-6s %-10s %-7s %-12s %-12s %10s"
            % (
                item.get("plate"),
                item.get("engine"),
                item.get("layers"),
                item.get("total_time"),
                ("%.2f g" % item["filament_weight_g"]) if item.get("filament_weight_g") else "-",
                Path(item.get("gcode", "")).name,
            )
        )
print("\nWrote %s" % summary_path)
PY

if [ "$failures" -gt 0 ]; then
    exit 1
fi
