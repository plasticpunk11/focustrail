# 专注页 WebView 真 3D 执行计划（v2 · 经审查修订）

> 状态：v2，经代码级审查修订，待确认后执行（确认前不改业务代码）
> 日期：2026-12-07（v1 草案 → v2 修订）
> 关联：`design-demo/focus-terrain-prototype.html`（T0 原型）、`docs/terrain-3d-optimization-design.md`（§0.6 最终决策、§14 已落地步骤）、`focustrail_flutter/lib/shared/map/`
> 背景：手机端 `maplibre_gl` 受限于上游 MapLibre Native 至今未实现 `setTerrain`，无法真地形。经评估**放弃换 Mapbox（换栈 + 按 MAU 计费）**，改采 **方案 B：maplibre_gl 原生主体 + 专注页局部 WebView 内跑开源 MapLibre GL JS（`setTerrain` 真 3D）**。零 key、零订阅。

---

## 0. v2 审查修订摘要（与 v1 冲突处以此为准）

v1 经真实代码 + 官方文档核查后，发现以下**漏判/误判**，v2 逐条修正。编号 P0=会导致「没山体/崩溃」的硬伤，P1=影响「性能优秀/可维护」的重要项。

| 编号 | v1 的问题 | v2 修正 | 依据 |
|---|---|---|---|
| **P0-1** | D3/T0 用 **Mapterhorn** 作主 DEM、「失败回退 AWS」 | **直接用 GoMap 样式内嵌的 AWS terrarium DEM**（全球 z0–z15 处处可用），不再用 Mapterhorn 作主源 | 设计文档 §0.6 已决策放弃 Mapterhorn：用户路线以南美/非洲/亚洲/中国为主，Mapterhorn z13+ 无覆盖，专注页 zoom 12.4–14 会请求 404 → **空洞=没山体**。AWS 全球有数据，才满足「确保有山体」。原型里的 Mapterhorn 只验证了欧洲（幸存者偏差） |
| **P0-2** | T3 条件 `mapRuntimeSupported && !FLUTTER_TEST` | 改为 **`!kIsWeb && mapRuntimeSupported && !FLUTTER_TEST`** | `map_runtime_web.dart` 在 **Flutter Web 也返回 true**；而 `webview_flutter` 官方仅支持 Android/iOS/macOS、**不支持 Web**。用户常用 Chrome 做 Web 预览，不加 `!kIsWeb` 会误走 WebView 崩溃 |
| **P0-3** | §3「轨迹/徒步者/队友/地标**全部搬到 JS**」，且 §7 又说「覆盖层中文用 Flutter」——**自相矛盾、低估工作量** | 明确：这些在当前是 **Flutter Widget 覆盖层 + `toScreenLocationBatch` 投影**（`trail_map.dart:1088-1172 / 1841 / 2185`，含 `PartyAvatar` 头像、脉冲动画）。迁到 WebView 后须在 **JS 里用 DOM Marker 重建**（见 §4.5）；**中文名/昵称用 DOM 文本直接渲染，不受 glyph 字体限制**（消除 §7 的矛盾）。头像用随包素材/内联 SVG，不依赖在线 sprite | 直接读 `trail_map.dart`、`trail_layers.dart` 确认标记渲染方式 |
| **P0-4** | 未提 Android minSdk | **Android `minSdk` 显式提到 24**（`webview_flutter` 4.14.1 要求 Android SDK 24+；项目当前 `minSdk = flutter.minSdkVersion` 可能为 21）。iOS 已是 13.0，满足要求 | pub.dev webview_flutter 4.14.1 平台支持表 |
| **P1-1** | 未提专注页 Flutter 天空带 | 专注页现有 `FocusHorizonBand`（顶部 38% 天空渐变，`trail_map.dart:435-442`）在 WebView 方案下**移除**，天空/地平线交给 GL JS（或保留由 JS 绘制），避免双层错位 | 读 `trail_map.dart` |
| **P1-2** | 版本表述矛盾（D1/§10 写 Dart 3.11.5，T1 写本机 3.47.9） | 统一：`pubspec.yaml` 的 `sdk: ^3.11.5` 是**下限**；**实际运行统一本机 `D:\flutter-3.47.9`（Flutter 3.47.9 / Dart 3.13.7）**，`webview_flutter 4.14.1` 兼容 | 读 `pubspec.yaml` + 环境 |
| **P1-3** | §7 性能只写「用户已接受差一档」 | 新增 §7「性能工程」：**静止/暂停停帧**、分级降级、首屏、PlatformView 合成、controller 生命周期/dispose、真机基准矩阵。把「≥30fps 否则降级」落成具体开关 | 用户核心诉求「性能优秀」 |
| **P1-4** | 手势冲突只一句 | 专注页相机自动跟随、无需手动转图：**WebView 内禁用地图手势交互**，确保 Flutter 外壳（暂停/结束/更多/混音）可点；若需保留「点地图暂停」由 JS→Flutter 上报点击再处理 | 读 `focus_session_view.dart` |
| **P1-5** | `progress` 同时传 `walkedMeters` 与 `pos` | **以 `walkedMeters` 为唯一真相**，JS 端用 `route.coords` 沿轨迹算位置+bearing（与现有 `FocusCamera.positionFor` 一致的里程→位置口径），避免两端坐标口径漂移 | 读 `focus_extras.dart` / `trail_layers.dart` |

