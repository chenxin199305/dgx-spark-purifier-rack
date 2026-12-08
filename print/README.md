# 打印指南 — Bambu Lab H2C（8 主机 + 8 电源全竖放）

本目录是 8 主机 + 8 电源全竖放的 19 盘打印包：3MF、打印姿态、切片报告和复现脚本。尺寸单位 mm。

## 1. 打印机与材料

| 项目 | 设置 |
|---|---|
| 打印机 | Bambu Lab H2C，0.4 mm 喷嘴 |
| 成型区 | 单左喷嘴 325×320×320；双喷嘴并集 330×320×320 |
| 热床 | Textured PEI Plate |
| 材料 | PETG；不要用 PLA 打风道/仓体 |
| 层高 | 0.2 mm |
| 墙数 | 4 |
| 顶/底实心层 | 5 / 4 |
| 填充 | 25%，Gyroid |
| 支撑 | 无 |
| brim | 底盘、模块盘 5 mm outer；其余盘无 |

## 2. 分盘方案

`print/3mf/` 有 19 个 3MF，全部 H2C 0.4 / Textured PEI。模型已按打印姿态摆放，**不要再翻转**；侧仓左右同件，装左侧时整件转 180°。

| 盘 | 3MF | 内容 | 数量 | brim |
|---|---|---|---|---|
| 1 | `plate_1_base.3mf` | 底盘 `base_print` | 1 | 5 mm |
| 2–9 | `plate_*_module_*.3mf` | 竖放 4 槽模块 | 8 | 5 mm |
| 10–11 | `plate_*_side_caddy_*.3mf` | 外侧电源竖仓 | 各 1 | 5 mm |
| 12–13 | `plate_*_caddy_*.3mf` | 顶部理线仓 + 仓脚 + 角帽 ×2 | 各 1+1+2 | 无 |
| 14–15 | `plate_*_lid_*.3mf` | 仓盖 + 角帽 ×2 | 各 1+2 | 无 |
| 16–17 | `plate_*_cap_*.3mf` | 顶盖 + 线夹 ×4 | 各 1+4 | 无 |
| 18–19 | `plate_*_tray_*.3mf` | 压重托盘 | 各 1 | 无 |

单左喷嘴下，底盘 300 + 5 mm brim = 310 mm，325 mm 宽度仍有 7.5 mm/侧余量。

## 3. 打印姿态（重要）

| 零件 | 姿态 | 说明 |
|---|---|---|
| `base_print.stl` | 顶面朝下、脚朝上 | 已预翻转；300×300 首层 |
| `module.stl` | 底架着床、槽/前窗向上 | 墙/板垂直；800 层；无支撑 |
| `side_caddy.stl` | 底臂着床、开口向上 | 277×110 首层；槽/百叶垂直；无支撑；打 2 个，左右同件 |
| `caddy.stl` | 底臂着床、开口向上 | 四槽/墙垂直；无支撑 |
| `caddy_feet.stl` | 4 个平放 | 粘到仓体顶部浅痕 |
| `caddy_lid_print.stl` | 顶面朝下、唇向上 | 已预翻转 |
| `corner_cap_print.stl` ×8 | 法兰着床、翅片/下唇向上 | 已预翻转；45 mm 高 |
| `cap.stl` | 底面着床、刻字向上 | 实心板 |
| `clip.stl` ×8 | 平放 | 方孔/卡口垂直 |
| `ballast_tray.stl` ×2 | 底着床、开口向上 | 托盘 |

`stl/base.stl`、`caddy_lid.stl` 是装配参考件，不用于打印。`stl/check_gauge.stl` 可选。

## 4. 导入与打印

1. 用 BambuStudio 02.08 打开第 1 盘，确认 H2C 0.4、单左喷嘴、PETG、Textured PEI。
2. 检查 0.2 mm/4 墙/25% Gyroid/无支撑；底盘和模块盘有 5 mm outer brim。
3. GUI 预览：底盘脚朝上、仓盖唇朝上、仓体/侧仓开口朝上、角帽翅片朝上；不要出现大面积桥接。
4. 先打第 1 盘 + 第 12 盘（角帽/仓体）+ 第 10 盘（侧仓）试装；确认角帽、电源竖槽后再打 8 个模块。
5. 按盘打印；PETG 拆 brim 趁热或略加热。

**时间/耗材：** H2S 0.4 单喷嘴代理估算合计约 **194 h 26 min、7369 g**（约 7.37 kg，8.1 天）。H2C 实际会不同；以 GUI 切片为准。

## 5. 已知 CLI 问题

BambuStudio 02.08.02.61 CLI 加载 H2C/H2D 多喷嘴配置切片会报：

```
No valid nozzle found. Please check nozzle count.
```

H2S 0.4 单喷嘴可完整切片，所以验证用 H2S 代理（`--engine h2s` 跳过 H2C 尝试，部分盘 H2C 尝试会挂住）；**代理 gcode 不要直接拿到 H2C 打印**。3MF 本身是 H2C 配置，正式打印在 GUI 用 H2C 重新切片。

CLI 还只读 preset 叶子节点、不解析 `inherits`，会把 `printable_height` 留在 100 mm、`filament_type` 留在 PLA。`scripts/flatten_profiles.py` 递归展开；`make_3mf.py` 断言 `printable_height >= 320`、`filament_type == PETG`、`nozzle_diameter == 0.4`。

## 6. 复现

```bash
./scripts/build.sh
python3 scripts/validate_meshes.py
python3 scripts/make_3mf.py
./scripts/slice_h2c.sh
./scripts/slice_h2c.sh --self-test
```

中间文件在 `print/tmp/`（已忽略）。

## 7. 文件

- `print/3mf/` — 19 个分盘 3MF + manifest
- `print/slice-report.md` — 零件校验、切片结果、环境与限制
- `scripts/build.sh` — STL/渲染
- `scripts/validate_meshes.py` — 水密/包络校验
- `scripts/make_3mf.py` — 分盘与 3MF
- `scripts/slice_h2c.sh` — 切片与统计
- `scripts/flatten_profiles.py` — profile 展开
- `scripts/requirements.txt` — trimesh/numpy
