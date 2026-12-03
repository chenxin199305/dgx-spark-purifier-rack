# 切片验证报告 — Bambu Lab H2C

生成日期：2026-12-04  
BambuStudio：02.08.02.61（`/Applications/BambuStudio.app/Contents/MacOS/BambuStudio`）  
OpenSCAD：2025.12（`/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD`）  
系统 profile：`~/Library/Application Support/BambuStudio/system/BBL`

## 1. 结论

1. 7 种打印几何、共 10 个 STL（含装配参考件和 1 个诊断量规）全部水密、正体积，并满足 H2C 330×320×320 包络 + 5 mm/侧余量（有效 320×310×310）。
2. 7 个分盘均以 H2C 0.4 配置导出 3MF；`printable_height=325`、`printable_area=330×320`、`filament_type=PETG`、`nozzle_diameter=0.4`、热床 `Textured PEI Plate`。
3. 7/7 盘在 **H2S 0.4 单喷嘴代理**下切片成功；预计合计 **49 h 20 min、1730.46 g**。
4. H2C/H2D 的系统 profile 在 CLI 切片阶段报 `No valid nozzle found. Please check nozzle count.`；H2S 0.4 可完整切片。这是 BambuStudio CLI 对多喷嘴 H2 系列的解析问题，不是模型问题。**H2C 的实际打印必须在 GUI 中用 H2C 配置重新切片。**
5. 打印姿态已修正：底盘使用 `base_print`（顶面朝下、脚朝上），仓盖使用 `caddy_lid_print`（顶面朝下），电源仓脚为独立 `caddy_feet`；不再有 300×300 或 220×90 的大面积桥接。

## 2. 打印件校验

包络：330×320×320，5 mm/侧余量，允许零件最大 320×310×310。

| 零件 | 三角面 | 水密 | 体积 cm³ | bbox X×Y×Z mm | 用途 |
|---|---:|---:|---:|---|---|
| `base_print.stl` | 10116 | 是 | 682.43 | 300×300×28 | 底盘打印件 |
| `module.stl` | 5688 | 是 | 182.88 | 190×190×70 | Spark 模块 ×4 |
| `cap.stl` | 4174 | 是 | 287.11 | 190×190×8 | 顶盖 |
| `caddy.stl` | 3532 | 是 | 617.30 | 220×90×115 | 电源仓体 |
| `caddy_feet.stl` | 1136 | 是 | 12.35 | 110×20×10 | 4 个仓脚（一行） |
| `caddy_lid_print.stl` | 4054 | 是 | 117.27 | 220×90×8 | 仓盖打印件 |
| `clip.stl` | 288 | 是 | 7.76 | 30×34×12 | 线夹 ×4 |

装配参考件 `base.stl`、`caddy_lid.stl` 也通过水密/包络检查，但**不用于打印**。

## 3. 打印姿态

| 零件 | 姿态 | 关键点 |
|---|---|---|
| `base_print` | 顶面朝下、脚朝上 | 300×300 完整首层；脚为 20 mm 立柱；沉孔向上 |
| `module` | 托盘在床、立柱向上 | 托盘 190×190 首层；无支撑 |
| `caddy` | 仓底在床、开口向上 | 220×90 完整首层；槽/隔板垂直；无 10 mm 桥接 |
| `caddy_feet` | 平放 | 4 个 Ø20×10 圆柱一行；打印后粘/拧到仓体底部浅痕 |
| `caddy_lid_print` | 顶面朝下、唇向上 | 220×90 完整首层；避免 204×74 桥接 |
| `cap` | 底面在床、刻字向上 | 190×190 实心板；无支撑 |
| `clip` | 平放 | 4 个；方孔/卡口/线槽垂直 |

## 4. Profile 继承链

CLI 只读 preset 叶子节点，不解析 `inherits`；直接加载会把 `printable_height` 留在 100 mm、`filament_type` 留在 PLA。`scripts/flatten_profiles.py` 递归展开后再交给 CLI。