> 结论（是否最优解）：在「手机端真 3D + 零订阅 + 只改专注页」的既定约束下（Mapbox 换栈付费已否决、Cesium 太贵、maplibre native 无 terrain），**方案 B 是当前唯一可行的零订阅真 3D 路线，方向正确**。v1 的硬伤集中在「DEM 选错→没山体」「Web 预览崩溃」「标记架构矛盾」「性能没兜底」；v2 已修正。落地时以「**原生伪 3D 永远可回退兜底**」保证「即使 WebView 性能不达标也一定有山体」，从而同时满足「有山体 + 性能优秀」。

---

## 1. 目标与范围

**目标**：仅在**专注页**，让手机端显示**真 3D 山体**（真几何地形、可转视角、有遮挡视差），由 WebView 里的 MapLibre GL JS `setTerrain` 渲染。

**范围（已定）**：
- **只有专注页（focus）** 做真 3D。探索/预览/足迹/回放 **保持现状**（maplibre_gl 原生伪 3D，已按设计文档 §14 强化）。
- 专注页的**地图层**换成 WebView；**专注页外壳与业务状态机完全不动**。

**关键边界（守住）**：
- `TrailMap` 对外 API 不变；专注页 `focus_session_view.dart:241-253` 的 `TrailMap(mode: focus)` 这**一层**替换为新的 `FocusTerrainWebView`，上层 `_TopStatusStrip / _SensoryStrip / _FocusSheet / _PauseMask` 等 Flutter 外壳照常叠加。
- **「有山体」兜底**：任何情况（非移动端 / `FLUTTER_TEST` / Web 预览 / WebView 初始化失败 / WebGL 不可用 / 低端机降级）都**回退到现有 `TrailMap(mode: focus)` 原生伪 3D**（已有 hillshade + color-relief 山体阴影，保证「有山体」不落空）。

**不包含**：其它页真 3D、后端、路线数据变更、非专注 UI、离线瓦片。

---

## 2. 现状（基于真实代码核查）

### 2.1 专注页结构（`lib/features/focus_session/ui/focus_session_view.dart`）
- 全屏 `Stack`（第 237 行起）：
  - **第 0 层地图**：`Positioned.fill(child: TrailMap(mode: TrailMapMode.focus, …))`（241–253）。入参：`theme / route / landmarks / walkedMeters / animationQuality / cameraFollowPaused / teammates`。
  - 其上叠加：`_PauseMask`（254）、`SafeArea → Column`（`_TopStatusStrip` / `_SensoryStrip` / `_FocusSheet`，255–307）、`_MixerPopover`、通知横幅、结算对话框等。
