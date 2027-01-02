# explore（探索）

对应设计原型：`design-demo/index.html` 的探索页；旧 React 版组件已删除，不是当前工程。

## 边界

- `ui/explore_view.dart`：探索页编排壳（目录加载、手势让位 chrome、浮层叠放与入口路由）。
- `ui/route_detail_sheet.dart`：全屏路线详情（覆盖层由 `OverlayController` 驱动）。
- 已拆 section（B8d，位于 `ui/widgets/`）：
  - `explore_map_section.dart`：2D `TrailMap` / 3D `ExploreMapShell` 底图装配与相机目标映射；
  - `explore_search_capsule.dart` + `explore_search_entrance.dart`：搜索/筛选入口胶囊与搜索面板入场动画（搜索面板本体在 `explore_search_panel.dart`）；
  - `explore_bubble_overlay.dart`：选中路线内联气泡与纯函数位置计算 `resolveExploreBubbleLayout`；
  - `explore_filter_sheet.dart`：筛选与图例底部抽屉（区域预设与路线结果列表收在搜索面板内）；
  - `roam_places_section.dart`：搜索面板「漫游地点」横向地点卡（`Key('roam-place-card-<id>')`，受 `ROAM_MODE_ENABLED` 门控）；
  - `roam_place_sheet.dart`：漫游地点卡底部抽屉（简介/标签/最佳时段、时长 5–90 分钟 5 步进、计时模式、目标里程、开始漫游）；开始后关闭抽屉并打开 `RoamDepartureConfigOverlay`。
- `controller/explore_controller.dart`：瞬态筛选/选中/视野状态 + 纯函数筛选；漫游选中态 `selectedRoamPlaceId` / `roamHighlightVisible`（默认 true），`selectRoamPlace` 清路线选中并飞往地点中心（zoom 12.5），`clearRoamSelection` / `setRoamHighlightVisible`；路线选中/清除/预设跳转同时清漫游选中（互斥）。

## B9 交互与可读性（2027-01）

- 搜索胶囊高 48dp，搜索 / 筛选热区 ≥44dp；搜索面板为固定搜索行 + 可滚动 `CustomScrollView`，区域预设横向滚动，结果行 72dp + 48px 白框缩略图，空态含「清除搜索与筛选」；搜索展开时 `AppShell` 的 Esc / Android 返回先 `closeSearch()`。
- 筛选抽屉 chip / 重置按钮均 ≥44dp，chip 组与图例用 `Wrap`（图例文本 `Flexible` 换行）；漫游地点卡使用语义色（无硬编码琥珀 / 发光），卡片与地点抽屉支持 200% 滚动。
- 路线详情全量语义字阶与语义 token，返回 44dp / 底部 CTA 48dp；200% 下标题、指标、进度/成就卡与锁定提示可换行；缺失路线显示图标 + 标题 + 说明空态。
- `resolveExploreBubbleLayout` 使用实际气泡宽高避让；`MapPinCard` 不再钳制文本缩放（>1.3× 短名与 meta 上下排布，`maxCardWidthFor` 供 2D/3D 贴边钳制复用）；地图标签 / 漫游标签 / 聚合 / 队友名 / 离线 chip 统一 ≥11px 语义字阶。
- 证据与 200% 检查见 [ui-ux-explore-2027-01.md](../../../../docs/review/ui-ux-explore-2027-01.md)。

## 漫游入口（M2）

- 2D 地图：`ExploreMapSection` / `ExploreMapShell` 把 `roamPlaces`、`roamPlaceLabels`、`selectedRoamPlaceId`、`onSelectRoamPlace` 透传给 `TrailMap`；探索模式在 `kRoamPlaceNameMinZoom` 以上显示琥珀光晕 + 地点名，远缩放按 120px 聚合为胶囊簇；离线示意用 `Key('roam-marker-<id>')` 渲染可点击标记。
- 3D 地球高亮为 M2b 可选，本批未做；`ExploreView` 在 `kRoamModeEnabled && state.roamHighlightVisible` 时读取 `roamPlacesProvider`。
- 地点文案走 `shared/l10n/roam_place_copy.dart`（按 id 查 ARB，未知回退 JSON 字段）；开关 `--dart-define=ROAM_MODE_ENABLED=false` 可隐藏入口。

## 依赖

- 只通过 `data/providers.dart` 读取目录/treks/settings/unlock/漫游地点（`roamPlacesProvider`），通过
  `FocusStore.selectOrResumeRoute` / `restartCompletedRoute` 写 trek。
- 地图统一使用 `shared/map/trail_map.dart`，不直接使用 `maplibre_gl`。

## 3D 地球（flutter_scene）

- 子模块说明见 [globe/README.md](globe/README.md)。
- `globe/` 是探索页写实地球的 Flutter 原生实现，3D 引擎为 `flutter_scene`（`.fmat` 材质）：
  地球 / 云 / 大气、极光 / 行星带 / 尘粒、星场 / 星云 / 流星、Bloom / 暗角、NE 50m 国界 / 海岸线 + 大洲大洋标签。
