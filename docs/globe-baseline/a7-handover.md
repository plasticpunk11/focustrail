# A7 交接文档：首屏 3D 地球 · 3D↔2D 交接 · Pin 卡

> 交接时间：2026-12-25（Round A7）
> 计划：`docs/explore-2d-storybook-handoff-plan.md`（Phase 2–4）
> 报告：`docs/globe-baseline/a7-report.md`（§3/§6 待补实测数值）
> 基线：`docs/globe-baseline/a5-report.md`、`a6-report.md`、`a7/style-parity.md`

> **执行状态（2026-12-25 第二轮）**：§2 的 5 项待办已全部处理完毕，回执见 **§11**；
> 实测数值与口径见 `docs/globe-baseline/a7-report.md` §7。以下 §0–§10 保留交接时的原文。

---

## 0. 30 秒版本

- **Phase 2–4 的代码全部落地**：交接公式、溶解、分档、首屏 3D 状态机、Pin 卡（2D+3D+聚类+短名+ARB）、单测、golden、文档。
- **全量门禁最近一次通过（`--smoke` / `--skip-builds`）是在最后几处 Pin 修复之前**；之后又改了 5 个文件（见 §3 的「最后一批修复」）→ **接手第一件事就是重跑 `--smoke`**。
- Web 走查做了 5 轮，发现 **7 个真实缺陷，全部已修**，并已进入最后一次 `flutter build web`。
- **最后一轮走查被中断**：`docs/globe-baseline/a7/web/` 里只有 desktop(23 帧) 和 tablet(21 帧)，**mobile 缺帧、`walkthrough.json` / `metrics.json` 都没有**。报告 §3/§6 的实测段落因此没有定稿。
- 遗留 6 项已按第一性原理分类（测量工具 / 验收口径 / 真产品 / 数学必然 / 设备）→ 见 §6。
- **用户明确要求：真机验证不做**，其余都要完成。

---

## 1. 交付边界（来自用户）

| 要求 | 状态 |
|---|---|
| 执行 `explore-2d-storybook-handoff-plan.md` Phase 2–4 | ✅ 代码完成 |
| 除真机外全部验收（Web 截图、像素/残差、交接帧、专注页对比度、门禁） | ⏳ 门禁待重跑、报告数值待定稿 |
| 完成后启动 Flutter Web 预览 | ✅ 在跑：`http://127.0.0.1:10937/` |

---

## 2. 现在最该做的事（按顺序）

1. **重跑门禁**（最后一次改动后还没跑过）：
   ```bash
   cd focustrail_flutter
   TEMP='D:\tmp-flutter' TMP='D:\tmp-flutter' node tool/run_gates.mjs --smoke
   ```
   通过后再跑 `--skip-builds`（含 golden，约 8 分钟）。注意 golden：`explore_globe_shell_flat.png` 与 4 语言 `explore_view_*.png` 是本轮重拍的基线。
2. **重跑 Web 走查 + 指标**（§4.4），把 `docs/globe-baseline/a7-report.md` §3/§6 的实测段落补齐，并把 `docs/explore-2d-storybook-handoff-plan.md` 顶部状态行改为「Phase 4 除真机外完成」。
3. **加 QA probe**（§6.1）——做完这一步，交接状态判定、`onLoaded` 耗时、交接点断言全部精确化，走查不再靠猜像素。
4. **过渡窗口逐帧采样**（§6.2），替换现在的「首末帧色差」。
5. 产品调参（§6.4 对比度、§6.5 clamp），拿到干净数值后再决定。

---

## 3. 本会话改动清单

### 3.1 核心代码（Phase 2）