- **外壳全部是屏幕固定 UI，不依赖地图投影** → 迁移 = 只换地图层，状态机零改。✔
- 已有业务数据可直接喂地图：`route.coordinates`、`currentWalkedMeters`、`position`、`progressPct`、`partyTeammates`、`state.isPaused`、`state.speedMultiplier`。

### 2.2 现有专注地图（`trail_map.dart` + `focus_extras.dart`）
- `_isFocus`（`:202`）；focus 相机分支（`:513-519`、`:901-937`）：`FocusCamera.positionFor`（tilt 固定 50°、bearing=前进方向、zoom 12.4–14）；跟随由 `_scheduleFollow()` **60ms 定时 + `easeCamera` 260ms**（≈16Hz 连续补间，60× 不排队）。
- 图层：`trail_map.dart:769-780` 在 `_isFocus` 时调 `installFocusExtras`；`focus_extras.dart` 装 `focus-dem`（**AWS terrarium 256 / maxzoom15**）+ `focus-color-relief` + `focus-hillshade`（**multidirectional**，exag 0.55 light/0.60 dark）+ `setLight`；并**隐藏内嵌 `hillshade-gomap`** 防双层发脏。即当前**伪 3D**。
- **标记（关键）**：徒步者 / 队友 / 地标**不是地图原生图层**，而是 `trail_layers.dart` 生成 `TrailMarkerSpec` → `toScreenLocationBatch` 投影（`trail_map.dart:1168-1172`）→ `_buildMarker` 用 **Flutter Widget** 绘制（`_HikerMarker` `_TeammateMarker` `_LabelBadge`，`:1324-1420`、`:1841`、`:2185`）。队友用 `PartyAvatar`。**迁移后需在 JS 重建**（§4.5）。
- 天空带：`_isFocus` 时叠 `FocusHorizonBand`（`:435-442`）——WebView 方案需移除/交给 JS。

### 2.3 GoMap 样式（`assets/mapstyles/gomap_light.json` / `gomap_dark.json`）
- 标准 MapLibre style v8，**无 sky/light/projection 等专有扩展** → **GL JS 可直接加载**（D6 成立）。
- 内嵌 `dem` source（**AWS terrarium，tileSize 256，encoding terrarium，maxzoom 15**）+ `hillshade-gomap` 图层（`maxzoom 20`）。`sprite/glyphs/tiles` 均为 OpenFreeMap 在线 URL。
- → **WebView 直接复用该样式即可天然带 DEM + 山体阴影，再 `setTerrain` 即真 3D**；不需要 v1 原型里的 Mapterhorn / liberty。

### 2.4 T0 原型（`design-demo/focus-terrain-prototype.html`）
- 已跑通：`maplibre-gl@4.7.1` + OpenFreeMap liberty + **Mapterhorn 512 DEM** + hillshade + `setTerrain(exaggeration 1.2)` + 轨迹/徒步者/相机跟随 + 外壳模拟；截图 `tools/.cache/shots/focus-terrain.png` 观感通过。
- ⚠️ 原型用 Mapterhorn 只在欧洲验证——**正式实现改回 GoMap/AWS（§0 P0-1）**，视觉改由 GoMap 样式承载，观感以「真 3D 几何 + GoMap 配色」为准。

### 2.5 运行时探测（`map_runtime.dart` 条件导出）
- `map_runtime_io.dart`：`FLUTTER_TEST=='true'`→false；否则 `Platform.isAndroid || Platform.isIOS`。
- `map_runtime_web.dart`：**Web 恒 true**（⬅ 必须用 `!kIsWeb` 排除，P0-2）。

---

## 3. 架构（方案 B）

