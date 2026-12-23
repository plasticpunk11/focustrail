# A0 硬件基线重拍与测试视角 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-globe-route-a-fidelity-plan.md` §3 A0 |
| 状态 | **A0 完成**；A1 起待执行 |
| 路线 | 路线 A+（Flutter 原生；不引入 WebView / flutter_scene） |
| 提交 | `9ad71d6`（测试视角/uniform）、`e00ecb4`（硬件基线/指标证据） |

## 结论

1. 参考项目已在**硬件 GPU**（`ANGLE (AMD, AMD Radeon(TM) Vega 8 Graphics ... D3D11)`）上重拍 5 状态 × 手机/桌面共 10 张，落盘 `docs/globe-baseline/hw-v2/`，并写 `capture-meta.json`（含 renderer、资源命中、时间戳）。旧 SwiftShader 基线保留在 `docs/globe-baseline/` 作为历史，不再作 P0 验收。
2. Flutter POC 增加仅 `?globePoc=1` 生效的测试视角参数：`lat / lon / dist / sun / sunLat / lighting=day,fusion,night / clouds / aurora / rings`；同参重拍 5 状态 × 2 视口共 10 张，落盘 `docs/globe-baseline/a0/cur/`。
3. 为支持 5 状态对拍，`earth_cinematic.frag` 补了 `uTerminatorEnabled / uNightWeight` 两个参考分支（day/fusion/night）；这是测试必需的最小改动，A1 仍会继续收敛其余公式（极冠/海陆/晨昏三带/Fresnel/城市灯 twinkle 等）。
4. 新增指标脚本 `tools/globe_compare_metrics.py`（圆盘内亮度/饱和度/p95/分区 + 对拍差分），指标落盘 `docs/globe-baseline/a0/metrics/`。

## 交付清单

| 文件 | 内容 |
|---|---|
| `tools/capture-globe-reference-hw.mjs` | 硬件 GPU 参考抓帧：5 状态 × 2 视口、清 localStorage、等 NASA 4 张 + NE2 ≥8、`h`/`Space`/`1..5`、meta JSON |
| `tools/capture-globe-compare.mjs` | 增加 `--states` / 状态参数；默认兼容旧 global 抓帧 |
| `tools/globe_compare_metrics.py` | 圆盘内统计与同参差分（PIL + numpy） |
| `tools/recompile_web_shader.mjs` | 纳入版本管理（B1a 产物，A0 重编译 shader 时使用） |
| `docs/globe-baseline/hw-v2/*.png` + `capture-meta.json` | 10 张硬件参考帧 + 元数据 |
| `docs/globe-baseline/a0/cur/*.png` | 10 张 Flutter POC 同参帧 |
| `docs/globe-baseline/a0/metrics/*.json` | 10 组指标 |
| `focustrail_flutter/lib/main.dart` | POC 查询参数解析 |
| `focustrail_flutter/lib/features/explore/globe/globe_controller.dart` | `GlobeLightingMode`；`GlobeCamera` 支持 `sunLat/sunAngle` |
| `focustrail_flutter/lib/features/explore/globe/globe_view.dart` | `camera / lightingMode / showClouds` 透传 |
| `focustrail_flutter/lib/features/explore/globe/globe_renderer.dart` | 绑定 `uTerminatorEnabled / uNightWeight` |
| `focustrail_flutter/shaders/earth_cinematic.frag` | day/fusion/night 分支（37 uniforms，Web 重编译通过） |

## 同参指标（默认真源 `hw-v2`，指标见 `a0/metrics/`）

格式：参考 / 当前；`ΔRGB` 为圆盘内平均绝对差（0–1，含参考标签/UI 与实现差异，仅作趋势参考）。

