# 全 App 2D Storybook 地图换肤与 3D↔2D 无缝交接执行计划

| 项 | 值 |
|---|---|
| 状态 | **Phase 0–4 已执行（2026-12-25，除真机）**：43 层样式直移植 + parity ✅、registry/token/主题链路 ✅、交接公式/溶解/分档/首屏 3D/防抖/失败回退 ✅、Pin 卡（2D+3D+聚类+短名）✅、QA probe（`A7_PROBE`）+ Web 三视口走查 + 交接读数 ✅、中心残差预算钳制（lat≤60 ≤3px）✅、路线对比度（≥3:1 + CVD）✅、`--smoke`/`--skip-builds` ✅。**未做**：真机、≥30fps 下的过渡逐帧观感、参考工程样张逐像素比对——缺口与实测见 `docs/globe-baseline/a7-report.md` §7（口径修订见本文 §1.2.1） |
| 参考源 | `D:\BaiduNetdiskDownload\星图地球-·-minimalist-3d-globe (1)`（React 19 + Three.js 0.188 + MapLibre GL JS） |
| 目标 | `focustrail_flutter`：探索页 3D 地球、全部 `TrailMap` 2D 地图、地图 Pin 卡 |
| 技术路线 | 方案 A：Flutter 原生 shader 地球 + `maplibre_gl`，不引入球面瓦片流送 |
| 关联文档 | `docs/explore-cinematic-globe-migration-plan.md`、`docs/explore-globe-route-a-fidelity-plan.md`、`docs/focus-session-map-visual-redesign.md`、`docs/globe-baseline/a5-report.md`、`a6-report.md` |
| 复核依据 | 逐项核对参考 `mapPalette.ts` / `GlobeViewport.tsx` / `Map2DViewport.tsx` / `DestinationPinCard.tsx` / `App.tsx` 与当前 `explore_map_shell.dart`、`globe_scene.dart`、`globe_renderer.dart`、`globe_transition.dart`、`trail_map.dart`、`style_registry.dart`、`tools/bake_gomap_styles.js`、`assets/mapstyles/gomap_light.json` |

## 0. 已确认决策（不变）

| # | 决策 | 落地含义 |
|---|---|---|
| 1 | **整个软件的地图都切换成参考项目的 2D 地图样式** | 所有 `TrailMap` 使用点（探索页、路线详情预览卡、专注页、存档回放页、离线回退）统一使用同一套 Storybook 底图与地图调色板 |
| 2 | **2D 地图始终保持亮色** | 不提供深色 2D 底图；App 深色主题下地图仍是亮色 Storybook，地图内浮层使用亮色地图表面 token，地图外页面 chrome 仍跟随 App 主题 |
| 3 | **首屏进入先看 3D 地球** | 进入探索页默认呈现全球态 3D 地球；`focusTarget`/`focusBounds` 等定向请求直接进 2D |
| 4 | **方案 A** | 在地球贴图仍清晰的尺度处交接（不追参考项目 85% 的深度交接），不增加球面瓦片/矢量瓦片流送 |
| 5 | **先移植视觉样式，Pin 卡也要移植，其余不移植** | 做：Storybook 2D 样式 + `DestinationPinCard` 同款极坐标照片卡。不做：参考项目的 `RoutePreviewCard`、悬浮语义 tooltip、目的地相机偏移、相机预设、控制 Dock、智能标签模式 |
| 6 | **暂时不增加 2D/3D 手动按钮** | 不新增显式切换按钮与 `M` 键；交接仍由缩放驱动，保留现有「回到全球」与搜索/筛选飞往逻辑 |

### 0.1 口径说明

- 本文的“**首屏**”指**进入探索页的首帧**。App 启动路由仍落 `Home`（`lib/app/router.dart` `initialLocation: AppTab.home.path`），不改导航。
- “**全 App 地图**”以 `TrailMap` 的实际使用点为准：
  - `lib/features/explore/globe/explore_map_shell.dart`（`TrailMapMode.explore`）
  - `lib/features/explore/ui/explore_view.dart`（特性开关关闭时的回退分支，`TrailMapMode.explore`）
  - `lib/features/explore/ui/widgets/route_detail_map_card.dart`（`TrailMapMode.preview`）
  - `lib/features/focus_session/ui/widgets/focus_session_scene.dart`（`TrailMapMode.focus`）
  - `lib/features/archive/ui/trek_report_view.dart`（`TrailMapMode.replay`）
  - `lib/shared/map/trail_map_offline.dart`（测试/桌面预览离线回退）
  - `TrailMapMode.footprint` 当前无产品调用点，但样式经同一 `MapStyleRegistry` 解析，自动覆盖；新增调用点不得绕过 registry。
- **不在本次范围**：参考项目的 `RoutePreviewCard`、`ControlDock`、`tuning` 面板、`realtimeSun`、5 个相机预设、智能标签 `smart/always/off`、点击目的地自动右偏相机、球面瓦片流送、MapLibre 透明化叠加、深色 2D 地图、2D/3D 按钮。
- **“贴图档位”以运行时实际渲染器为准**，不是设备预设值。当前探索页实际传入的是 `_prefetched`（`explore_map_shell.dart:191,363`，固定 `low` 1K），必须先修正分档与预热链路（§4.2 / §4.3），否则下文的档位交接距离全部不成立。

### 0.2 复核修订摘要（相对初稿）

| # | 类型 | 初稿判断 | 核对事实 / 修订 |
|---|---|---|---|
| 1 | 误判 | 在 `gomap_*.json` 上“只重烘焙样式参数”即可对齐参考 | `gomap_*` 由 `soft_light.json` 烘焙（91 层，含 sprite POI、AWS DEM hillshade、GoMap 色板）；参考 `buildStorybookMapStyle` 是 43 层的独立样式（NE2 底纹 + 生物群系 + 公园/用地/机场 + 海岸晕 + 建筑 + 12 道路层/铁路 + 3 边界 + 7 标注，无 POI sprite、无 DEM hillshade）。**改为直接移植参考 style spec**，见 §4.1 |
| 2 | 误判 | 3D 球体视觉已按 A0–A6 落地、保留即可 | 探索页把 `GlobeRenderer.load(tier: low)` 的 `_prefetched` 传给 `GlobeScene`，**生产路径实际渲染 1K 地球**，与 A6 的 high/medium 基线不符；`detectTier` 又把 Web 一律当桌面（移动 Web 会走高配 105 MiB）。见 §2.2 / §4.2 / §4.3 |
| 3 | 误判 | `handoffDistance` 只按贴图 1:1 清晰度取（medium 3.9–4.3、low 5.0+） | 清晰度距离可能**大于首屏整球适配距离**（1440×900 的 `_fitDistance` 为 3.21、平板 1024×768 也为 3.21；medium 1:1 在 h=900 需 d=4.41），会导致首屏或横屏一启动就被判为“已越过交接阈值”直接落 2D；且未计 DPR 对物理像素清晰度的影响。见 §4.2 的 `clamp(clarity, fit+0.35, fit+0.85)` 约束与分档表 |
| 4 | 误判 | 首屏初始相机用 `_fitDistance`（桌面 3.21） | 参考 `cameraDistance=3.68`、A6 基线也是 3.68；用 3.21 会缩窄 3D 可缩放区间并偏离既有基线。改为 `max(3.68, fitDistance)`（窄屏才被 fit 拉远），见 §4.2 / §4.3 |
| 5 | 漏判 | 交接公式直接替换即可 | `GlobeTransitionModel` 在 `build` 时用 `_globe.camera.lat` 构造（`explore_map_shell.dart:309-311`），但 shell 不监听 `_globe`，拖动后 lat 是旧值（lat 60 时 zoom 偏差约 0.85）；且地球 lat 夹 ±85（`globe_controller.dart:182,198,223`）、Mercator 夹 ±82，极点附近会跳。见 §4.2 |
| 6 | 漏判 | 预演带只溶解空间装饰与背景色 | 参考还随时间平滑溶解**晨昏线/夜面/城市灯**（`termFade`、`nightFade`）、国界、标签与 bloom；否则「夜间模式地球 → 永远亮色的 2D」是硬切。`GlobeScene` 已具备 `uTerminatorEnabled` / `uNightWeight` 等 uniform，需接入。见 §4.2 |
| 7 | 漏判 | 溶解按 zoom 进度直接计算 | 参考用 `colorK/layerK = 1-exp(-k·dt)` 做**时间平滑**，并在 2D 期暂停渲染；退出 2D 时空间层从 0 渐显，不会瞬现。初稿会把退出阈值（`handoff-0.35`）直接映射到“空间完整”导致星空瞬间弹出。见 §4.2 |
| 8 | 漏判 | 只写“反向缩放可打断” | 手势在阈值处切换 `mapGesturesEnabled` 会中断进行中的双指缩放（新建 recognizer 收不到已按下指针）；2D 的旋转/倾斜未禁用，回 3D 会丢 bearing/pitch（参考 `maxPitch:0, dragRotate:false`）。见 §4.2 |
| 9 | 漏判 | 自动旋转未提及 | `_autoRotate` 只在 `initState`/`didChangeDependencies` 设置（`explore_map_shell.dart:139-141`），滚轮缩放与选中 Pin 时不停，交接中心会漂移。参考在有选中/飞行/用户交互时自动旋转为 false。见 §4.2 / §4.4 |
| 10 | 漏判 | `variant` 稳定后切主题不重建即可 | `TrailMap.didUpdateWidget` 在 `theme` 变化时调用 `_resetMapRuntime()`（`trail_map.dart:304-307,414`）清空 controller 与 `_styleLoaded`；若 key 不变，`onMapCreated` 不再触发，9 秒后判样式失败。必须改重置条件。见 §4.1 |
| 11 | 漏判 | Pin 卡 z≥5（2D）/ 距离阈值（3D） | 在交接点（z≈3）3D Pin 会消失、2D Pin 要到 z=5 才出现，中间有可见空档；且 36 条路线在多洛米蒂/犹他/日本/中国成簇，无碰撞/聚合；路由名 8–12 字放不进参考 38px 短名位；`selectRoute` 必带 zoom 9 飞行（`explore_controller.dart:171-186`），3D 点 Pin 会立刻飞走，看不到“3D 选中态”；3D 也没有气泡锚点。见 §4.4 |
| 12 | 漏判 | 标签与气泡的交接 | 3D 有洲/洋标签、2D 有国家/城市/道路/山峰标注，交叉淡入会双影；`RouteBubble` 锚点只在 2D 产生。需要在同一时刻、同一位置交接。见 §4.2 / §4.4 |
| 13 | 漏判 | “加载失败退化 2D” | `GlobeScene` 失败时会直接绘制 `Text('globe shader load failed: ...')`（`globe_scene.dart:430-431`），而 shell 的 `onError` 只置 `_globeReady=false`、不退出 globe 阶段；2D 样式未就绪时交接还会落到旧相机/空白。需定义就绪门槛、超时与失败分类。见 §4.2 / §4.3 |
| 14 | 漏判 | `MapStyleSpec.isDarkSurface` 恒为 false | 这会让 `MAP_STYLE_FAMILY=gomap` 回退在深色主题下得到深色底图 + 亮色轨迹 token，可读性反转。应保留 `isDarkSurface = variant 以 _dark 结尾`，仅让 Storybook variant 返回 false。见 §4.1 |
| 15 | 漏判 | “地图内浮层都用亮色表面 token” | 3D 地球内部浮层（昼夜切换、回到全球）位于深空上，应沿用深色 token；仅 2D 亮色地图上（气泡、控件、聚合、Pin）与跨交接保持的 Pin/气泡用亮色 token。见 §4.1 |
| 16 | 漏判 | 验收“3 个纬度 ≤3 px” | 3D 透视球面 vs 2D Mercator 只在中心匹配：d=2.7、h=900、lat26 时，经度偏 20° 的残差约 23px（约 11%），偏 30° 约 53px。3px 只能作为**中心区**判据；外围要在过渡中用径向遮罩/时序避免双影，并单独验收。见 §1.2 / §4.2 |
| 17 | 漏判 | 测试与性能 | golden 无平台视图，无法验证 MapLibre 样式/交接外观；缺少冷启动、交接帧时间、内存预算与高 DPR 真机缺口。见 §7 / §8 |
| 18 | 漏判 | 无障碍与 i18n | 预演溶解依赖 ticker，`disableAnimations` 下 ticker 关闭需直接映射；Pin 卡新增文案/语义需四语 ARB 与 pseudo/gen-l10n。见 §4.2 / §4.4 / §7 |

---

## 1. 目标与总体验收

### 1.1 用户可感知目标

1. 打开探索页先看到全球态 3D 地球（不会先闪一张 2D 地图），且冷启动球体清晰度不低于 A6 基线（按实际 DPR/档位判定）。
2. 从地球放大到 2D、从 2D 缩小回地球时，**颜色、比例、中心位置连续**，没有硬切、没有明显跳变、没有深色/亮色闪烁、没有星空突然弹出或双层海岸线。
3. 所有页面的 2D 地图变成参考项目的暖色 Storybook 风格：羊皮纸陆地基底、青蓝海面、NE2 浮雕底纹、暖色路网、白色国界、亮色标签；**图层结构与配色以参考 `buildStorybookMapStyle` 为唯一真源**。
4. 深色 App 主题下，2D 地图仍是亮色，地图内元素按亮色表面配色，保证可读；深色下的页面 chrome 保持可读且不刺眼。
5. 探索页地图与地球上出现参考项目同款 **Polaroid 照片 Pin 卡**，可点击选中路线；交接瞬间 Pin 集合、位置、选中态不跳变、不闪断。

