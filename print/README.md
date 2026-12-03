# 打印指南 — Bambu Lab H2C

本目录是 4×DGX Spark 净化器顶部支架的打印包：7 个分盘 3MF、打印姿态说明、切片验证报告和复现脚本。尺寸单位均为 mm。

## 1. 打印机与材料

| 项目 | 设置 |
|---|---|
| 打印机 | Bambu Lab H2C，0.4 mm 喷嘴 |
| 成型区 | 单左喷嘴 325×320×320；双喷嘴并集 330×320×320 |
| 热床 | Textured PEI Plate |
| 材料 | PETG（推荐 Bambu PETG Basic / PETG HF）；不要用 PLA 打电源仓 |
| 层高 | 0.2 mm |
| 墙数 | 4 |
| 顶/底实心层 | 5 / 4 |
| 填充 | 25%，Gyroid |
| 支撑 | 无 |
| brim | 底盘、模块盘 5 mm outer；其余盘不加 |

## 2. 分盘方案

`print/3mf/` 有 7 个 3MF，均以 H2C 0.4 配置导出，热床为 Textured PEI。3MF 中的模型已经按打印姿态摆放，**不要再次翻转**。

| 盘 | 3MF | 内容 | 数量 | brim |
|---|---|---|---|---|
| 1 | `plate_1_base.3mf` | 底盘 `base_print` | 1 | 5 mm |
| 2 | `plate_2_module_1.3mf` | Spark 模块 | 1 | 5 mm |
| 3 | `plate_3_module_2.3mf` | Spark 模块 | 1 | 5 mm |
| 4 | `plate_4_module_3.3mf` | Spark 模块 | 1 | 5 mm |
| 5 | `plate_5_module_4.3mf` | Spark 模块 | 1 | 5 mm |
| 6 | `plate_6_caddy_lid.3mf` | 电源仓 + 仓脚 + 仓盖 + 线夹 ×4 | 1+1+1+4 | 无 |
| 7 | `plate_7_cap.3mf` | 顶盖 | 1 | 无 |

单左喷嘴模式下，底盘 300 mm + 5 mm brim = 310 mm，325 mm 宽度仍有 7.5 mm/侧余量。

## 3. 打印姿态（重要）

| 零件 | 打印姿态 | 说明 |
|---|---|---|
| `base_print.stl` | 顶面朝下，脚朝上 | 已在 STL 中预翻转；第一层是完整 300×300 平面，脚是向上立柱，沉孔为向上盲孔；**不要再翻** |
| `module.stl` | 托盘在床，立柱向上 | 无支撑；凹槽/通风孔在顶面 |
| `caddy.stl` | 仓底在床，开口向上 | 仓体已去掉 10 mm 脚，底面完整贴床；槽/隔板垂直 |
| `caddy_feet.stl` | 平放 | 4 个 Ø20×10 脚排成一行；打印后粘/拧到仓体底部的 4 个定位浅痕 |
| `caddy_lid_print.stl` | 顶面朝下，定位唇向上 | 已预翻转；避免 204×74 mm 桥接；顶面刻字在底面（不可见） |
| `cap.stl` | 底面在床，顶面刻字向上 | 8 mm 实心板，无支撑 |
| `clip.stl` | 平放 | 4 个；方孔/卡口/线槽均为垂直结构 |

`stl/base.stl` 和 `stl/caddy_lid.stl` 是**装配/渲染参考件**，不是打印件；打印请用带 `_print` 的版本。`stl/check_gauge.stl` 是诊断量规，可选。

## 4. 导入与打印

1. 用 BambuStudio 02.08 打开 `print/3mf/plate_1_base.3mf`（其余盘同理）。
2. 确认打印机为 **Bambu Lab H2C 0.4 nozzle**；推荐单左喷嘴模式（325×320×320，和本包 brim 排布一致）。
3. 材料选 **Bambu PETG Basic**，热床 **Textured PEI Plate**，检查 0.2 mm/4 墙/25% Gyroid/无支撑。
4. 在 GUI 中切片并预览：底盘脚朝上、仓盖唇朝上、仓体开口朝上；不应出现大面积桥接。
5. 按盘打印。PETG 拆 brim 时趁热或略加热，避免撕裂底层。

**时间/耗材：** `print/slice-report.md` 记录的实际切片结果是 H2S 0.4 单喷嘴代理：合计约 **49 h 20 min、1730 g**。H2C 的真实时间和耗材会不同；以 GUI 切片为准。

## 5. 已知 CLI 问题（必读）

BambuStudio 02.08.02.61 的命令行加载 H2C/H2D 多喷嘴配置切片时会报：

```
No valid nozzle found. Please check nozzle count.
```

H2S 0.4 单喷嘴可以完整切片，所以验证脚本用 H2S 作为代理；**代理 gcode 不要直接拿到 H2C 上打印**。3MF 文件本身仍是 H2C 配置，正式打印请在 GUI 中用 H2C 重新切片。

另一个坑：CLI 只读 preset 叶子节点，不解析 `inherits` 链，会把 `printable_height` 留在 100 mm、`filament_type` 留在 PLA。`scripts/flatten_profiles.py` 递归展开整条链后再导出；`make_3mf.py` 会断言 `printable_height >= 320`、`filament_type == PETG`、`nozzle_diameter == 0.4`。

## 6. 复现脚本

```bash
# 1. 从 CAD 重新导出 STL + 渲染图
./scripts/build.sh

# 2. 校验：水密、正体积、H2C 330×320×320 包络 + 5 mm 余量
python3 scripts/validate_meshes.py

# 3. 生成 7 个分盘 3MF（H2C 配置、Textured PEI）
python3 scripts/make_3mf.py

# 4. 逐盘导出/切片；H2C 失败时自动用 H2S 代理，并更新报告
./scripts/slice_h2c.sh

# 仅验证工具链（20 mm 立方体）
./scripts/slice_h2c.sh --self-test
```

中间文件在 `print/tmp/`（已忽略）：`profiles/` 展开的配置、`gcode/` 切片结果、`logs/` 日志、`slice-stats.json` 统计。

## 7. 文件

- `print/3mf/` — 7 个分盘 3MF + `manifest.json`
- `print/slice-report.md` — 实际切片结果、零件校验、环境与限制
- `scripts/build.sh` — OpenSCAD 出 STL/渲染
- `scripts/validate_meshes.py` — 网格校验（自动建 `.venv`）
- `scripts/make_3mf.py` — 分盘与 3MF 导出
- `scripts/slice_h2c.sh` — 切片与统计
- `scripts/flatten_profiles.py` — BambuStudio profile 继承链展开
- `scripts/requirements.txt` — trimesh/numpy
