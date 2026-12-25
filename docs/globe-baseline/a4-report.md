# A4 深空 / 星场 / 暗角 · 执行报告

| 项 | 值 |
|---|---|
| 日期 | 2026-12-23 |
| 依据 | `docs/explore-globe-route-a-fidelity-plan.md` §3 A4、§2.1、§2.2、§4.2 |
| 状态 | **A4 代码完成**；A5 起待执行 |
| 对比真源 | `docs/globe-baseline/hw-v2/`（AMD D3D11 硬件 GPU，5 状态 × 2 视口） |
| 本轮帧 | `docs/globe-baseline/a4/cur/`（10 张）、`a4/diag/`（bloom 关 / 多层关，4 张） |
| 指标 | `docs/globe-baseline/a4/metrics/`（10 组 JSON，`--state` 按状态传距离） |
| 门禁 | `--skip-builds` ALL GATES PASSED（527.6s，675 tests + 17 golden）；重构后再跑 `--smoke` ALL GATES PASSED（80.7s） |
| 参考源码 | `D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe`（`shaders.ts:1567-1800`、`VignettePostShader`、`GlobeViewport.tsx:1430-1447`） |

## 1. 结论

1. **深空从「平涂 + 150 软斑」换成逐像素参考公式**：新增 `space_cinematic.frag`，把 `createCosmosBackdropMaterial` 全式搬入（两条星云带 `band1/band2`、`fbm3` 域内星云、倾角银道带 `exp(-planeDist²·13)`、`mwWarp` 驱动的**大暗裂**、银心 `coreGlow`、太阳日冕 `pow(cos,16/180)` 与日面 `smoothstep(0.9986,0.9996)`），颜色按 THREE linear 绑定，输出前做参考 OutputPass 的 tone map。
2. **黑位差在传输函数，不在配色**：首轮沿用各层「Narkowicz ACES + 2.2 gamma」，深空底色落在 13/255 的蓝色灰雾（A3 平涂 `#040811` 是 9/255）。参考 OutputPass 是 **three.js ACES 矩阵版 + 精确 sRGB OETF**：其 RRT 拟合在 v≈0 处输出负值并被 clamp 为 0，且 sRGB 线性段只输出 0.0177（≈4.5/255）。改同式后角点像素 **(0,1,5)/(0,0,3)** 与参考逐值一致，盘外底色 p50 从 A3 的 0.0306 降到 **0.0008**（参考 0.0008）。
3. **星场改为「参考 PSF 原尺寸图集 + 逐星闪烁」**：`gl_PointSize` 在 Flutter 无对应能力；把一张大精灵缩到 1–3px 会被双线性糊成方块（首轮实测）。改为按 1/2/3/4px（普通星）与 8/10/12/14/16px（hero 星）**逐个预烘** PSF，运行时单次 `drawAtlas` 批量绘制，逐星用颜色 alpha 承载 `vAlpha = mix(0.36,0.85,spike) + (0.48-0.16·spike)(0.5+0.5·sin(t·speed+phase))` 与 `starOpacityDay/Night (0.48/0.96)`；星场绕 Y 以 `0.0022 rad/s` 旋转，落点对齐整像素。
4. **星点亮度必须做「线性 HDR → ACES → sRGB」预映射**：参考在**线性 HDR** 里加色，最终由 OutputPass 统一 tone map；Flutter 在 sRGB 画布上直接加 0.2 会得到比参考暗约 3 倍的星点（采样区 >0.1 亮度像素 33 vs 153）。按 `srgbOetf(ACES(alpha·1.06/0.6))` 预映射后 0.2→0.5465、0.4→0.7347，星点观感与参考同量级（最高 hero 0.674 vs 参考同区 0.743）。
5. **暗角回到参考公式**：`vig = clamp(1 - dot(uv·1.06)²·0.18)`、`rgb *= mix(0.66,1,vig)`。Flutter 无法跨图层做乘法，改输出等效黑色叠加层 `alpha = 1 - mix(0.66,1,vig)`（在 srcOver 下与乘法**严格等价**）。1440×900 角部仅压暗 **3.4%**，旧 Painter 是边缘恒定 18%——这是此前画面「四周发闷」的一个来源。
6. **球盘内指标无回归**：5 状态 × 2 视口与 A3 逐项持平（§4），阈值仍不满足的三项（aurora / ringHorizon）与 A3 同值同因，未因 A4 恶化。

