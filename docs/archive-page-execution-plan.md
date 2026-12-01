# 足迹页复刻执行计划（design demo → Flutter）

> 目标：用 `design-demo/index.html` 的 `#archive`（专注分析）完整替换 Flutter `ArchiveView`，并让页面内所有交互基于真实数据可用。
>
> 状态：v4（已执行并验证）。
>
> 真源：`design-demo/index.html` 第 407–527 行（样式）、859–864 行（页面壳）、893–902 行（记录 Sheet）、1108–1467 行（数据与渲染逻辑）。
>
> 现状实现：`focustrail_flutter/lib/features/archive/ui/archive_view.dart`、`ui/widgets/focus_analytics_panel.dart`、`controller/archive_controller.dart`、`lib/domain/services/analytics_engine.dart`。

---

## 1. 已确认决策

| # | 决策 | 结论 |
| --- | --- | --- |
| 1 | 旧页面内容 | **完全替换**：删除「统计洞察 / 旅程档案」分段、世界足迹地图、进行中/已完成旅程列表与报告回放入口。`trek_report_view.dart`、`TrekReportOverlay`、`TrailMap` 等组件保留，但不再从足迹页挂载。 |
| 2 | 统计口径 | **按 demo 重写**：日=今天、周=本周一至今、月=本月、年=今年；趋势图为 24 小时 / 7 天 / 本月第 1~N 周 / 12 个月；含上期对比。 |
| 3 | 标签 | **沿用真实标签**（内置 5 个 + 自定义）；颜色稳定映射：内置按 `id` 固定灰阶，自定义按稳定哈希取灰阶；不改 `FocusTag` 模型与数据库。 |
| 4 | 空态「开始专注」 | 有活跃路线 → 打开 `DepartureConfigOverlay(routeId)`；无活跃路线 → `context.go(explore)`。与首页「继续旅程」一致。 |
| 5 | 配色/深色 | **映射现有 `DesignTokens`**，浅色下接近 demo，深色下自适应；不写死 `#f4f4f2`。 |
| 6 | 记录列表 | 静态展示，点击记录行不跳转。 |
| 7 | 跨午夜口径 | **统一按 `endedAt`**（范围、日趋势、时段、热力、记录日期），与全站口径一致。 |
| 8 | 筛选空态 | **区分两种空态**：完全无会话 → 开始专注；筛选为 0 → 清除筛选。 |
| 9 | 标签颜色稳定性 | **稳定映射**：内置固定、自定义哈希；稳定优先，撞色可接受。 |

---

## 2. 审查修正摘要（v1 → v3）

v1 计划存在以下问题，本版已修正：

1. **事实错误**：v1 写「旧 `AnalyticsEngine` 方法保留给其他页面使用」。实际 grep 结果：生产代码只有足迹页使用；`test/domain/analytics_summary_test.dart` 与 `test/domain/golden_parity_test.dart` 仍直接依赖它。
   - 修正：`AnalyticsEngine` 保留为**旧 Web 口径的对拍资产**，不删除、不重写；新足迹页只依赖 `ArchiveAnalytics`。删除旧 UI `focus_analytics_panel.dart`，避免两套 UI 并存。
2. **测试路径错误**：v1 写 `test/domain/services/archive_analytics_test.dart`；项目现有领域测试直接在 `test/domain/`。改为 `test/domain/archive_analytics_test.dart`。
3. **漏删旧 UI**：v1 未列出删除 `lib/features/archive/ui/widgets/focus_analytics_panel.dart`。本版加入。
4. **口径描述不准**：v1 写「范围切换后所有数据重算」。实际热力图只受标签筛选影响，不受日/周/月/年范围影响（demo 行为）。本版明确。
5. **交互描述不准**：顶部标签胶囊点击是「选中」，不是「切换」；只有标签行的点击是「切换 / 取消」。本版区分。
6. **深色色阶自相矛盾**：v1 浅色 8 档、深色 4 档。本版统一为 `inkPrimary` + 8 档 alpha，深浅自动反转。
7. **缺少工程要素**：加载/错误态、无障碍语义、动效与 reduced-motion、滚动位置保持、性能上的单次过滤复用、跨午夜口径、模型命名冲突，v1 均未覆盖。本版补齐。
8. **架构不够清晰**：v1 没有明确「页面负责取数、卡片只做展示」的边界，容易复刻出现有 737 行 `FocusAnalyticsPanel` 式的巨型文件。本版增加架构约束与文件规模上限。
9. **重复造轮子**：v1 建议新增 `activeTrekProvider`，实际 `data/providers_io.dart` 与 `data/providers_web.dart` 已有同逻辑 Provider。本版改为直接复用。

---

## 3. 目标页面功能清单

页面为单列滚动，底部保留现有 4 Tab 导航。以下全部为**必须可用**的真实功能：

1. 顶部标题区：`专注数据` kicker + `专注分析` 标题 + 右侧当前范围日期胶囊。
2. 范围筛选：日 / 周 / 月 / 年 四段，切换后除热力图外的所有数据重算。
3. 标签筛选：全部标签 + 真实标签胶囊横滑；点击胶囊直接选中；点击标签行切换 / 取消（回全部）。
4. 概览卡：
   - 周期名（今日/本周/本月/今年）+ 上期对比百分比（上升/下降/暂无上期对比）。
   - 周期总时长（h/m）。
   - 活跃日数、专注次数。
   - 零分心纯净率圆环（无会话显示 `—`）。
   - 三格辅助数据：专注次数、活跃日均、行进里程。
   - 「查看记录」入口。
