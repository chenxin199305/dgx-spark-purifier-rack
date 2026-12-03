# DGX Spark ×4 空气净化器顶部支架

一个可 3D 打印的立式机架：放在**米家全效空气净化器**顶部，承载 4 台 **超聚变 / NVIDIA DGX Spark** 和它们的 4 个 240 W 原装电源。模型针对 **拓竹 Bambu Lab H2C**（0.4 mm 喷嘴，PETG）设计，已按打印姿态拆件并生成 7 个分盘 3MF。

![装配渲染](renders/assembly.png)

## 这个支架解决什么

- 4 台 DGX Spark 竖直堆叠，占地只有 190×190 mm；前面开放，随时可取放。
- 4 个 240 W 电源放在后部独立仓内，输出线从仓底缺口走到每层 Spark 后部。
- 底座由四个脚抬高 20 mm，形成 plenum；300×300 底座四周留 25 mm 环缝，尽量不把净化器出风口完全封死。
- 四根 M4 螺杆贯穿底座、4 个模块和顶盖，结构简单、可拆装、可单独更换某一层。
- 底盘、仓盖、仓脚都有**预翻转/分件**的打印版本，避免大面积桥接；全部零件在 H2C 单左喷嘴 325×320 内。

> **适用机型确认：** 本项目按 350×350×736 mm 的米家全效空气净化器建模，**不是**带升降出风口的“全效空气净化器 2 Ultra”。打印前请确认顶面平整、无升降机构、凸边低于 18 mm；详见 [参考数据](docs/reference.md)。

## 快速规格

| 项目 | 数值 |
|---|---|
| 底座 | 300×300×28 mm（含 20 mm 脚），R12 圆角 |
| 塔架 | 190×190 mm，4 层，层距 70 mm |
| 电源仓 | 220×90×115 mm，2×2 个立放槽 |
| 总高 | 净化器顶面以上 316 mm（顶盖；盖形螺母约 322 mm） |
| 装载 | 4×Spark（约 5.0 kg）+ 4×电源（约 2.2 kg）+ 打印件（约 1.3 kg）≈ 8.5 kg |
| 材料 | PETG（推荐）；不要用 PLA 打电源仓/托盘 |
| 打印机 | Bambu Lab H2C，0.4 mm；单左喷嘴 325×320×320 |
| 打印包 | 7 盘，约 49 h 20 min / 1.73 kg（H2S 代理估算，见下） |
| 硬件 | 4×M4×300 螺杆、4×M4 螺母、4×M4 盖形螺母、8×垫片、4×橡胶脚垫 |

## 打印清单

打印文件在 `stl/`；分盘 3MF 在 `print/3mf/`。`base.stl`、`caddy_lid.stl` 是装配参考件，**不要用来打印**。

| 零件 | 文件 | 数量 | 分盘 | 备注 |
|---|---|---:|---|---|
| 底盘 | `base_print.stl` | 1 | 1 | 已预翻转：顶面朝下、脚朝上 |
| Spark 模块 | `module.stl` | 4 | 2–5 | 托盘 + 4 立柱一体 |
| 电源仓体 | `caddy.stl` | 1 | 6 | 底面贴床，开口向上；不含脚 |
| 电源仓脚 | `caddy_feet.stl` | 1 盘（4 个） | 6 | 打印后粘/拧到仓底浅痕 |
| 仓盖 | `caddy_lid_print.stl` | 1 | 6 | 已预翻转：顶面朝下、唇向上 |
| 线夹 | `clip.stl` | 4 | 6 | 卡在两根后立柱上 |
| 顶盖 | `cap.stl` | 1 | 7 | 底面贴床，刻字朝上 |

可选诊断件：`stl/check_gauge.stl`（`part="check"`）用于试 Spark/电源/螺杆配合，不参与整机装配。

建议先打印 `check_gauge.stl` 和一个 `module.stl`，用实物 Spark、电源和 M4 杆试装；确认凹槽/槽宽/孔距后再打印全套。

### 打印设置

- 0.2 mm 层高，4 墙，5 顶/4 底，25% Gyroid，无支撑。
- Textured PEI Plate；PETG 热床 70 °C；底盘/模块盘加 5 mm outer brim。
- 3MF 已按 H2C 0.4 配置导出；**正式打印请在 BambuStudio GUI 中用 H2C 重新切片**。CLI 在 H2C/H2D 多喷嘴配置下会报 `No valid nozzle found`，仓库里的时间是 H2S 单喷嘴代理估算；详见 [打印指南](print/README.md) 和 [切片报告](print/slice-report.md)。

## 物料清单（BOM）

| 物料 | 数量 | 说明 |
|---|---:|---|
| M4×300 螺纹杆 | 4 | 可买 1 m 杆自己切；端部去毛刺 |
| M4 螺母 | 4 | 底座底面沉孔内 |
| M4 盖形螺母 | 4 | 顶盖上方；手拧，不大力 |
| M4 平垫片 | 8 | 上下各 4 |
| Ø12 mm 橡胶脚垫 | 4 | 贴在底座四个脚底，防滑 |
| 502/UV 胶或 VHB | 少量 | 固定 4 个电源仓脚 |
| M3×10 自攻螺钉 | 2（可选） | 固定仓盖 |

## 装配步骤

