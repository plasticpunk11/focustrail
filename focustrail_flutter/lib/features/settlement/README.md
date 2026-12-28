# settlement

对应 Web 源：components/SettlementView.tsx（结算、明信片、日记照片、海报分享）

## 边界

- 本目录只允许 `ui/` 与 `controller/`（见 docs/flutter-migration-plan.md §3 规则 3）。
- 禁止 import 其他 feature；跨 feature 复用下沉到 `lib/shared` 或 `lib/core`。
- 业务数值一律由 `lib/domain/services` 计算，UI 不得自行推导。
- 状态：持久化字段走 drift + stream；瞬态 UI 状态留在本 feature 的 controller。

## Phase 3 交付说明

- `ui/settlement_view.dart`：结算统计、进度、随笔/照片卡片与 lightbox、奇遇明信片、里程碑回退卡、纪念品卡片翻转、海报预览/保存相册/分享、回首页/再来一次。
- 海报 720×960：`shared/painting/share_poster_painter.dart` + `export.dart`（`gal` / `share_plus`）。
- 海拔剖面暂缓至 Phase 4；明信片 720×900 导出暂缓至 Phase 7（已登记附录 A）。

## 漫游结算（M4）

- `SettlementView` 按 `SettlementResult.roamSession != null` 委托 `RoamSettlementView`：标题用地点名 +「漫游结算」，不显示终点/进度条/总路线里程/里程碑；`justFinished` 对漫游恒为 false，按钮与跳转由漫游分支决定。`RoamSettleOverlay` 也直接渲染 `RoamSettlementView`。
- 漫游专用组件：`ui/widgets/settlement_roam_header.dart`、`settlement_roam_stats_card.dart`、`settlement_roam_encounter_list.dart`、`settlement_roam_journal_preview.dart`、`settlement_roam_bottom_actions.dart`、`roam_route_thumbnail.dart`（已走轨迹折线 + 起点圆点，无终点旗）。
- 手账预览由 `RoamJournalComposer` 生成；「查看日记」写入 `roamJournalRequestProvider` 并跳转旅记页，由 `JournalPage` 监听后切到日记分区并打开 `DiaryDetailOverlay(diaryId: 'diary-<roamSession.id>')`（避免 feature 交叉 import，不再开创作台）；「再漫游一次」打开 `RoamDepartureConfigOverlay(placeId: ...)`，不走 `DepartureConfigOverlay(routeId: roam:...)`。
- 海报：`renderSharePosterPng(roam: RoamPosterData(...))` 绘制「在 {地点} 漫游」、路线缩略图与 1–2 条路过，不显示完成进度。
- 统计口径：漫游计入专注时长/总里程/连续天数，不计入完成路线数（`RouteAccess` / `JournalStatsAggregator` / `TrekProgressEngine.completedTreks` 过滤 `roam:`）。