5. 趋势卡：
   - 标题 + 当前范围副标题。
   - 柱状图（24 根 / 7 根 / N 根 / 12 根）。
   - 点击柱条切换选中态，并更新顶部明细文案（标签、分钟、次数）。
6. 坚持日历：
   - 近 16 周 × 7 天热力图，周一起始，含未来禁用格。
   - 月份标签、星期标签、少→多图例。
   - 只受标签筛选影响，不受当前范围影响。
   - 点击某天打开该日记录 Sheet（受当前标签筛选影响）。
7. 专注标签：
   - 占比条（按标签分钟占比分段）。
   - 标签行：名称、分钟、百分比；点击切换标签筛选，再点取消回「全部」。
8. 专注时段：
   - 24 小时柱状分布。
   - 峰值两小时窗口高亮与提示；无数据时提示「完成首次专注后生成时段建议」。
9. 空态：
   - 完全无会话：显示「从一段专注开始」+「开始专注」。
   - 有会话但当前筛选为 0：显示「当前筛选暂无记录」+「清除筛选」（已确认）。
10. 记录 Sheet：
    - 由「查看记录」或热力格打开。
    - 头部标题/副标题/关闭按钮。
    - 记录行：标签、日期 + 分心次数、时长、起止时间；按结束时间倒序。

---

## 4. 精确统计口径（对齐 demo）

### 4.1 范围边界

| 范围 | 当期区间 | 上期区间（用于对比） | 日期胶囊 |
| --- | --- | --- | --- |
| 日 | 今天 00:00 – 今天 23:59:59.999 | 昨天全天 | `M月D日` |
| 周 | 本周一 00:00 – 今天 23:59:59.999 | 上周一 – 上周日 | `M月D日—M月D日` |
| 月 | 本月 1 日 00:00 – 今天 23:59:59.999 | 上月 1 日 – 上月最后一天 | `M月D日—M月D日` |
| 年 | 今年 1 月 1 日 – 今天 23:59:59.999 | 去年全年 | `YYYY年` |

- 会话归属时间统一用 `endedAt`（跨午夜归结束日），复用 `core/utils/date_key.dart` 的 `parseIsoLocal` / `sessionDateKey` 语义。
- 周起始为**周一**（`DateTime.weekday == 1`）。
- 所有边界基于本地时区；`now` 由 `clockProvider` 注入，领域层不调用 `DateTime.now()`。

### 4.2 分钟口径

统一定义 `sessionMinutes(s)`：

```
effectiveSeconds <= 0 ? 0 : max(1, round(effectiveSeconds / 60))
```

- 概览、趋势、热力、标签、时段、记录行统一使用 `sessionMinutes` 求和；概览的 `totalMinutes = sum(sessionMinutes)`，保证各卡片口径一致。

- 展示格式：`2h 30m` / `45m`；概览无数据显示 `—`；记录行 0 分钟显示 `0m`。
- 复用 `core/utils/format.dart` 的 `pad2`、`formatMonthDay`，新增 `formatDurationSpaced`、`formatHmRange`。

### 4.3 概览

- `totalMinutes`：当期 + 当前标签筛选后的 `sum(sessionMinutes)`。
- `count`：会话数。
- `activeDays`：不同结束日期数。
- `avgDailyMin`：`round(totalMinutes / activeDays)`，`activeDays = 0` 时为 0。
- `meters`：`metersEarned` 总和。
- `purityPct`：`distractCount == 0` 的会话占比，四舍五入；`count = 0` 时为 `null`。
- `delta`：`round((当期 totalMinutes - 上期 totalMinutes) / 上期 totalMinutes * 100)`；上期 `totalMinutes = 0` 时为 `null`；`0` 视为正增长 0%。

### 4.4 趋势

| 范围 | 柱数 | 分桶 | 标签 | 当前柱 |
| --- | --- | --- | --- | --- |
| 日 | 24 | 当天每个小时，按会话归属时间的小时 | 每 3 小时显示 `00/03/.../21` | 当前小时 |
| 周 | 7 | 本周一至周日，按 `endedAt` 归属 | `一 二 三 四 五 六 日` | 今天 |
| 月 | `ceil(today.day / 7)` | 本月第 1–7 日、8–14 日……最后到今天 | `1周 2周...` | 今天所在段 |
| 年 | 12 | 每月 1 日 – 月末，按 `endedAt` 归属 | `1月 ... 12月` | 本月 |

- 柱高：`minutes > 0 ? max(8, minutes / maxMinutes * 100) : 2`，`maxMinutes = max(60, 所有柱分钟最大值)`。
- 选中柱使用主色，其余使用弱化色；`selectedBarKey` 由筛选控制器保存。
- 明细文案：未选中「轻触柱条查看时段明细」；选中「标签 · N 分钟 · N 次」。
- 跨午夜口径：统一使用 `endedAt` 小时（已确认，见 §13.3）。

### 4.5 坚持日历