## 2. 改动清单

| 文件 | 改动 |
|---|---|
| `shaders/space_cinematic.frag`（新增） | 深空穹顶全屏片元：`NOISE_3D_GLSL`（hash31/vnoise3/fbm3）+ 两条星云带 + 银道带 + 大暗裂 + 银心 + 太阳日冕/日面；`uNightWeight` 衰减日冕；输出 three.js ACES 矩阵版（`/0.6` 曝光缩放）+ 精确 sRGB OETF |
| `shaders/vignette_cinematic.frag`（新增） | 参考 `VignettePostShader` 等效叠加层：`alpha = 1 - mix(0.66,1,vig)`，`uDarkness=0.18`、`uOffset=1.06` |
| `lib/features/explore/globe/space_layer.dart`（新增） | `SpaceRenderer` + `SpaceSkyPainter`；`VignetteRenderer` + `VignetteOverlayPainter`（着色器缺失时回退旧 `VignettePainter`）；`SpaceBackdrop`（深空段 section widget，避免 `globe_view` 的 build 继续膨胀） |
| `lib/features/explore/globe/space_background_painter.dart` | 移除 150 软斑 / 26 暗裂 / CPU 太阳柔斑（保留为着色器失败回退）；新增 `StarSprites`（读 `star_atlas.json`，按尺寸取最近桶）与 `GlobeSpaceMath`（旋转、闪烁、点尺寸、tone map、暗角纯函数）；星场改单次 `drawAtlas`；流星透明度改参考 `meteorOpacity·(night?1:0.35)` |
| `lib/features/explore/globe/globe_view.dart` | 加载 `StarSprites` / `SpaceRenderer` / `VignetteRenderer`；图层顺序：**深空穹顶 → 星场/流星 → 环远半 → 地球 → 云 → 大气 → 极光 → 环近半 → 尘粒 → Bloom → 暗角** |
| `tools/bake_globe_stars.py`（新增） | 参考 PSF 按原尺寸逐桶烘焙 `star_atlas.png`（90×20）+ `star_atlas.json`（精灵矩形清单） |
| `assets/globe/star_atlas.png` / `star_atlas.json`（新增） | 797 B + 清单；删除首轮不合格的 `star_glow.png` / `star_spike.png` |
| `pubspec.yaml` | 注册 `space_cinematic.frag`、`vignette_cinematic.frag` |
| `tools/recompile_web_shader.mjs` | 默认编译 7 个 shader |
| `assets/globe/ATTRIBUTION.md` | 追加星点图集来源（本项目烘焙） |
| `test/features/explore/globe_a4_space_test.dart`（新增） | 10 个用例：自转速率、闪烁速度/幅值上下界、昼夜全局透明度、点尺寸保底、图集桶与图集资源解码、精灵最近桶选择、tone map 单调与参考值、暗角公式与单调性 |

## 3. 关键判据

### 3.1 黑位：ACES 矩阵版 + sRGB OETF

同参角点（global 桌面，`(2,2)` 与 `(895,1435)`）：

| 版本 | 角点 RGB | 盘外 p50 luma |
|---|---|---|
| 参考 `hw-v2` | `(0,1,5)` / `(0,0,3)` | 0.0008 |
| A3（平涂 `#040811`，无 tone map） | `(3,7,14)` / `(4,7,14)` | 0.0306 |
| A4 首轮（Narkowicz + 2.2 gamma） | `(0,6,13)` / `(0,5,11)` | 0.0171 |
| **A4 定稿（three.js ACES + sRGB OETF）** | **`(0,1,5)` / `(0,0,3)`** | **0.0008** |

推导核对：`uBg #040811` → linear `0.0013/0.0031/0.0071`；`×1.06/0.6` 后进 RRT，R 通道 `a<0` 被 clamp 0；B 通道输出 0.0014 → sRGB 线性段 `×12.92 = 0.0178` → 4.5/255。与参考逐值一致，说明差异纯由传输函数造成，与 mood 色值无关。

