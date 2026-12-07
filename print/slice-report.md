# 切片验证报告 — Bambu Lab H2C（v2）

生成日期：2026-12-07  
BambuStudio：02.08.02.61  
OpenSCAD：2025.12  
系统 profile：`~/Library/Application Support/BambuStudio/system/BBL`

## 1. 结论

1. 9 种打印几何、14 个 STL（含装配参考件和试装量规）全部水密、正体积，并满足 H2C 330×320×320 包络 + 5 mm/侧余量。
2. 7 个分盘均以 H2C 0.4 配置导出 3MF；`printable_height=325`、`printable_area=330×320`、`filament_type=PETG`、`nozzle_diameter=0.4`、热床 `Textured PEI Plate`。
3. 7/7 盘在 **H2S 0.4 单喷嘴代理**下切片成功；预计合计 **56 h 23 min、2208.46 g**。
4. H2C/H2D 的系统 profile 在 CLI 切片阶段报 `No valid nozzle found`；H2S 可完整切片。**正式打印必须在 GUI 用 H2C 配置重新切片。**
5. 打印姿态：`base_print` 预翻转；`caddy_lid_print` 预翻转；`clamp_print`/`clamp_caddy_print` 预旋转；仓脚独立；模块/仓体/顶盖无大面积桥接。

## 2. 打印件校验

包络：330×320×320，5 mm/侧余量，允许零件最大 320×310×310。

| 零件 | 三角面 | 水密 | 体积 cm³ | bbox X×Y×Z mm | 用途 |
|---|---:|---:|---:|---|---|
| `base_print.stl` | 8300 | 是 | 671.04 | 300×300×28 | 底盘 |
| `module.stl` | 11186 | 是 | 265.86 | 200×200×70 | 风道模块 ×4 |
| `cap.stl` | 3534 | 是 | 315.52 | 200×200×8 | 顶盖 |
| `caddy.stl` | 2774 | 是 | 635.02 | 90×220×115 | 电源仓 |
| `caddy_feet.stl` | 752 | 是 | 12.30 | 110×20×10 | 4 仓脚 |
| `caddy_lid_print.stl` | 3974 | 是 | 118.04 | 90×220×8 | 仓盖 |
| `clamp_print.stl` | 384 | 是 | 55.91 | 43.8×100×35 | 普通夹具 ×3 |
| `clamp_caddy_print.stl` | 676 | 是 | 62.58 | 75.8×100×35 | 右夹具（带耳）×1 |
| `clip.stl` | 252 | 是 | 7.51 | 30×36×12 | 线夹 ×4 |
| `check_gauge.stl` | 6958 | 是 | 381.49 | 300×200×8 | 试装量规（可选） |

装配参考件 `base.stl`、`caddy_lid.stl`、`clamp.stl`、`clamp_caddy.stl` 也通过校验，不用于打印。

## 3. 打印姿态

| 零件 | 姿态 | 关键点 |
|---|---|---|
| `base_print` | 顶面朝下、脚朝上 | 300×300 完整首层；侧向 M4 孔水平；沉孔向上 |
| `module` | 托盘着床、墙/板向上 | 200×200 首层；前墙/侧墙/均流板垂直；无支撑 |
| `caddy` | 底着床、开口向上 | 90×220 完整首层；槽/隔板垂直 |
| `caddy_feet` | 平放 | 4 个 Ø20×10 一行 |
| `caddy_lid_print` | 顶面朝下、唇向上 | 90×220 首层；避免大面桥接 |
| `clamp_print` / `clamp_caddy_print` | 板面着床、臂/耳向上 | 预旋转；35 mm 高；螺钉孔水平 |
| `cap` | 底着床、刻字向上 | 200×200 实心板 |
| `clip` | 平放 | 方孔/卡口垂直 |

## 4. Profile 继承链

CLI 只读叶子、不解析 `inherits`；直接加载会留下 `printable_height=100`、`filament_type=PLA`。`scripts/flatten_profiles.py` 递归展开。