### 1.2 量化验收口径

| 项 | 验收标准 |
|---|---|
| 2D 样式 | 与参考 `buildStorybookMapStyle` 做**结构 + 像素**双重比对：43 个图层 id/顺序/类型/source-layer 一致（允许本地字体/CJK 适配的差异必须列出）；1440×900 与 390×844、z=2/5/8/12 样张并排比对，底色 `#eee4cd`、海 `#69c2e0`、海岸晕 `#e3f5f7`、路线 `#f28b30` 的样张均值偏差 ≤ 约定阈值（建议每通道 ≤ 6/255，区域均值）；NE2 与 OpenFreeMap 瓦片已核验同源（见 §4.1） |
| 中心比例匹配 | 交接瞬间，相机中心附近取 ±5° 范围内 3 个经纬度点，2D 与 3D 屏幕投影偏移 ≤ 3 px（1440×900、390×844、1000×700 各测；lat=26 与拖动后 lat=60 各测一次） |
| 外围投影残差 | 记录 d=handoff 时 ±10°/±20°/±30° 经度偏移的 3D vs 2D 像素差；d=2.7、h=900、lat26 基线约 8 / 23 / 53 px。过渡过程在 opacity≈0.5 的帧上，**中心 ±20° 内不得出现可辨认的双海岸线/双文字**；外围采用径向遮罩（中心先、外圈后）或更短淡出验证，不要求全屏 ≤3 px |
| 交接观感 | 缩放序列（全球 → z 2 → z 2.5 → z 3 → z 5）中：无硬切、无整屏闪烁、无星空瞬现、无尺度跳变；**同一次滚轮/双指手势跨阈值不松手可连续缩放**；反向缩放可立刻打断且不反复抖动（回滞 0.35 zoom，退出阈值 `handoff - 0.35`） |
| 交接时刻连续性 | 交接前后同一帧的：中心经纬度一致、2D zoom 中心匹配误差 ≤3px、Pin 卡集合/位置（≤3px）/选中态一致、无 3D 标签与 2D 标签同屏双影、气泡锚点不跳、背景色（海色）连续；三种昼夜模式（day/fusion/night）均需通过 |
| 首屏 | 冷启动进入探索页首帧为 3D 场景（深空底占位 → 地球显现），不出现 2D 闪屏、不出现调试错误文字；Web/桌面高配在 2.5 s 内完成首帧地球，移动端按档位记录实际耗时；地球加载失败/超时退化为同尺度 2D（若 2D 也未就绪则退离线示意，不空白） |
| 亮色不漂移 | App 浅色/深色主题下，`TrailMap` 全部使用亮色 Storybook；切换 App 主题**不重建底图、不丢相机**；地图内浮层（气泡、Pin 卡、聚合、控件、attribution）按背景使用亮色表面 token，3D 深空浮层保持深色 token |
| 全地图覆盖 | 探索、路线详情预览卡、专注页、存档回放页四类地图均改为 Storybook；专注页 3D 建筑/山体/天空渐变同步换色；离线回退与无平台运行时的示意层使用同一 Storybook 调色板 |
| 专注页可读 | 已走/未走/当前段、队友标记、里程碑在 Storybook 底图与 3D 增强上满足对比度与色觉可辨（保留线宽/形态分层，不只靠色相）；低画质档不回退到 `soft_*` / `gomap_*` 深色分支 |
| Pin 卡 | 2D 与 3D 地球均可显示、选中、点击；36 条路线无卡片堆叠/覆盖（碰撞阈值与聚合规则见 §4.4）；单卡版式与参考 `DestinationPinCard` 一致（46/54px、3px 白边、9px 圆角、琥珀选中、菱形指针、叠卡 4°/7°）；深色主题下地图内卡片仍按亮色表面可读 |
| 回归 | `node tool/run_gates.mjs --smoke` 通过；提交前 `--skip-builds` 通过；现有探索气泡、路线详情、专注会话、存档回放、筛选/搜索/昼夜切换无功能回归 |
| 性能预算 | 交接过渡期间无明显掉帧（目标：中端机 ≥30fps、桌面 60fps，单帧上限按设备档位记录）；静置 0fps 依赖 ticker 门控；地球+2D 同时驻留内存不超出 A6 分档预算（high 约 105 MiB 仅桌面；medium ≤40 MiB；low ≈10 MiB），真机无数据须如实标注 |

### 1.2.1 口径修订（A7 执行后，2026-12-25）

工程实现与测量能力定稿后的修订，实测数据见 `docs/globe-baseline/a7-report.md` §5：

1. **中心残差**：仍断言「交接瞬间中心 ±5° ≤3px」，但由 `handoffZoom ≤ residualBoundZoom` 保证——
   gnomonic（3D）与 Web Mercator（2D）的残差随纬度按 `tanφ` 放大，高纬必须**更早**交接。
   lat ≤ 60（产品视口 440×900）全部达标；lat ≥ 65 时最短 3D 滑行段（`fit+0.35`）本身就超预算，
   按「数学必然」只记录该纬度理论值，不再继续压缩滑行段（否则 3D 段趋近于 0、体验更差）。
2. **外围残差**：±10/±20/±30° 只记录不设阈值；观感验收看「中心 ±20° 内无双海岸线/双文字」。
3. **叠加窗口**：允许 ≤300ms 的 cross-dissolve 叠影；指标改为**逐帧**「ΔE 峰值 / 中心位移 / fade 单调性」，
   不再用首末帧色差（该方法对 300ms 窗口无意义）。
4. **陆色比对**：合成像素只作「是否落在 Storybook 色域」的冒烟判据；逐像素比对须以参考工程渲染样张为准，
   本轮未跑参考工程，标注为缺口而不是通过。
5. **路线对比度（新增验收）**：Storybook 路线加暗墨棕描边 `#7A3E10`——相对陆地 6.58:1、海面 4.12:1，
   橙芯/未走点线相对描边 3.37/3.50，满足 WCAG 1.4.11 的 3:1；橙芯仍是参考 `#f28b30`，路线色均值不受影响。

### 1.3 验收测量方法（必须可复跑）

- **结构**：`tools/check_storybook_style.mjs` 读取 `storybook_light.json` 与参考 `buildStorybookMapStyle` 的导出快照，断言图层 id/顺序/类型/source-layer、关键 paint 表达式（NE2 衰减、道路色、边界色）以及 sources/attribution；输出 diff。
- **像素**：Web 构建后按固定 viewport（1440×900、390×844、1000×700）与 z=2/5/8/12 截图；同一脚本采样中心与外围海/陆色、与参考样张做每通道均值/ΔE 统计；结果写 `docs/globe-baseline/a7/`。
- **交接**：同一脚本进入探索页，用固定滚轮/触摸序列（含跨阈值不松手、反向打断、三种昼夜模式、拖动到 lat=60 后交接）逐帧截图；同时跑纯函数单测核对公式/阈值。
- **诚实边界**：`flutter test` 无 GPU、无 MapLibre 平台视图；golden 只覆盖壳层/离线示意，**不把 golden 当作 2D 样式或地球视觉的验收证据**；Web CanvasKit 与原生 MapLibre/Impeller 的标签字体、栅格透明度可能有差异，需在报告中区分“已测/未测”。

---

## 2. 参考项目拆解与当前实现差距

### 2.1 参考项目关键机制

| 机制 | 参考实现 | 位置 |
|---|---|---|
| 交接阈值 | 相机距离换算成缩放百分比：预加载 74% → 溶解 78% → 进入 2D 85% → 回地球 80%（回 3D 恢复位姿按 `exit2DZoomPct − 2 = 78%` 的安全上限夹取） | `mapPalette.ts:92-110`、`App.tsx:251-290` |
| 精确尺度公式 | 相机处地表分辨率反算 MapLibre 512px zoom：`z = log2(2π·cosφ·h / (1024·(d−1)·tan(fov/2)))`；反向 `d = 1 + 2π·cosφ·h / (1024·2^z·tan(fov/2))` | `mapPalette.ts:147-175` |
| 过渡前溶解 | 78%–85%：背景色 `spaceBg→ocean`、星场/星云/银河/太阳辉光、极光、云、环、**晨昏线 `termFade`、夜面 `nightFade`、大气强度** 均乘以 `spaceKeepFactor`；并且用 `colorK/layerK = 1 − exp(−k·dt)` **逐帧时间平滑**；2D 期间整个 WebGL tick 暂停，恢复时从 0 渐显 | `GlobeViewport.tsx:1185-1350` |
| 交接防抖 | 进入后 550ms 锁；退出后 `exitLockRef` 冷却；滚轮累计 70px（320ms 窗口）才退出；`onExit` 仅在 `zoomend` 且有原始事件时触发 | `Map2DViewport.tsx:520-610` |
| 位姿同步 | 进入 2D 用球体当前 lat/lon/zoom；退出时按 78% 安全上限夹取 MapLibre 当前 zoom 反算相机距离；进入 2D 用 `jumpTo` 无补间；`bearing/pitch` 恒 0 | `App.tsx:251-290`、`Map2DViewport.tsx:630-660` |
| 2D 样式 | `buildStorybookMapStyle`：OpenFreeMap 矢量瓦片 + NE2 浮雕栅格（0.92→0.14 随 zoom 衰减、saturation 0.36、contrast 0.12、brightness 0.08–0.96）+ 暖羊皮纸色板；**43 个图层**（见 §4.1）；`MAP_PALETTE` 是 3D/2D 唯一色源 | `mapPalette.ts:9-70, 186-1060` |
| 2D 地图选项 | `maxPitch:0`、`dragRotate:false`、`bearing:0`、`pitch:0`、`minZoom 2.0 / maxZoom 16`、`fadeDuration 180`、`renderWorldCopies:true`、关闭内置 attribution 用自绘文本 | `Map2DViewport.tsx:369-386` |
| Pin 卡投影 | 2D/3D 共用同一 DOM 卡片：`map.project` / 相机投影 → `translate3d(x, y−(sel?10:7)) translate(-50%,-100%) scale(sel?1.08:hover?1.06:1)`；背面/地平线用 `horizonFade = smoothstep(facing, 0.16, 0.36)`，选中项强制 ≥0.95；未选中且存在选中项时 2D 透明 0.34、3D 透明 0.26；`pointerEvents` 仅 opacity>阈值 时开启；**选中态 zIndex 25**；Pin 卡与地球/平面同时存在，交接时位置连续 | `GlobeViewport.tsx:948-1010`、`Map2DViewport.tsx:286-356` |
| Pin 卡视觉 | 白相纸卡、`p-[3px]`、圆角 9、1px 边框、选中 `border-amber-400/95`（约 `#fbbf24`）阴影 `0_10px_28px_rgba(8,18,32,.45)`；照片 46×46 / 选中 54×54、圆角 6；下方 10px semibold 短名（`max-w-[38px]` truncate）+ 9px 右侧 meta（`N线`）；指针 9×9 旋转 45°、`-mt-[5px]`；多路线右上叠 `rotate(4deg)`/hover `7deg` 的 `#f3f0e5` 底卡 | `DestinationPinCard.tsx:1-86` |
| 2D 浮层 | 2D 状态下页头/读数切换为深色文字以适配亮色地图；2D 容器 `opacity` 380ms 过渡；地图自身常驻挂载、不销毁（切换只改 opacity） | `App.tsx:450-560`、`Map2DViewport.tsx:722` |

### 2.2 当前 Flutter 差距（含初稿未列出的现状）