### 3.2 星点：为什么不能缩放精灵

首轮把 32px/128px 精灵缩到 1–3px，双线性只采到核心几个纹素，1–4px 星点变成**实心方块**（`a4/cur` 首轮帧可见）。改为按整数像素尺寸逐桶烘焙后：

- 普通星 1/2/3/4px、hero 8/10/12/14/16px，运行时 `scale=1`、按 `size±` 取最近桶、平移对齐整像素；
- 每桶的 alpha 表按 `gl_PointCoord=(x+0.5)/N-0.5` 逐像素求 PSF，与参考的片元采样同式；
- 1px 星点只能承载 1 个像素，这是参考点精灵的物理上限，不是实现降级。

### 3.3 星点亮度：线性 HDR 预映射

`toneMapAlpha(l) = srgbOetf(ACES(l·1.06/0.6))`：

| 线性 alpha | 预映射后 sRGB |
|---|---|
| 0.05 | 0.2054 |
| 0.10 | 0.3537 |
| 0.20 | 0.5465 |
| 0.40 | 0.7347 |
| 1.00 | 0.894 |

采样区（global 桌面，左边缘 `x 0..280 / y 200..660`）最终帧：星点簇 35、>0.1 亮度像素 39、峰值 0.674；参考同区簇 60、>0.1 像素 153、峰值 0.743（参考该区混入 HUD 碎片，含一簇 343px，故不能按面积直接比）。预映射前该区 >0.1 像素仅 33。

## 4. 同参指标（圆盘内，A3 → A4）

| 状态 | Δluma A3 | Δluma A4 | Δsat A3 | Δsat A4 | Δp95 A3 | Δp95 A4 |
|---|---|---|---|---|---|---|
| global 桌面 | +0.0124 | +0.0105 | −0.0223 | −0.0226 | +0.0151 | +0.0131 |
| global 移动 | +0.0195 | +0.0158 | −0.0346 | −0.0347 | +0.0168 | +0.0095 |
| terminator 桌面 | +0.0012 | −0.0012 | −0.0484 | −0.0488 | +0.0187 | +0.0140 |
| terminator 移动 | +0.0062 | +0.0099 | −0.0357 | −0.0358 | +0.0136 | +0.0180 |
| aurora 桌面 | −0.0250 | −0.0261 | −0.1584 | −0.1592 | −0.0765 | −0.0800 |
| aurora 移动 | −0.0215 | −0.0178 | −0.1041 | −0.1040 | −0.2339 | −0.2131 |
| nightCities 桌面 | −0.0201 | −0.0201 | −0.2523 | −0.2529 | −0.1433 | −0.1441 |
| nightCities 移动 | −0.0281 | −0.0256 | −0.2656 | −0.2600 | −0.1891 | −0.1722 |
| ringHorizon 桌面 | −0.0293 | −0.0302 | −0.0527 | −0.0530 | −0.0012 | −0.0026 |
| ringHorizon 移动 | −0.0432 | −0.0458 | −0.0275 | −0.0283 | −0.0182 | −0.0266 |

- §4.2 阈值（|Δluma| ≤ 0.02）：10 组中 7 组达标；未达标的 aurora 桌面 / ringHorizon 桌面+移动与 A3 同值同因（极光细丝与信息层、环地平视角），属既有 P2，不是 A4 回归。
- 盘外背景（球盘外 1.06R，桌面）：p50 全部与参考同量级（global 0.0008 vs 0.0008、terminator 0.0039 vs 0.0042、aurora 0.0045 vs 0.0084、nightCities 0.0051 vs 0.0079、ringHorizon 0.0008 vs 0.0008）。参考帧的盘外**均值**被 HUD 卡片/标签抬高（global 0.0184），不能当作星场亮度真源。

## 5. 结构检查（§4.2）