```
┌─────────────── FocusSessionView (Flutter, 现状不动) ───────────────┐
│  Stack                                                              │
│  ├─ [第0层] FocusTerrainWebView  ← 新：WebView 承载 GL JS 真3D地图   │
│  │            ├ GoMap 样式（含 AWS DEM + hillshade）+ setTerrain     │
│  │            ├ 已走/未走轨迹（line layer）                          │
│  │            ├ 起点终点/徒步者/队友/地标（DOM Marker，见 §4.5）     │
│  │            └ 相机跟随（tilt/bearing/暂停冻结，JS 内帧级）          │
│  ├─ _PauseMask / _TopStatusStrip / _SensoryStrip / _FocusSheet …     │
│  │   （Flutter 外壳照旧叠加，不依赖地图投影）                        │
│  └─ [兜底] 若 WebView 不可用/失败：TrailMap(mode: focus) 原生伪 3D    │
└────────────────────────────────────────────────────────────────────┘
        ▲ Flutter→JS：route 坐标 / walkedMeters(1Hz) / 队友 / paused / 画质
        ▼ JS→Flutter：ready / error / tap / (调试 stats)
```

**分工原则**：地图、轨迹、徒步者、队友、地标、相机跟随**全部在 WebView 的 GL JS 内完成**；Flutter 只做两件事——① 保留专注页外壳 UI；② 通过 JS channel 把**低频（1Hz）**的里程/暂停/队友/画质传给 WebView。
**为什么**：专注页逐秒跟随，若让 Flutter 覆盖层叠在 WebView 上再同步相机，必然抖动/漂移；Web 端本就没有现成业务图层可复用，JS 侧新建是必然。跨桥只传 1Hz，**帧级平滑与插值都在 JS 内做**，桥接压力最小。

---

## 4. 关键设计决策

| 编号 | 决策 | 说明 |
|---|---|---|
| D1 | 承载用 **`webview_flutter`（官方 4.14.1）** | iOS 底层 WKWebView（Apple 2.5.6 合规）、Android 底层系统 WebView；Android SDK 24+ / iOS 13+。 |
| D2 | GL JS **本地化打包** | `maplibre-gl@4.7.1` 的 js/css 下到 `assets/webview/`，`loadFlutterAsset` 加载；**样式用内联 JSON 对象**（避免 file:// 下 fetch 的 CORS 问题），**不依赖 CDN**（页面本体离线可开；瓦片/DEM/字体仍在线）。 |
| D3 | DEM **用 GoMap 内嵌的 AWS terrarium**（全球 z0–z15），**不用 Mapterhorn** | 复用 `gomap_*.json` 自带 `dem` source；`setTerrain({source:'dem'})`。确保全球路线（含南美/非洲/亚洲/中国）都有地形，不空洞。 |
| D4 | **双向 JS channel** | Flutter→JS 走 `runJavaScript`；JS→Flutter 走 `JavaScriptChannel('FocusMap')`。协议见 §5。 |
| D5 | 相机跟随**在 JS 侧** | tilt≈50、bearing=前进方向、暂停冻结：JS 帧级控制；Flutter 只传 `walkedMeters`（真相）+ `paused`。 |
| D6 | 配色 **直接用 GoMap 浅/深** | `gomap_light/dark.json` 是标准 style，GL JS 加载 + 主题切换即可（深/浅随 `settings.theme`）。 |
| D7 | **回退**：`!kIsWeb && mapRuntimeSupported && !FLUTTER_TEST` 之外、或 WebView 初始化/首帧失败 → `TrailMap(mode:focus)` 原生伪 3D | 保证测试、Web 预览、低端机、失败场景不崩且「有山体」。 |
| D8 | **禁用 WebView 地图手势** | 专注页无需手动转图；外壳按钮优先可点。需要「点图暂停」则由 JS 上报 `tap` 给 Flutter 处理。 |

### 4.5 标记在 JS 的重建方案（P0-3）
- **徒步者**：DOM Marker + CSS 脉冲环（对应 `_HikerMarker`），位置随 `walkedMeters` 插值，固定屏幕视觉焦点。
- **队友**：DOM Marker + 头像（`PartyAvatar` 的 avatarId → 随包 SVG/PNG 素材内联）；自己黑底置顶；昵称用 DOM 文本（中文不受 glyph 限制）。
- **地标**：DOM Marker + 徽标形状（峰▲/水≈/垭口◆/村●）+ 中文名 + 海拔，DOM 文本渲染。
- **起点/终点**：DOM 圆环（实心/空心）。
- **轨迹**：GL JS `line` 图层（未走虚线 + 已走实线），复用 `trail_layers.dart` 的 GeoJSON 生成逻辑（可移植到 JS 或在 Flutter 端算好传入）。
- 说明：DOM Marker 数量小（专注页单条路线，地标/队友个位数），性能无压力；中文/头像都不依赖 online glyph/sprite。