| 维度 | 当前实现 | 本次变化 |
|---|---|---|
| **3D 贴图档位** | `ExploreMapShell` 700ms 后预热 **固定 low（1K day/night）**，并把该 renderer 传给 `GlobeScene`（`explore_map_shell.dart:191,363`）；生产探索页实际不是 A6 的 high/medium。`GlobeRenderer.detectTier`（`globe_renderer.dart:155-166`）把 `kIsWeb` 当桌面，移动 Web 会选 high（约 105 MiB） | 修正分档策略（按视口/DPR/长宽比而非仅设备类），预热实际运行档位；见 §4.2/§4.3。A6 的 high/medium/low 结论只在 POC 路径有效 |
| 3D 球体视觉 | 已按参考 A0–A6 落地（除上述档位链路）；海色对齐 `#69c2e0`/`#4aa8d1`（`shaders/earth_cinematic.frag`） | 保留；新增预演溶解参数与时间平滑状态 |
| 尺度公式 | `GlobeTransitionModel.zoomForDistance` 用球体**轮廓半径**反算（`globe_transition.dart:41-47`），默认 3.68 下桌面 `z_h≈1.945`，比参考中心地表公式低约 0.4 zoom；`lat` 在 shell `build` 时缓存（`explore_map_shell.dart:309-311`），不随拖动更新 | 改为参考公式，使用**实时相机 lat**，`φ` 夹 ±82；更新 `globe_transition_test.dart` 期望值 |
| 入场与首屏 | `_stage = flat`；首屏 fit 全部路线（`explore_map_shell.dart:85`、`trail_map.dart:580-625`）；入场取 `max(尺度匹配, 整球适配)`，会主动改变尺度 | 首屏 `globe`；初始距离 `max(3.68, _fitDistance)`；交接不再被 fit 覆盖；见 §4.2/§4.3 |
| 过渡编排 | 只有 300ms 整层 `Opacity`；`GlobeStage.transition`/`globeOpacityFor` 仅测试使用；`GlobeScene` 各层只有 show 布尔，无逐层溶解参数，也没有时间平滑 | 新增 `GlobeDissolveState`（目标值由 zoom 决定、逐帧平滑、2D 期冻结），覆盖 §4.2 全层清单；`GlobeStage` 收敛为 globe/preHandoff/flat/failed |
| 防抖与手势 | 移动端松手判定；桌面滚轮越阈值立即返回；无进入锁/冷却/滚轮累计；切换 `mapGesturesEnabled` 会中断当前手势；2D 未禁 rotate/tilt | 550ms 进入锁、750ms 退出冷却、滚轮累计 70px；探索模式统一手势所有权（§4.2）；2D 禁用旋转/倾斜 |
| 自动旋转 | `_autoRotate` 仅 init/reduceMotion 设置；滚轮/拖动后仍恢复，选中 Pin 也不停 | 用户交互/选中/交接/预演带内暂停；行为与参考一致 |
| 首屏加载 | 700ms 定时器后才挂载 `GlobeScene`；纹理加载期无明确占位；失败时 `GlobeScene` 渲染错误文字（`globe_scene.dart:430-431`）且 shell 不退出 globe | 立即异步加载 + 就绪门槛 + 超时/失败分类 + 无调试文字；2D 预加载在接近阈值时才挂载 |
| 2D 样式 | GoMap：`soft_light` 烘焙 91 层，含 `sprite` POI、`hillshade-gomap`（AWS terrarium DEM）、冷白底 `#EFF3ED`、NE2 0.45；深色主题走 `gomap_dark` | 新建 `storybook_light.json`，**直接移植参考 43 层样式**（不重烘 `soft_light`），保留 `gomap_*` 回退 |
| 主题切换 | `didUpdateWidget` 遇 `theme` 变化调用 `_resetMapRuntime()`（`trail_map.dart:304-307,414`）；若 variant 稳定则 controller 被清空且 `onMapCreated` 不再触发 | 改为仅在解析出的 styleString/variant 真变化时重置；主题切换不重建底图 |
| 地图内浮层 | `TrailPalette.forSpec` 依赖 `spec.isDarkSurface`；气泡/控件用 App `DesignTokens`（深色主题为深色） | 新增 `MapSurfaceTokens`（亮色 2D 表面）与 `MapSpaceTokens`（3D 深空表面）；`isDarkSurface` 仍按 variant 推导，保证 gomap 回退可读 |
| Pin 卡 | 探索页有 `RouteBubble`、端点圆点、区域聚合胶囊；无 Pin 卡；3D 无路线标记 | 新增共享 `MapPinCard`，2D/3D 同一套投影/聚类/选中逻辑；`RouteBubble` 保留并统一锚点 |
| 数据模型 | 36 条路线（`assets/data/routes.json`），封面图齐全；`routeShortPlaceLabels` 仅 10 条（`trail_landmarks.json:306-317`），部分路线重名（如“迪庆”） | Pin 短名需补全/生成（新字段或完整短名表），聚类卡显示 `N 条`；见 §4.4 |
| 数据源 | `gomap_light.json` 含 `ne2_shaded`（OpenFreeMap `natural_earth/ne2sr`）与 `openmaptiles`；已核验与参考 klokantech NE2 同源（z2/3/1 PNG 字节一致 236,658 bytes、MAE=0）；额外有 AWS `dem` 源 | 不换 NE2/矢量源，移除 Storybook 中的 `dem`/hillshade/sprite；attribution 补 `Natural Earth II (CC0)`；见 §4.1 |

---

## 3. 涉及领域与各领域专家做法

| 领域 / 角色 | 会先追问什么 | 本计划的动作 |
|---|---|---|
| **交互设计 / 动效** | 切换的先后顺序、可打断性、同一次手势是否连续、选中后是否被镜头带走、减少动效时的降级 | 先溶解空间装饰再露平面；交接由单次手势连续驱动（不松手可跨阈值）；反向缩放可打断且 0.35 回滞；`disableAnimations` 下溶解直接映射目标值、缩短淡出；Pin 单击只选中、不自动飞往详情（见 §4.4） |
| **手势系统 / 输入仲裁** | 滚轮、触控板、双指、拖拽、双击、键盘各自的归属；跨阈值时指针仍按下怎么办；2D 能否旋转/倾斜 | 探索页统一由 shell 手势层驱动当前表面（或至少保证跨阈值期间手势不丢）；2D 禁用 rotate/tilt（对齐参考 `maxPitch:0 / dragRotate:false`）；回 3D 时以 map center 反算球体位姿；交接期间锁输入（除继续的手势） |
| **实时渲染 / Flutter 图形** | `FragmentProgram` 与 PlatformView 的合成边界；sRGB 色彩管线；时间平滑；投影差异；纹理过滤/DPR | 保持“MapLibre 常驻底层 + 地球层在上”；不透明化 2D；背景色/空间层/地球 uniform 全部由 Dart 层参数驱动；新增 `GlobeDissolveState` 逐帧平滑；用 `uTerminatorEnabled/uNightWeight/uCloudsEnabled/uAuroraEnabled/uAtmoStrength` 及可选 `uHandoffFlat` 做颜色对齐；所有清晰度计算区分逻辑像素（尺度匹配）与物理像素（贴图采样） |
| **地图学 / GIS** | 球面透视 vs Web Mercator 的比例关系、纬度、视口高度、minZoom、投影残差、标签层级 | 采用参考中心地表分辨率公式（逻辑像素）；`φ` 夹 ±82 与地球相机一致；按 `clamp(clarity, fit+0.35, fit+0.85)` 定义交接 zoom；按半径记录残差（中心 ≤3px，外围见 §1.2）；2D 保持 512px tile 语义、minZoom 2.0（探索允许 0 仅为了交接，实际交接点 ≥ 1.6）；NE2 与 OpenFreeMap 同源已核验 |
| **制图 / 视觉设计** | 2D 与 3D 色板、图层结构、纹理权重、标签可读性、Pin 卡版式 | 直接移植参考 43 层样式（§4.1），不以 GoMap 重烘代替；NE2 衰减/浮雕与参考一致；暖色路网/国界/标签；亮色 2D 表面 token 与深空 token 分离；Pin 卡按参考 Tailwind 精确取值（amber-400 等） |
| **地图引擎 / 合规** | 样式规范、字体/CJK、外部服务、署名、边界表述 | MapLibre Style v8；矢量/NE2 继续用 `tiles.openfreemap.org`；NE2 与 klokantech 瓦片字节一致，无需新增依赖；attribution 补 `Natural Earth II (CC0)`；沿用迁移计划的港澳台/国界合规约定（2D 标注与 3D 国界均需检查） |
| **Flutter 跨平台架构 / 性能** | 平台视图初始化与重建、冷启动解码与 shader 编译、内存分档、高 DPR 清晰度、帧率 | 首屏不挂平台视图，接近阈值才预热/挂载 MapLibre；地球按视口/DPR/长宽比分档并在首屏前预热所选档；`TrailMap` 主题变化不重置运行时；Pin 卡 `RepaintBoundary` + `cacheWidth`；定义帧时间/内存/冷启动预算并用 `--profile`/Web 实测 |
| **数据 / 产品 / 信息架构** | 36 条路线 vs 参考 8 个目的地；短名；聚合；筛选后的地图表达；选中与飞行语义 | 为 Pin 卡建立短名与聚类规则（屏幕空间网格 + 叠卡 `N 条`）；筛选结果即时反映到 2D/3D Pin；Pin 选中与 fly-to 分离；空态一致 |
| **状态机 / QA** | 首屏、交接、失败回退、暂停、resize/旋转、金标、测量可复跑 | 纯函数单测 + 状态机单测 + widget 测试 + Web 序列截图；golden 只覆盖壳层/离线示意；输出可复跑的样式 parity 与指标脚本；真机缺口如实记录 |
| **无障碍 / i18n** | 读屏语义、文本缩放、减少动效、四语 ARB | 地球容器与 Pin/气泡语义；文本缩放上限；`disableAnimations` 降级；Pin 文案/语义走 ARB + `tool/i18n.dart pseudo` + `flutter gen-l10n` |
| **产品 / 文档** | 范围、旧文档边界修订、可回退 | 更新迁移计划的 2D 边界与交接状态机/验收；更新专注页视觉文档（中性灰→Storybook）；保留 `MAP_STYLE_FAMILY=gomap` 与 `EXPLORE_CINEMATIC_V1=false` 回退；出 A7 报告 |

---

## 4. 关键设计

### 4.1 全 App 统一亮色 Storybook 2D

**样式资产：直接移植，不在 GoMap 上重烘**

- 新增 `tools/port_storybook_style.mjs` 生成 `assets/mapstyles/storybook_light.json`（或手工导出后由脚本校验）；**不要把 `soft_light.json` 当骨架重烘**：
  - `soft_light`/`gomap` 为 91 层，含 `sprite` POI、`hillshade-gomap`（AWS terrarium DEM）、GoMap 专用图层语义；参考只有 43 层，无 sprite、无 DEM hillshade、无 POI 图标。重烘只能得到“换了色的 GoMap”，不是参考的 2D 形态。
  - 参考 43 层清单（顺序即绘制顺序，parity 脚本逐项断言）：
    1. `background`（`#eee4cd` 羊皮纸底）
    2. `ne2-terrain-underlay`（NE2 栅格，opacity 5→0.92 / 8.5→0.68 / 11.5→0.36 / 14→0.14；saturation 0.36、contrast 0.12、brightness 0.08–0.96）
    3. `landcover-wood / grass / farmland / sand / wetland / rock / ice`（7 个 fill，各自 opacity 随 zoom 变化）
    4. `park-fill`、`park-outline`（虚线 `line-dasharray [3,2]`，minzoom 9）
    5. `landuse-residential / commercial / industrial / recreation`
    6. `aeroway-area / aeroway-runway`
    7. `waterway-line`、`water-coastal-halo`、`water-fill`（海岸晕 `#e3f5f7`）
    8. `building-footprint`
    9. `road-path / road-minor(-casing) / road-secondary(-casing) / road-primary(-casing) / road-trunk(-casing) / road-motorway(-casing) / road-rail`（12 层，暖色层级）
    10. `boundary-region / boundary-country-halo / boundary-country`（白国界 + `rgba(62,78,92,.28)` halo）
    11. `label-water / label-mountain-peak / label-road / label-place-minor / label-place-town / label-place-city / label-place-country`（7 层；`preferredName` 顺序 `name:zh → name:zh-Hans → name → name:en`；country maxzoom 8.8）
  - `glyphs`：`https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf`；`sprite` 无；不引入 `dem` 源、不引入 `terrain`。
  - 数据源：
    - 矢量：`openmaptiles` 继续用 `https://tiles.openfreemap.org/planet`（TileJSON）；参考为动态取 OpenFreeMap tile template，源数据一致（OpenMapTiles）。
    - NE2：保留现有 `https://tiles.openfreemap.org/natural_earth/ne2sr/{z}/{x}/{y}.png`（tileSize 256、maxzoom 6）。已实测 z2/3/1 与参考 `klokantech...natural_earth_2_shaded_relief.raster` PNG **完全字节一致**（236,658 bytes，逐像素 MAE=0），因此“不新增 klokantech 依赖”成立，但需在脚本中断言该一致性并在报告记录。
    - attribution：`OpenFreeMap © OpenMapTiles · Data from OpenStreetMap · Natural Earth II (CC0)`（最终文案以合规评审为准）。
  - 字体/CJK：参考 `localIdeographFontFamily` 是 GL JS 构造参数；Flutter native 无此选项，继续走 OpenFreeMap glyphs PBF 的 `Noto Sans Regular/Bold/Italic`（现有地图已能显示中文）。新增 Web（CanvasKit）与 Android/iOS 的中文标注实际渲染截图检查；若 native 某语言缺字，沿用现有本地 CJK 回退方案并在报告注明。
  - `hillshade`：参考无 DEM hillshade；**Storybook 不保留 `hillshade-gomap`**。专注页的 3D 地形增强（`focus_extras`）是既有功能，继续保留但需换色，见下。
- 保留 `gomap_light.json` / `gomap_dark.json` 与现有 `soft_*` / `nav_*` 不删除，作为回退。

**代码装配**