| 项 | 结果 |
|---|---|
| 无 10px 级极光柱状硬条 / 无 66° 蓝极冠 | 保持 A3 修复后状态（本轮未触及极光/地表） |
| 行星环在默认帧可见；远/近半无断口 | 保持 A3 双实例修复 |
| 球缘外无矩形色块/断口 | 深空穹顶无边界，盘外为纯黑 + 星点，无矩形 |
| 银河有暗裂与核球结构 | 结构已按参考公式实现；**在参考曝光下与参考同为近黑**（全天球最亮 1% 方向 luma ≈0.13–0.18，中位 0.0075），肉眼只在日冕与高纬云带方向读到极弱层次 |
| 星点大小/亮度/密度 | 1–4px 整数桶 + hero 8–16px；亮度经 HDR 预映射；采样区簇数 35，参考 60（含 HUD 碎片与 2–3px 星点的多簇分裂），视觉密度接近 |
| hero 星不抢戏 | 最大 hero 峰 0.674（参考同区 0.743），四芒细且不连片 |
| 星场层耗时 <2ms | **未实测 GPU 时间**（本机无真机/无 CanvasKit 计时设施）：每帧仅构建 RSTransform/Color 列表（4200 项，不可见星提前剔除）+ 一次 `drawAtlas`；计入 A6 真机实测 |

## 6. 诊断帧

`docs/globe-baseline/a4/diag/`
- `bloom-off/`：global 关 Bloom（其余层全开）；
- `layers-off/`：global 关 Bloom/环/极光/云。

结论：角点像素三组完全相同（`(0,6,13)`/`(0,5,11)`，为 A4 首轮 2.2 gamma 帧）；证实灰雾来自深空着色器本身的传输函数，而非 Bloom 或其它层叠加——据此改为 sRGB OETF。

## 7. 门禁与复跑

```bash
cd focustrail_flutter
node tool/run_gates.mjs --skip-builds    # ALL GATES PASSED (527.6s，675 tests + 17 golden)
node tool/run_gates.mjs --smoke          # 重构后再跑：ALL GATES PASSED (80.7s)

# 资产与参考帧
python tools/bake_globe_stars.py

# 参考项目（另开终端，在参考项目目录）：npx vite --port 3100 --host 127.0.0.1
node tools/capture-globe-reference-hw.mjs --url http://127.0.0.1:3100/ --out docs/globe-baseline/hw-v2

# POC 抓帧（先 build web）
node tools/capture-globe-compare.mjs \
  --url "http://127.0.0.1:8765/?globePoc=1&frozen=1" \
  --out docs/globe-baseline/a4/cur \
  --states global,terminator,aurora,nightCities,ringHorizon

# 指标（必须带 --state，否则半径按 global 计算）
"$BOX_AGENT_PYTHON" tools/globe_compare_metrics.py \
  --ref docs/globe-baseline/hw-v2/aurora_desktop_1440x900.png \
  --cur docs/globe-baseline/a4/cur/aurora_desktop_1440x900.png \
  --viewport desktop --state aurora \
  --json-out docs/globe-baseline/a4/metrics/aurora_desktop_1440x900.json
```

## 8. 诚实边界与 P2

1. **银河可见度**：公式与结构 1:1，但在参考的 ACES + 曝光 1.06 下深空必然压到近黑；本轮不为「让银河更好看」偏离参考（若产品要更强银河，需单列调参并与参考对齐口径）。
2. **星点尺寸量化**：参考 `gl_PointSize` 可为小数（1.4px 会覆盖 1–2 像素），我们取整数桶，2–3px 星点略少，星点整体略细。
3. **hero 核心增白**：参考 `col = mix(vColor, white, core·0.65)`，图集只能整体调制颜色，核心略偏星色（暖星核心偏暖），差异仅在 1–2 像素。
4. **重叠加色不联合 tone map**：逐星预映射是近似，多颗星/星云叠加处的亮度略低于「整体 HDR 合成」。
5. **昼夜星点透明度**：参考按 `colorK` 在 0.48↔0.96 间插值，本轮按模式取端点（无过渡动画）。
6. **性能**：深空是每帧一次全屏片元（与地表同量级），未做「相机不变时缓存为 ui.Image」；真机 fps、Web 首屏体积与内存仍在 A6。
7. **安全区外**：`_paintNebulaFallback` / `VignettePainter` 仅作为着色器加载失败的回退保留，不再作为对拍口径。