| 文件 | 改动 |
|---|---|
| `lib/features/explore/globe/globe_transition.dart` | 重写为参考公式：`handoffZoom = clamp(clarityZoom, fit+0.35, fit+0.85)`、`φ` 夹 ±82、单侧回滞 0.35、DPR 清晰度距离 |
| `lib/features/explore/globe/globe_dissolve.dart`（新） | `GlobeDissolveState` 时间平滑（k=6.5），各图层按窗口先后退出 |
| `lib/features/explore/globe/globe_renderer.dart` | `dayTextureWidthFor` 分档（4096/2048/1024）、`resolveTierForViewport`（Web 不再当桌面）、`buildShader(spaceKeep)` |
| `lib/features/explore/globe/globe_scene.dart` | `sceneReady` 门控装饰层、骨架态占位、背景色向 `ocean` lerp、`_onTick` 推进溶解、失败不再显示调试文字 |
| `lib/features/explore/globe/globe_controller.dart` | lat 夹取 ±85 → ±82 |
| `lib/features/explore/globe/explore_map_shell.dart`（重写） | 首屏 3D 状态机、按需挂载 2D、就绪门槛、9s 兜底计时、交接 300ms cross-dissolve、3D Pin 层 |

### 3.2 Pin 卡（Phase 3）

| 文件 | 改动 |
|---|---|
| `lib/shared/map/map_pin_card.dart`（新） | Polaroid 版式，自适应宽 66–104，`RepaintBoundary`，语义 |
| `lib/shared/map/map_pin_layout.dart`（新） | 屏幕空间贪心聚类、地平线淡出、未选中透明度 |
| `lib/shared/map/trail_map.dart` / `trail_map_labels.dart` / `trail_map_markers.dart` / `trail_layers.dart` | 2D Pin 渲染、`pinMinZoom`、`onMapReady`、`onSelectPin`、Web `_AttributionBadge` |
| `assets/data/trail_landmarks.json` + 3 个 l10n 覆盖层 | `routeShortPlaceLabels` 补全 36 条 |
| `lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb` | `mapPinCount` / `mapPinDistance` / `mapPinSemantics` / `mapAttributionLabel`（已跑 pseudo + gen-l10n） |

### 3.3 最后一轮修复（走查发现，**已进 build #5，但门禁未重跑**）

| # | 问题 | 修复 |
|---|---|---|
| 1 | Pin 卡 66 宽截断短名/meta | 按实测文本宽自适应 66–104 |
| 2 | 卡片贴列边缘被裁 | `left: dx.clamp(54, width-54)` |
| 3 | Web 原生 attribution 压底部 Tab 栏 | 自绘 24px `i` 徽标 + `web/index.html` CSS 隐藏原生 |
| 4 | 桌面窄列首屏看不到 Pin（距离门槛 6.2 > handoff+1.2） | 移除 3D 距离门槛，8 张上限控密度 |
| 5 | 短名仍截断（「冈仁…」） | 文本行改用 `TextPainter` 实测宽度分配（原 3:2 flex 是根因） |
| 6 | 3D 全球态 8 张卡互压、盖住昼夜切换 | 3D 聚类半径 68→92 + 顶部 92px 控件带排除非选中卡 |
| 7 | 首屏「有球无 Pin、不旋转」 | `_handleGlobeLoaded` 缺 `setState`（门控在 `_globeReady` 上）；另修簇卡「N 条」重复显示 |

### 3.4 测试 / 工具 / 文档

| 文件 | 说明 |
|---|---|
| `test/features/explore/globe_transition_test.dart` | 重写，25 项 |
| `test/features/explore/globe_a6_production_test.dart` | 新增分档用例 |
| `test/shared/map/map_pin_layout_test.dart`（新） | 11 项 |
| `test/shared/map/map_pin_card_test.dart`（新） | 4 项 |
| `test/golden/globe_transition_golden_test.dart` | `debugStartFlat: true` 确定性进 2D |
| `tools/a7-web-walkthrough.mjs`（新） | puppeteer-core 三视口走查脚本 |
| `tools/a7-web-metrics.py`（新） | 色板 ΔE / 交接帧 / 三视口指标 → `a7/web/metrics.json` + `a7/web-metrics.md` |
| `tools/a7-handoff-metrics.py`（新） | 3D vs 2D 投影残差 → `a7/handoff-residuals.json` |
| `docs/globe-baseline/a7-report.md`（新） | A7 报告，§3/§6 待补 |
| `docs/explore-cinematic-globe-migration-plan.md` / 两个 README | 交接段与 A7 状态机改写 |

---