- 起始列：本周一往前 15 周；共 16 列 × 7 行 = 112 天。
- 未来日期渲染为禁用态（降低透明度、不可点）。
- 等级：`>=120 → 4`、`>=60 → 3`、`>=30 → 2`、`>0 → 1`、否则 0。
- 统计范围为**近 16 周全部会话**，只受当前标签筛选影响，**不受日/周/月/年范围影响**。
- 月份标签：列首日期月份与上一列不同时显示 `M月`；第一列总是显示。
- 每格携带 `topTagName`、`sessionsCount`、`future` 标记，供无障碍与后续扩展。

### 4.6 标签占比

- 统计范围为**当期 + 全部标签**，不受当前标签筛选影响（同 demo）。
- 仅保留 `minutes > 0` 的标签，按分钟降序。
- 百分比：`round(minutes / sumTagMinutes * 100)`，`sumTagMinutes` 为当前范围全部标签分钟之和。
- 颜色：稳定映射（内置 `id` 固定、自定义稳定哈希），见 §6.5。

### 4.7 专注时段

- 范围为当期 + 当前标签筛选；按会话归属时间的小时聚合（`endedAt`，已确认）。
- 峰值：遍历 0–22 时，取 `bucket[h] + bucket[h+1]` 最大者；和为 0 时显示「完成首次专注后生成时段建议」，否则 `HH:00–HH:00`。
- 柱高：`minutes > 0 ? max(10, minutes / maxMinutes * 100) : 3`，`maxMinutes = max(15, 最大桶)`。
- 峰值两桶使用主色，其余弱化色。

### 4.8 记录 Sheet

- 由「查看记录」打开：
  - 标题：`${周期名}专注记录`（今日/本周/本月/今年）。
  - 副标题：`${日期胶囊文案} · ${时长} · ${count} 次`。
  - 数据：当期 + 当前标签筛选的全部会话。
- 由热力格打开：
  - 标题：`M月D日专注记录`。
  - 副标题：`${时长} · ${count} 次专注`。
  - 数据：该日期 + 当前标签筛选的会话。
- 排序：`endedAt` 降序。
- 日期展示：按会话归属日（`endedAt`，已确认）。
- 时间区间：`HH:mm–HH:mm`，起点 `startedAt`、终点 `endedAt`。
- 时长：`formatDurationSpaced(sessionMinutes * 60)`，与趋势/热力口径一致。
- 空数据：正文显示「这个时段还没有专注记录。」

### 4.9 空态

- 全量会话为空 → 「从一段专注开始」+「开始专注」。
- 全量非空、但当前筛选结果为 0 → 「当前筛选暂无记录」+「清除筛选」；点击清除后 `tagFilter = all`，保留当前范围。
- 两种空态都不渲染概览/趋势/热力/标签/时段卡片。

---

## 5. 架构设计

### 5.1 分层

```
domain/services/archive_analytics.dart   纯计算 + 不可变数据模型（无 Flutter import）
domain/services/analytics_engine.dart    旧 Web 口径，保留为对拍资产（不改）
features/archive/controller/...          Riverpod：只组装 sessions/tags/clock/filter → ArchiveAnalyticsData
features/archive/ui/archive_view.dart    唯一取数入口 + 布局
features/archive/ui/widgets/...           纯展示卡片，接收数据与回调，不 watch Provider
```

### 5.2 两条引擎的边界

- `ArchiveAnalytics`：**唯一**服务足迹页的口径来源。
- `AnalyticsEngine`：旧 Web 口径，已被 `golden_parity_test` 与 `analytics_summary_test` 锁定；本次不改方法、不改测试。
- 在 `analytics_engine.dart` 文件头补一行注释（可选）：`Legacy Web 口径；足迹页已改用 ArchiveAnalytics。`
- `ArchiveSubView` / `archiveSubViewProvider` / `AnalyticsFilter.selectedDateKey` / `focus_analytics_panel.dart` 删除。

### 5.3 数据模型（新文件内，统一 `Archive` 前缀，避免与旧模型重名）

- `ArchiveRangeWindow`：`start/end/previousStart/previousEnd/rangeLabel/periodName`。
- `ArchiveSummary`：`totalMinutes/count/activeDays/avgDailyMin/meters/purityPct(int?)/deltaPct(int?)`。
- `ArchiveTrendItem`：`key/label/minutes/sessionsCount/isCurrent`。
- `ArchiveHeatmapCell`：`dateKey/label/minutes/sessionsCount/level/topTagName/isFuture`。
- `ArchiveTagItem`：`tagId/name/minutes/pct/colorIndex`。
- `ArchiveHourlyBucket`：`hour/minutes/sessionsCount`。
- `ArchiveHourlyDistribution`：`buckets/peakWindowLabel/hasEnoughData`。
- `ArchiveAnalyticsData`：`window/summary/trendItems/heatmapColumns/heatmapMonths/tagItems/hourly/periodSessions/hasAnySessions/maxTrendMinutes/maxHourMinutes`。

> 不复用 `analytics_engine.dart` 的 `HeatmapCell` / `TrendBarItem` 等类，避免字段语义分叉；用 `Archive` 前缀明确区分。

### 5.4 单次过滤、多处复用

一次 `ArchiveAnalyticsData` 构建只做以下过滤，后续卡片全部复用结果：