---

## 5. 通信协议设计（JS channel）

**Flutter → JS**（`window.__focus.apply(msg)`，JSON）：
| type | 字段 | 频率 | 说明 |
|---|---|---|---|
| `init` | `style`(内联 style 对象或 gomap_light/dark 标识), `pitch`, `zoom`, `quality` | 一次 | 初始化底图/DEM/地形 |
| `route` | `coords:[[lng,lat]…]`, `totalMeters`, `milestones:[{lng,lat,name,ele}]`, `landmarks:[…]` | 进页/换路线 | 画全程轨迹/地标 |
| `progress` | `walkedMeters`, `paused`（**pos/bearing 由 JS 依 coords 自算**） | **1Hz** | 已走/未走切分、徒步者、跟随、暂停冻结 |
| `teammates` | `members:[{id,name,avatarId,lng,lat,status,isSelf}]` | 变化时 | 队友头像点 |
| `quality` | `low`(bool) | 变化时 | 低画质关 terrain/hillshade |

**JS → Flutter**（`FocusMap.postMessage(JSON)`）：
| type | 说明 |
|---|---|
| `ready` | 地图与首帧就绪（Flutter 收后淡出加载占位） |
| `error` | 初始化/DEM/WebGL 失败（触发回退原生专注地图） |
| `tap` | 用户点地图（可选：用于暂停/继续，替代 v1 「点图暂停」） |
| `stats` | 调试用：fps / 瓦片错误计数（仅 debug） |

> 关键：**跨桥 1Hz**，帧级平滑插值、相机 ease、沿轨迹的徒步者位置都在 JS 内做。`walkedMeters` 是唯一真相。

---

## 6. 分阶段执行计划（T0 已完成，T1→T8）

### T0 原型验证 ✅ 已完成
- `design-demo/focus-terrain-prototype.html` 跑通真 3D + 轨迹 + 跟随 + 外壳模拟；截图观感通过。（正式实现 DEM/配色改为 GoMap/AWS，见 P0-1。）

### T1 依赖与工程配置
- `pubspec.yaml`：加 `webview_flutter: ^4.14.1`。
- `android/app/build.gradle.kts`：`minSdk` 显式 `= 24`（P0-4；与 maplibre_gl 不冲突）。
- 下载 `maplibre-gl@4.7.1` dist（js/css）→ `assets/webview/`；`pubspec assets` 增加 `assets/webview/`。
- Android：`INTERNET` 权限（已有则确认）、WebView 硬件加速（默认开）。iOS：WKWebView 无需额外。
- 验收：空 WebView 能加载本地 HTML 并回传 `ready`。

### T2 新建 `FocusTerrainWebView` 组件
- `lib/shared/map/focus_terrain_webview.dart`：`WebViewController` + `loadFlutterAsset('assets/webview/focus_map.html')` + `JavaScriptChannel('FocusMap')`；入参 = `route / walkedMeters / teammates / paused / theme / quality`。
- 入参 diff 后按 §5 协议 post；维护 `ready/error` 状态；`dispose()` 释放 controller。
- 验收：`FLUTTER_TEST` 下不起真 WebView（走回退/桩），单测可控。

### T3 专注页接线（最小改动）
- `focus_session_view.dart:241-253`：`TrailMap(mode: focus)` → 条件渲染 `FocusTerrainWebView`；外壳（254 起）一行不动；**同时去掉该层的 `FocusHorizonBand` 依赖**（改由 WebView/JS 处理天空）。
- 条件：**`!kIsWeb && mapRuntimeSupported && !FLUTTER_TEST`** 用 WebView，否则回退 `TrailMap(mode: focus)`（P0-2）。
- 验收：专注页进页/出页、暂停/结束/切前后台不崩，外壳叠加正确；Web 预览仍走原生。

