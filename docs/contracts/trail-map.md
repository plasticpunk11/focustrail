# 契约：TrailMap 地图组件

> 基线：`1a341fa`（2026-12-25）；2026-12-27 增补漫游地点参数（M2）与漫游追尾相机参数（M3）。源码真源：`focustrail_flutter/lib/shared/map/trail_map.dart`（含 6 个 part）。
> 相关：[architecture.md](../architecture.md) §3.2 / §6、[ADR-0004](../decisions/0004-trailmap-native-only.md)、[shared/map/README.md](../../focustrail_flutter/lib/shared/map/README.md)。

## 1. 当前实测清单：构造参数（39 个 + `key`）

| 分组 | 参数 | 类型 / 默认 | 说明 |
|---|---|---|---|
| 必填 | `mode` | `TrailMapMode` | `explore` / `preview` / `focus` / `footprint` / `replay` |
| 必填 | `theme` | `AppThemeMode` | 主题；2D 永远亮色底图，深色主题不换底图 |
| 数据 | `routes` | `List<Route> = const []` | 全部路线 |
| 数据 | `route` | `Route?` | 单路线模式（专注/回放等） |
| 数据 | `landmarks` | `List<TrailLandmark> = const []` | 地标徽标 |
| 数据 | `shortPlaceLabels` | `Map<String, String> = const {}` | 短地名 |
| 数据 | `pinLabels` | `Map<String, String> = const {}` | 路线 id → Pin 卡短名 |
| 数据 | `pinMinZoom` | `double?` | Pin 卡最早出现 zoom；null 不画 |
| 数据 | `walkedMeters` | `double = 0` | 已走里程 |
| 数据 | `completedRouteIds` | `Set<String> = const {}` | 已完成路线 |
| 数据 | `selectedRouteId` | `String?` | 选中路线 |
| 漫游 | `roamPlaces` | `List<RoamPlace> = const []` | 漫游策展地点（仅探索模式 2D 地图渲染；3D 地球高亮为 M2b） |
| 漫游 | `roamPlaceLabels` | `Map<String, String> = const {}` | 漫游地点 id → 本地化展示名（缺省回退 `RoamPlace.name`） |
| 漫游 | `selectedRoamPlaceId` | `String?` | 选中的漫游地点 id（与 `selectedRouteId` 互斥，由 `ExploreController` 保证） |
| 漫游 | `onSelectRoamPlace` | `ValueChanged<String>?` | 漫游地点标记点击（放大后的地点名标记） |
| 漫游 | `roamMode` | `bool = false` | 漫游专注追尾相机：禁用旋转/倾斜、只画已走轨迹、跳过 Catmull-Rom 加密 |
| 漫游 | `roamZoom` | `double?` | 漫游追尾相机 zoom（缺省 14.5；专注页按 `roamZoomForRadius(place.radiusM)` 传入） |
| 相机 | `focusTarget` | `MapFocusTarget?` | flyTo 请求（`nonce` 变化触发） |
| 相机 | `focusBounds` | `MapFocusBounds?` | 区域预设跳转（`nonce` 变化触发） |
| 相机 | `jumpTarget` | `MapJumpTarget?` | 立即跳转（无补间，`nonce` 变化触发） |
| 相机 | `minZoom` | `double = 2.0` | 最小 zoom；探索页可缩到全球尺度 |
| 相机 | `cameraFollowPaused` | `bool = false` | 专注暂停时冻结相机 |
| 回调 | `onSelectRoute` | `ValueChanged<String>?` | 选中路线 |
| 回调 | `onVisibleRoutesChange` | `ValueChanged<List<String>>?` | 视野内路线变化 |
| 回调 | `onSelectedRouteAnchor` | `ValueChanged<Offset?>?` | 选中路线屏幕锚点（气泡跟随） |
| 回调 | `onMapBackgroundTap` | `VoidCallback?` | 点击空白处 |
| 回调 | `onCameraChanged` | `ValueChanged<MapCameraSnapshot>?` | 相机位姿变化（地球交接判定） |
| 回调 | `onMapReady` | `VoidCallback?` | 样式加载完成且首帧可绘制 |
| 回调 | `onSelectPin` | `ValueChanged<String>?` | Pin 卡点击（只选中不飞行；缺省回退 `onSelectRoute`） |
| 控件 | `showZoomControls` | `bool = false` | 缩放控件 |
| 控件 | `compactControls` | `bool = false` | 探索页紧凑控件（图层/全球全览） |
| 控件 | `controlsHidden` | `bool = false` | 拖动地图时让位 |
| 控件 | `attributionBottomInset` | `double = 0` | 版权按钮底部内边距 |
| 控件 | `controlsInsets` | `EdgeInsets = EdgeInsets.only(top: 12, right: 12)` | 控件内边距 |
| 控件 | `onResetGlobal` | `VoidCallback?` | 全球全览 |
| 生命周期 | `active` | `bool = true` | `false` 卸载平台视图（单实例） |
| 生命周期 | `animationQuality` | `AnimationQuality = high` | `low` 回退 `soft_*` 底图，关闭 extrusion/光晕/脉冲 |
| 生命周期 | `teammates` | `List<TrailTeammate> = const []` | 结伴队友头像（非空时替代单人 hiker） |
| 生命周期 | `mapGesturesEnabled` | `bool = true` | 是否把原生手势让给上层（地球态为 false） |