1. `periodSessions`：当期 + 当前标签（1 次遍历）。
2. `previousSessions`：上期 + 当前标签（1 次遍历）。
3. `heatmapSessions`：近 16 周 + 当前标签（1 次遍历）。
4. `allPeriodSessions`：当期 + 全部标签（仅标签占比需要；`tagFilter == all` 时直接复用 `periodSessions`）。

禁止在每张卡片内部再次对全量 sessions 过滤。趋势、时段、概览、标签占比都从上述结果派生。

### 5.5 展示组件约束

- 每张卡片一个文件，接收不可变数据 + 回调；文件目标 ≤ 250 行（现有 `FocusAnalyticsPanel` 737 行是反例）。
- 卡片不 import `data/providers.dart`，不 watch Provider；筛选条可接收 tags 与回调。
- 页面是唯一 watch `sessionsProvider` / `focusTagsProvider` 的地方；热力格 Sheet 的按日查询用页面已持有的全量 sessions + `ArchiveAnalytics.sessionsOnDate`，卡片不自行取数。
- 时间/颜色/尺寸常量集中在 `archive_palette.dart`，避免散落魔法数。

---

## 6. 视觉规格（从 demo CSS 抄录）

### 6.1 页面

- 背景：`tokens.bgCanvas`。
- 页面内边距：18（左右上），底部 118。
- 最大宽度沿用 `AppPage` 的 430。
- 滚动：`SingleChildScrollView` + `PageStorageKey('archive-scroll')`，筛选切换后保持位置；必要时给 `AppPage` 增加可选 `scrollKey` 参数（不破坏现有调用）。

### 6.2 字体与字距

- 标题：`AppTextStyles.sans(size: 34, weight: FontWeight.w600, letterSpacing: -1.19, height: 1.2)`。
  - demo 的 `letter-spacing: -0.035em` 必须换算为 `34 * -0.035 = -1.19`，不能直接填 `-0.035`。
  - demo 的 `font-weight: 650` 在 Flutter 没有对应常量（只有 w100–w900），用 `w600` 近似；若视觉偏轻再改 w700。
- kicker / 正文 / 按钮：`sans`。
- 数字、日期范围、时长、百分比：`mono`。
- 标题不要用 `editorial`（demo 为无衬线）。

### 6.3 头部与筛选

| 元素 | 规格 |
| --- | --- |
| kicker | 13px、500、`inkSecondary`，图标与文字间距 6 |
| 标题 | 34px、行高 1.2、字距 -1.19、600（demo 650 近似）、`inkPrimary` |
| 日期胶囊 | 最小高 34、左右 10、圆角 999、1px `hairline`、`bgSurface` alpha 0.7、12px `inkSecondary` |
| 筛选区间距 | 顶部 20 |
| 范围条 | 4 列等分、gap 4、padding 4、圆角 14、`bgElevated` 背景 |
| 范围按钮 | 高 38、圆角 10、14px/500；选中 `bgSurface` + 阴影，未选中透明 + `inkSecondary` |
| 标签行 | 顶部 10、间距 8、横向可滚动、无滚动条 |
| 标签胶囊 | 高 34、左右 13、圆角 999、1px `hairline`；选中 `bgElevated` 背景、无边框 |

- 范围条**不复用** `AppSegmentedControl`（其 shadcn 容器与选中样式和 demo 不一致），在 `archive_range_filter.dart` 内自建。
- 卡片阴影在深色主题下省略：`tokens.isDark ? null : BoxShadow(...)`。

### 6.4 卡片

- 卡片：顶部间距 14、padding 18、圆角 20、1px `hairline`、`bgSurface`、阴影 `0 4 18 rgba(11,11,12,0.025)`。
- 概览卡 padding 20。
- 小节标题 16px/600；副标题 12px、行高 1.5、`inkMuted`、最小高 18。
- 「查看记录」文字按钮：13px/500、`inkPrimary`，点击下划线。
- 图表元信息条：padding 8/10、圆角 10、`bgElevated`、12px `inkMuted`。

### 6.5 标签灰阶（稳定映射）

统一用 `inkPrimary` + 8 档 alpha，深浅主题自动反转：

```
1.00  0.78  0.60  0.45  0.34  0.26  0.20  0.15
```

- 内置标签固定映射（按 catalog id）：
  - `tag-work` → 0（最深）
  - `tag-study` → 1
  - `tag-read` → 2
  - `tag-write` → 3
  - `tag-explore` → 4
- 自定义标签：`fnv1a32(tag.id) % 8`。不要使用 `String.hashCode`，避免跨平台/跨 VM 差异。
- 封装为 `ArchiveTagPalette.colorFor(FocusTag tag, DesignTokens tokens)`。
- 稳定优先，撞色可接受：标签仍有名称与色点，不会造成识别障碍。
- 8 档循环；最低档 0.15，不再降低，保证深色/浅色都可辨。

### 6.6 关键组件