- `lib/shared/map/style_registry.dart`
  - 新增 `storybookLightAsset` / `storybookLightVariant = 'storybook_light'`；`MapStyleRegistry.resolve({theme, focusMode})` 在 `MAP_STYLE_FAMILY != 'gomap'` 时对所有 `theme` / `focusMode` 返回 Storybook；
  - `MapStyleSpec.isDarkSurface` **保留推导逻辑**（`variant.endsWith('_dark')`），使 `gomap_dark` 回退仍可读；Storybook variant 返回 `false`；
  - 新增 `StorybookMapPalette`（ocean/land/routePrimary/routeGlow/routeInactive/label 等，引用参考 `MAP_PALETTE` 值，Dart 侧唯一色源）+ `MapSurfaceTokens`（亮色 2D 表面）+ `MapSpaceTokens`（3D 深空表面）。**不要把所有地图内浮层一刀切为亮色**：
    - 2D 亮色地图上：`RouteBubble`、区域聚合、缩放/重置控件、attribution、Pin 卡、气泡指针 → 亮色表面（白/纸色底、`#2f3d48` 墨色、hover/选中琥珀 `#fbbf24`）；
    - 3D 深空上：昼夜切换、回到全球、地球态提示 → 沿用深色/深空 token；
    - 跨交接保留的 Pin 卡/`RouteBubble` → 保持亮色表面（白卡在深空与亮图上均可读），交接不换肤。
  - attribution：若 `maplibre_gl` 允许隐藏原生 attribution 按钮，则改自绘亮色 attribution chip（支持点击展开/链接，文本含 NE2）；否则保留原生按钮并在亮色底图上验证其对比度（列入 Phase 1 检查）。
- `lib/shared/map/trail_map.dart`
  - **修复主题切换重置**：`didUpdateWidget` 中不要在 `oldWidget.theme != widget.theme` 时调用 `_resetMapRuntime()`。改为比较上一次解析出的 `spec.styleString`/`variant`（或在 `MapStyleRegistry` 保证同一 variant 时直接跳过）；只有 styleString/variant 真变化才重置（此时 `MapLibreMap` key 变化会重新触发 `onMapCreated`）。补一条 widget 测试：切换 App 主题后仍能保持地图实例、相机与 `_styleLoaded`。
  - 非 `active` 占位色由 `tokens.bgElevated` 改为 Storybook 陆地底色（用解析后的 spec 决定，回退 gomap 时仍用对应底色），避免深色主题切换时闪深色；
  - 探索页/预览等 2D 模式禁用 rotate/tilt（`dragRotate`/`tiltGesturesEnabled: false`，`pitch:0,bearing:0`），与参考一致；专注页按现状保持顶视；
  - `theme` 参数保留 API 兼容，但 Storybook 下不再切换底图家族；`minZoom` explore 保持 0.0（交接需要），其余 2.0。
- `lib/shared/map/trail_layers.dart`
  - 路线配色统一到 Storybook 暖橙系：主 `#f28b30`、高亮/光晕 `#ffcf73`、未完成 `#d99b66`、描边/底色按亮色表面；
  - 专注页保留 `FocusTrailMetrics` 的线宽/光晕/分段语义与 halo，只替换颜色来源（`TrailPalette.forFocus`）；`dark` 由 `spec.isDarkSurface` 推导（Storybook 恒 false，gomap 回退保持原逻辑）；
  - 增加对比度验收：已走/未走/当前段在 Storybook 陆色（含 NE2 纹理/暖色路网）上可辨；浅色线与白 halo 不得糊成一片（建议用形态/宽度分层 + 至少 3:1 非文本对比度或等价的 ΔE 检查）。
- `lib/shared/map/focus_extras.dart`、`focus_session_scene.dart`
  - 专注页 3D 建筑、山体、天空/地平线渐变（`FocusHorizonBand`、`colorRelief`、`hillshade`、`setLight`）由深色分支改为亮色 Storybook 配色（暖白天空、暖灰绿地形、暖色建筑）；`dark` 参数继续由 spec 决定，以便 `gomap` 回退不坏；
  - `focusUsesFlatBasemap`（`focus_extras.dart:297-298`）低画质档可关闭 color relief / extrusion，但仍走 Storybook 底图，不回退 `soft_*`；
  - 同步修订 `docs/focus-session-map-visual-redesign.md`：说明“中性灰纸”方案被全 App Storybook 决策取代（2026-12-24），并保留其“明度/宽度/形态分层、不靠色相区分进度”的可读性约束。
- `lib/shared/map/trail_map_offline.dart`
  - 离线示意层使用 Storybook 调色板（羊皮纸陆/青蓝海/暖橙路线）；新增/更新离线示意 golden。
- 回退开关：`--dart-define=MAP_STYLE_FAMILY=gomap`（默认 `storybook`）全部退回 `gomap_*`；`EXPLORE_CINEMATIC_V1` 保持不变；两者互不依赖。回退时 `isDarkSurface` 与 `MapSurfaceTokens` 选择需要自洽（用 spec 推导而不是写死）。

### 4.2 3D ↔ 2D 交接（方案 A：校准后）

#### 4.2.1 尺度公式与首屏距离

- `lib/features/explore/globe/globe_transition.dart`
  - 采用参考公式（**逻辑像素**，尺度匹配与 DPR 无关）：
    - `z = log2(2π·cosφ·h / (1024·(d−1)·tan(fov/2)))`
    - `d = 1 + 2π·cosφ·h / (1024·2^z·tan(fov/2))`
    - `φ` 取**当前相机 lat**（不是构造时缓存值），夹 `[-82, 82]`；`h` 为视口逻辑高度；`fov` 取 `camera.fov`（40）。
  - 地球相机/控制器 lat 也统一夹 `±82`（`globe_controller.dart:182,198,223` 的 ±85 改为 ±82），与 2D Mercator 一致，避免极点附近中心跳变；补 lat=82 测试。
  - 移除轮廓半径旧公式；`globe_transition_test.dart` 的 `handoffZoom≈1.945` 等期望值同步更新。
- `ExploreMapShell` 必须**实时取相机 lat** 构造模型（`GlobeTransitionModel(lat: _globe.camera.lat, ...)` 或在 handler 内 `copyWith`），不要用 `build` 时缓存值；新增单测：拖动地球到 lat=60 后触发交接，二维 zoom 与公式一致（避免 0.85 zoom 的 stale 偏差）。
- **首屏整球适配**：保留参考默认全球距离 `3.68`（也是 A6 基线），窄屏再被 fit 拉远：
  - `initialDistance = min(maxDistance, max(3.68, _fitDistance))`
  - `_fitDistance` 仍按 `0.45 * min(viewport)` 求半径（窄屏会被 `maxDistance=6.2` 夹取）；桌面 1440×900 → 3.68（不是 3.21），手机 390×844 → 6.2。
  - 这样 3D 可缩放区间不被额外压缩，且不改变 A6 全球基线。
- **贴图清晰度距离**（用于限制交接深度，物理像素）：
  - 中心 1° 经度屏幕物理像素 ≈ `DPR · f · cosφ · π/180 / (d−1)`；贴图每度像素 ≈ `texW/360`（4K=11.38、2K=5.69、1K=2.84）。
  - `d_clarity = 1 + DPR · π·h·cosφ / (texW·tan(fov/2))`（1:1 采样；小于此距离即开始放大）。
  - 4K 只是 **day** 纹理；night/normal/data/dark/cloud 在 high 档仍为 2K，不要把 day 的清晰度当成全材质。
- **交接 zoom 定义**（必须同时满足：够清晰、留出 3D 缩放区间、不反超 fit）：
  - `fitZoom = zoomForDistance(initialDistance)`，`clarityZoom = zoomForDistance(d_clarity)`。
  - `handoffZoom = clamp(clarityZoom, fitZoom + 0.35, fitZoom + 0.85)`（即至少给用户 0.35 zoom 的 3D 滑行段，最多 0.85 zoom，超出清晰度就接受软一点；`handoffZoom` 同时受 maxZoom 夹取）。
  - `flatEnterZoom = handoffZoom`（3D→2D 进入阈值）；`globeEnterZoom = handoffZoom − 0.35`（2D→3D 退出阈值，单侧回滞 0.35，与预演带起点对齐；见 §4.2.3）。
  - 示例（lat=26、fov=40、DPR=1；括号为进入 2D 前 3D 滑行段）：

    | 场景 | 档位/纹理 | 初始距离（fit 规则） | fitZoom | 1:1 清晰距离（逻辑） | 建议 handoffZoom → d | 等效 z 区间 | 说明 |
    |---|---|---|---|---|---|---|---|
    | 1440×900 桌面 | high（day 4K） | 3.68 | 2.35 | 2.70 | 3.00 → 2.70 | 2.35→3.00（+0.65） | 1:1 清晰；DPR2 时按下一行注 |
    | 1440×900 桌面（DPR2） | high（day 4K） | 3.68 | 2.35 | 4.41（物理） | 3.20 → 2.48 | 2.35→3.20（+0.85） | 物理像素下 4K 也无法 1:1（初始约 1.27×、交接点约 2.3× 放大）；4K 是上限，记录为已知上限 |
    | 1024×768 横屏 | medium（2K） | 3.68 | 2.12 | 3.91 | 2.47 → 3.10 | 2.12→2.47（+0.35） | 2K 在横屏初始已不足 1:1；建议评估 landscape 走 high，否则接受约 1.4× 软 |
    | 390×844 竖屏 | medium（2K） | 6.20（fit 夹取） | 1.30 | 4.20 | 2.00 → 4.20 | 1.30→2.00（+0.70） | 逻辑 1:1；DPR3 时初始约 1.85×、交接点约 3.0× 物理放大（已知真机风险，见 §8） |
    | 390×844 竖屏 | low（1K） | 6.20 | 1.30 | 7.40（>max） | 1.65 → 5.07 | 1.30→1.65（+0.35） | 永远达不到 1:1；约 1.6× 逻辑 / 4.7× 物理（DPR3）放大，弱机接受并记录 |

  - **明确舍弃**：方案 A 下桌面 high 的 3D 滑行段只有约 0.65 zoom（约 2–3 次滚轮）；这是静态 4K 贴图的物理上限（从 3.68 放大到 2.70 已 1:1）。要得到参考 85% 的深度滑行，必须引入球面瓦片/更高分辨率，已被决策 4 排除。此取舍写入报告，不再对“更长 3D 滑行”作承诺。
- `GlobeStage` 收敛为：`globe`（含 `preHandoff` 预演带）、`flat`、`paused`、`failed`；`transition` 仅表示淡入淡出动画状态，不再承载“按 zoom 算透明度”的旧逻辑。

#### 4.2.2 手势、自动旋转与输入连续性

- **统一手势所有权**（关键修复，避免跨阈值断触）：
  - 探索模式由 `ExploreMapShell` 的手势层统一接收 wheel / pinch / drag（`RawGestureDetector` + `Listener` 或等价），根据当前阶段驱动 `GlobeController` 或 `MapLibreMapController`；MapLibre 在探索模式关闭内置手势（`gestureRecognizers: {}`）或至少保证切换时已按下的指针继续由 shell 驱动相机直到抬起。
  - 需要保证：双指从初始距离捏到 `handoffZoom` 对应距离以下（跨阈值）**不松手**，画面连续缩放并在同一次手势里过渡到 2D；反向立即缩小可打断（0.35 回滞内不抖）；桌面滚轮累计与参考一致（进入后 550ms 锁、退出冷却 750ms、向下滚轮累计 70px/320ms 窗口才退出）。
  - 如评估认为全量接管成本过高，最低要求是：**过渡动画期间（globe opacity 0→1）禁止 MapLibre 接手当前手势**，待指针抬起后再交给 MapLibre，并接受该手势结束；同时把“跨阈值不松手”列为待验收缺口，不可默认为已实现。
- **2D 手势限制**：探索/预览模式禁用 rotate/tilt（`dragRotate:false`、`tiltGesturesEnabled:false`、`pitch:0`、`bearing:0`），避免回 3D 丢姿态；专注/回放模式保持既有顶视。
- **自动旋转**：
  - 参考：`controls.autoRotate = curAuto && !activeFly && !curSelDestId && !softwareGL && !prefersReducedMotion`。
  - 本计划：任何用户交互（drag/pinch/wheel/tap）、存在选中路线、处于 `preHandoff` 带、交接动画期间都暂停自动旋转；用户交互后不自动恢复（与参考 `handleUserInteract` 关闭 autoRotate 一致），只保留「回到全球」/首次进入时的默认开启（`disableAnimations` 时默认关闭）。补单测：滚轮缩放后相机经度不再自行漂移。

#### 4.2.3 预演溶解状态机（时间平滑 + 退出不瞬现）

- 新增纯 Dart 状态 `GlobeDissolveState`（可单测）：
  - `target = 1 - smoothstep(zoom, handoffZoom - 0.35, handoffZoom)`，表示“空间保留系数”（1=完整深空，0=已融成海色/平面态）。
  - 每帧向 target 平滑：`value += (target - value) * (1 - exp(-k·dt))`，`k≈6.5`（与参考 `layerK` 同量级）；背景色用 `k≈5.5`。
  - **进入 2D 时冻结状态**（`GlobeScene.animate` 已受 `_stage==globe` / opacity 控制）；**从 2D 回到 3D 时先把 `value` 初始化为 0**（或沿用离开 2D 时的 0），再渐显到当前 target（退出阈值 `handoffZoom-0.35` 的 target=1，于是星空/空间在 ~300ms 内平滑回来，而不是瞬间弹出）。
  - `disableAnimations` 下不启 ticker：`value = target` 直接映射，同时把淡出时长缩为 `MotionTokens.reducedFade`。