辅助类型：`MapFocusTarget(lat, lng, zoom=12, nonce)`、`MapCameraSnapshot(zoom, lat, lng)`、`MapJumpTarget(lat, lng, zoom, nonce)`、`MapFocusBounds(bounds, maxZoom, nonce)`、`globalTrailBounds`。

## 2. 模式、主题与共用

- 5 种模式：`explore`（探索）、`preview`（预览）、`focus`（专注）、`footprint`（足迹）、`replay`（回放）。
- 探索页与专注页共用同一引擎；探索页另有 `features/explore/globe/` 原生 3D 地球负责交接，专注页用 `focus` 模式顶视相机。
- 样式来自 `assets/mapstyles/`；`style_registry.dart` 解析默认 `storybook_light`（`MAP_STYLE_FAMILY=gomap` 回退）；2D 永远亮色，深色主题不换底图。
- 运行期只新增 `trail-*` / `focus-*` / `hiker-*` 图层；样式层调色在构建期完成。
- 底图地名按 App locale 本地化：`tools/storybook_style.mjs` 的 `MAP_LABEL_NAME_FIELDS` 定义 4 语言（`zh` / `zh_Hant` / `en` / `ja`）字段优先级与 `/` 并列双名清洗，构建期生成 4 份静态样式资产（`storybook_light.json` 简体基线 + `_zh_Hant` / `_en` / `_ja`）；`MapStyleRegistry.resolve(locale:)` 将 locale 纳入变体，`TrailMap` 据此切换底图，`map_label_localization.dart` 负责 locale 归一。
- 同一时刻最多一个 `active` 的 `TrailMap`；单测环境（`FLUTTER_TEST=true`）走离线示意图层。
- 6 个 part（`part of 'trail_map.dart'`）：`trail_map_layers`（图层装配）、`trail_map_camera`（相机/跟随）、`trail_map_labels`（投影/标签）、`trail_map_markers`（点击/marker/飞行）、`trail_map_overlays`（自绘覆盖层/控件）、`trail_map_offline`（离线示意回退）。
- 漫游地点标记（M2）：`trail_layers.dart` 的 `TrailMarkerKind.roamPlace` / `roamCluster` 与 `buildRoamPlaceMarkers`；探索模式在 `kRoamPlaceNameMinZoom = 6.0` 以上显示琥珀光晕 + 地点名，远缩放按 120px 屏幕距离聚合为胶囊簇（点击飞往簇中心）；离线示意用 `Key('roam-marker-<id>')` 渲染可点击标记。3D 地球高亮为 M2b。
- 漫游追尾相机（M3，`roamMode: true`，仅 `focus` 模式使用）：`FocusCamera.roamPositionFor` 以角色当前位置为 target、前进方向为 bearing（`resolveRoamBearing` 走最短角）、tilt 50、zoom 取 `roamZoom`；`lockViewAngle` 禁用旋转/倾斜手势；`buildRoamTrack` 跳过 Catmull-Rom 加密（点数与原始坐标一致）；`buildRoamLayerPayloads` 只保留已走轨迹（base/remaining/milestones 为空）；离线示意只画已走轨迹 + hiker。`roamZoomForRadius` 分档：≤350 m→15、≤600 m→14.6、≤900 m→14.3、否则 14。

## 3. 变更规则

1. 新增构造参数必须有默认值（除 `mode`/`theme`），并同步更新本文件与 `shared/map/README.md`；破坏性改名需先改契约与调用点。
2. feature 不直接使用 `maplibre_gl`；地图能力只通过 `TrailMap` 或 `shared/map/` 暴露。
3. 保持 `part` 结构；拆分只按变更原因抽 section/extension，不改变外部构造契约。
4. 样式/图层改动必须跑地图测试 + golden；视觉变更需说明预期并更新基准（见 [testing.md](../testing.md)）。
5. 不新增第三套地图实现（WebView 3D 栈已下线，见 ADR-0004）。

## 4. 验证方式

```bash
cd focustrail_flutter
flutter test test/shared/map test/features/explore test/features/focus_session
flutter test --tags golden
dart run tool/check_layers.dart
grep -rn "maplibre_gl" lib/features
```

- 最后一条应无输出（feature 不直接依赖 maplibre_gl）。
- 地图视觉基准：`test/golden/visual_baseline_test.dart`、`test/golden/globe_transition_golden_test.dart`、`test/golden/locale_golden_test.dart`（Windows 参考环境）。