- **纯净率圆环**：76×76、线宽 7、track `bgElevated`、value `inkPrimary`、圆头；用 `CustomPainter` 绘制（不引入 Material `CircularProgressIndicator`）。中心数字 mono 18、标签 11。
- **总时长**：mono 34、`unit` 14 sans、`inkSecondary`。
- **趋势柱**：整块高 160、track 124、柱最大宽 24、圆角 6/6/3/3、最小高 3；标签 11px。
- **热力图**：左侧星期列 14px 宽、gap 8；每列 gap 4；单元格 1:1、圆角 4；图例 5 格 10×10。
  - 16 列月份标签在窄屏可能溢出：用 `FittedBox(fit: BoxFit.scaleDown)` 或省略「月」字，优先保证不溢出。
- **标签占比条**：高 8、圆角 999、`bgElevated` 底；用 `Row + Expanded(flex: max(1, pct))` 分配，不用绝对百分比宽度（避免四舍五入溢出）。
- **标签行**：8px 圆点 + 名称 + 右侧值，padding 10/8，圆角 10；行间 1px 分隔；选中 `bgElevated`。
- **时段柱**：高 82、gap 2、圆角 3/3/1/1；峰值主色。
- **峰值提示条**：padding 10/12、圆角 12、`bgElevated`、13px。
- **空态**：padding 34/24、圆角 20；图标容器 56×56、圆角 18、`bgElevated`；标题 19/600；说明 13/1.65；按钮高 44、圆角 12、`ctaBg`/`ctaInk`。
- **记录 Sheet**：沿用项目 `showAppSheet` + `AppSheet`；**不要**在 child 里再画一个拖动条，AppSheet 已自带。头部 10/18/14、底部分隔；标题 18/600、副标题 12；关闭按钮 36 圆形；正文左右 18、底部 26；记录行 padding 14、底部分隔；图标 38 圆角 12。

### 6.7 图标

统一使用 `lucide_icons_flutter` 线框图标：

- 专注数据 → `barChart3`
- 日历 → `calendar`
- 时钟 → `clock`
- 上升/下降 → `arrowUpRight` / `arrowDownRight`
- 关闭 → `x`

实现时以已安装的 `lucide_icons_flutter 4.0.3` 实际导出名为准。

### 6.8 动效与无障碍

- 选中态、柱高变化使用 `AnimatedContainer`（180–220ms）；`MediaQuery.disableAnimations` 为 true 时使用 `Duration.zero`。
- 无障碍语义：
  - 范围条：`Semantics(label: '统计范围')`，每个按钮 `button: true, selected: ...`。
  - 标签胶囊/标签行：`button: true, selected: ...`。
  - 趋势柱：`label: '${label} ${minutes} 分钟'`，`selected`。
  - 热力格：`label: 'M月D日 专注 N 分钟'`，未来格 `enabled: false`。
  - 图表明细条：`Semantics(liveRegion: true)`。
  - 圆环：`Semantics(label: '零分心纯净率 X%')`。
  - 空态按钮：`button: true`。

### 6.9 加载与错误态

- `sessionsProvider` 首次 loading → 页面级 `AppSpinner`，避免先闪空态再出数据。
- `sessionsProvider` error → 文本 + 重试。
- `focusTagsProvider` loading/error → 只显示「全部标签」，不阻塞主内容。

---

## 7. 文件改动

### 7.1 新增

| 文件 | 职责 |
| --- | --- |
| `lib/domain/services/archive_analytics.dart` | demo 口径纯计算 + `Archive*` 不可变模型。 |
| `lib/features/archive/ui/widgets/archive_header.dart` | kicker + 标题 + 日期胶囊。 |
| `lib/features/archive/ui/widgets/archive_range_filter.dart` | 自建范围分段 + 标签胶囊。 |
| `lib/features/archive/ui/widgets/archive_overview_card.dart` | 概览卡 + 圆环 + 辅助三格 + 查看记录。 |
| `lib/features/archive/ui/widgets/archive_trend_card.dart` | 趋势卡 + 柱状图 + 选中明细。 |
| `lib/features/archive/ui/widgets/archive_heatmap_card.dart` | 16 周热力图 + 图例 + 点击回调。 |
| `lib/features/archive/ui/widgets/archive_tag_card.dart` | 占比条 + 标签行。 |
| `lib/features/archive/ui/widgets/archive_hourly_card.dart` | 24 小时柱 + 峰值提示。 |
| `lib/features/archive/ui/widgets/archive_empty_state.dart` | 空态卡 + 开始专注 / 清除筛选。 |
| `lib/features/archive/ui/widgets/archive_records_sheet.dart` | 记录 Sheet 内容与 `show()` 入口。 |
| `lib/features/archive/ui/archive_palette.dart` | 灰阶、圆角、间距、时长等局部常量。 |
| `test/domain/archive_analytics_test.dart` | 领域层单测。 |

### 7.2 修改

| 文件 | 改动 |
| --- | --- |
| `lib/features/archive/ui/archive_view.dart` | 整体重写；移除 `_SubViewSwitcher`、`_OngoingTrekCard`、`_CompletedTrekCard`、地图、Trek/TrailMap/catalog 依赖，以及 `AppTabScope` / `overlayEmpty` / `tabActive` 逻辑。 |
| `lib/features/archive/controller/archive_controller.dart` | 删除 `ArchiveSubView` 与 `archiveSubViewProvider`；`AnalyticsFilter` 移除 `selectedDateKey`；`analyticsDataProvider` 改为 `ArchiveAnalyticsData`，不再依赖 `dailyMinutesByDateProvider` 与 `settingsProvider`。 |
| `lib/features/home/ui/home_view.dart` | 可选小改：私有 `_activeTrek` 改为读取现有 `activeTrekProvider`，消除重复逻辑。 |
| `lib/core/widgets/app_page.dart` | 增加可选 `scrollKey`（默认 null），供足迹页保持滚动位置。 |
| `lib/core/utils/format.dart` | 新增 `formatDurationSpaced`、`formatHmRange`。 |
| `test/features/archive/archive_test.dart` | 删除两条旅程档案测试；重写为新页面测试。 |
| `test/features/navigation_test.dart` | 两处「足迹与统计」断言改为「专注分析」。 |

