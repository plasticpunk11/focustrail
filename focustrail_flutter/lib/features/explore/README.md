# explore（探索）

对应 Web：`src/components/ExploreMapView.tsx`、`src/components/RouteDetailSheet.tsx`、
`src/components/ElevationProfile.tsx`（Phase 4 交付）。

## 边界

- `ui/explore_view.dart`：全屏地图 + 搜索胶囊 + 筛选入口 + 区域预设 + 速览卡 + 折叠轮播。
- `ui/route_detail_sheet.dart`：全屏路线详情（覆盖层由 `OverlayController` 驱动）。
- `ui/widgets/explore_filter_sheet.dart`：筛选与图例底部抽屉。
- `controller/explore_controller.dart`：瞬态筛选/选中/视野状态 + 纯函数筛选。

## 依赖

- 只通过 `app/providers.dart` 读取目录/treks/settings/unlock，通过
  `FocusStore.selectOrResumeRoute` / `restartCompletedRoute` 写 trek。
- 地图统一使用 `shared/map/trail_map.dart`，不直接使用 `maplibre_gl`。

## 3D 地球（路线 A，POC）

- `globe/` 是探索页写实地球的 Flutter 原生分层实现：B0、B1a、B2、B3 已落地（球体 shader、
  极光 / 行星带 / 尘粒、星场 / 星云 / 流星、外晕 / 暗角），目前仅通过 Web
  `?globePoc=1` 对拍入口运行，**尚未接入探索页**（B4）。
- 进度、偏差与后续批次见 `docs/explore-cinematic-globe-migration-plan.md`；
  对拍基准帧在 `docs/globe-baseline/`。
- 接入时由 B4 的 `explore_map_shell.dart` 统一手势与「地球层在上淡出」交接，
  不要让探索页直接依赖 `globe_view.dart`。

## 已知偏差

- 栅格底图 A 档回退、CJK 标签走 Flutter 覆盖层、回放/提示语义等见
  `docs/flutter-migration-plan.md` 附录 A 第 24–34 条。