- 由 `GlobeDissolveState` 统一驱动以下**全部层**（缺一不可；现有 `GlobeScene` 仅 show 布尔，需加参数）：
  1. 深空背景色：`moodSpaceBg → #69c2e0`（与 `_colorA.lerp` 一致）；
  2. 星场/星云/银河/流星/太阳辉光（`SpaceBackdrop` 内部按 `spaceKeep` 衰减或使用引用的 `spaceKeepFactor`）；
  3. 远/近行星带、尘粒、发丝轨道；
  4. 极光壳层（`showAurora` 是用户偏好，另乘 `spaceKeep`）；
  5. 云 shader 与云壳层（`uCloudsEnabled` 与 `CloudShellPainter.opacity`）；
  6. 大气外晕/内缘强度（`uAtmoStrength` 与 `AtmosphereShellPainter`）；
  7. 地球着色器：**`uTerminatorEnabled *= spaceKeep`、`uNightWeight *= (lightingMode==night ? spaceKeep : 0)`、`uCityLightIntensity`/夜间反照按 `spaceKeep` 衰减**；fusion 模式也需让晨昏线退到日面，避免夜间/晨昏地球硬切到亮色 2D；
  8. 国界/海岸叠加层（`BorderShellPainter`）；
  9. 大洲/大洋标签（`GlobeLabelsPainter`，预演带内随 `spaceKeep` 淡出；2D 标签延后淡入，见下）；
  10. Bloom（`GlobeBloomPainter` 的 sigma/强度）与暗角（`VignettePainter`）。
  - 保留旧迁移计划 §4.2 的顺序要求：**空间装饰先退 → 极光/环/尘粒 → 大气外晕与云 → 球面 → 光晕/暗角最后退**；外晕必须在球面消失前基本退完，避免蓝色加色光晕残留在奶油色 2D 上。
- **颜色连续性**：
  - 交接瞬间球面与 2D 海的实测颜色必须一致（不能只看 hex 常量）。在 Web 截图上采样中心/外围海陆像素，记录 ΔE/通道差；若 day/fusion/night 下球面 ocean 与 `#69c2e0` 差值超过阈值：
    - 方案 1（首选，低成本）：在地球 shader 增加 `uHandoffFlat`（0..1，随 `spaceKeep` 反向驱动），把高光/浮雕/方向光/夜面逐步 lerp 到平涂 Storybook 色；
    - 方案 2：只调整 `uSunIntensity/uExposure/uReliefStrength/uOceanShininess` 在预演带内的权重。
  - 要求三种昼夜模式在交接瞬间的球面中心与 2D 中心色差 ≤ 约定阈值（建议 ΔE2000 ≤ 4 或每通道均值 ≤ 8/255，随实测校准写入报告）。
- **标签交接**：
  - 预演带内 3D 洲/洋标签随 `spaceKeep` 淡出；
  - 2D 的 symbol 图层（`label-*`）在 3D 期保持 `text-opacity 0`（或延迟到 globe opacity < 0.35 后再淡入 150–200ms），避免同屏出现两套国家/城市地名；在 `storybook_light.json` 中为 label 层加统一前缀/元数据以便按组控制透明度；
  - 交接后 2D 标注密度/大小按参考样式；在 z≈3（参考 country 标签存在、water/town 等 minzoom 更高）实际截图检查是否有标签突现或空白带。

#### 4.2.4 投影残差与过渡遮罩（3px 之外的真实问题）

- 3D 透视球面与 2D Web Mercator 只在中心尺度对齐：d=2.7、h=900、lat26 时，经度偏移 20° 的屏幕位移差约 23px（约 11%），30° 约 53px；这是投影差异，不改公式能消除。参考项目在 85% 也有同类残差（且它靠球面瓦片补细节），因此不要宣称“全屏无缝”。
- 本计划的验收分两级（§1.2）：
  - 中心区 ±5° ≤3px；
  - 过渡过程避免“双海岸线”叠影：Phase 2 先做**全屏 crossfade** 实测（opacity≈0.5 的帧），若中心 ±20° 内肉眼可见双影/双文字，则切换为**径向溶解**：在 globe 层上施加 `ShaderMask`/`BlendMode.dstIn` 的径向 alpha（中心先透出 2D，外圈保持球面），随 `spaceKeep` 从中心向外展开，与空间溶解同时结束；或把 globe 淡出缩短到 180–220ms 并保留背景色过渡。记录选型与对照帧。
- 不引入 `translucentTextureView`、不把 MapLibre 透明化；径向遮罩只作用于 Flutter 自绘的 globe 层（PlatformView 仍在下层）。

#### 4.2.5 2D 就绪门槛与失败回退

- **按需预热/挂载 2D**（参考 `shouldMount = active || preload || mountedOnce`）：
  - 首屏 3D 阶段**不挂载** `MapLibreMap`（避免平台视图初始化与 3D 解码抢首帧）；`MapSession.preWarm()` 可在进入探索页时保留（轻量预热）。
  - 当 zoom ≥ `handoffZoom - 0.8`（或用户开始手势）时触发 2D 预热：挂载 `TrailMap`、加载 style、按当前球体位姿 `jumpTo` 到等效 center/zoom（不透明，被 globe 覆盖）。
  - **交接门槛**：只有 `_styleLoaded && 首帧 2D 像素已提交` 才允许 globe 淡出。若用户很快到达阈值而 2D 未就绪，保持 globe 并继续接收缩放/拖动（不硬切），加载完成后自动完成交接；若 9s 超时/样式失败，保留 globe 并显示轻量提示（可切离线示意），**不得淡出到空白或旧相机**。
  - 成功后：进入 2D 时把 `TrailMap` 相机设为球体当前 lat/lon + `zoomForDistance(d)`（`MapJumpTarget` 无补间，参考 `jumpTo`），并清空/忽略旧的 focus 动画（避免先飞旧目标）。
- **错误分类**（`GlobeScene` / shell）：
  - 纹理解码失败、FragmentProgram/WebGL 不可用、加载超时、渲染异常；
  - 任何一类都应走 `_stage = failed`/回退：若 2D 就绪则同尺度切 2D；否则显示离线示意（`_buildOfflineFallback`）或重试按钮；**删除产品路径上的 `Text('globe shader load failed: ...')`（`globe_scene.dart:430-431`）**，仅 debug 日志记录；
  - `onError` 后 shell 必须 `_fadeTo(0)`/切换阶段并同步 2D 相机。
- **focusTarget/focusBounds 编排**：
  - 从 3D 到达定向请求：不在 3D 半途启动 MapLibre 飞往；先按当前球体位姿完成 3D→2D 交接（同步相机、淡出），再在 2D 上 `animateCamera` 到目标；或明确选择“直接以目标位姿进入 2D”的快速路径（则不播交接动画，直接 200ms 淡入 2D 目标），二者择一并在测试中固定。初稿“跳过地球态直接进 2D”与“先完成交接再飞往”二选一，避免同一路径两种行为。
  - 从 2D 收到定向请求：沿用现有 flyTo，不触发 globe。
- **resize/旋转**：
  - 视口尺寸或 DPR 变化时重建模型、重算 fit/handoff，但**不因尺寸变化自动切换阶段**（除非用户手势导致越阈）；重设 gl/O 相机距离夹取并在 2D 中保持原 center/zoom；补横竖屏切换测试。
- **生命周期**：沿用 `_paused` 停 ticker；应用后台/切 Tab 时冻结 `GlobeDissolveState` 与 2D 相机到 `MapSession`，回来不闪。

### 4.3 首屏 3D 地球

- 探索页首次进入默认 `GlobeStage.globe`（预演带 `spaceKeep≈1`）：
  - 立即挂载 `GlobeScene`（不再等 700ms 预热定时器），但**分档与预热必须修正**：`ExploreMapShell` 不能固定 `low`（`explore_map_shell.dart:191`），应按 §4.2.1 的策略选档并加载该档 renderer；`GlobeScene.onLoaded` 之前显示深空底 + 轻量占位（不显示 2D、不显示调试文字）；
  - 初始相机：`lat 26, lon 74, distance = min(maxDistance, max(3.68, _fitDistance))`；
  - 2D 地图首屏**不挂载**（按 §4.2.5 在接近阈值时预热）；`ExploreView` 的 `MapSession.preWarm()` 可保留；
  - 切换 Tab/返回：若 `ExploreMapShell` 状态未销毁则保留阶段与位姿；若被销毁则从 `MapSession.cameraFor(ownerId)` 恢复（若记录为 2D 且 z>阈值则恢复 2D，否则 3D 全球）；`resetToGlobal` 统一回 3D 全球（2D 态保留现有 reset 行为并同步相机）。
- **分档策略**（修正 `globe_renderer.dart:144-166`）：
  - 不要用 `kIsWeb` 当桌面；Web 上 `defaultTargetPlatform` 已能区分移动/桌面，应结合物理短边、DPR、长宽比（横向/纵向）与内存预算选档；
  - 原则：按“**首屏/交接所需中心角分辨率**”选档，而不是按设备标签。横向大视口（桌面、横屏平板）需要 high（4K day）；竖屏手机在 fit 距离较远时 medium 足够逻辑 1:1，但高 DPR 下物理仍偏软（见 §4.2.1 表）。可选评估一个移动中间档（4K day + 降档辅助纹理，约 50–60 MiB，需真机内存/帧率实测；不超过 A6 的 high 预算，也不塞进低端机）；
  - `detectTier` 变更需更新 A6 分档单测（`globe_a6_production_test.dart`）或新增等价测试。
- **预热与解码**：
  - 优先在 App 首屏（Home）首帧后 idle 时预热所选档 `GlobeRenderer.load(tier)`（或至少并行解码），让进入探索页时直接命中缓存；`GlobeScene` 仍兼容未预热的异步加载；
  - 若担心 4K 首帧慢：可先用低档渲染第一帧再异步升级到目标档并单帧替换（升级时需避免明显锐度闪变；是否启用由实测决定，写入报告）；
  - 记录冷启动首帧时间预算（桌面/高端 Web ≤2.5s；移动按档位记录，不伪造）；超时 e.g. 8s 走失败回退。
- **低画质/降级**：`EXPLORE_CINEMATIC_V1=false` 仍回退纯平面（保持现状）；`disableAnimations` 关闭自动旋转、溶解直接映射，仍显示静态 3D 全球。
- **3D 内部浮层**：昼夜切换、回到全球使用 `MapSpaceTokens`（深色），不随 2D 亮色 token 改变；预演带/交接期间透明度随 globe 层一起处理。

### 4.4 Pin 卡移植（2D + 3D 一套组件）

**视觉规格（对齐 `DestinationPinCard.tsx`）**

- 新增 `lib/shared/map/map_pin_card.dart`（放 `shared/map` 以便 2D/3D 共用；遵循分层约束）。
- 版式（以参考 CSS 为准）：
  - 白色相纸：`padding: 3`、圆角 9、1px 边框、默认阴影 `0 6px 16px rgba(30,48,64,.20)`；选中/高亮 `border-amber-400/95`（约 `#fbbf24`）、阴影 `0 10px 28px rgba(8,18,32,.45)`；深色 App 主题不改变卡片配色（始终亮色相纸）。
  - 照片区：默认 46×46、选中 54×54，圆角 6，背景 `#dcebf0`；`Image.asset(route.coverImage, cacheWidth: ...)` + `errorBuilder` 回退渐变 `#83c8dc → #84c561 → #ebe3ba`。
  - 文本行：10px semibold `#1e293b` 短名（truncate）+ 9px `#94a3b8` 右侧 meta（mono/tabular）；参考短名 `max-w-[38px]`，**我们的路线名 8–12 字放不下**（见下“数据与短名”）。
  - 指针：9×9 菱形（旋转 45°、`-mt 5px`、白底、选中琥珀边框），位于卡片底部中心。
  - 多卡：参考在 `routeCount > 1` 时右上叠一张 `rotate(4deg)`（hover/选中 7°）的 `#f3f0e5` 底卡；本 App 单路线不叠，**聚合簇**复用此叠卡母题显示 `N 条`。
- **数据与短名**：
  - 现有 `routeShortPlaceLabels` 仅 10 条（`trail_landmarks.json:306-317`），其余 26 条需要补全或提供 `shortName` 字段（建议 2–4 个汉字/字符，避免同名：目前“中国·云南·迪庆”等区域重名）；短名从路线语义取（如“武功山”“香八拉”“富士山”“格底斯”“雨崩”“冈仁波齐”“库拉冈日”“熊野”“中山道”“虎跳峡”“珠峰 EBC”“黄山”“冰岛”“TMB”“多洛米蒂”“西高地”“朝圣之路”“三峰山”“五渔村”“迷雾瀑布”“南凯巴布”“锡安”“纳帕利”“布莱斯”“印加”“百内”“菲茨罗伊”“圣克鲁斯”“乞力马扎罗”“桌山”“图卜卡勒”“米尔福德”“塔斯马尼亚”“汤加里罗”“拉拉平塔”“大洋路”）；若沿用参考 38px 宽，短名最多 3 个汉字，建议**卡片宽度自适应短名**（可放宽到 ~64px，视觉仍与参考同构）并在 A7 记录与参考的宽度偏差。
  - meta：单路线显示本地化 `distanceKm`（如 `12.4 km`/`12.4 公里`，按现有 ARB 风格决定并加 key）；聚合卡显示 `N 条`（`{count} 条` ARB）。
  - 筛选/搜索后：Pin 集合必须即时反映筛选后的 `routes`；结果为空时与平面态一致显示空态，不留旧 Pin。