### T4 WebView 内 GL JS 地图与图层（核心）
- 把 T0 原型改造为 `assets/webview/focus_map.html`（本地化）：
  - 底图样式：**内联 GoMap 样式对象（浅/深）**、`dem`（AWS）、`hillshade`、`setTerrain({source:'dem', exaggeration≈1.1–1.2})`（P0-1/D3）；
  - 已走/未走轨迹（line）、起点/终点、徒步者、队友、地标（§4.5 DOM Marker）；
  - 相机跟随（tilt≈50、bearing 前进方向、`paused` 冻结）、帧级 ease；**禁用地图手势**（D8）。
- 接收 §5 `route/progress/teammates/quality` 并驱动。
- 验收：Chrome 直接打开本地化 html（内联样式避免 CORS）观感与 T0 一致，且山体在**非欧洲**路线（如南美/亚洲）也有地形。

### T5 数据/通信打通
- Flutter 侧把 `currentWalkedMeters/teammates/paused` 以 1Hz 推给 WebView；处理 `ready/error/tap`。
- 验收：真机进度推进、轨迹分段、徒步者跟随、暂停冻结与外壳状态一致。

### T6 配色迁移到 GoMap
- 直接用 `gomap_light/dark.json`（已标准 style）；深浅随主题切换；校验 glyph/sprite 在线可用（中文标签在底图由 OFM glyph 渲染，覆盖层中文由 DOM）。
- 验收：深浅主题切换正确、观感贴 App（黑白灰/清透青绿）。

### T7 性能与体验打磨（见 §7）
- 首屏占位/淡入；低端机自动降级；手势禁区；切前后台/锁屏/返回；controller dispose。

### T8 真机验收 + 清理
- Android/iOS 真机：专注页真 3D、跟随、暂停、队友、结算；帧率/发热、包体积增量、离线页面本体可开。
- 保留回退路径；更新 `lib/shared/map/README.md` 与本文档。

---

## 7. 性能工程（用户核心诉求：性能优秀）

| 维度 | 措施 |
|---|---|
| 首屏 | 本地 assets 预热；加载占位 → `ready` 后淡入；GL JS 单文件 dist；样式内联（省一次 fetch） |
| 帧率 | 基准：中端机 ≥30fps、高端 60fps；`stats` 回传 fps；低于阈值自动降级（关 terrain/hillshade → hillshade-only → 回退原生伪 3D） |
| **省电/发热** | **静止或 `paused` 时停帧**（不持续 RAF；仅用 `map.triggerRepaint()` 按需重绘）；`speedMultiplier=1×` 且位移小步时降重绘频率；专注页是长时间常驻渲染，此项最关键 |
| PlatformView | Android 默认 **Texture Layer Hybrid Composition**（较省）；内存/发热异常时可评估切换 `displayWithHybridComposition` |
| 画质分级 | `quality.low`→关 `setTerrain`（退 hillshade 伪 3D，仍「有山体」）；跟随 `settings.animationQuality` |
| 生命周期 | 进后台/锁屏暂停 RAF + 停瓦片请求；出页 `controller.dispose()`；避免泄漏 |
| 包体积 | `maplibre-gl` dist ≈1MB（压缩后更小）；计入增量评估 |
| 回退 | 任何不达标→原生伪 3D（性能优秀 + 有山体） |

**风险登记**
| 风险 | 缓解 |
|---|---|
| 低端 Android WebGL 弱/发热 | 分级降级 + 停帧 + 回退原生伪 3D |
| 首屏比原生慢 | 本地 assets + 占位淡入 + 预热 |
| WebGL 被关 | 启动探测，失败回退 |
| CJK 标签 | 底图用 OFM glyph；覆盖层中文用 DOM 文本 |
| 手势与外壳冲突 | WebView 禁交互（D8），点图经 `tap` 上报 |
| 数据同步抖动 | 严格 1Hz + JS 内沿轨迹插值（以 walkedMeters 为准） |