## 4. 运行手册

### 4.1 环境约束（Windows）

```bash
# C 盘只剩 ~270MB：所有 flutter 命令必须带 TEMP/TMP
export TEMP='D:\tmp-flutter' TMP='D:\tmp-flutter'
# Flutter 固定 3.47.9，用 wrapper 或显式路径
'D:\flutter-3.47.9\bin\flutter.bat' ...
"D:/flutter-3.47.9/bin/cache/dart-sdk/bin/dart.exe" analyze ...
```

- **不要并发跑两个 `flutter test` / `flutter build`**（`.dart_tool` 锁）。
- 构建日志写仓库根 `.temp_*.log`；**这些是临时文件，不要提交**（`.gitignore` 未覆盖，需手工删）。

### 4.2 构建

```bash
cd focustrail_flutter
TEMP='D:\tmp-flutter' TMP='D:\tmp-flutter' \
  'D:\flutter-3.47.9\bin\flutter.bat' build web --release --no-pub
# 约 4–8 分钟
```

### 4.3 Web 预览

```bash
# 当前在跑：http://127.0.0.1:10937/（缓存目录 focustrail_flutter/build/web）
cd focustrail_flutter/build/web && "$BOX_AGENT_PYTHON" -u -m http.server 0 --bind 127.0.0.1
# 端口在输出里；服务不会跨会话保留，重启命令同上
```

### 4.4 Web 走查 + 指标（可选，随后台 Chrome headless）

```bash
node tools/a7-web-walkthrough.mjs http://127.0.0.1:10937/   # 三视口，约 7 分钟
"$BOX_AGENT_PYTHON" tools/a7-web-metrics.py                 # → a7/web/metrics.json
"$BOX_AGENT_PYTHON" tools/a7-handoff-metrics.py             # → a7/handoff-residuals.json
```

- 走查脚本前置：`node_modules/puppeteer-core` + 本机 Chrome（`C:/Program Files/Google/Chrome/Application/chrome.exe`），headless + swiftshader（**无 GPU 也能跑**，地球靠软件渲染）。
- 脚本内部坐标（改脚本必看）：进入探索 = 等 8s → 点右上「跳过」(appLeft+appWidth−30, 28) → 点底部探索 Tab (appLeft+appWidth*0.3, height−45)；**桌面端 App 是居中的 440px 列**，所有坐标必须按 `appLeft/appWidth` 算，不能按全宽。
- 帧序列：`01_globe_initial / 02_zoom_in_NN / 03_flat / 04_back_globe / 05_day / 06_night / 07_globe_lat60 / 08_flat_lat60`。

---

## 5. 已验证与实测数值

### 5.1 静态检查 / 测试（最后一次改动后）

| 项 | 结果 |
|---|---|
| `dart analyze lib test/shared/map test/features/explore` | 0 issue |
| `flutter test test/shared/map test/features/explore/{explore_flow,globe_transition}_test.dart` | 50 passed |
| `--smoke` / `--skip-builds` | ⚠️ **最近一次通过是在最后 5 处修复之前，必须重跑** |

### 5.2 交接帧色差（来源：build #3/#4 走查数据；当前 `web/` 是残缺的 build #5 跑）

| 视口 | 交接帧 | 中心 ΔE |
|---|---|---|
| desktop1440x900 | `02_zoom_in_04 → 02_zoom_in_05` | **0.43** |
| mobile390x844 | `01 → 02`（阈值噪声，实为溶解帧） | 7.36 |
| tablet1000x700 | `02 → 03`（同上） | 6.48 |

> 早期版本曾测到 **ΔE 17.08**（球体夜面 → 平面亮色）。代码在交接时是 **300ms cross-dissolve**（`_fade.animateBack(0, 300ms)`，地球在上层淡出，2D 已在其下），而截图每 450ms 一张 → 端点数被过渡时长稀释/放大，**方法本身不可靠**，见 §6.2。

### 5.3 2D 色板（`03_flat` 中心区高频色，ΔE vs 设计 token）