- **可见性、连续性与聚类（关键：交接无空档）**：
  - 2D 与 3D 使用**同一套聚类 + 可见性判定**：以屏幕像素距离（建议 64–72px）贪心聚合；簇卡显示叠卡 + `N 条`，选中/靠近中心的路线优先；随 zoom 增大逐步拆分。3D 先做 `facing > 0.16` 地平线淡出（`smoothstep(facing, 0.16, 0.36)`）+ `occludedByEarth` 剔除，再在屏幕空间聚类。
  - **交接点必须连续**：2D Pin 显示阈值不得从 z=5 才开始；应从交接点开始（或与 3D 的 `distance ≤ handoffDistance + 1.2` 对齐为同一 zoom 条件），保证交接前后同一帧的 Pin 集合、屏幕位置（中心区 ≤3px）、选中态、叠卡角度一致。若需在高 zoom 才展开，使用“簇→单卡”的平滑拆分（scale/opacity），而不是整组消失再出现。
  - 上限：2D 视口内最多 12 张（簇计 1），3D 最多 8 张（含选中）；超出按“选中优先 → 距中心近优先 → 有封面图优先”保留，其余并入簇。
  - 碰撞与优先级：当卡片矩形（含指针/label）重叠超过阈值时合并/隐藏低优先级；选中卡片永远置顶（z 序：选中 > hover > 簇 > 普通），未选中且存在选中项时降低透明度（2D 0.34 / 3D 0.26），与参考一致。测试数据至少覆盖多洛米蒂（2 路线相邻）、犹他（2）、日本（3）、中国西部（多条）场景。
- **2D 集成**：
  - 探索页 `TrailMapMode.explore`：复用 `_ProjectedMarker` 同步投影（`trail_map_camera.dart:163-205`），但 Pin 卡作为独立层在 `trail_map.dart` 的 Stack 中按 `ValueListenable` 更新；与现有端点圆点/路线标签/区域聚合协调（Pin 出现时隐藏对应的端点符号层，避免重叠；低 zoom 保留区域聚合胶囊）。
  - 选中路线仍走现有 `RouteBubble`（保留）与详情链路；`RouteBubble` 锚点、宽度 236、gap 16 与 Pin 卡指针统一避让；气泡与 Pin 用同一 `MapSurfaceTokens`。
  - 其他模式（preview/focus/replay）不显示 Pin 卡，保持现有路线端点标记。
- **3D 集成**：
  - 在 `ExploreMapShell` 的 Stack 中叠加 Pin 层（在 `GlobeScene` 之上、搜索/气泡/控制之下），用 `GlobeProjection(camera, size).project(latLonToVec3(route midpoint))` 与 `facing/occludedByEarth` 计算屏幕位置与透明度；锚点 `translate(-50%, -100%)` 并上移 7px（选中 10px）、scale 1.08/1.06；用 `ValueListenable`/节流更新避免每帧重建全部卡片（`RepaintBoundary` + 仅在位置/状态变化时更新）。
  - 显示距离：`distance <= handoffDistance + 1.2` 或存在选中路线（与 2D 阈值协同，见上）；相机距离较远时只显示聚类/轻量点，不堆 8 张。
  - **选中语义（修正初稿）**：`selectRoute` 目前带 `focusTarget zoom=9`（`explore_controller.dart:171-186`），直接调用会让 3D 点 Pin 立刻飞走，3D 选中态不可见。建议：
    - 新增 `selectRoute(route, {focus = true})`（或 `selectRouteOnly`）：Pin 单击 → `focus:false` 选中并显示选中卡 + 气泡（3D 上气泡锚点由 shell 从同一个 `GlobeProjection` 发出；2D 沿用现有）；自动旋转暂停；
    - 再次点击选中 Pin / 点气泡 / 双击 / 列表或搜索选择 → `focus:true`（先保证 3D→2D 交接完成，再 `animateCamera` 到路线中点 z=9）；详情页仍由气泡点击打开；
    - 地图空白点击清空选中并恢复 autoRotate 规则（交互后仍不自动恢复，或按产品决定；至少一致）。
  - `onSelectedRouteAnchor` 需同时在 2D 与 3D 产生（3D 用投影位置；2D 用 map.project），`RouteBubble` 才能在两种形态下都正确锚定且交接不跳。
- **性能**：Pin 卡使用 `RepaintBoundary`；图片 `cacheWidth` 按 2x 逻辑尺寸解码并缓存；投影列表仅在相机变化时更新（3D 下与 `GlobeScene` 的 tick 同步但避免整树 `setState`，使用 `ValueNotifier`/`AnimatedBuilder` 局部刷新）；36 路线 + 聚类在低端机的帧耗时纳入 §7 走查。
- **无障碍与 i18n**：
  - `Semantics(button: true, label: <ARB>)`（参考 aria-label：`查看 {name} 的 {count} 条徒步路线`）；簇卡语义包含数量；选中态 `selected: true`；
  - 文本缩放：卡片文字可随 `MediaQuery.textScaler` 在有限范围内缩放（clamp），避免溢出；卡片最小点击区域 ≥44×44；
  - 新增 ARB 四语（`app_zh/en/ja/zh_Hant`）+ `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`（按 AGENTS.md）。
- **不做**：参考的悬浮 tooltip、`RoutePreviewCard`、点击目的地右偏相机；hover 仅桌面 Web 可选，不作必做。

### 4.5 不做项（明确边界）

- 不新增 2D/3D 切换按钮与 `M` 键；不移植参考项目的 `RoutePreviewCard`、悬浮 tooltip、相机预设、`ControlDock`、视觉调参面板、`realtimeSun`、智能标签模式。
- 不引入球面瓦片流送 / 矢量瓦片球面渲染（保持迁移计划 P2 结论），不把交接推进到 85%。
- 不把 2D MapLibre 改为透明叠加（不切 `translucentTextureView`，不依赖 platform view 淡出）。
- 不做深色 2D 地图；深色主题下只换地图内浮层的表面 token（按背景区分 2D 亮面 / 3D 深空）。
- 不在 Storybook 中引入 DEM hillshade/terrain（但专注页既有的 3D 地形增强保留并换色）。

---

## 5. 分阶段执行计划

> 原则：先固化口径与基线（Phase 0），再做 2D 样式与主题链路（Phase 1），再做交接/首屏/手势（Phase 2），再做 Pin 卡（Phase 3），最后统一验收与文档（Phase 4）。每阶段结束跑 `node tool/run_gates.mjs --smoke`，提交前跑 `--skip-builds`。

### Phase 0 — 口径固化与基线（1 天）

- 运行参考项目，截取 2D 在 z=2/5/8/12 的 1440×900 / 390×844 样张；导出 `MAP_PALETTE` 与 `buildStorybookMapStyle` 结构快照（43 层）；
- 截取当前 Flutter 探索（**暴露 low 档模糊现状**）、路线预览卡、专注页、存档回放页基线；记录当前探索页实际使用 `_prefetched(low)` 的证据；
- 记录参考 `DestinationPinCard` 2D/3D 状态截图（普通/选中/叠卡）与 `GlobeViewport` 的 Pin 投影/地平线淡出数值；
- 验证 NE2 与 OpenFreeMap 同源（已做 z2/3/1，可多取几片写入脚本断言）；确认 Web/native 字体与 CJK 渲染；
- 修订 `docs/explore-cinematic-globe-migration-plan.md`：2D 边界改为“全 App Storybook”，更新 §4.2 交接顺序与 §5.4 状态机（新 threshold/dissolve/Pin 规则），注明被本计划取代的旧假设；
- 产出：`docs/globe-baseline/a7/` 基线帧、结构快照、参数表。
- 退出条件：图层清单、源、色值、Pin 尺寸与交互口径确认；无待定口径。

### Phase 1 — Storybook 2D 样式全 App 落地（3–4 天）

- 任务：
  - 新增 `tools/port_storybook_style.mjs` 生成 `assets/mapstyles/storybook_light.json`（直接移植参考 43 层，不含 sprite/DEM/hillshade）；新增 `tools/check_storybook_style.mjs` parity 校验；
  - `style_registry.dart` 全局返回 `storybook_light`；新增 `StorybookMapPalette`、`MapSurfaceTokens`、`MapSpaceTokens`；attribution 更新与原生按钮处理；回退开关 `MAP_STYLE_FAMILY`；
  - **修复 `trail_map.dart:304-307` 主题切换重置**；主题切换不重建底图、不丢相机；`isDarkSurface` 保留推导；探索/预览禁用 rotate/tilt；非 active 占位色换陆色；
  - `trail_layers.dart`、`trail_map_layers.dart`、`trail_map_overlays.dart`、`trail_map_markers.dart`、`trail_map_offline.dart` 改亮色 Storybook 调色板与路线色；气泡/控件/聚合用 `MapSurfaceTokens`（球上控件用 `MapSpaceTokens`）；
  - `focus_extras.dart`、`focus_session_scene.dart` 的 3D 建筑/山体/天空渐变改亮色 Storybook；低画质档也走 Storybook；更新 `docs/focus-session-map-visual-redesign.md` 边界；
  - 更新涉及底图/轨迹色的 golden 基准；补主题切换/回退 `gomap` 深色可读性测试。
- 影响文件：`tools/port_storybook_style.mjs`、`tools/check_storybook_style.mjs`、`assets/mapstyles/storybook_light.json`、`lib/shared/map/*`、`lib/features/explore/ui/widgets/route_bubble.dart`、`lib/features/focus_session/ui/widgets/focus_session_scene.dart`、`lib/features/archive/ui/*`、`lib/features/explore/ui/widgets/route_detail_map_card.dart`、`test/golden/*`。
- 退出条件：浅色/深色 App 主题下，探索、路线预览卡、专注页、存档回放页全部显示亮色 Storybook；parity 通过；切换主题不重置地图；聚焦页轨迹层级清晰、对比度达标；离线回退不崩；无深色底图残留。

### Phase 2 — 交接公式、分档预热、状态机与首屏 3D 地球（4–5 天）

- 任务：
  - `globe_transition.dart`：参考公式（实时 lat、±82 夹取、DPR 清晰度、`handoffZoom = clamp(clarityZoom, fitZoom+0.35, fitZoom+0.85)`、单侧回滞 0.35）；更新 `globe_transition_test.dart`；补 fit/handoff 跨视口与 lat=60/82 测试；
  - `globe_renderer.dart` / `explore_map_shell.dart`：修正分档策略（非 `kIsWeb=桌面`，按视口/DPR/长宽比）；预热实际档位（不再固定 low）；首屏初始距离 `max(3.68, fit)`；立即挂载 `GlobeScene` 但异步加载与占位；`onError` 退出 globe、移除错误文字；
  - `explore_map_shell.dart`：首屏 `globe`、2D 按需预热/挂载、就绪门槛、`focusTarget` 编排、双向位姿同步（含退出阈值 `handoff-0.35` 与 78% 等价夹取语义）、550ms/750ms/滚轮累计防抖、resize/旋转处理、autoRotate 暂停规则；
  - 手势：探索模式统一手势层/跨阈值连续缩放（至少实现“过渡期间不切走手势”；能全量接管则更佳），补 widget/集成测试；
  - `globe_dissolve.dart`（或 `globe_scene.dart` 内纯状态类）+ `globe_scene.dart` / `space_background_painter.dart` / `cloud_layer.dart` / `atmosphere_layer.dart` / `aurora_layer.dart` / `ring_layer.dart` / `globe_labels.dart` / `border_layer.dart` / `globe_bloom.dart`：接入时间平滑溶解全层清单（含晨昏线/夜面/城市灯/大气/标签/国界/bloom/暗角/背景色）；`lightingMode` 三态在交接时归到日面；可选 `uHandoffFlat`；
  - 2D 标签淡入时序（避免双标签）；投影残差测量与必要的径向遮罩 A/B；
  - 补测试：状态机、阈值/回滞、溶解平滑与退出不瞬现、就绪门槛、失败回退、autoRotate、resize。
- 退出条件：
  - 冷启动探索页首屏为 3D 地球（无 2D 闪屏、无错误文字）；high/medium/low 按实际运行时档位在三视口下的中心匹配 ≤3px、无硬切/闪烁/星空瞬现；反向可打断且不抖；跨阈值手势连续（或已记录明确缺口）；
  - Web 走查三种昼夜模式与 lat=60 交接；`focusTarget` 定向路径正常；2D 未就绪不硬切；地球失败退化不空白。

### Phase 3 — Pin 卡（2D + 3D + 聚类）（3–4 天）

