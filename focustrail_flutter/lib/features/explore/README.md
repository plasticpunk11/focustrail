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

## 已知偏差

- 栅格底图 A 档回退、CJK 标签走 Flutter 覆盖层、回放/提示语义等见
  `docs/flutter-migration-plan.md` 附录 A 第 24–34 条。