| RGB | 占比 | vs 陆地 `#EEE4CD` | vs 海 `#69C2E0` |
|---|---|---|---|
| (240,224,184) | 22.3% | 5.3 | 34.0 |
| (240,232,184) | 18.7% | 7.6 | 35.2 |
| (232,224,176) | 8.5% | 7.8 | 34.8 |

> 偏黄来自 NE2 浮雕在 0.68 混合下的叠加，属预期。

### 5.4 交接投影残差（`a7/handoff-residuals.json`）

| 视口 | lat | handoffZoom | 中心 ≤5° 残差 | ±30° 残差 |
|---|---|---|---|---|
| 440x900 | 26 | 2.241 | 1.72 px | 108.96 px |
| 1440x900 | 26 | 3.000 | 3.02 px | 200.18 px |
| 390x844 | 26 | 2.000 | 1.45 px | 91.05 px |
| 1000x700 | 26 | 2.335 | 1.87 px | 121.70 px |
| 440x900 | **60** | 1.395 | **4.00 px（超 3px 阈值）** | 217.40 px |

### 5.5 对比度（计算值，WCAG 2.x，非像素采样）

| 颜色 | vs 陆地 | vs 海 | vs 白 |
|---|---|---|---|
| routePrimary `#F28B30` | **1.95:1** | 1.22:1 | 2.47:1 |
| routeInactive `#D99B66` | 1.88:1 | 1.18:1 | 2.38:1 |
| routeGlow `#FFCF73` | 1.15:1 | 1.39:1 | 1.46:1 |
| ink `#2F3D48` | 8.83:1 | 5.52:1 | 11.16:1 |
| inkMuted `#586975` | 4.50:1 | 2.81:1 | 5.69:1 |
| inkWater `#216583` | 5.11:1 | 3.19:1 | 6.45:1 |
| strokeCasing `#FFF6E4` | 1.18:1 | 1.88:1 | 1.07:1 |
| accent `#FBBF24` | 1.32:1 | 1.21:1 | 1.67:1 |

参考达标候选：`#C25712` → 陆地 3.56:1；`#B45309` → 3.97:1。

### 5.6 控制台 / 网络

- 走查期间 **10–11 条错误全部是快速缩放时被取消的瓦片请求**（`net::ERR_ABORTED`，`tiles.openfreemap.org`），无 `console.error`、无 `pageerror`。
- 已知一次真实缺陷：tablet 首帧曾整屏只有深空、没有球体（加载未就绪），后续修复 `setState` 后该现象与「有球无 Pin」一并消失（**build #5 尚未完整复测**）。

---

## 6. 未解决问题：第一性原理分析

| 条目 | 真实性质 | 本质 |
|---|---|---|
| 交接色差 ΔE 17/0.43/7.36 | **测量问题** | 300ms cross-dissolve 里只采到 0–1 帧，端点差无意义 → 该测**逐帧变化率** |
| 2D 陆色 ΔE 5.3–10.5 | **口径错误** | 拿合成像素比设计 token；应比参考实现渲染或 OKLCH hue/chroma 带 |
| lat60 4px、±30° 91–217px | **数学必然 + 一处真问题** | 透视 vs Mercator 只在中心局部尺度相等；lat60 是 clamp 破了「中心分辨率相等」条件 |
| 路线 1.95:1 | **真产品问题** | WCAG 1.4.11 要 3:1；光晕 1.15:1 等于没有分隔 |
| 专注页 3D 未测 | **验收手段缺失** | 先确认 Web 能否渲染 3D，不能则降级为颜色解析单测 + 真机缺口 |
| 真机 | **不可消除** | 可用静态预算（纹理内存 / `onLoaded` 耗时）把风险量化 |

### 6.1 QA probe（最高优先级，先做）

- 领域：测试工程 / 可观测性。
- **不要从像素反推状态**。用 `dart-define=A7_PROBE` 门控，在 `main.dart` 里通过 `dart:js_interop` 往 `window.__a7` 暴露：
  `{stage, zoom, distance, handoffZoom, dissolve, fade, loadedMs, frameMs}`。
- 截图只负责「看起来对不对」；状态归属、交接时刻、`onLoaded` 毫秒数全部来自 probe。
- 顺带能测：首屏骨架持续多久（目前完全没量过，真机风险就在这里）。

