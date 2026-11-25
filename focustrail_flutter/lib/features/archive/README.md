# archive（足迹）

对应 Web：`src/components/ArchiveView.tsx`（Phase 4 仅交付地图与回放部分）。

## 边界

- `ui/archive_view.dart`：世界足迹地图（footprint）+ 进行中/搁置/已完成旅程 +
  页级轨迹回放（`TrailMap(mode: replay)`）。
- 统计洞察（`FocusAnalyticsPanel`）、报告模态、日记/照片等 Phase 7 引入；
  Phase 7 会把回放从页级切换改为覆盖层。

## 依赖

- 目录与 trek 来自 `catalogProvider` / `treksProvider`；
- 地图样式写入 `settings.mapStyle`；恢复搁置路线走 `FocusStore.selectOrResumeRoute`。

## 已知偏差

- 回放页为页级切换、BottomNav 仍可见（见附录 A）。