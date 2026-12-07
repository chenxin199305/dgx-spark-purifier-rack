# 打印指南 — Bambu Lab H2C（v2 前后贯通风道）

本目录是 v2 的 7 盘打印包：3MF、打印姿态、切片报告和复现脚本。尺寸单位 mm。

## 1. 打印机与材料

| 项目 | 设置 |
|---|---|
| 打印机 | Bambu Lab H2C，0.4 mm 喷嘴 |
| 成型区 | 单左喷嘴 325×320×320；双喷嘴并集 330×320×320 |
| 热床 | Textured PEI Plate |
| 材料 | PETG（Bambu PETG Basic / PETG HF）；不要用 PLA 打风道/仓体 |
| 层高 | 0.2 mm |
| 墙数 | 4 |
| 顶/底实心层 | 5 / 4 |
| 填充 | 25%，Gyroid |
| 支撑 | 无 |
| brim | 底盘、模块盘 5 mm outer；其余盘无 |

## 2. 分盘方案

`print/3mf/` 有 7 个 3MF，均以 H2C 0.4 配置导出，热床 Textured PEI。模型已按打印姿态摆放，**不要再翻转**。

| 盘 | 3MF | 内容 | 数量 | brim |
|---|---|---|---|---|
| 1 | `plate_1_base.3mf` | 底盘 `base_print` | 1 | 5 mm |
| 2 | `plate_2_module_1.3mf` | 风道模块 | 1 | 5 mm |
| 3 | `plate_3_module_2.3mf` | 风道模块 | 1 | 5 mm |
| 4 | `plate_4_module_3.3mf` | 风道模块 | 1 | 5 mm |
| 5 | `plate_5_module_4.3mf` | 风道模块 | 1 | 5 mm |
| 6 | `plate_6_caddy_lid.3mf` | 电源仓 + 仓脚 + 仓盖 | 1+1+1 | 无 |
| 7 | `plate_7_cap.3mf` | 顶盖 + 夹具 ×3 + 右夹具 ×1 + 线夹 ×4 | 1+4+4 | 无 |

单左喷嘴下，底盘 300 + 5 mm brim = 310 mm，325 mm 宽度仍有余量。

## 3. 打印姿态（重要）

| 零件 | 打印姿态 | 说明 |
|---|---|---|
| `base_print.stl` | 顶面朝下、脚朝上 | 已预翻转；首层完整 300×300；侧向 M4 孔水平；**不要再翻** |
| `module.stl` | 托盘着床，墙/均流板向上 | 前墙、侧墙、均流板、角柱均为垂直墙；无支撑 |
| `caddy.stl` | 底面着床，开口向上 | 仓体已去掉脚；槽/隔板垂直；无 10 mm 桥接 |
| `caddy_feet.stl` | 4 个平放 | 打印后粘到仓底 4 个定位浅痕 |
| `caddy_lid_print.stl` | 顶面朝下、唇向上 | 已预翻转；避免大面桥接 |
| `clamp_print.stl` ×3 | 板面着床，臂/螺钉孔向上 | 已预旋转；35 mm 高，无支撑 |
| `clamp_caddy_print.stl` ×1 | 同上 | 带 30 mm 电源仓耳板 |
| `cap.stl` | 底面着床，刻字向上 | 8 mm 板，无支撑 |
| `clip.stl` ×4 | 平放 | 方孔/卡口/线槽垂直 |

`stl/base.stl`、`caddy_lid.stl`、`clamp.stl`、`clamp_caddy.stl` 是装配参考件，不用于打印。`stl/check_gauge.stl` 是可选试装量规。

## 4. 导入与打印

1. 用 BambuStudio 02.08 打开 `print/3mf/plate_1_base.3mf`（其余盘同理）。
2. 确认打印机是 **Bambu Lab H2C 0.4 nozzle**；推荐单左喷嘴模式。
3. 材料 **Bambu PETG Basic**，热床 **Textured PEI Plate**；检查 0.2 mm/4 墙/25% Gyroid/无支撑。
4. GUI 预览：底盘脚朝上、仓盖唇朝上、仓体开口朝上、夹具臂朝上；不应出现大面积桥接。
5. 按盘打印。PETG 拆 brim 趁热或略加热。

**时间/耗材：** `print/slice-report.md` 的实际切片结果是 H2S 0.4 单喷嘴代理：合计约 **56 h 23 min、2208 g**。H2C 实际会不同；以 GUI 切片为准。

## 5. 已知 CLI 问题

BambuStudio 02.08.02.61 CLI 加载 H2C/H2D 多喷嘴配置切片会报：

```
No valid nozzle found. Please check nozzle count.
```

H2S 0.4 单喷嘴可完整切片，所以验证用 H2S 代理；**代理 gcode 不要直接拿到 H2C 打印**。3MF 本身是 H2C 配置，正式打印在 GUI 用 H2C 重新切片。

CLI 还只读 preset 叶子节点、不解析 `inherits`，会把 `printable_height` 留在 100 mm、`filament_type` 留在 PLA。`scripts/flatten_profiles.py` 递归展开；`make_3mf.py` 断言 `printable_height >= 320`、`filament_type == PETG`、`nozzle_diameter == 0.4`。

## 6. 复现

```bash
./scripts/build.sh
python3 scripts/validate_meshes.py
python3 scripts/make_3mf.py
./scripts/slice_h2c.sh
./scripts/slice_h2c.sh --self-test   # 只测工具链
```

中间文件在 `print/tmp/`（已忽略）。

## 7. 文件

- `print/3mf/` — 7 个分盘 3MF + manifest
- `print/slice-report.md` — 零件校验、切片结果、环境与限制
- `scripts/build.sh` — STL/渲染
- `scripts/validate_meshes.py` — 水密/包络校验
- `scripts/make_3mf.py` — 分盘与 3MF
- `scripts/slice_h2c.sh` — 切片与统计
- `scripts/flatten_profiles.py` — profile 展开
- `scripts/requirements.txt` — trimesh/numpy