### 6.2 过渡窗口逐帧采样

- 用 CDP screencast 或 16ms 连拍，只在交接窗口开录。
- 指标：窗口内**每帧 ΔE 峰值**、**每帧中心位移 ≤1–2px**、单调收敛不回弹、窗口 ≤300ms。

### 6.3 验收口径修订（写进计划文档）

- 陆色：比参考渲染 / OKLCH 带，不比 hex。
- 残差：只断言中心 ≤5°；±30° 不设阈值。
- 允许 ≤300ms 的叠影窗口（cross-dissolve 期间双海岸线是设计，不是 bug）。
- clamp 生效时记录该纬度下的理论残差上界。

### 6.4 对比度实施方案

- 暗色 casing（如 `#7A3E10`）包橙线，或主线加深到 `#C25712`（只用于 focus）；
- 做 **CVD 模拟**（Machado 矩阵）后判「已走/未走」；补第二编码通道（线宽/虚线/透明度）——目前无线型区分。

### 6.5 lat60 clamp 自适应

- `handoffZoom` 的 clamp 上限随 `cosφ` 伸缩，或显式输出「clamp 生效时的理论残差表」。

### 6.6 专注页 & 真机替代

- 先确认专注页 3D 在 Web 上是否走 maplibre（可截）；不能就颜色解析单测 + 真机登记。
- 纹理预算：`4096×2048×3B ≈ 25MB/张`，day+night(+cloud) 叠加后手机内存要核。

---

## 7. 状态机速查（改代码必读）

```
GlobeStage { globe, flat, paused, failed }
首屏: stage=globe, _fade=1, 2D 不挂载
交接: _returnToFlat → 2D 就绪(_mapReady) → 同步位姿 → _fade 300ms 淡出地球（cross-dissolve）
回落: _handleCameraChanged(zoom ≤ globeEnterZoom) → _enterGlobe
兜底: _returnToFlat 未就绪 → _pendingFlat + 9s _readyFallback 强制交接
失败: _handleGlobeError → 同尺度退化 2D
防抖: _leaveFlatLock 550ms / _enterFlatCooldown 750ms / _wheelExitThreshold 70 / _wheelWindow 320ms
```
- 常量：`kMapPinClusterRadius=68`（2D）/ 3D 用 92、`kMapPin2DMaxVisible=12`、`kMapPin3DMaxVisible=8`、`kMapPinDim2D=0.34`、`kMapPinDim3D=0.26`、`_prewarmLead=0.8`。
- 分档：`dayTextureWidthFor(tier)` = 4096/2048/1024；Web 不参与桌面升档；短边≥700 且长边≥1280 才 high（且仅非 Web 桌面），短边≥500 → medium，否则 low。

---

## 8. 陷阱与注意事项

1. **TEMP 不设 = 失败**：C 盘剩余不足 300MB，任何 flutter 命令前都要 `TEMP/TMP=D:\tmp-flutter`。
2. **不并发 flutter**；构建/测试都在 `focustrail_flutter/` 下走 wrapper。
3. 工作区有大量**用户既有的未提交改动**（home/journal/archive/passport 等），不是本轮的，**不要回滚**；仓储也未提交（用户没要求 commit）。
4. `.temp_*.log`、`build/`、`docs/globe-baseline/a7/web/`（大截图）别提交。
5. **Pin 卡有意偏差**：参考 `max-w-[38px]`，我们 66–104（中文短名放不下 38px），已记录在 a7-report §5 第 4 条。
6. **Web attribution**：`web/index.html` 里 `.maplibregl-ctrl-attrib { display:none }` 必须与自绘 `_AttributionBadge` 同存；否则地图版权信息缺失。
7. 走查脚本连的是**构建产物**，改代码后必须 `flutter build web` 再走查。
8. `flutter gen-l10n` / `i18n pseudo` 改 ARB 后必须重跑（CI 会校验生成物）。
9. golden 以 **Windows** 为基准；只有确认视觉变更是预期才更新基准。

---

