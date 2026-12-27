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
  - `roam_place_sheet.dart`：漫游地点卡底部抽屉（简介/标签/最佳时段、时长 5–90 分钟 5 步进、计时模式、目标里程、看实景、开始漫游）；开始后关闭抽屉并打开 `RoamDepartureConfigOverlay`。
  - `social_scenery_button.dart` + `social_scenery_sheet.dart`：路线详情（标题块下方）与漫游地点卡（开始漫游上方）的「看实景」入口与平台面板；平台按 `countryCode` 排序（国内：小红书/抖音/哔哩哔哩/Instagram/TikTok/YouTube；海外相反），点击按平台策略走 App/Universal Link → Web 兜底，失败复制关键词并 toast，面板底部常驻「复制关键词」。
- `controller/explore_controller.dart`：瞬态筛选/选中/视野状态 + 纯函数筛选；漫游选中态 `selectedRoamPlaceId` / `roamHighlightVisible`（默认 true），`selectRoamPlace` 清路线选中并飞往地点中心（zoom 12.5），`clearRoamSelection` / `setRoamHighlightVisible`；路线选中/清除/预设跳转同时清漫游选中（互斥）。
- `controller/social_keywords_provider.dart`：加载 `assets/data/social_keywords.json`（`SocialKeywordsLoader`），供「看实景」入口解析关键词；加载失败回退名称。

## 漫游入口（M2）

- 2D 地图：`ExploreMapSection` / `ExploreMapShell` 把 `roamPlaces`、`roamPlaceLabels`、`selectedRoamPlaceId`、`onSelectRoamPlace` 透传给 `TrailMap`；探索模式在 `kRoamPlaceNameMinZoom` 以上显示琥珀光晕 + 地点名，远缩放按 120px 聚合为胶囊簇；离线示意用 `Key('roam-marker-<id>')` 渲染可点击标记。
- 3D 地球高亮为 M2b 可选，本批未做；`ExploreView` 在 `kRoamModeEnabled && state.roamHighlightVisible` 时读取 `roamPlacesProvider`。
- 地点文案走 `shared/l10n/roam_place_copy.dart`（按 id 查 ARB，未知回退 JSON 字段）；开关 `--dart-define=ROAM_MODE_ENABLED=false` 可隐藏入口。

## 依赖

- 只通过 `data/providers.dart` 读取目录/treks/settings/unlock/漫游地点（`roamPlacesProvider`），通过
  `FocusStore.selectOrResumeRoute` / `restartCompletedRoute` 写 trek。
- 地图统一使用 `shared/map/trail_map.dart`，不直接使用 `maplibre_gl`。
- 社交平台外跳统一走 `shared/social/social_launcher.dart`（`url_launcher`），不直接调用 `launchUrl`；关键词与 URI 构造在 `domain/services/social_link_builder.dart`。

## 3D 地球（路线 A）

- 子模块说明见 [globe/README.md](globe/README.md)。
- `globe/` 是探索页写实地球的 Flutter 原生分层实现：球体 shader、云 / 大气、
  极光 / 行星带 / 尘粒、星场 / 星云 / 流星、外晕 / 暗角、NE 50m 国界 / 海岸线 + 大洲大洋标签。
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
- 特性开关：`--dart-define=EXPLORE_CINEMATIC_V1=false` 回退纯平面（`kExploreCinematicV1`）。
- 对拍入口已移至 `lib/dev/globe_poc_main.dart`（`flutter run -d chrome -t lib/dev/globe_poc_main.dart`，支持 `lat/lon/dist/sun/sunLat/lighting/clouds/aurora/rings/borders/labels` 同参）。
- 进度、偏差与后续批次见 `docs/explore-globe-route-a-fidelity-plan.md` / `docs/explore-cinematic-globe-migration-plan.md`；
  对拍基准帧与每批报告在 `docs/globe-baseline/`，A7 交接与 Pin 卡报告见 `docs/globe-baseline/a7-report.md`。

## 已知偏差

- 栅格底图 A 档回退、CJK 标签走 Flutter 覆盖层、回放/提示语义等见
  `docs/flutter-migration-plan.md` 附录 A 第 24–34 条。