> `activeTrekProvider` 已存在于 `data/providers_io.dart` 与 `data/providers_web.dart`，足迹页直接复用，不新增。

### 7.3 删除

- `lib/features/archive/ui/widgets/focus_analytics_panel.dart`。
- `archive_controller.dart` 中的 `ArchiveSubView` / `archiveSubViewProvider`。

### 7.4 保留不动

- `trek_report_view.dart`、`TrekReportOverlay`、`TrailMap`、Trek 相关 Provider。
- `analytics_engine.dart` 及其两个测试（旧 Web 口径对拍资产）。
- `design-demo/index.html`（已是目标真源）。
- `FocusTag` 模型、数据库、标签种子。
- 其他 3 个 Tab。

### 7.5 依赖

不新增依赖。复用 `flutter_riverpod`、`lucide_icons_flutter`、`showAppSheet/AppSheet`、`DesignTokens`、`AppTextStyles`、`FtMotion`。

> `showAppSheet` 内部基于 shadcn 的 `ShadSheet`，但它是项目既有标准封装；本次直接复用，不新增 shadcn 用法。若要求彻底自建 Sheet，需另开任务，不在本次范围。

---

## 8. 分阶段执行

### P1 领域层：`ArchiveAnalytics`

1. 定义 `Archive*` 模型（§5.3）。
2. 实现 `window(range, now)`、`scopedSessions(...)`、`previousScopedSessions(...)`。
3. 实现 `summary(...)`、`deltaPct(...)`。
4. 实现 `trendItems(...)`（四种范围分桶）。
5. 实现 `heatmap(...)`（16 周）。
6. 实现 `tagBreakdown(...)`、`hourly(...)`。
7. 实现 `sessionsOnDate(dateKey, tagFilter)`。
8. 编写 `test/domain/archive_analytics_test.dart`，覆盖：
   - 周日 / 周一 / 月末 / 年初的边界；
   - 上期对比正负与无上期；
   - 日 24 桶、周 7 天、月 N 段、年 12 月；
   - 热力未来格与 16 列、范围无关性；
- 峰值相邻两小时；
   - 标签筛选与全部标签占比；
   - 跨午夜会话统一归结束日；
   - 全量为空 vs 筛选为空的判定；
   - 标签颜色稳定映射（内置 id、自定义哈希）。

**完成标准**：新单测全绿，旧 `analytics_engine` 零改动。

### P2 控制器

1. 删除 `ArchiveSubView` / `archiveSubViewProvider`。
2. 精简 `AnalyticsFilter`，保留 `range / tagFilter / selectedBarKey`；切换范围或标签时清空 `selectedBarKey`。
3. `analyticsDataProvider` 构建一次 `ArchiveAnalyticsData`（§5.4）。
4. 复用现有 `activeTrekProvider`；可选项：首页 `_activeTrek` 改为读 Provider。

**完成标准**：`flutter analyze` 无未使用/未定义错误。

### P3 视觉组件

按 §6 规格逐个实现，先在 widget 测试中用固定数据验证几何，再接真实数据：

1. Header + 日期胶囊。
2. Range + 标签筛选。
3. Overview + 圆环。
4. Trend 柱状图。
5. Heatmap。
6. Tag 占比/列表。
7. Hourly + 峰值。
8. Empty state。

**完成标准**：组件独立渲染无溢出；390×844 与 390×1200 均无 RenderFlex overflow。

### P4 页面组装

1. `ArchiveView` 使用 `ColoredBox(bgCanvas) + SafeArea + AppPage(padding 18/18/18/118)`。
2. 组装 Header → Filter → 卡片列表；完全无数据时只显示 Header/Filter/Empty。
3. 移除旧地图、分段、旅程卡与相关 import。
4. 空态按钮按 §1 决策 4 实现。
5. 处理 loading/error。

**完成标准**：页面只出现 demo 内容；旧地图/旅程列表不再出现。

### P5 记录 Sheet 与交互收口

1. `ArchiveRecordsSheet.show(context, title, subtitle, sessions)` 使用 `showAppSheet`。
2. 「查看记录」传当期 scoped sessions。
3. 热力格用页面持有的全量 sessions + `ArchiveAnalytics.sessionsOnDate` 计算该日 sessions（受标签筛选），传入 Sheet。
4. 趋势柱点击只更新 `selectedBarKey`。
5. 标签胶囊直接选中；标签行切换 / 取消。

**完成标准**：所有入口可打开/关闭，空记录有提示。

### P6 测试、构建与视觉验收