- 产品入口：`explore_map_shell.dart`。A7 起：
  - **首屏即 3D 全球态**，2D `TrailMap` 不挂载；缩放到 `handoffZoom − 0.8` 或开始手势时
    才按当前球体位姿预热挂载（`jumpTo`，被地球盖住）。
  - 交接阈值由 `globe_transition.dart` 按参考中心地表公式 + 实时相机 lat 计算：
    `handoffZoom = clamp(clarityZoom, fitZoom+0.35, fitZoom+0.85)`；
    进入 2D 于 `handoffZoom`、回 3D 于 `handoffZoom − 0.35`（单侧回滞）。
  - 预演带由 `globe_dissolve.dart` 驱动：空间装饰 → 极光/环/尘粒 → 云/大气 → 球面 → bloom
    按 `spaceKeep` 时间平滑退出，同时把晨昏线/夜面/城市灯压到日面；2D 期冻结，回 3D 从 0 渐显。
  - 2D 未就绪（样式 + 首帧）时保持地球，就绪后自动完成；地球失败同尺度退化 2D（不显示调试文字）。
  - 探索模式禁用 2D 旋转/倾斜；自动旋转在拖动/滚轮/选中/预演带内暂停且不自动恢复。
- Pin 卡：`shared/map/map_pin_card.dart`（Polaroid 版式）+ `map_pin_layout.dart`（2D/3D 共用的
  屏幕空间聚类/可见性）；2D 通过 `TrailMarkerKind.pinCard` 渲染，3D 由 `explore_map_shell`
  的 `_GlobePinLayer` 用 `GlobeProjection` 投影。单击只选中（`selectRouteOnly`），不飞行。
  性能计划 1.2 起：3D Pin 层按 routeId 复用卡片子树（每帧只算聚类/位置/透明度，透明度 1/64 量化，
  `RepaintBoundary` 在 `Opacity` 之内），`MapPinCard` 的文本宽度按 (文案, 样式, 缩放) 缓存。
- 性能（[第一性原理计划](../../../../docs/explore-globe-performance-first-principles-plan.md) Phase 1）：
  `ExploreController.chromeHidden` 是独立 `ValueNotifier`（拖动让位只通知底栏与地图 section，不重建 `ExploreView`）；
  搜索胶囊用 0.94 不透明实色（不再叠 `BackdropFilter`）；`GlobeController.pose` 承载每帧位姿；
  产品壳层的地球走 `SceneRenderMode.onDemand`（`EXPLORE_GLOBE_ON_DEMAND=false` 可回退）。
- 性能（Phase 3，像素预算/自适应/回退）：`globe_pixel_budget.dart` 按物理像素预算
  `min(1, sqrt(2.6 MP / physicalPixels))` 降内部渲染比例（1440×900@DPR1 不降，DPR2 → 0.708），
  交互期（拖动/缩放/滚轮）临时 ×0.75、停手 200 ms 恢复；`globe_adaptive_quality.dart` 按滑动窗口
  帧时间迟滞降级（FXAA → renderScale → 非核心层 → low 纹理档，最低档仍慢则退化 2D）；
  启动时 `globe_env_probe*.dart` 探测 WebGL2/软件渲染（无 WebGL2 直接 2D，软件渲染 DPR1 + low 档）；
  视口/DPR 变化防抖 350 ms 重算纹理档。开关：`EXPLORE_GLOBE_PIXEL_BUDGET=0`、
  `EXPLORE_GLOBE_INTERACTION_SCALE=false`、`EXPLORE_GLOBE_ADAPTIVE_QUALITY=false`、`EXPLORE_GLOBE_ENV_PROBE=false`。
- 性能基准与门禁（Phase 4）：`npm run perf:globe`（POC release 后评估冷启动 + 4 视口交互矩阵，对比
  `docs/globe-baseline/b7/perf/perf-gate-baseline.json`；nightly/手动见 `.github/workflows/globe-perf.yml`）；
  产品壳层矩阵 `node tools/benchmark-globe-shell.mjs --no-probe`。数据/报告在 `docs/globe-baseline/b7/`
  （§11 记录壳层 DPR1 33 ms p95 与自适应质量误降级两项未达标）。
- 特性开关：`--dart-define=EXPLORE_CINEMATIC_V1=false` 回退纯平面（`kExploreCinematicV1`）。
- 对拍入口为 `lib/dev/globe_scene_poc_main.dart`（`flutter run -d chrome -t lib/dev/globe_scene_poc_main.dart`，支持 `lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/borders/stars/meteors/dust/tier/frozen/time/progressive/cloudmap/spacemap/pixelbudget/dprcap/adapt/interact` 同参）。
- 进度、偏差与后续批次见 `docs/explore-globe-route-a-fidelity-plan.md` / `docs/explore-cinematic-globe-migration-plan.md`；
  对拍基准帧与每批报告在 `docs/globe-baseline/`，A7 交接与 Pin 卡报告见 `docs/globe-baseline/a7-report.md`。

## 已知偏差

- 栅格底图 A 档回退、CJK 标签走 Flutter 覆盖层、回放/提示语义等见
  `docs/flutter-migration-plan.md` 附录 A 第 24–34 条。