| 状态 | 视口 | 平均亮度 | 平均饱和度 | p95 亮度 | ΔRGB |
|---|---|---|---|---|---|
| global | desktop | 0.602 / 0.606 | 0.479 / 0.465 | 0.844 / 0.877 | 0.166 |
| terminator | desktop | 0.497 / 0.511 | 0.455 / 0.436 | 0.799 / 0.833 | 0.174 |
| aurora | desktop | 0.217 / 0.209 | 0.693 / 0.544 | 0.570 / 0.457 | 0.128 |
| nightCities | desktop | 0.074 / 0.145 | 0.714 / 0.520 | 0.354 / 0.414 | 0.125 |
| ringHorizon | desktop | 0.347 / 0.321 | 0.580 / 0.564 | 0.821 / 0.829 | 0.129 |
| global | mobile | 0.595 / 0.623 | 0.533 / 0.491 | 0.834 / 0.855 | 0.149 |
| terminator | mobile | 0.521 / 0.554 | 0.424 / 0.378 | 0.777 / 0.807 | 0.159 |
| aurora | mobile | 0.207 / 0.214 | 0.652 / 0.550 | 0.606 / 0.449 | 0.135 |
| nightCities | mobile | 0.079 / 0.157 | 0.724 / 0.513 | 0.329 / 0.432 | 0.124 |
| ringHorizon | mobile | 0.413 / 0.370 | 0.498 / 0.518 | 0.814 / 0.824 | 0.148 |

**读数**：
- 默认 `global` 亮度已接近（Δ≤0.03），但饱和度仍低 0.014–0.042、p95 偏高 → 仍偏白/偏高光。
- `nightCities` 当前亮度约为参考 2 倍（0.145 vs 0.074），饱和度 0.520 vs 0.714 → 夜色不够黑、灯火不够锐，是 A1 的直接目标。
- `aurora` 饱和度 0.544 vs 0.693、p95 0.457 vs 0.570 → 极光/极盖亮度与色彩尚未收敛，属 A1/A3。
- 参考帧包含 Esri 标签与目的地卡片（本轮按现有约定不启用 Esri、不搬卡片）；ΔRGB 不可直接当像素验收，A5 做完 NE 50m 国界/标签后再收敛。

## 测试视角验证

- `nightCities` 抓帧确认：`lighting=night` 已切到全夜（深色地表 + 城市灯可见），不是黑屏/回退到 fusion。
- `terminator` / `aurora` / `ringHorizon` 的相机（lat/lon/dist）与太阳角均已生效。
- 已知既有缺陷（留给 A1–A3，不在 A0 修）：
  - `aurora` 视角北极可见放射状条纹/极冠问题；
  - 极光仍为球缘外块状柱条（A3）；
  - 行星环不可见（alpha 常数，A3）；
  - 云层白雾、默认帧无国界/标签（A2/A5）。

## 命令（可复跑）

```bash
# 参考项目（另开终端，在参考项目目录）：
npx vite --port 3100 --host 127.0.0.1

node tools/capture-globe-reference-hw.mjs --url http://127.0.0.1:3100/ --out docs/globe-baseline/hw-v2

# Flutter POC（需先 build web）：
cd focustrail_flutter && tool\use-flutter.cmd build web --no-tree-shake-icons
cd .. && node tools/capture-globe-compare.mjs \
  --url "http://127.0.0.1:8765/?globePoc=1&frozen=1" \
  --out docs/globe-baseline/a0/cur \
  --states global,terminator,aurora,nightCities,ringHorizon

"$BOX_AGENT_PYTHON" tools/globe_compare_metrics.py \
  --ref docs/globe-baseline/hw-v2/global_desktop_1440x900.png \
  --cur docs/globe-baseline/a0/cur/global_desktop_1440x900.png \
  --viewport desktop --json-out docs/globe-baseline/a0/metrics/global_desktop_1440x900.json
```

## 门禁与验证

- `node --check tools/capture-globe-reference-hw.mjs tools/capture-globe-compare.mjs`：通过。
- `python -m py_compile tools/globe_compare_metrics.py`：通过。
- `flutter analyze lib/main.dart lib/features/explore/globe`：No issues found。
- `flutter test test/features/explore/globe_camera_test.dart test/features/explore/globe_b2b3_geometry_test.dart`：12/12 通过。
- `node tools/recompile_web_shader.mjs`：37 uniforms，通过。
- `flutter build web --no-tree-shake-icons`：EXIT=0（260.0s）。
- 硬件参考脚本强制校验 renderer，非 SwiftShader / 软件渲染会报错退出。

## 下一步

进入 **A1 地球本体保真**：极冠 80–84°、海陆阈值、晨昏三带/Fresnel、城市灯 twinkle、透视求交核验、4K/2K 采样；重拍后用 `a0` 指标对照。
