# archive（足迹）

对应真源：`docs/footprint-redesign-execution-plan.md`（历史执行定案）与 `design-demo/footprint-redesign.html`（视觉原型）；现行时间入口交互以本文件「页面骨架」为准。


## 边界

- `ui/archive_view.dart`：唯一取数入口与页面组装；按 `ArchiveAnalyticsData` 分支渲染首次空态、范围/筛选空态与内容卡片。
- `ui/widgets/`：纯展示组件（含选择器 Sheet），接收不可变数据与回调，不直接 watch Provider。
- `controller/archive_controller.dart`：`AnalyticsFilter` 瞬态筛选状态与 `analyticsDataProvider` 取数参数。
- `ui/archive_l10n.dart`：周期标签、对比文案、趋势桶/时段/标签名的本地化格式化。
- `domain/services/archive_analytics.dart`：`ArchivePeriod`、`ArchiveDateRange`、`ArchiveRangeWindow`、`ArchiveAnalyticsData` 等纯计算与不可变模型。

旧地图、旅程档案、分段切换与报告回放入口已从足迹页移除；`trek_report_view.dart` 保留但不再由本页挂载。旧引擎 `domain/services/analytics_engine.dart` 保留给 `StatsRange.year` 对拍资产，足迹页不再使用。

## 页面骨架

- 页头不重复 Tab 名（底部导航已展开「足迹」）；左上时间胶囊常驻（首次使用态除外），显示 `archiveRangeLabel`（当前选中的时间或时间范围），点击打开统一选择器 Sheet。
- 三项等宽分段（44px 高）：日 / 周 / 月，无「年」、无「自定义」、无标签胶囊。
- 已移除旧的「自定义」分段与左右箭头周期导航行；时间与自定义区间均在头部时间胶囊打开的 Sheet 内切换（Sheet 内含 日 / 周 / 月 / 自定义 模式切换）。
- 标签筛选只在「时间去向」卡片内，选中后顶部出现 `只看「X」 清除` 状态条。
- 空态三分类：首次使用（隐藏头部时间入口与分段，插画 + 三条价值预览 + CTA）、所选范围/区间无记录、标签筛选为空；后两者下方仍显示坚持日历。
- 日视图隐藏「专注时段」卡；自定义区间 2 天隐藏，≥3 天显示。

## 周期与锚点模型

`AnalyticsFilter` 包含 `period`（`day/week/month/custom`）、`anchorDate`、`customRange`、`tagFilter`、`selectedBarKey`、`selectedHeatDayKey`，全部纳入值判等；状态只在内存中，重启默认回到当前周。

- `anchorDate == null`：日/周/月当前周期，跟随 `clockProvider`，窗口为「周期开始 → 现在」；跨午夜自动跟随新的一天。
- `anchorDate != null`：严格过去的完整日/周/月周期；任何让所选周期包含今天的操作都归一为 `null`。
- `customRange != null`：仅 `period == custom` 成立，`anchorDate == null`；含首尾完整自然日，`2 ≤ dayCount ≤ 366`，`end ≤ 今天`。
- 自定义与日/周/月互切：切走取 `customRange.end` 为锚点（若新周期包含今天则归一为 `null`）；在 Sheet 内点「本周 / 本月 / 今天」快捷项回到当前周期；切走不保留上次自定义区间。
- 周期/区间变化后重置 `selectedHeatDayKey` 为新的 `heatmapAnchorDate` 并清 `selectedBarKey`。

## 选择器 Sheet

`ui/widgets/archive_date_picker_sheet.dart`：纯 widgets + `showAppSheet`，不依赖 `features/schedule`，不调用 Material `showDatePicker`。统一返回 `ArchivePickerResult`，由 `archive_view.dart` 分派到 `selectPeriod` + `selectDate` 或 `setCustomRange`。

- Sheet 顶部 日 / 周 / 月 / 自定义 模式切换；日 / 周 / 月点选即生效并关闭；自定义区间两击选范围，点「查看这 N 天」确认；取消保持原周期。
- 未来日期禁用；今天描边、选中反色；日期格 ≥44px 并带完整语义。
- 自定义：第二击早于开始日则以该日重新开始；点已选开始日不产生 1 天区间；至少 2 天、最多 366 天，超过 366 天提示「最多选择 366 天」且确认禁用；快捷「最近 7 天」「最近 30 天」「重选」。

## 数据口径