## 9. 当前机器状态（交接时快照）

- Web 预览：`http://127.0.0.1:10937/` 返回 200（python http.server，bash_id `c6cf4693`，**runtime 生命周期，重启或会话结束即失效**）。
- `focustrail_flutter/build/web` = 第 5 次构建（含全部修复）。
- `docs/globe-baseline/a7/web/`：`desktop1440x900/`(23 帧)、`tablet1000x700/`(21 帧)，**无 mobile、无 walkthrough.json、无 metrics.json**。
- `docs/globe-baseline/a7/handoff-residuals.json` 是最新一次残差结果。
- 临时日志：`.temp_webbuild{,2..5}.log`、`.temp_a7walk{,2..5}.log`（可直接删）。

---

## 10. 参考

- 交接几何与溶解的参数真源：`lib/features/explore/globe/globe_transition.dart`、`globe_dissolve.dart`
- 状态机：`lib/features/explore/globe/explore_map_shell.dart`
- Pin：`lib/shared/map/map_pin_card.dart`、`map_pin_layout.dart`、`trail_map_markers.dart`
- 样式 token：`lib/shared/map/style_registry.dart`（`StorybookMapPalette` / `TrailPalette.storybook`）
- 参考项目：`D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe (1)`（React 19 + Three.js + MapLibre GL JS）

---

## 11. 执行回执（第二轮，2026-12-25）

| §2 待办 | 状态 | 结果 |
|---|---|---|
| 1 重跑门禁 | ✅ | 最终代码上 `--smoke`（140.4s）与 `--skip-builds`（含 golden）通过；`dart analyze` 0 issue；新增 39 项测试（`globe_transition` 31 / `style_contrast` 8） |
| 2 重跑 Web 走查 + 指标 | ✅ | 三视口齐套（静帧 desktop 11 / tablet 10 / mobile 9，另各有交接窗口 screencast 帧）；`walkthrough.json`（probe 快照 + 应用内逐帧时间线）与 `metrics.json` 生成；`a7-report` §7 定稿；计划文档状态行已更新 |
| 3 加 QA probe | ✅ | `--dart-define=A7_PROBE=true` 门控；`window.__a7` 快照 + `window.__a7Timeline` 逐帧时间线；走查不再用亮度阈值判 3D/2D |
| 4 过渡窗口逐帧 | ⚠️ 环境不可测 | 预览 6–7fps（`frameMs` 133–175ms），300ms cross-dissolve 只跨 1 帧（`fade` 1→0 无中间值）。已改用「fade 单调 + 相机 1–2 帧对齐」作为可负责的判据；逐帧观感留真机/GPU，不假装测过 |
| 5 产品调参 | ✅ | 路线暗墨棕描边 `#7A3E10`（vs 陆地 6.58:1、海面 4.12:1；橙芯 3.37、未走点线 3.50；三种 CVD 全过）+ 交接 zoom 残差预算钳制（lat60 4.00→3.00px；lat≥65 记理论值） |
| §6.6 专注页 | ✅/⚠️ | 确认专注页 = `TrailMap(focus)` + maplibre `fill-extrusion`/`hillshade`（不是 WebView，可截但需进会话）；本轮用颜色解析单测覆盖，像素截图仍缺 |

### 11.1 交接单之外发现并已记录的问题

1. **Web 预览平台视图副作用**：`maplibre_gl_web-0.28.1` 的 `buildView` 忽略 `gestureRecognizers`，藏在 3D 下面的 2D 地图
   仍收到原生滚轮事件，交接后继续惯量缩放 +0.31～0.34 zoom。移动端平台视图走纹理层、触摸只进 Flutter 手势竞技场，
   理论上不受影响（**真机待验**）。已在 `metrics.json`/`web-metrics.md` 单列「交接后漂移」。
2. **无头环境冷启动 >20s 才出现 canvas**：走查脚本加「等 canvas + 重载一次」，否则会把「页面没启动」误判成「没球」。
   上一轮 tablet 只有 21 帧就停在那里的根因之一即此类启动抖动。