- 任务：
  - 新建 `MapPinCard`（版式/选中/叠卡/封面/占位/语义/文本缩放/禁用动效）；补 36 条路线短名（或 `shortName` 字段）与 ARB 文案 + pseudo/gen-l10n；
  - 屏幕空间聚类与碰撞规则（2D/3D 共用纯函数）；可见性/上限/优先级；交接连续（同一阈值、位置/选中一致）；
  - 2D 探索集成（替换端点标记、保留 `RouteBubble`、锚点统一）；3D 集成（投影/地平线淡出/遮挡/选中/气泡锚点/单击不飞 + 再次点击飞行）；
  - 处理选中态、视口边缘裁剪、与气泡/搜索胶囊/控件的避让；筛选/空态联动；
  - 补 Pin 卡 golden、投影/聚类/可见性纯函数单测、交接连续性测试；性能走查（36 路线 + 聚类）。
- 退出条件：2D/3D Pin 卡外观与参考一致（允许短名宽度适配并记录）；36 路线无堆叠/遮挡；点击选中与详情/飞行链路无回归；交接瞬间 Pin 不闪断；深色主题下卡片仍按亮色表面可读。

### Phase 4 — 全量验收、性能与文档（2–3 天）

- 任务：
  - Web 构建后跑缩放序列截图（z 2/2.5/3/5/8，1440×900、390×844、1000×700；浅色/深色 App 主题；day/fusion/night；lat=26/60）；跑结构 parity 与像素指标脚本；
  - 三端走查：探索页、路线详情预览、专注页、存档回放；有 Android/iOS 设备则补真机交接、DPR 清晰度、帧率/内存，无设备如实记录缺口；
  - 跑门禁 `node tool/run_gates.mjs --smoke` 与 `--skip-builds`（发布前全量 `node tool/run_gates.mjs`）；
  - 更新 `docs/explore-cinematic-globe-migration-plan.md`、`docs/focus-session-map-visual-redesign.md`、`focustrail_flutter/lib/features/explore/README.md`、`lib/shared/map/README.md`、`assets/mapstyles` 说明与 attribution（含 `Natural Earth II (CC0)`）；
  - 输出 `docs/globe-baseline/a7-report.md`（改动、结构 diff、对照帧、中心匹配/残差/颜色/标签/Pin 指标、性能、缺口）。
- 退出条件：§1.2 全部验收满足或缺口已在报告明确标注；工作区无回归。

---

## 6. 影响文件清单

