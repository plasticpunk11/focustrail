# archive（足迹）

对应真源：`design-demo/index.html` 的 `#archive`（专注分析）。

## 边界

- `ui/archive_view.dart`：唯一取数入口与页面布局。
- `ui/widgets/`：纯展示卡片，接收不可变数据与回调，不直接 watch Provider。
- `controller/archive_controller.dart`：范围 / 标签 / 趋势选中柱的瞬态状态，以及 `ArchiveAnalyticsData` 组装。
- `domain/services/archive_analytics.dart`：demo 口径的纯计算与不可变模型。

旧地图、旅程档案、分段切换与报告回放入口已从足迹页移除；`trek_report_view.dart` 保留但不再由本页挂载。

## 开发者模拟数据（仅 debug）

- 入口：足迹页顶部 `ArchiveDevMockBar`（`archiveDevToolsEnabledProvider`，仅 `kDebugMode` 为 true；测试 harness 默认关闭）。
- 填充：`archiveMockEnabledProvider.notifier.fill()` 在当前页面内存中覆盖会话与标签（`archiveSessionsProvider` / `archiveTagsProvider`），**不写数据库**，也不影响其它页面。
- 清除：`clear()` 一键撤销覆盖并重置筛选；真实数据原样恢复。
- 数据：`lib/dev/archive_mock_data.dart`，全部日期相对 `now` 生成，覆盖日 / 周 / 月 / 年、16 周热力图 0~4 级与 5 个内置标签。

## 数据依赖

- 会话：`sessionsProvider`（经 `archiveSessionsProvider` 读取）
- 标签：`focusTagsProvider`（经 `archiveTagsProvider` 读取）
- 当前时间：`clockProvider`
- 活跃路线：`activeTrekProvider`（空态「开始专注」）
- 地图样式与设置不再参与本页。

## 口径

- 所有归属统一使用 `endedAt`（跨午夜归结束日）。
- 分钟统一为 `sessionMinutes`，概览、趋势、热力、标签、时段、记录行一致。
- 范围：日=今天、周=本周一至今、月=本月、年=今年；上期用于对比。
- 热力图只受标签筛选影响，不受范围影响。
- 空态区分：完全无会话 / 当前范围无记录 / 标签筛选无结果。

## 已知偏差

- 记录 Sheet 复用项目既有 `showAppSheet`（最大高度 90%），demo 为 82%。
- 深色主题由 `DesignTokens` 派生，无 demo 深色稿。
- 标签占比条使用 flex 权重而非绝对百分比宽度。

## 旧引擎

`domain/services/analytics_engine.dart` 为旧 Web 口径的对拍资产，仍由 `golden_parity_test.dart` 与 `analytics_summary_test.dart` 覆盖；足迹页不再使用。