3. **拖动过冲**：原脚本固定向下拖 130px 会直接撞到 `±82` 夹取；改成按 probe 实时纬度自适应后，
   惯性仍会把落点推到 65–73°（`07/08` 帧名保留 lat60 语义，报告如实标注实测 lat）。
   因此「lat60 ≤3px」由解析表 + 单测保证，不依赖这次拖动。
4. **1440×900 档 handoff 从 3.000 微调到 2.993**：残差钳制把 3.02px 收到 3.00px，肉眼不可辨；单测与报告已同步。

### 11.2 需要人做的验收（真机 / GPU 浏览器；自动化替代不了）

1. **交接观感（最重要）**：真机进探索页 → 双指放大直到切进 2D，主观确认：无硬切、无双海岸线/双文字、无缩放跳变；
   反向缩回同样看一遍。桌面预览在 6–7fps 下这一段只跨 1 帧，看不出问题≠没问题。
2. **交接帧率**：DevTools Performance 或 Flutter DevTools 录 5s，记交接前后平均帧率（目标：中端机 ≥30fps）。
3. **清晰度与内存**：高 DPR 手机上看地球是否发软（对照 `docs/globe-baseline/a7/web/*/01_globe_initial.png`）；
   用 Xcode Instruments / Android Profiler 看峰值（high 档静态核算 60–90 MiB，未实测）。
4. **专注页 3D**：真机进一次专注会话，看橙线 + 暗描边在亮底图与 3D 建筑上是否清楚，截一张图存 `docs/globe-baseline/a7/`。
5. **（可选）GPU 浏览器逐帧**：`--dart-define=A7_PROBE=true` 构建 → 打开预览 → 控制台看 `__a7.frameMs`；
   只有 ≤20ms 时，逐帧 ΔE/中心位移才有意义（脚本已就绪）。

复跑命令（Windows，注意 TEMP）：

```bash
cd focustrail_flutter
TEMP=D:	mp-flutter TMP=D:	mp-flutter D:lutter-3.47.9inlutter.bat build web --release --no-pub --dart-define=A7_PROBE=true
cd build/web && python -m http.server 0 --bind 127.0.0.1     # 端口看输出
node tools/a7-web-walkthrough.mjs http://127.0.0.1:<port>/   # 三视口，约 10 分钟
python tools/a7-web-metrics.py                               # → a7/web/metrics.json + a7/web-metrics.md
python tools/a7-handoff-metrics.py                           # → a7/handoff-residuals.json
```

> `A7_PROBE` 只用于观测，发布构建不要带；未开启时 probe 全部是空实现。

### 11.3 现在的机器状态

- Web 预览：`node tools/serve_web.mjs focustrail_flutter/build/web 8080` → `http://127.0.0.1:8080/`
  （项目自带静态服务器，正确 MIME；进程随 Box-Agent 退出而失效，重启命令见 §11.2）。
- `focustrail_flutter/build/web` = **干净预览构建**（第 8 次，不带任何 define；`main.dart.js` 里已无 `__a7`）。
  想看 probe 读数时按 §11.2 的命令重新构建 `--dart-define=A7_PROBE=true`；发布构建不要带该 define。
- `docs/globe-baseline/a7/web/`：三视口静帧 + `transition/*.jpg` + `walkthrough.json` + `metrics.json`。
- `docs/globe-baseline/a7/handoff-residuals.json`：含 `cases` 与 `latitudeSweep`（残差钳制后的真实交接 zoom）。
- 临时文件：`.temp_*.log`、`.temp_probe_check.mjs` 已清理，不提交。

### 11.4 本轮最终数据集

- `docs/globe-baseline/a7/web/{desktop1440x900,tablet1000x700,mobile390x844}/`：静帧 11 / 10 / 9 张 + `transition/*.jpg`（交接窗口 screencast）。
- `walkthrough.json`：每张静帧的 probe 快照、滚轮步进、应用内逐帧时间线、错误清单。
- `metrics.json` / `web-metrics.md`：probe 表格、fade 单调与「300ms 内跨 1 帧」判定、2D 色板。
- 应用侧 0 条 console/page 错误；harness 只记了 canvas 启动等待提示。