| 用途 | 叶子 | 展开链 |
|---|---|---|
| H2C 机器 | `machine/Bambu Lab H2C 0.4 nozzle.json` | `fdm_bbl_3dp_002_common` → `fdm_machine_common` |
| H2C 工艺 | `process/0.20mm Standard @BBL H2C.json` | `fdm_process_dual_0.20_nozzle_0.4` → `fdm_process_dual_common` → `fdm_process_common` |
| H2C 材料 | `filament/Bambu PETG Basic @BBL H2C 0.4 nozzle.json` | `Bambu PETG Basic @base` → `fdm_filament_pet` → `fdm_filament_common` |
| H2S 代理 | H2S 0.4 + 0.20mm Standard @BBL H2S + PETG | 单喷嘴链 |

展开后 H2C：330×320、高 325；H2S 代理：340×320、高 340。两者均 0.2 mm/4 墙/25% Gyroid/无支撑/PETG。

## 5. 切片设置

| 设置 | 值 |
|---|---|
| 打印机 | H2C 0.4（3MF 导出）；H2S 0.4（切片代理） |
| 工艺 | 0.20 mm Standard |
| 层高 | 0.2 mm |
| 墙数 | 4 |
| 顶/底 | 5 / 4 |
| 填充 | 25% Gyroid |
| 支撑 | 关 |
| 热床 | Textured PEI Plate |
| brim | 底盘/模块 5 mm outer；其余无 |
| 材料 | Bambu PETG Basic，70 °C |

## 6. 切片结果（H2S 代理）

| 盘 | 内容 | 层数 | 预计时间 | 耗材 g |
|---:|---|---:|---|---:|
| 1 | 底盘 `base_print` | 140 | 10 h 39 min 36 s | 366.54 |
| 2 | 模块 1 | 350 | 6 h 40 min 44 s | 272.52 |
| 3 | 模块 2 | 350 | 6 h 40 min 44 s | 272.52 |
| 4 | 模块 3 | 350 | 6 h 40 min 46 s | 272.52 |
| 5 | 模块 4 | 350 | 6 h 40 min 44 s | 272.52 |
| 6 | 电源仓 + 仓脚 + 仓盖 | 575 | 14 h 10 min 51 s | 579.10 |
| 7 | 顶盖 + 夹具 ×4 + 线夹 ×4 | 175 | 4 h 49 min 48 s | 172.74 |
| **合计** | 7 盘 |  | **56 h 23 min 11 s** | **2208.46** |

所有盘 `return_code=0`。排布：

- 底盘 x=10..310、y=10..310；5 mm brim 后仍在单左喷嘴 325×320 内。
- 模块 200×200、顶盖 200×200、电源仓 90×220、仓盖 90×220、夹具 100×43.8、仓脚 110×20 均在 330×320 内。
- 第 7 盘：顶盖 200×200 + 4 夹具（2×2 100×87.6）+ 4 线夹；切片通过。

## 7. CLI 失败证据

```
[error] found slicing or export error for partplate 1
No valid nozzle found. Please check nozzle count.
run found error, exit
```

H2D 0.4 同样失败；H2S 0.4 成功。3MF 导出不受影响，文件中的打印机仍是 H2C。

## 8. 复现

```bash
./scripts/build.sh
python3 scripts/validate_meshes.py
python3 scripts/make_3mf.py
./scripts/slice_h2c.sh
```

统计写入 `print/tmp/slice-stats.json`，gcode 写入 `print/tmp/gcode/plate_*/`，日志写入 `print/tmp/logs/`。

## 9. 限制

- H2S 代理区（340×320×340）比 H2C（330×320×325）更宽/高；只能证明可切片，不能替代 H2C 的碰撞/擦嘴/换嘴检查。
- 56 h 23 min / 2208 g 是 H2S 代理估算；H2C 实际不同。
- 3MF 是 H2C 配置；正式打印用 GUI H2C 重切。
- 悬垂/桥接/热变形仍需 GUI 预览复查；脚本“无支撑”不代表所有几何都无需支撑。
- 本报告基于 2026-12-07 CAD：`params.scad` sha256 `278c46ed…`，`rack.scad` sha256 `e9b12a37…`。CAD 改动后重跑。