---

## 8. 测试策略
- **天然隔离**：`FLUTTER_TEST=true` / Web / 非移动端 → 走回退（原生专注地图/离线示意图），**现有专注页流程测试不受 WebView 影响**（`focus_flow_test.dart` 等）。
- 新增：`FocusTerrainWebView` 的桩/回退单测；真机 `integration_test` 覆盖进页→跟随→暂停→结束。
- 真机人工验收清单：真 3D 观感、跟随跟手、暂停冻结、队友、主题切换、前后台、帧率/发热。

---

## 9. 验收标准
- Android/iOS 真机：专注页可见**真 3D 山体**（含全球各地路线，非仅欧洲），可随行进转视角、有遮挡视差；跟随跟手、暂停冻结正确；外壳与现状一致。
- **任何环境失败都回退原生伪 3D，确保「一定有山体」不落空**。
- 其它页（探索/预览/足迹/回放）**不受影响**，仍走 maplibre_gl。
- `flutter analyze` 0 issue；专注页及相关测试全绿；Web 预览正常（走原生，不崩）。
- 包体积增量可接受；中端机 ≥30fps 或正确降级；长时间停留不异常发热（停帧生效）。

---

## 10. 依赖与待确认
1. **webview_flutter**：锁 `4.14.1`（官方）；Android minSdk→24、iOS 13（已满足）。
2. **GL JS 本地化来源**：`maplibre-gl@4.7.1`（与 T0 一致）dist 下 assets；样式内联。
3. **GoMap 样式 GL JS 兼容**：已确认标准 style、无专有扩展；直接复用（T6 只需主题切换）。
4. **真机**：本机无 Android 设备，T5/T7/T8 真机验证需项目方配合；本机可完成 T1–T4 并在 Chrome 验证 HTML 观感（桌面 WebGL，非手机 WebView 性能）。
---

## 11. 实施进度（2026-12-07，本机已完成 T1–T4）

- ✅ **T1**：`webview_flutter 4.14.1` 入依赖（pub get 成功）；Android `minSdk → 24`；main `AndroidManifest.xml` 补 `INTERNET` 权限；`maplibre-gl@4.7.1` dist（js 803KB + css 65KB）本地化到 `assets/webview/`；`pubspec assets` 注册 `assets/webview/`。
- ✅ **T2**：`lib/shared/map/focus_terrain_webview.dart` 改为**条件导出**——`focus_terrain_webview_io.dart`（webview_flutter 真实现，仅 Android/iOS）、`focus_terrain_webview_stub.dart`（Web/非 io 桩，不引入 webview_flutter，**不破坏 Flutter Web 预览**）。
- ✅ **T3**：`focus_session_view.dart` 接线，条件 `!kIsWeb && mapRuntimeSupported && !FLUTTER_TEST`；`onUnavailable` / 初始化失败自动回退 `TrailMap(mode: focus)` 原生伪 3D；`onTap` 点图暂停。外壳与状态机零改。
- ✅ **T4**：`assets/webview/focus_map.html`——内联 GoMap 样式 + AWS DEM + `setTerrain` + 轨迹/徒步者/队友/地标（DOM，中文正常）+ 相机跟随 + 暂停停帧 + 1Hz 协议。用 ego-browser（真实 Chromium）截图确认**真 3D 山体脊谷清晰、terrain 生效**（`design-demo/focus_map_ego.png`）。
- ✅ **验证**：`flutter analyze` **0 issue**；地图相关测试（`focus_extras_test` / `map_registry_test` / `map_styles_test`）**26 项全绿**。`focus_flow_test` 3 项超时为**既有基线红灯**（`_pumpUntil` 等待已废弃文案「把专注时长换算成里程」，现仅存于 `lib/dev/theme_preview_page.dart`；行号 205/308/446 与本改动无关）。
- ⏳ **T5–T8 待真机**：本机无 Android 设备，跨桥 1Hz 跟随/暂停冻结/队友/主题切换/帧率发热/首屏需真机验收；Web 预览（走原生）未受影响。