# shared/map（地图共享层）

Phase 4 起所有地图能力集中于此，feature 只允许组合 `TrailMap`。

| 文件 | 职责 |
|---|---|
| `trail_map.dart` | 五模式地图组件；平台视图 / 离线示意图双路径；图层、标签、工具条；专注相机跟随 |
| `focus_extras.dart` | 专注页 3D：tilt/缩放/位姿、terrarium DEM、hillshade、color relief、打光、地平线渐变、专注轨迹常量 |
| `style_registry.dart` | 底图解析（默认亮色 `storybook_light`，`MAP_STYLE_FAMILY=gomap` 回退 GoMap）；轨迹/专注调色板；`MapSurfaceTokens`（2D 亮面）/`MapSpaceTokens`（3D 深空） |
| `map_pin_card.dart` | 探索页 Polaroid 照片 Pin 卡（2D/3D 共用；46/54 照片、amber 选中、叠卡 `N 条`） |
| `map_pin_layout.dart` | Pin 屏幕空间聚类/可见性/短名/里程纯函数（可单测） |
| `map_label_localization.dart` | 把 App locale 归一到 Storybook 4 语言底图样式变体键（纯函数） |
| `tile_source_config.dart` | 栅格瓦片源抽象（默认 A 档关闭，`FOCUSTRAIL_RASTER_TILES` 开启） |
| `map_session.dart` | 预热、相机记忆、实例登记（单实例软约束） |
| `trail_layers.dart` | GeoJSON 构造、里程碑/图钉/标签数据（纯函数，可单测）；漫游地点标记 `TrailMarkerKind.roamPlace` / `roamCluster`、`buildRoamPlaceMarkers`、`kRoamPlaceNameMinZoom = 6.0`；漫游轨迹 `buildRoamLayerPayloads`（只保留已走段） |
| `viewport_route_filter.dart` | 视野包围盒、可见路线、`fitBounds` 相机数学 |
| `map_runtime_io.dart` / `_web.dart` | 平台视图可用性探测（测试/桌面回退） |

## 6 个 part（`trail_map.dart` 的 `part`，保持结构）

`trail_map.dart`（740 行）通过 `part` 拆出 6 个职责文件；它们共享 `_TrailMapState`，不是独立库：

| part | 职责 |
|---|---|
| `trail_map_layers.dart` | 图层装配：GeoJSON 轨迹三层与符号层的安装/同步（`_installLayers` 等） |
| `trail_map_camera.dart` | 相机：flyTo/follow/聚焦相机、可见路线调度、专注顶视相机位姿 |
| `trail_map_labels.dart` | 投影/标签：墨卡托投影、投影标定、标签定位与刷新 |
| `trail_map_markers.dart` | 覆盖层装配：点击处理、提示、marker 组装与飞行 |
| `trail_map_overlays.dart` | 覆盖层 widget：徽标/图钉/徒步者/队友/聚合簇/控件等自绘组件 |
| `trail_map_offline.dart` | 离线示意：无平台视图时的自绘回退（单测/桌面/样式失败） |

> 拆分原则：按变更原因拆 section/extension，不改变 `TrailMap` 外部构造契约（见 [docs/contracts/trail-map.md](../../../../docs/contracts/trail-map.md)）。

## 约束

- 运行期只新增 `trail-*` / `focus-*` / `hiker-*` 图层；样式层调色在构建期完成。
- 底图地名按 App locale 选择 4 份静态样式资产（`storybook_light.json` 简体基线 + `_zh_Hant` / `_en` / `_ja`），由 `MapStyleRegistry.resolve(locale:)` 纳入样式变体；`map_label_localization.dart` 负责 locale 归一，字段优先级与 `/` 并列双名清洗真源在 `tools/storybook_style.mjs` 的 `MAP_LABEL_NAME_FIELDS`，由 `port_storybook_style.mjs` 落盘、`check_storybook_style.mjs` 校验。
- 底图默认 `assets/mapstyles/storybook_light.json`（43 层，参考 `buildStorybookMapStyle`
  直移植，`tools/storybook_style.mjs` 生成、`check_storybook_style.mjs` 校验）；
  `gomap_*` / `soft_*` / `nav_*` 保留为回退。2D 永远亮色，深色主题不换底图。
- 主题切换只在解析出的 `variant` 真变化时重建运行时（`trail_map.dart` 的 `_resolvedVariant`），
  否则清空 controller 且 key 不变会导致样式加载超时。
- 探索/预览/足迹模式禁用旋转与倾斜（`pitch 0 / bearing 0`），避免回 3D 丢姿态；
  专注/回放保持既有顶视。
- 同一时刻最多一个 `active` 的 `TrailMap`；`active=false` 时不挂载平台视图。
- 单测环境（`FLUTTER_TEST=true`）一律走离线示意图层。
- 漫游地点标记（M2，仅探索模式 2D）：`TrailMap` 的 `roamPlaces` / `roamPlaceLabels` / `selectedRoamPlaceId` / `onSelectRoamPlace`；放大后琥珀光晕 + 地点名，远缩放按 120px 屏幕距离聚合为胶囊簇（点击飞往簇中心）；离线示意用 `Key('roam-marker-<id>')` 渲染可点击标记。3D 地球高亮为 M2b。
- 专注页相机（B4 顶视）：`tilt 0`、`bearing 0`、center 锁当前位置；方向由化身箭头表达；`easeCamera(linear)` 平滑跟随，暂停时冻结。总览与探索页同为 2D 顶视。
- 漫游追尾相机（M3，`roamMode: true` + `roamZoom`）：`FocusCamera.roamPositionFor` 以角色位置为 target、前进方向为 bearing（`resolveRoamBearing` 最短角）、tilt 50；`lockViewAngle` 禁用旋转/倾斜；`buildRoamTrack` 跳过 Catmull-Rom 加密；`buildRoamLayerPayloads` 只画已走轨迹；离线示意只画已走轨迹 + hiker。`roamZoomForRadius`：≤350 m→15、≤600 m→14.6、≤900 m→14.3、否则 14。
- `AnimationQuality.low` → `soft_*` + hillshade；不画 extrusion/光晕/脉冲（附录 A）。
- 方案 A 视觉见 `docs/focus-session-map-visual-redesign.md`：墨线 + halo + 朝向化身 + 尾迹，地形退成中性灰纸。

## Phase 5 交付

- `FocusCamera`：按官方里程分档缩放（12.4–14.0）与位姿。
- `installFocusExtras`：`focus-dem`（terrarium）+ `focus-color-relief` + `focus-hillshade` + `setLight`；`building-3d` 可见性随画质切换；任一步失败仅降级该步。
- `FocusHorizonBand`：`setSky` 不可用时的地平线渐变模拟。
- `trail_map.dart` 专注分支：`nav_*` 样式、蓝色信标、轨迹光晕/描边、相机跟随与暂停冻结。