1. 更新 `archive_test.dart` 与 `navigation_test.dart`。
2. 运行 analyze、全量测试、web build。
3. 用 Chrome 打开 `design-demo/index.html`（含 `?empty=1`）与 Flutter Web，逐项对照。
4. 深色主题下再走查一次。

---

## 9. 测试计划

### 9.1 领域单测（新增）

- `window`：日/周/月/年与上期边界。
- `summary`：总时长、活跃日、日均、纯净率（含 0 次 → null）。
- `deltaPct`：正、负、0、无上期。
- `trendItems`：四种范围的柱数、标签、分钟、当前柱。
- `heatmap`：112 格、16 列、周一起始、未来禁用、等级阈值、不受范围影响。
- `tagBreakdown`：忽略当前标签、降序、百分比。
- `hourly`：24 桶、峰值窗口、无数据文案。
- `sessionsOnDate`：日期与标签双过滤。
- 性能烟测（可选）：1000 条会话下构建 `ArchiveAnalyticsData` 不出现明显退化。

### 9.2 Widget 测试（更新）

基于 `DemoSeeder` + 固定时钟（沿用现有 `pumpArchive` 思路）：

1. 默认进入「专注分析」，标题、日期胶囊、四个范围按钮、标签胶囊存在。
2. 切换日/周/月/年，概览与趋势柱数量变化；热力图仍为 16 列。
3. 点击趋势柱出现明细文案。
4. 点击标签胶囊后概览/图表数据变化；点击标签行切换，再点取消回全部。
5. 点击热力格打开记录 Sheet，标题含日期，关闭按钮可关闭。
6. 点击「查看记录」打开当期记录 Sheet。
7. 完全无数据 → demo 空态；筛选无结果 → 「当前筛选暂无记录」+ 清除筛选。
8. 空态按钮：有活跃路线 → 出发配置；无活跃路线 → 探索。
9. 旧内容断言移除：不再出现「统计洞察」「旅程档案」「世界足迹总览」。
10. 无障碍：范围/标签/柱/热力格的可点元素具备 button/selected 语义。

> 现有 `pumpArchive` 使用 390×1000；新页面更长，断言下方卡片前需 `scrollUntilVisible` 或调高测试视口。

### 9.3 回归

- `navigation_test.dart`：足迹 Tab 断言改为「专注分析」。
- `analytics_summary_test.dart`、`golden_parity_test.dart`：**保持不变**，确认旧引擎未被误改。
- 全量 `flutter test`。

---

## 10. 验证命令（PowerShell）

> 本机 git-bash 直接跑 `flutter` 会失败；按 `docs/启动指令.md` 使用 PowerShell 与固定路径。

```powershell
cd <repo>\focustrail_flutter
D:\flutter-3.47.9\bin\flutter.bat analyze
D:\flutter-3.47.9\bin\flutter.bat test test\domain\archive_analytics_test.dart
D:\flutter-3.47.9\bin\flutter.bat test test\features\archive\archive_test.dart
D:\flutter-3.47.9\bin\flutter.bat test
D:\flutter-3.47.9\bin\flutter.bat build web
```

预览：

```powershell
cd <repo>\focustrail_flutter; D:\flutter-3.47.9\bin\flutter.bat run -d chrome
```

设计对照：

- Chrome 打开 `design-demo/index.html` 并切到「足迹 Archive」；
- Chrome 打开 `design-demo/index.html?empty=1` 查看空态；
- Chrome 打开 Flutter Web 预览。

---

## 11. 验收清单

- [ ] 页面只包含 demo 的专注分析内容，旧地图/分段/旅程列表完全移除。
- [ ] 日/周/月/年切换后，日期胶囊、概览、趋势、标签、时段按 demo 口径变化；热力图只随标签变化。
- [ ] 标签胶囊直接选中、标签行切换可用，取消后恢复全部。
- [ ] 趋势柱点击有选中态与明细文案。
- [ ] 热力格点击打开对应日期记录 Sheet。
- [ ] 「查看记录」打开当期记录 Sheet。
- [ ] 记录 Sheet 的标题、副标题、排序、空态符合 §4.8。
- [ ] 两种空态正确：完全无会话 → 开始专注；筛选为 0 → 清除筛选。
- [ ] 空态按钮正确跳转（活跃路线 → 出发配置；否则 → 探索）。
- [ ] 增删标签后，其他标签颜色不变。
- [ ] 浅色/深色主题均可读，无写死浅色背景；深色下无不可见阴影。
- [ ] 390 宽度下无横向滚动与 RenderFlex overflow。
- [ ] 关键可点元素具备无障碍语义。
- [ ] 筛选切换后滚动位置不跳回顶部。
- [ ] `flutter analyze` 0 issue。
- [ ] 新增领域单测与更新后的 widget 测试全绿。
- [ ] 旧引擎的两个测试保持通过。
- [ ] `flutter build web` 成功。
- [ ] Chrome 预览与 demo 逐项对照通过。

---

## 12. 已知偏差（相对 demo）