| 文件 | 阶段 | 说明 |
|---|---|---|
| `tools/port_storybook_style.mjs`（新） | 0–1 | 从参考 `buildStorybookMapStyle` 生成 `storybook_light.json` |
| `tools/check_storybook_style.mjs`（新） | 0,4 | 43 层结构/表达式/源 parity 校验 |
| `focustrail_flutter/assets/mapstyles/storybook_light.json`（新） | 1 | 新底图样式（保留 gomap 作为回退） |
| `focustrail_flutter/pubspec.yaml` | 1 | 如新增样式资产需登记 |
| `lib/shared/map/style_registry.dart` | 1 | 全局样式解析、`StorybookMapPalette`/`MapSurfaceTokens`/`MapSpaceTokens`、attribution、回退开关、`isDarkSurface` |
| `lib/shared/map/trail_map.dart` | 1 | 修复主题切换 `_resetMapRuntime`；禁用 rotate/tilt；非 active 占位色；Pin 层宿主 |
| `lib/shared/map/trail_layers.dart` | 1 | 路线暖橙调色板、专注页颜色来源与对比度 |
| `lib/shared/map/trail_map_layers.dart` / `trail_map_overlays.dart` / `trail_map_markers.dart` / `trail_map_camera.dart` | 1,3 | 亮色表面 token、Pin 卡投影/宿主、控件与聚合 |
| `lib/shared/map/focus_extras.dart` | 1 | 专注页 3D 增强换色、`dark` 推导、低画质档 |
| `lib/shared/map/trail_map_offline.dart` | 1 | 离线回退亮色 Storybook |
| `lib/features/focus_session/ui/widgets/focus_session_scene.dart` | 1 | 专注页天空/地平线改亮色 |
| `lib/features/explore/ui/widgets/route_bubble.dart` | 1,3 | `MapSurfaceTokens`、与 Pin 卡避让 |
| `lib/features/explore/globe/globe_transition.dart` | 2 | 参考公式、实时 lat、±82、fit/clarity/handoff、回滞 |
| `lib/features/explore/globe/explore_map_shell.dart` | 2,3 | 首屏 3D、按需预热、状态机、手势所有权、autoRotate、Pin 层、气泡锚点 |
| `lib/features/explore/globe/globe_scene.dart` / `space_background_painter.dart` / `globe_labels.dart` / `border_layer.dart` / `cloud_layer.dart` / `atmosphere_layer.dart` / `aurora_layer.dart` / `ring_layer.dart` / `globe_bloom.dart` | 2 | 溶解全层参数、时间平滑、错误隐藏 |
| `lib/features/explore/globe/globe_renderer.dart` | 2 | 分档策略（视口/DPR/长宽比）、预热档位、DPR 清晰度 |
| `lib/features/explore/globe/globe_controller.dart` | 2 | lat 夹 ±82、autoRotate 交互暂停（必要时） |
| `lib/features/explore/globe/globe_dissolve.dart`（新，或并入 scene） | 2 | 溶解状态纯函数 |
| `lib/features/explore/controller/explore_controller.dart` | 3 | `selectRoute(focus:false)` / 选中不飞行 |
| 新增 `lib/shared/map/map_pin_card.dart` | 3 | Polaroid Pin 卡组件（2D/3D 共用） |
| `lib/l10n/arb/app_zh.arb` / `app_en.arb` / `app_ja.arb` / `app_zh_Hant.arb` + 生成物 | 3 | Pin/语义/聚合文案；执行 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n` |
| `assets/data/trail_landmarks.json`（或 `routes.json`） | 3 | 补全 36 条路线短名（避免重名） |
| `test/features/explore/globe_transition_test.dart` 等 | 2,3 | 公式、状态机、首屏、失败回退、手势、溶解、Pin 投影/聚类 |
| `test/shared/map/*`、`test/golden/*`、`docs/globe-baseline/a7/**` | 1–4 | 主题切换/回退、样式 golden、基准重拍与验收报告 |

---

## 7. 测试与门禁

1. **纯函数单测**
   - 公式正反算往返（1440×900、1000×700、390×844 × lat 0/26/60 × high/medium/low × DPR 1/2/3 的清晰度计算）；
   - `handoffZoom = clamp(clarity, fit+0.35, fit+0.85)` 的大小关系与边界；`handoff ≤ fit` 恒成立；medium/low 不反超 fit；
   - 实时 lat：构造模型后改变地球 lat=60 再求 zoom，与直接以 60 构造一致；Mercator/地球 lat ±82 夹取；
   - 阈值/回滞（进入 `handoff`、退出 `handoff-0.35`）、进入锁 550ms、冷却 750ms、滚轮累计 70px；
   - `GlobeDissolveState` 时间平滑：2D→3D 退出从 0 渐显，1→0 进 2D 不瞬变；`disableAnimations` 直接映射；
   - 首屏状态选择（含 fit > 3.68 的竖屏、3.68 > fit 的桌面、resize/旋转不误触交接）、focusTarget 路径；
   - Pin 卡纯函数：聚类/碰撞/上限/优先级/地平线 facing/遮挡/交接前后同集合与位置；
   - 路由短名唯一性（36 条无重复）、ARB key 存在性。
2. **Widget / Golden**
   - 探索页 Storybook 平面态（离线示意）、专注页、路线预览卡、存档卡；
   - `MapPinCard` 普通/选中/叠卡/文本缩放；
   - 主题切换不重建底图（`_styleLoaded`/相机保持）、`MAP_STYLE_FAMILY=gomap` 深色回退可读；
   - 说明：`flutter test` 无 GPU、无 MapLibre 平台视图；golden **不覆盖**参考 2D 样式与 `FragmentProgram` 地球视觉，只作壳层/离线示意回归；样式由 parity 脚本 + Web 截图验收，地球沿用 A6/Web 截图对拍。
3. **Web 视觉与交互走查（可复跑脚本）**
   - `flutter build web` 后启动本地服务，抓 1440×900、390×844、1000×700 缩放序列（地球全球 → z 2 → z 2.5 → z 3 → z 5）；浅色/深色 App 主题；day/fusion/night；lat=26 与拖动到 lat=60；
   - 结构 parity + 样式样张像素采样（中心/外围海陆色），与参考样张对比并输出指标；
   - 交接帧检查：opacity≈0.5 的帧无双海岸线/双标签/双 Pin；Pin 集合/位置/选中一致；星空不瞬现；背景海色连续；
   - 交互检查：跨阈值不松手、反向打断、550/750ms 锁定、自动旋转暂停、选中不飞行、再次点击飞行、筛选/空态；
   - 检查 console error、瓦片/字体/NE2 请求失败、样式重载；
   - 注意：Web 的 `maplibre_gl_web` 与原生 MapLibre Native 渲染（字体、栅格 opacity、表达式）可能不同，Web 通过不等于真机通过。
4. **回归范围**
   - 探索：搜索/筛选/气泡/详情/昼夜三态/回到全球/筛选空态/相机记忆；
   - 路线详情预览卡、专注会话（含队友/暂停/低画质档/文本缩放）、存档回放；
   - 离线回退与无 GPU 测试环境、gomap 回退开关、`EXPLORE_CINEMATIC_V1=false`。
5. **性能与资源**
   - 记录冷启动进入探索页首帧/地球首帧、交接过渡帧耗时、静置 CPU/GPU（ticker 停止）、内存（地球+2D 同驻留）；
   - Android/iOS 真机（如有）：DPR 清晰度（至少一台高 DPR 手机）、帧率、内存与 hybrid composition 手势；无设备时在 A7 报告如实标注缺口，不假称已验证。
6. **门禁命令**（在 `focustrail_flutter/` 下）
   - 日常：`node tool/run_gates.mjs --smoke`
   - 提交前：`node tool/run_gates.mjs --skip-builds`
   - 发布前：`node tool/run_gates.mjs`
   - i18n 改动后：`dart run tool/i18n.dart pseudo` + `flutter gen-l10n`（并在同一提交包含生成物）。

---

## 8. 风险与缓解

| 风险 | 说明 | 缓解 |
|---|---|---|
| 2D 样式“换了色的 GoMap” | `soft_light` 91 层与参考 43 层结构不同；重烘无法得到参考的图层层级/海岸晕/道路体系 | 直接移植 `buildStorybookMapStyle`；parity 脚本断言 43 层；样张并排比对 |
| 生产 3D 实际是 low 档 | `ExploreMapShell` 固定 low 预取并传入；A6 high/medium 结论不适用于生产 | Phase 0 暴露基线；Phase 2 修正分档策略与实际档位预热；A6 分档测试同步 |
| 交接阈值反超 fit | medium/low 清晰度距离可能 > 首屏整球适配距离，导致首屏/横屏直接 2D | `handoffZoom = clamp(clarity, fit+0.35, fit+0.85)`；首屏 `max(3.68, fit)`；跨视口单测 |
| 高 DPR 球体发糊 | 4K 是 day 上限；DPR2/3 下初始就可能 1.5–3× 放大，真机比 Web DPR1 软 | 清晰度按物理像素计算；尽早交接限制放大；评估移动中间档（4K day + 降档辅助，实测内存）；报告如实标注 |
| 方案 A 的 3D 滑行段短 | 桌面 high 从 3.68→2.70 仅约 0.65 zoom；静态贴图上限 | 明确写入决策/报告；不承诺 85%；若未来必须更长，作为球面瓦片/更高贴图的新决策 |
| 夜间/晨昏地球硬切亮 2D | 用户可切 night/fusion，而 2D 永远亮色 | 预演带把 terminator/nightWeight/城市灯/大气归到日面；三模式交接验收；必要时 `uHandoffFlat` |
| 透视 vs Mercator 双影 | 中心外 20°/30° 残差 23/53px，crossfade 会双海岸线/双文字 | 中心 ≤3px 验收 + 残差记录；实测 opacity 0.5 帧；必要时径向遮罩（中心先）或缩短淡出；不宣称全屏无缝 |
| 退出 2D 时星空瞬现 | 若溶解直接按 zoom 计算，`handoff-0.35` 处 target=1 会瞬弹 | `GlobeDissolveState` 时间平滑，进入 3D 先置 0；2D 期冻结状态；补单测 |
| 跨阈值手势断触 | 切换 `mapGesturesEnabled` 后已按下指针不进入新 recognizer，双指缩放卡住 | 统一手势层驱动；最低要求过渡期不交给 MapLibre 直至抬手；列为验收项而非默认通过 |
| 2D 允许旋转/倾斜 | 回 3D 时 globe 无 bearing/pitch，中心与朝向跳变 | 探索/预览禁用 rotate/tilt（对齐参考）；专注/回放保持顶视 |
| 自动旋转导致中心漂移 | 滚轮/选中时仍在转，交接中心与触发时不一致 | 交互/选中/预演带/交接暂停 autoRotate，交互后不自动恢复 |
| 主题切换后地图失效 | `trail_map.dart:304-307,414` 清空 controller，key 不变不再 `onMapCreated` | 仅在 styleString/variant 变化时重置；补 widget 测试 |
| 2D 样式未就绪/失败 | 交接时 style 还在加载会淡出到空白/旧相机；失败无离线 painter | 按需预热 + 就绪门槛；未就绪保持 globe；超时/失败回退离线示意；移除调试错误文案 |
| Pin 卡空档与堆叠 | 3D 在 z≈3 显示、2D 到 z=5 才显示；36 路线成簇（多洛米蒂/犹他/日本/中国） | 2D/3D 同一阈值与同一屏幕空间聚类；簇用参考叠卡 `N 条`；交接同集合/位置/选中 |
| Pin 短名与点击语义 | 路线名 8–12 字放不下 38px；`selectRoute` 必飞 z9，3D 无法停留选中 | 补 36 条短名/放宽卡宽；`selectRoute(focus:false)` 单击只选中，再次点击/气泡/双击才飞 |
| 焦点页视觉身份与可读性 | 从“中性灰纸 + 墨线”改为 Storybook 暖底橙线，进度段/3D 地形对比需重验 | 保留 `FocusTrailMetrics` 线宽/光晕分层；新增对比度/色觉验收；更新专注页文档 |
| golden 不能验证样式 | 平台视图与 FragmentProgram 不进 golden | 样式用 parity 脚本 + Web 截图/指标；golden 只覆盖壳层/离线示意 |
| `gomap` 回退深色不可读 | `isDarkSurface` 写死 false / 地图内浮层全亮 | 保留 variant 推导；`MapSurfaceTokens` 与 `MapSpaceTokens` 按 spec 选择；回退专项测试 |
| 外部服务与合规 | OpenFreeMap/NE2 域名、署名；2D 标签边界表述 | 用现有源（NE2 已核验同源）；attribution 补 `Natural Earth II (CC0)`；沿用港澳台/边界合规检查并写入 A7 报告 |
| 工作区已有大量未提交改动 | 本轮只改文档；实施时可能与其他在途改动冲突 | 按文件粒度改动，不回滚无关变更；先读后改；每阶段跑门禁 |

---

## 9. 实现口径（细节默认值，不阻塞开工）

- **首屏相机**：`lat=26, lon=74, distance = min(6.2, max(3.68, _fitDistance))`；`_fitDistance` 半径取 `0.45 × min(viewport)`。
- **交接阈值**：`handoffZoom = clamp(zoomForDistance(d_clarity), fitZoom + 0.35, fitZoom + 0.85)`；进入 2D 于 `zoom ≥ handoffZoom`；退出 3D 于 `zoom ≤ handoffZoom − 0.35`；`d_clarity` 按 `DPR` 物理像素与 day 贴图宽度计算；`φ` 夹 ±82。
- **2D 预热**：`zoom ≥ handoffZoom − 0.8` 或首次手势时挂载；交接前要求 `_styleLoaded` + 首帧；未就绪保持 3D；超时/失败走离线回退。
- **预演溶解**：`spaceKeep` 目标 `1 - smoothstep(zoom, handoff−0.35, handoff)`，`k≈6.5`（背景色 `k≈5.5`）；退出 2D 进入 3D 时 state 置 0；覆盖 §4.2.3 全层；`disableAnimations` 直接映射。
- **2D 可见路线 Pin 卡**：从交接点起与 3D 使用同一可见性/聚类规则（屏幕空间 64–72px 贪心聚类，叠卡 `N 条`）；视口上限 12（簇计 1）；3D 上限 8（含选中）；低 zoom 保留区域聚合胶囊。
- **3D 可见路线 Pin 卡**：`facing` 淡出 `smoothstep(0.16, 0.36)` + `occludedByEarth`；距离 ≤ `handoffDistance + 1.2` 或选中态可见；未选中在有选中项时 0.26（3D）/0.34（2D）。
- **Pin 卡交互**：单击选中（不飞行、暂停 autoRotate）；再次点击/气泡/双击 → 先完成交接再 flyTo z=9/详情；地图空白清空选中；卡片文本随系统缩放但 clamp，点击区 ≥44×44。
- **Pin 卡 meta**：单路线显示本地化 `distanceKm`；聚合卡显示 `{count} 条`；短名优先用新补的路线短名（2–4 字，唯一），可适度放宽卡宽并记录与参考 38px 的偏差。
- **地图内表面 token**：2D 亮面用 `MapSurfaceTokens`（白/纸色底、`#2f3d48` 墨、`#586975` 次墨、`#fbbf24` 选中）；3D 深空用 `MapSpaceTokens`（沿用 `DesignTokens` 深色/现有球上控件）；跨交接的 Pin/气泡保持亮面；页面 chrome 沿用 `DesignTokens`。
- **特性开关**：`MAP_STYLE_FAMILY=gomap` 回退底图（含 `isDarkSurface` 推导与 token 自洽）；`EXPLORE_CINEMATIC_V1=false` 回退纯平面探索；两者互不依赖。
- **无相机/无 GPU 环境**：离线示意层使用 Storybook 调色板；不因平台视图缺失改变样式逻辑。

---

## 10. 工作量粗估

| 阶段 | 工作量 | 说明 |
|---|---|---|
| Phase 0 口径与基线 | 1 天 | 参考样张、结构快照、当前 low 档证据、旧文档边界 |
| Phase 1 Storybook 全 App 换肤 | 3–4 天 | 43 层样式移植、registry/token、主题重置修复、专注页、golden |
| Phase 2 交接与首屏 3D 地球 | 4–5 天 | 公式/分档/预热、溶解全层与时间平滑、手势、标签、就绪门槛、失败回退、测试 |
| Phase 3 Pin 卡 | 3–4 天 | 组件、36 短名、聚类、2D/3D 投影、选中/气泡锚点、ARB、测试 |
| Phase 4 验收与文档 | 2–3 天 | parity/像素/交接序列、门禁、A7 报告、旧文档更新 |
| **合计** | **约 13–17 个工作日** | 不含真机环境补齐与额外视觉调参；若要做“全量接管探索手势”与径向遮罩 A/B，取上限 |

---

## 11. 决策记录

| 日期 | 决策 |
|---|---|
| 2026-12-24 | 以星图地球参考项目作为全 App 2D 样式与 3D↔2D 交接的参考真源 |
| 2026-12-24 | 全 App 地图统一使用参考项目的 2D Storybook 样式 |
| 2026-12-24 | 2D 地图始终亮色，不做深色 2D 变体 |
| 2026-12-24 | 探索页首屏默认进入 3D 地球（全球态） |
| 2026-12-24 | 采用方案 A：不引入球面瓦片流送，按贴图档位在清晰极限处交接 |
| 2026-12-24 | 先移植视觉样式 + Pin 卡；不移植参考项目的其他交互与面板 |
| 2026-12-24 | 暂不增加 2D/3D 手动切换按钮 |
| 2026-12-24（v2 复核） | 2D 样式**直接移植**参考 43 层 `buildStorybookMapStyle`，不再以 `soft_light` 重烘代替；保留 `gomap_*` 回退 |
| 2026-12-24（v2 复核） | 首屏距离取 `max(3.68, fit)`；`handoffZoom = clamp(clarity, fit+0.35, fit+0.85)`；交接公式用实时 lat、±82 |
| 2026-12-24（v2 复核） | 预演溶解覆盖晨昏线/夜面/城市灯/标签/国界/bloom，并做时间平滑；退出 2D 从 0 渐显 |
| 2026-12-24（v2 复核） | 探索模式统一手势所有权，2D 禁用 rotate/tilt；交互/选中/交接暂停自动旋转 |
| 2026-12-24（v2 复核） | 修正地球分档与预热（不再固定 low、Web 不再一律桌面）；主题切换不重置地图 |
| 2026-12-24（v2 复核） | Pin 卡 2D/3D 同一可见性与屏幕空间聚类，交接连续；单击只选中不飞行，再次点击/气泡才飞 |
| 2026-12-24（v2 复核） | 2D 浮层（亮面）与 3D 浮层（深空）token 分离；`isDarkSurface` 保留 variant 推导 |
| 2026-12-24（执行） | Phase 0–1 落地：`storybook_light.json`（43 层，`tools/storybook_style.mjs` 生成 + `check_storybook_style.mjs` 含 `--reference` parity）；`storybook_light` 为默认变体，`gomap` 仅回退 |
| 2026-12-24（执行） | 主题切换不再 `_resetMapRuntime`（按解析变体比较）；探索/预览/足迹禁用旋转与倾斜；非 active 占位色改底图陆色 |
| 2026-12-24（执行） | 专注页地形/建筑/打光改暖色 Storybook；无 `building-3d` 时自建 `focus-buildings` 拉伸层 |
| 2026-12-25（执行） | Phase 2：交接改参考中心地表公式（实时 lat、±82、DPR 清晰度、`handoffZoom=clamp(clarity, fit+0.35, fit+0.85)`、单侧回滞 0.35）；`GlobeDissolveState` 时间平滑并覆盖空间/极光/环/云/大气/晨昏线/夜面/城市灯/国界/标签/bloom；首屏 3D、2D 按需挂载 + 就绪门槛、550/750ms 与滚轮 70px 防抖、autoRotate 暂停、失败同尺度退化 |
| 2026-12-25（执行） | Phase 2 分档修正：`kIsWeb` 不再等于桌面；按物理短边/长边 + 平台选档；day 贴图宽度参与清晰度计算 |
| 2026-12-25（执行） | Phase 3：`MapPinCard` + `map_pin_layout` 纯函数；2D 走 `TrailMarkerKind.pinCard`、3D 走 `GlobeProjection`；2D/3D 同一 68px 聚类与上限（12/8）；`selectRouteOnly` 单击只选中；补全 36 条短地名与 4 语 ARB |
| 2026-12-25（执行） | Phase 4 部分：`--smoke`/`--skip-builds` 通过、golden 按首屏基线重拍、迁移计划 §5.4 与 B4 状态更新、`docs/globe-baseline/a7-report.md` 落地；Web 截图/像素指标/真机仍为缺口 |

---

## 12. 是否最优解（结论）

**结论：在 0 节已确认约束（不引入球面瓦片、2D 永远亮色、首屏 3D、不做手动切换按钮、只移植样式 + Pin 卡）下，方案 A 是最合理的工程解，但初稿不是最优实现；v2 修正后才能成立。**

| 方案 | 做法 | 收益 | 代价/边界 | 判定 |
|---|---|---|---|---|
| **A（本计划）** | 静态分档贴图 + 中心尺度匹配交接 + 时间平滑溶解 + 同套 2D 样式与 Pin | 无新渲染引擎/瓦片流送；2D 可 1:1 复刻参考；交接 ≤0.65–0.85 zoom 滑行段内可控 | 3D 滑行段短（桌面 high 约 0.65 zoom）；高 DPR 下贴图偏软；透视 vs Mercator 外围残差需遮罩/时序处理；达不到参考 85% 深度 | **采用（v2 校准后）** |
| B：追参考 85% + 球面瓦片/矢量流送 | 球面实时瓦片/客户端重绘 | 深度滑行、交接细节更足 | 与决策 4 冲突；实现/维护成本倍增（参考用 Three.js 客户端 PBF 重绘，Flutter 无对应栈）；本迭代不做 | 不采用，留作未来升级路径 |
| C：直接把参考 React 应用 WebView 嵌入 | 原样复用 | 视觉一致最快 | 与“原生 TrailMap/下线 WebView 3D 栈”架构冲突；交互/主题/性能/离线不可控；已否决 | 不采用 |
| D：提高 3D 贴图（8K/多级） | 8K equirect 或局部高清贴图 | 延长 3D 滑行、减轻糊 | 8K RGBA ≈128 MiB（含 mip 更高），超 A6 预算；Web/移动不可行；局部贴图需球面映射与动态切换，复杂 | 不采用；可评估移动 4K day 中间档 |

**v2 相对初稿必须修正的核心（已写入上文）**：
1. 2D 样式必须**直接移植参考 43 层**，而不是给 GoMap 重上色——这是“2D 形式完美移植”的必要条件；
2. 交接阈值必须满足 `handoffZoom = clamp(clarity, fit+0.35, fit+0.85)`，首屏距离保留参考 3.68，并修正实际档位（当前生产是 low 1K）——这是“首屏 3D 不误触、清晰度符合预期”的必要条件；
3. 预演溶解必须覆盖**晨昏线/夜面/城市灯/标签/国界/bloom**并做**时间平滑**、退出不瞬现——这是“夜间模式/反向缩放/标签不双影”的必要条件；
4. 手势统一所有权、禁用 2D 旋转/倾斜、自动旋转暂停、2D 就绪门槛与失败回退——这是“过渡优秀流畅、不卡死/不空白”的必要条件；
5. Pin 卡 2D/3D 同一阈值与聚类、交接连续、单击不飞行、补全 36 条短名——这是“Pin 卡可选中、交接不闪断、36 路线不堆叠”的必要条件；
6. 投影残差与高 DPR 清晰度必须如实定义验收与缺口（中心 ≤3px，外围记录 + 遮罩/时序处理），不能宣称全屏无缝。

若未来把“3D 滑行段更长、交接深度接近参考 85%”提升为一等目标，需重新评估方案 B（球面瓦片/矢量流送）或方案 D（更高贴图），届时再修订决策 4；在此之前，v2 是当前约束下的最优可行解。