- 日期加减一律用 `DateTime(y, m, d ± n)` 日历日构造，跨度用 UTC 日历日差，避免夏令时 23/25 小时日少算一天。
- 所有归属统一按 `endedAt`（跨午夜归结束日）；分钟统一为 `sessionMinutes`。
- 窗口与对比：
  - 当前日 / 周 / 月：对「昨日同时段 / 上周同期 / 上月同期」（截断到同一时刻，封顶本周期起点）；过去完整周期对完整上一期；自定义对紧邻等长前 N 天（`较前 N 天`）。
  - `end = 今天` 的自定义区间采用「自然日等长」口径，不按小时截断；需要严格同时段对比时用日/周/月当前周期。
  - 上期为 0 显示「暂无同期对比」；相等显示「与{上期}持平」；涨跌中性色，不用红绿。
  - `ArchiveSummary.previousTotalMinutes` 用于对比语义，`deltaPct` 保留。
- 趋势分桶：
  - 日：24 根按 `startedAt.hour`；周：7 根；月：当前月到今天，过去完整月按当月天数。
  - 自定义：2–31 天按日、32–120 天按 7 天段、121–366 天按自然月裁剪。
  - `ArchiveTrendItem` 带 `startDate`、`endDate`、`bucketUnit`；桶数 >8 时轴标签最多 6 个刻度（首尾 + 等距），峰值/选中完整标签在 meta 与数值标注。
- 时间去向（标签占比）：始终展示全部标签，行内精确占比条与百分比，点击行筛选，再点取消；`hasSessionsInRange` 按全部标签判断。
- 专注时段：24 桶按 `startedAt.hour`；至少 5 段且分布在至少 3 个不同日期才给出峰值窗口（连续两小时和最大，平局优先首小时时长更大）；样本不足显示「记录还不多，先不急着总结节律」，不显示峰值高亮。
- 坚持日历：锚点取所选范围最后一天（当前周期为今天，过去周期为周期末，自定义为 `customRange.end`），展示截至该日的近 16 周；晚于锚点的格子 `isDisabled = true`。交互为「先选中、再查看」：点击格子更新详情行，右侧「查看记录」打开当日 Sheet。字段 `topTagId` 由 UI 按 id 本地化标签名，避免读到英文兜底名。
- 记录 Sheet：周期 / 自定义 / 当日均按结束日分组，显示日期 + 周几 + 当日总时长/段数，行内显示标签、起止时间、分心次数、时长；关闭按钮 44px。
- 空态出口：「查看最近记录」取符合当前标签的最近一段会话的结束日，切到「日」粒度并定位该日（若就是今天则 `anchorDate = null`）；无匹配会话时隐藏该按钮。

## 开发者模拟数据（仅 debug）

- 入口：足迹页顶部 `DevMockBar`（`shared/dev/dev_mock_bar.dart`，`archiveDevToolsEnabledProvider`，仅 `kDebugMode` 为 true；测试 harness 默认关闭）。
- 填充：`archiveMockEnabledProvider.notifier.fill()` 在当前页面内存中覆盖会话与标签（`archiveSessionsProvider` / `archiveTagsProvider`），**不写数据库**，也不影响其它页面。
- 清除：`clear()` 一键撤销覆盖并重置筛选；真实数据原样恢复。
- 数据：`lib/dev/archive_mock_data.dart`，全部日期相对 `now` 生成，覆盖日 / 周 / 月 / 年、16 周热力图 0~4 级与 5 个内置标签；旅记页模拟数据（`features/journal/controller/journal_mock_controller.dart`）复用同一份会话生成器。

## 数据依赖

- 会话：`sessionsProvider`（经 `archiveSessionsProvider` 读取）
- 标签：`focusTagsProvider`（经 `archiveTagsProvider` 读取）
- 当前时间：`clockProvider`
- 活跃路线：`activeTrekProvider`（空态「开始专注」）；`roam:` 活跃路线打开 `RoamDepartureConfigOverlay(placeId: ...)`，不走 `DepartureConfigOverlay`
- 地图样式与设置不再参与本页。

## 漫游（M4）

- `TrekReportView` 对 `roam:` 路线通过 `RoamRouteResolver` + `roamSessionsProvider` 重建合成路线（版本变化用 `routeSnapshotJson` 兜底）；归档列表/完成路线统计过滤 `roam:`。
- 漫游会话计入专注时长/里程/连续天数，不计入完成路线数。

## 已知偏差

- 记录 Sheet 复用项目既有 `showAppSheet`（最大高度 90%），演示稿为 82%。
- 深色主题由 `DesignTokens` 派生，无 demo 深色稿。
- 时间去向占比条用绝对百分比宽度，演示稿为近似示意。
- 预览盲区：`providers_web` 为内存态、不持久化；持久化/迁移类改动需要真机或集成测试验证。