| 用途 | 叶子 | 展开链 |
|---|---|---|
| H2C 机器 | `machine/Bambu Lab H2C 0.4 nozzle.json` | `fdm_bbl_3dp_002_common` → `fdm_machine_common` |
| H2C 工艺 | `process/0.20mm Standard @BBL H2C.json` | `fdm_process_dual_0.20_nozzle_0.4` → `fdm_process_dual_common` → `fdm_process_common` |
| H2C 材料 | `filament/Bambu PETG Basic @BBL H2C 0.4 nozzle.json` | `Bambu PETG Basic @base` → `fdm_filament_pet` → `fdm_filament_common` |
| H2S 代理 | `machine/Bambu Lab H2S 0.4 nozzle.json` + `0.20mm Standard @BBL H2S` + PETG | 单喷嘴链 |

展开后的关键值：

| 项目 | H2C | H2S 代理 |
|---|---|---|
| 成型区域 | 330×320，高 325 | 340×320，高 340 |
| 喷嘴 | 0.4（双） | 0.4（单） |
| 工艺 | 0.2 mm、4 墙、5 顶/4 底、25% Gyroid、无支撑 | 同上 |
| 材料 | PETG，热床 70 °C | 同上 |

## 5. 切片设置

| 设置 | 值 |
|---|---|
| 打印机 | H2C 0.4（3MF 导出）；H2S 0.4（切片代理） |
| 工艺 | 0.20 mm Standard |
| 层高 | 0.2 mm |
| 墙数 | 4 |
| 顶/底实心层 | 5 / 4 |
| 填充 | 25%，Gyroid |
| 支撑 | 关闭 |
| 热床 | Textured PEI Plate |
| brim | 底盘、模块盘 5 mm outer；其余无 |
| 材料 | Bambu PETG Basic，70 °C |

## 6. 切片结果（H2S 代理）

| 盘 | 内容 | 层数 | 预计时间 | 耗材 g |
|---:|---|---:|---|---:|
| 1 | 底盘 `base_print` | 140 | 10 h 19 min 48 s | 369.56 |
| 2 | 模块 1 | 350 | 4 h 45 min 57 s | 151.38 |
| 3 | 模块 2 | 350 | 4 h 45 min 58 s | 151.38 |
| 4 | 模块 3 | 350 | 4 h 45 min 58 s | 151.38 |
| 5 | 模块 4 | 350 | 4 h 45 min 59 s | 151.38 |
| 6 | 电源仓 + 仓脚 + 仓盖 + 线夹 ×4 | 575 | 15 h 48 min 59 s | 603.84 |
| 7 | 顶盖 | 40 | 4 h 7 min 49 s | 151.54 |
| **合计** | 7 盘 |  | **49 h 20 min 28 s** | **1730.46** |

所有盘 `return_code=0`。排布检查：

- 底盘 x=10..310、y=10..310；5 mm brim 后仍在单左喷嘴 325×320 内，左右至少 5 mm。
- 模块 190×190、顶盖 190×190、电源仓 220×90、仓盖 220×90、仓脚 110×20 均在 330×320 内。
- 电源仓盘：仓体、仓盖、仓脚、4 个线夹由 BambuStudio 自动排布，切片通过。

## 7. CLI 失败证据

H2C 切片日志：

```
[error] found slicing or export error for partplate 1
No valid nozzle found. Please check nozzle count.
run found error, exit
```

H2D 0.4 同样失败；H2S 0.4 完整切片成功。3MF 导出不受影响，文件中的打印机仍是 H2C。

## 8. 复现命令

```bash
./scripts/build.sh
python3 scripts/validate_meshes.py
python3 scripts/make_3mf.py
./scripts/slice_h2c.sh
```

统计写入 `print/tmp/slice-stats.json`，gcode 写入 `print/tmp/gcode/plate_*/`，日志写入 `print/tmp/logs/`。

## 9. 限制与风险

- H2S 代理的成型区（340×320×340）比 H2C（330×320×325；单左 325×320×320）更宽、更高；只能证明几何可切片，不能替代 H2C 的碰撞、擦嘴和换喷嘴检查。
- 49 h 20 min / 1730 g 是 H2S 代理估算；H2C 的实际结果会不同。
- 3MF 以 H2C 配置导出；正式打印用 GUI H2C 重新切片。
- 悬垂/桥接/热变形仍需在 GUI 预览中复查；脚本的“无支撑”设置不代表所有几何都无需支撑。
- 本报告基于 2026-12-04 的 CAD：`params.scad` sha256 `f56d2e6f…`，`rack.scad` sha256 `8520f2e8…`。CAD 改动后需重跑。