1. **打印与去毛刺。** 按上表打印；重点清理底盘脚、模块凹槽、电源槽和 M4 孔。先干装一个模块和一根螺杆。
2. **底座预装。** 把 4 个 M4 螺母放进底座底面的 Ø9.5×4.5 沉孔，用少量胶/胶带临时固定；在四个脚底贴橡胶垫。
3. **放上净化器。** 把底座四脚对准净化器顶面的实体区域（目标 ±125 mm），放稳；再从底座顶面穿入 4 根 M4×300，拧进底螺母。检查四脚同时着地、无翘动；如果顶面有弹性，先加 6 mm 垫板。
4. **堆塔。** 依次放：模块 1 → Spark 1 → 模块 2 → Spark 2 → 模块 3 → Spark 3 → 模块 4 → Spark 4 → 顶盖。每层让 4 根螺杆穿过立柱孔；Spark 后部端口朝向电源仓（+Y），线缆从托盘后部 50 mm 缺口引出。
5. **顶盖。** 放上顶盖，4 个 M4 盖形螺母加垫片手拧；确认 4 根杆都吃到至少 5 mm 螺纹，不要大力拧。
6. **电源仓。** 把 4 个 `caddy_feet` 粘/拧到仓体底面的 4 个 Ø20.5 mm 定位浅痕；把仓体放到塔架后方（中心 y=+100），仓前缘与塔架后缘留 15 mm。4 个电源立放，输出面朝前、交流面朝后；USB-C 线从槽底 20×12 缺口引到仓下，再走到每层 Spark 后部。
7. **仓盖与线缆。** 4 根交流线从仓盖后部槽引出，接合格插排；盖上仓盖，可选 2×M3 螺钉。QSFP/10GbE 线从 Spark 后部直接引出，用 4 个 `clip` 卡在后立柱上，弯曲半径 ≥30 mm。
8. **检查。** 空载运行净化器 10 分钟，再装设备运行 1 小时；检查顶面变形、风量/噪声、电源仓温度、线缆温度。具体清单见 [气流与安全](docs/airflow-safety.md)。

## 气流与安全（摘要）

- 底座 300×300 放在 350×350 顶面上，四周 25 mm 环缝 + 20 mm plenum 是主气流路径；18 个 Ø32 孔中 14 个在塔架下、被托盘盖住，4 个在侧条带开放。
- **不要完全堵住出风口**：不要加实心垫板、不要把插排/书放在 plenum、不要堵住底座环缝。
- 净化器顶部承载**没有额定值**。总静载约 8.5–9.5 kg；如果顶面有弹性、异响或可见变形，立即卸载并加 6 mm 胶合板/亚克力垫板（340×340）。
- PETG Tg 约 66 °C；电源仓是热点，首次运行 1 小时后检查仓温，目标 <50 °C；不要用 PLA。
- 整机重心抬高，搬动/碰撞可能倾倒；建议靠墙、加防滑垫，搬动前清空电源仓。

完整分析见 [docs/airflow-safety.md](docs/airflow-safety.md)；尺寸、公差、五项实测清单见 [docs/reference.md](docs/reference.md)。

## 仓库结构

```
.
├── cad/
│   ├── params.scad          # 所有尺寸参数
│   └── rack.scad            # 参数化模型 + 装配/渲染
├── stl/                     # 导出的 STL（打印件 + 装配参考件）
├── renders/                 # 装配/细节渲染
├── docs/
│   ├── reference.md         # 尺寸、公差、实测清单、来源
│   └── airflow-safety.md    # 气流、载荷、热、电气安全
├── print/
│   ├── 3mf/                 # 7 个 H2C 分盘 3MF + manifest
│   ├── README.md            # 打印姿态/分盘/导入步骤
│   └── slice-report.md      # 实际切片结果与限制
├── scripts/
│   ├── build.sh             # OpenSCAD 出 STL/渲染
│   ├── validate_meshes.py   # 水密/包络校验
│   ├── make_3mf.py          # 分盘与 3MF 导出
│   ├── slice_h2c.sh         # 切片与统计
│   └── flatten_profiles.py  # BambuStudio profile 展开
└── README.md
```

## 复现

```bash
./scripts/build.sh
python3 scripts/validate_meshes.py
python3 scripts/make_3mf.py
./scripts/slice_h2c.sh
```

依赖：OpenSCAD 2025.12、BambuStudio 02.08、Python 3.9+（`scripts/requirements.txt` 会自动装到 `.venv`）。

## 来源

- 净化器身份/尺寸：[京东 SKU 10071367899768](https://item.m.jd.com/product/10071367899768.html)、[快科技评测](https://news.mydrivers.com/1/900/900066_1.htm)、[太平洋参数页](https://product.pconline.com.cn/jinghuaqi/mijia/1760827_detail.html)
- DGX Spark：[NVIDIA 硬件概览](https://docs.nvidia.com/dgx/dgx-spark/hardware.html)、[产品页](https://www.nvidia.com/en-us/products/workstations/dgx-spark/)
- 240 W 电源实测：[充电头网拆解](https://www.chongdiantou.com/archives/1781226605356.html)
- H2C 成型区：[Bambu Wiki](https://wiki.bambulab.com/en/h2/manual/max-printable-area)、[H2C 规格 PDF](https://store.bblcdn.com/s7/default/d741f5a073c94245885065ff89a0b2da/H2C_Spec.pdf)
- 详细来源表见 [docs/reference.md](docs/reference.md)。

## License

MIT。模型可自由修改、打印和分享；涉及净化器/电源/打印机的安全与保修，请自行评估。