| 偏差 | 原因 |
| --- | --- |
| 记录 Sheet 最大高度 90%（demo 82%） | 复用项目 `showAppSheet` 的既有约束，内部滚动。 |
| 标签占比条用 flex 权重，非绝对百分比宽度 | 避免四舍五入后总宽溢出，视觉近似。 |
| 底部 86px 纯色遮罩不复刻 | 由现有底部 Tab 栏与页面 padding 承担，避免双层遮挡。 |
| 筛选无结果显示「当前筛选暂无记录」 | 已确认；demo 会显示「从一段专注开始」。 |
| 跨午夜会话按结束日归属 | 已确认；与 demo 的 `startedAt` 分桶有差异。 |
| 深色主题配色为 token 派生 | demo 无深色版；数值与浅色 demo 存在色阶差异。 |
| 记录 Sheet 的 shadcn 实现 | 复用项目既有 `showAppSheet`，不新增 shadcn 用法。 |

---

## 13. 已确认的口径补充（原待确认项）

以下三项已于 2026-12-01 确认，直接按最终结论实现。

### 13.1 标签颜色稳定性

- 最终：**稳定映射**。内置标签按 `id` 固定灰阶；自定义标签用稳定哈希取模。
- 理由：产品经理视角，颜色稳定优先于「颜色唯一」；撞色有名称与色点兜底，不会影响识别。

### 13.2 筛选无结果空态

- 最终：**区分两种空态**。
- 完全无会话 → 「从一段专注开始」+「开始专注」。
- 有会话但筛选为 0 → 「当前筛选暂无记录」+「清除筛选」。

### 13.3 跨午夜会话口径

- 最终：**全部按 `endedAt`**（范围、日趋势小时、时段小时、热力、记录日期）。
- 理由：与全站「跨午夜归结束日」一致，保证趋势总和 = 概览总和。

---

## 14. 风险与应对

| 风险 | 应对 |
| --- | --- |
| 真实数据量少，图表接近空态 | 用 `DemoSeeder` 固定时钟测试；验收时分别看空态与有数据态。 |
| 周/月/年边界（周一、月末、跨年） | 领域层单测覆盖；所有计算只依赖注入的 `now`。 |
| 旧测试或其他页面引用被删 Provider | 全局搜索 `ArchiveSubView` / `archiveSubViewProvider` / `selectedDateKey` 后再删；全量测试兜底。 |
| 旧引擎被误改导致对拍失败 | `AnalyticsEngine` 本次零改动；两个旧测试保持通过。 |
| 深色模式灰阶对比不足 | 统一 `inkPrimary` + alpha 8 档；走查深色。 |
| Sheet 高度与项目封装差异 | 沿用 `showAppSheet` 90% 上限；内部滚动。 |
| 标签百分比四舍五入导致占比条总宽偏差 | 用 flex 权重分配。 |
| 稳定哈希导致两个标签撞色 | 可接受；名称与色点仍可区分，不为此引入受列表顺序影响的动态分配。 |
| 页面过长导致测试点击不到下方卡片 | 测试视口调高或 `scrollUntilVisible`。 |
| `AppPage` 增加 `scrollKey` 影响其他页面 | 参数可选、默认 null；只改足迹页调用。 |

---

## 15. 明确不做

- 不修改 `design-demo/index.html`（本次直接以现有 demo 为真源）。
- 不删除 `trek_report_view.dart` / `TrekReportOverlay` / `TrailMap`。
- 不修改 `AnalyticsEngine` 及其两个测试。
- 不修改 `FocusTag` 模型、数据库结构或标签种子。
- 不新增第三方依赖。
- 不改动旅程、探索、基地、设置页（首页的 `_activeTrek` 仅在需要消除重复时改为复用现有 Provider）。
- 不把记录行做成可跳转。
---

## 16. 执行结果（2026-12-01）

### 已交付

- 新增 `domain/services/archive_analytics.dart`（demo 口径纯计算 + `Archive*` 模型）。
- 重写 `features/archive/ui/archive_view.dart`，新增 11 个 UI 文件与 `archive_palette.dart`。
- 重写 `features/archive/controller/archive_controller.dart`；删除 `ArchiveSubView` / `selectedDateKey` / `focus_analytics_panel.dart`。
- `AppPage` 增加可选 `scrollKey`；`format.dart` 增加时长/时间区间格式化。
- 新增 `test/domain/archive_analytics_test.dart`（26 项）；重写 `test/features/archive/archive_test.dart`（10 项）；更新 `navigation_test.dart` 两处足迹断言。
- 更新 `features/archive/README.md`。

### 验证

- `flutter analyze`：0 issue。
- `flutter test test/domain`：106 项全部通过（含旧 `AnalyticsEngine` 对拍）。
- `flutter test test/features/archive/archive_test.dart`：10 项全部通过。
- `flutter build web`：成功。
- Ego lite 实际打开独立预览：390 宽度截图核对通过；周/日切换、热力图、标签、时段均正常。
- 记录 Sheet、空态跳转、标签筛选由 widget 测试覆盖。

### 全量测试现状

`flutter test` 仍有 13 个既有失败，均与足迹页无关：默认主题期望、首页旧文案、探索/专注流程、基地模态等。足迹页与领域层相关测试全部通过。

### 实现中的小偏差

- 空态细分为三种：完全无会话 / 当前范围无记录 / 标签筛选无结果。
- `ArchiveHourlyDistribution` 增加 `peakStartHour`，用于峰值两桶高亮。
- 记录 Sheet 关闭使用 `Navigator.maybePop`，测试 key 为 `archive-records-close`。