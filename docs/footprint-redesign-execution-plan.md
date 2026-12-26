# 足迹页改版执行计划

> 状态：**待确认**（2026-12-26，已补充「自定义区间」并完成一轮漏判/误判审查）
> 范围：`focustrail_flutter/` 的足迹页（`features/archive`）及其领域计算、文案、测试与文档。
> 演示稿：[`design-demo/footprint-redesign.html`](../design-demo/footprint-redesign.html)。本计划在演示稿基础上补充「去『年』」「任意日期与自定义区间」「日历锚点」等定案，执行时同步更新演示稿。

## 1. 已确认决策

| 项 | 决定 |
|---|---|
| 标题 | 用「足迹」统一：删掉眉题「专注数据」与大标题「专注分析」，H1 复用 `tabArchive`（足迹） |
| 范围 | 本次一起做：A 结构与空态、B 主总结与卡片、C 数据口径/文案/测试，不分期砍需求 |
| 历史周期 | 本次做：可回看任意日期对应的日 / 周 / 月，不再只看今天、本周、本月 |
| 「年」选项 | **从足迹页移除**，浏览粒度只保留日 / 周 / 月 + 自定义区间；`StatsRange.year` 保留给旧引擎/对拍资产，不删共享枚举 |
| 任意日期 | 两种方式并存：①「锚点日期 + 日/周/月」；②**自定义起止区间**（任意连续日期，2–366 天，结束日不晚于今天） |

> 年度总结以后单独做「年度回顾」卡片/分享页，不恢复「年」Tab；需要看一年左右的连续区间时用自定义区间（最长 366 天）。

## 2. 目标与非目标

### 2.1 目标

1. 页面只叫「足迹」，从「BI 数据面板」变成「看得懂的专注回顾」。
2. 任意日期可回看：日 / 周 / 月 × 任意锚点，外加任意起止区间的自定义视图。
3. 所有数字有明确口径：同期对比、自定义区间对比、样本门槛、按时段开始时间统计、日历跟随所选周期。
4. 空态不再有死筛选器、死胡同；首次使用、所选周期无记录、标签筛选为空各有出口。
5. 触控热区 ≥ 44px，标签筛选只出现一次，深色/大字号/四语言不溢出。

### 2.2 非目标

- 不做年度回顾、不做任意偏移对比（只能和紧邻的等长前区间比）、不做多区间叠加对比。
- 不做超过 366 天的自定义区间；更长跨度留给后续年度回顾。
- 不改数据库 schema、不改会话归属规则（仍按 `endedAt` 归结束日）、不改 Web 端（`web/` 冻结期只跟随数据）。
- 不引入第三方日历包；选择器用项目现有 `showAppSheet` + 纯 widgets 实现。
- 不改 `StatsRange` 共享枚举、不改旧 `analytics_engine.dart` 对拍资产。

## 3. 页面结构与交互

### 3.1 页面骨架

```
足迹                                  回到本周
[ 日 | 周 | 月 | 自定义 ]
[ ‹ ]  [ 本周 · 12月21日—27日  ⌄ ]  [ › ]

本周专注                          较上周同期 +12%
8 小时 50 分
6 个活跃日 · 13 段专注
周三最投入，常在 09:00–11:00 开始专注

活跃日均        零分心场次        行进里程
88 分钟         11 / 13 段        18.6 公里
──────────────────────────────────────────
查看这 13 段记录                       →
[ 专注节奏 ]  [ 时间去向 ]  [ 专注时段 ]
长期坚持 · 截至所选周期
[ 坚持日历 ]
```

- H1 固定「足迹」；右上「回到…」按钮（44px 热区）：
  - 日 / 周 / 月且不在当前周期：显示「回到今天 / 回到本周 / 回到本月」；
  - 自定义模式：始终显示「回到本周」，点击退出自定义并回到当前周；
  - 当前周期：不显示。
- 粒度分段：日 / 周 / 月 / 自定义，四项等宽，44px 高；**不再有「年」**。
- 周期导航行：左箭头 / 中间周期按钮 / 右箭头，三者均 44px 高；中间按钮带日历图标与下箭头，点击打开选择器 Sheet。
- 首次使用（从未有任何会话）：隐藏分段、周期导航、日期、标签筛选，只保留 H1 与首次空态。
- 标签胶囊整行移除；标签筛选只在「时间去向」卡片内；选中后顶部出现 `只看「X」 清除` 状态条（非首次空态）。
- 日视图隐藏「专注时段」卡（避免两张 24 小时图重复）；周 / 月 / 自定义（≥3 天）显示；自定义 2 天时不可能满足「5 段且跨 3 天」门槛，直接不渲染。

### 3.2 周期标签

| 粒度 | 当前周期 | 过去周期 |
|---|---|---|
| 日 | `今天 · 12月26日 周六` | `12月17日 周四`；不在今年带年份 `2025年3月10日 周一` |
| 周 | `本周 · 12月21日—27日`；跨年带两端年份 | `12月14日—20日`；不在今年带年份 `2025年3月3日—9日`；跨年 `2025年12月29日—2026年1月4日` |
| 月 | `本月 · 12月` | `2026年11月`（过去月份始终带年份） |
| 自定义 | `12月3日—12月17日`；跨年时两端都带年份 `2025年12月3日—2026年1月5日`；不在今年也带年份 | 同左 |

- Hero 标签：当前周期用「今日专注 / 本周专注 / 本月专注」；过去周期与自定义用周期标签 + 「专注」（如 `12月14日—20日专注`、`12月3日—17日专注`）。各语言用参数化 ARB 模板，不硬拼语序。
- 记录 Sheet 标题沿用 `{period}专注记录`；自定义为 `12月3日—17日专注记录`；副标题带周期标签、时长、段数、标签筛选上下文。

### 3.3 周期与锚点模型

状态字段：`period`（`day / week / month / custom`）、`anchorDate`（可空）、`customRange`（`start / end`，含首尾的 dateOnly）。

- `anchorDate == null`：日 / 周 / 月的当前周期，跟随 `clockProvider`，窗口为「周期开始 → 现在」的至今口径；跨午夜自动跟随新的一天。
- `anchorDate != null`：严格过去的日 / 周 / 月周期，窗口为该周期的**完整周期**；`anchorDate` 一定落在所选周期内。
- `customRange != null`：仅 `period == custom` 时成立，`anchorDate` 归一为 `null`；区间为含首尾的完整自然日，`2 ≤ 天数 ≤ 366`，`end ≤ 今天`。
- 归一规则：**任何会让日 / 周 / 月所选周期包含今天的操作，都把 `anchorDate` 归一为 `null`**，避免「停在当前周但明天变成过去周」。

| 操作 | 行为 |
|---|---|
| 左箭头（上一周期） | 日/周/月：回退一个完整周期，总是可用；自定义：整体前移 N 天（等长前区间），总是可用 |
| 右箭头（下一周期） | 日/周/月：仅当所选周期早于当前周期时可用，前进后若包含今天则归一为 `null`；自定义：整体后移 N 天，仅当移动后的结束日 ≤ 今天时可用，否则禁用 |
| 回到今天/本周/本月 | `anchorDate = null`，保持当前粒度；自定义模式的按钮是「回到本周」：`period = week, anchorDate = null, customRange = null` |
| 切换到日/周/月 Tab | 自定义 → 取 `customRange.end` 作为锚点；若新周期包含今天则归一为 `null`。日/周/月之间切换保留 `anchorDate` |
| 点击「自定义」Tab | 不立即改状态：先打开区间选择 Sheet，预填当前窗口的 `start .. min(end-1, 今天)`；确认后才切到自定义，取消则保持原 Tab |
| 自定义区间内改选 | 点中间周期按钮打开区间选择 Sheet，预填当前自定义区间；确认后替换区间 |
| 日/周/月 Tab 选中日期 | 选中日期落在当前周期则 `null`，否则存 `dateOnly` |

示例：今天 2026-12-26（周六），默认「周」→ 当前周 `12月21日—27日`，数据截至 26 日。点左箭头 → 锚点 `2026-12-19`，完整周 `12月14日—20日`；切到「月」→ 12 月包含今天，归一为当前月；切到「日」→ 当前日。切到「自定义」→ 预填 `12月21日—12月26日`，可改成 `12月3日—12月17日`。

> 等长平移的边界：自定义区间 `12月1日—10日`（10 天）右箭头可到 `12月11日—20日`；再右移会到 `12月21日—30日`，超过今天，因此右箭头禁用，不会自动截成 `12月21日—26日`（那会改变天数与对比口径）。尾部不足 N 天的区间由选择器或「最近 7 天/最近 30 天」预设完成。

### 3.4 选择器 Sheet

新组件 `ArchiveDatePickerSheet`，通过 `showAppSheet<DateTime>` / `showAppSheet<ArchiveDateRange>` 打开；日/周/月点选即生效并关闭，自定义区间点「查看这 N 天」确认后生效。

- **日模式**：标题「选择日期」；月份标题 `2026年12月` + 前后月箭头（不能翻到未来月份）；周一开头的 7 列月历；未来日期禁用；今天带描边、选中日期反色；底部快捷「今天」。
- **周模式**：标题「选择一周」；同月历，但点任意一天选中其所在整周（整行高亮）；底部快捷「本周」；返回该周内的一天作为锚点；跨月周在任一侧月份点击都选中同一周。
- **月模式**：标题「选择月份」；年份 `‹ 2026 ›`（不能超过当前年）+ 12 个月 3×4 网格；未来月份禁用；底部快捷「本月」；返回该月内一天（保持锚点日号，超出当月天数则夹到月末；当前月返回今天）。
- **自定义区间模式**：标题「选择日期区间」；同一月历，两击选范围：
  - 第 1 次点击设开始日；第 2 次点击设结束日；若第 2 次早于开始日，则以该日重新开始选择；点已选开始日不产生 1 天区间（保持等待结束日）。
  - 未来日期禁用；结束日不得早于开始日；**至少 2 天、最多 366 天**（含首尾）；超过 366 天时高亮只到第 366 天，底部提示「最多选择 366 天」，确认按钮禁用。
  - 开始日、结束日实心圆，区间内浅底；跨月选择时翻月保留已选开始日；可「重选」清空。
  - 底部预览 `12月3日—12月17日 · 共 15 天`；快捷预设「最近 7 天」「最近 30 天」（含今天）只填入选区，仍需点确认。
  - 确认按钮 `查看这 N 天`；只选 1 天时提示「只看一天请用「日」」，按钮禁用。
- 选中今天/本周/本月时统一返回今天，由控制器归一为 `null`；自定义确认时若结束日为今天，仍存自定义区间（不归一成周/月）。
- 无障碍：日期格 ≥ 44px，带完整日期/周范围/区间语义；禁用态 `enabled: false`；打开后焦点进入 Sheet，关闭恢复触发按钮；动效遵守 `disableAnimations`。
- 选择器不依赖 `features/schedule`，不调用 Material `showDatePicker`。

### 3.5 空态

| 场景 | 判定 | 展示 | 动作 |
|---|---|---|---|
| 首次使用 | 全部会话为空 | 保留 H1；隐藏分段/导航/筛选；插画 + 「从第一段专注开始」+ 三条价值预览 | 主：开始第一段专注（走原出发逻辑） |
| 所选周期/区间无记录 | 所选范围内（全部标签）无会话 | 保留 H1/分段/导航；紧凑空态卡；下方仍显示坚持日历 | 主：查看最近记录；次：开始专注；自定义/过去周期右上已有「回到本周」 |
| 标签筛选为空 | 范围内有会话，但当前标签无会话 | 保留 H1/分段/导航 + 筛选状态条；空态卡；下方日历仅显示该标签 | 主：清除筛选；次：开始专注 |

- 「查看最近记录」：取符合当前标签的最近一段会话的结束日，**切换到「日」粒度**并把锚点设到该日（若就是今天则 `anchorDate = null`）；若当前标签没有任何会话，则隐藏该按钮。自定义区间空态同样走这个出口，避免跳到另一个空区间。
- 空态卡标题/描述：日/周/月用周期文案（如「今天还没有专注记录」「这一周还没有专注记录」）；自定义用「所选区间还没有专注记录」；筛选空带标签名（如「这个区间没有『写作创作』的记录」）。
- 空态卡不再用图表图标；范围空用日历图标、筛选空用筛选图标。

### 3.6 自定义区间的展示规则

- **趋势分桶**（避免长区间柱子过多或过少）：

  | 区间天数 N（含首尾） | 分桶 | 桶数上限 | 轴标签 | 桶完整标签 |
  |---|---|---|---|---|
  | 2–31 天 | 每天一桶 | 31 | `12/3` | `12月3日` |
  | 32–120 天 | 从开始日起每 7 天一段，末段可不足 7 天 | 18 | 桶起始 `12/3` | `12月3日—9日`（跨月/跨年带完整日期） |
  | 121–366 天 | 按自然月裁剪：首尾月只取区间内日期，中间为完整月 | 13 | 同年 `12月`；跨年 `25/12` | 完整月 `2025年12月`；首尾残月 `2025年12月26日—31日` |

- 趋势 meta / 选中明细 / Hero 洞察的「最投入」都使用桶完整标签（如 `12月9日最投入`、`12月3日—9日最投入`、`2025年12月最投入`），再接「常在 HH:00–HH:00 开始专注」。
- 自定义区间始终显示「专注时段」卡（N ≥ 3）；按开始小时统计、样本门槛与标准模式一致；2 天区间不渲染（不可能满足 3 天门槛）。
- 坚持日历锚点取 `customRange.end`；「长期坚持」副说明显示「截至所选周期」。
- 自定义区间不自动切换成周 / 月 Tab：选 `12月14日—20日` 仍是自定义，对比口径是「较前 7 天」；选 31 天也不等于自然月，对比口径是「较前 31 天」。想要日历周/月口径，请用「周」「月」Tab。
- 自定义区间与周 / 月 Tab 的切换：切走时锚点取区间结束日；切回来时预填当前窗口，不保留上次自定义区间（避免状态歧义）。

## 4. 数据口径

### 4.1 窗口与同期对比

所有日期归属仍按 `endedAt`（跨午夜归结束日）；窗口为左闭右开。

| 粒度 | 当前周期窗口 | 过去完整周期窗口 | 上一期（当前周期） | 上一期（过去周期） | 对比文案 |
|---|---|---|---|---|---|
| 日 | 今天 00:00 → 明天 00:00（实际数据只到当前时刻） | 锚点日 00:00 → 次日 00:00 | 昨天 00:00 → 昨天同时刻（`昨天 00:00 + (now - 今天 00:00)`） | 锚点前一天整日 | 当前 `较昨日同时段`；过去 `较前一日` |
| 周 | 周一 00:00 → 明天 00:00 | 周一 00:00 → 下周一 00:00 | 上周一 00:00 → `上周一 + (now - 本周一)`，封顶本周一 00:00 | 上一完整周 | 当前 `较上周同期`；过去 `较前一周` |
| 月 | 1 日 00:00 → 明天 00:00 | 1 日 00:00 → 下月 1 日 00:00 | 上月 1 日 00:00 → `上月 1 日 + (now - 本月 1 日)`，封顶本月 1 日 00:00 | 上一完整月 | 当前 `较上月同期`；过去 `较前一月` |
| 自定义 | `start 00:00 → end+1 天 00:00`（含首尾完整自然日；若 end=今天则今天只到当前时刻） | 同左（自定义本身就是完整区间） | `start - N 天 00:00 → start 00:00`（紧邻的等长前区间） | 同左 | `较前 N 天`（N 为含首尾天数） |

- 自定义区间对比说明：结束日为今天时，当前区间包含今天已发生的数据，而前区间是 N 个完整自然日；这是「自然日等长」口径，不按小时截断。需要严格同时段对比时用日/周/月的当前周期。
- 不再出现「本周 6 天 vs 上周 7 天」的偏差；过去完整周/月对完整上一期；自定义对紧邻等长前区间。
- 上一期总时长为 0 时显示「暂无同期对比」；相等显示「与{上期}持平」；涨跌都用中性色，不用红绿。
- `ArchiveSummary` 增加 `previousTotalMinutes`（或 `deltaMinutes`），用于对比文案的 `title`/语义（“比上周同期多 1 小时”“比前 15 天少 40 分钟”）。
- 空集合仍 `purityPct = null`、`deltaPct = null`。

### 4.2 趋势（专注节奏）

- 日：24 根，按 `startedAt.hour` 归档；标签只显示 0/6/12/18/23 时，峰值/选中柱显示数值。
- 周：固定 7 根（周一至周日）；过去完整周无「当前柱」，当前周 `isCurrent` 标今天。
- 月：当前月按 `ceil(today.day / 7)` 分桶，最后一桶到 today；过去完整月按当月天数分桶（如 11 月为 1–7 / 8–14 / 15–21 / 22–28 / 29–30），最后一桶标签为 `29–30`。
- 自定义：按 3.6 的规则分桶；`isCurrent` 表示该桶包含今天（仅当区间结束日为今天且桶覆盖今天），否则为 false。
- 去掉常驻灰色提示条；卡片头下方一行 meta：默认「{峰值桶}是本周/本月峰值 · 时长」，选中后「{桶标签} · 时长 · N 段专注」，再次点击取消选中。自定义/过去周期的默认 meta 用「{峰值桶}最投入 · 时长」或「峰值 · 时长」，避免“本周”错位。
- 柱图有基线；峰值/选中柱反色并标数值；其他柱按主题 token 透明度；无障碍语义含桶标签与分钟。
- 桶数 > 8 时轴标签最多显示 6 个刻度（首、尾、中间等距取整），其余桶只画柱不标轴文；日视图固定 0/6/12/18/23。峰值/选中桶的完整标签始终在 meta 与数值标注里可见。
- 密集模式（> 12 桶）：柱间距 1px、柱顶圆角收窄到 4px；避免 31 根柱时圆角过大变成“胶囊”。

### 4.3 时间去向（标签）

- 顶部标签胶囊删除；`ArchiveTagCard` 行可点击筛选，再点取消；选中行高亮 + 卡片副标题「已筛选「X」· 再点一次取消」。
- 卡片始终展示所选范围**全部标签**的时长占比（不受标签筛选影响），便于切换；筛选影响 Hero、趋势、时段、日历、空态。
- 每行：标签名 + 时长 · 百分比 + 水平条；占比条宽度按精确占比，显示百分比四舍五入；行高 ≥ 44px。
- 无标签记录时显示空文案。

### 4.4 专注时段

- 24 桶按 `startedAt.hour` 统计（与「按开始时间统计」副标题一致）；日期归属仍按结束日，跨午夜记录在口径注释与测试中固定。
- 峰值窗口：连续两小时桶时长之和最大；平局时优先首小时时长更大的窗口（避免把 0 值小时拼进窗口）。
- 样本门槛：**至少 5 段专注且分布在至少 3 个不同日期**才给出「常在 HH:00–HH:00 开始专注」；否则显示「记录还不多，先不急着总结节律」，不显示峰值高亮。
- 文案去掉「高效窗口」；副说明「按开始时间统计 · 基于 N 段专注，仅作回顾参考」。
- 日视图不渲染本卡；自定义区间（N ≥ 3）渲染，2 天区间不渲染。

### 4.5 坚持日历

- **锚点改为所选范围的最后一天**：当前日/周/月为今天；过去日/周/月为周期末日；自定义为 `customRange.end`。展示截至该日的近 16 周；最后一列中晚于锚点的格子禁用。
- 分区标题「长期坚持」，副说明「截至所选周期」；卡片副标题：当前 `近 16 周 · 每格代表一天`，过去/自定义 `截至 {date} 的近 16 周 · 每格代表一天`；有标签筛选时前缀 `仅看「X」·`。
- 等级阈值不变：0 / <30 / <60 / <120 / ≥120 分钟。
- 交互改为「先选中，再查看」：点击格子只更新 `selectedHeatDayKey`，下方详情行显示 `日期 · 时长 · N 段专注`（或“这一天没有…记录”），右侧「查看记录」按钮（44px）打开当日 Sheet；默认选中锚点日。
- `ArchiveHeatmapCell.isFuture` 改名为 `isDisabled`（超出锚点即禁用，不一定是未来）；**新增 `topTagId`**（替代直接消费原始 `topTagName`），由 UI 按 `topTagId` + 当前语言解析标签名，修复屏幕阅读器读到 `Work` 等英文兜底名的问题。
- 选中/今天/禁用状态在深浅主题都有明确视觉区分；选中时不再叠加“今天”外圈。

### 4.6 记录 Sheet

- 周期 / 自定义区间 / 当日记录都按结束日分组：日期 + 周几 + 当日总时长/段数；行内显示标签名、开始–结束时间、分心次数、时长。
- 关闭按钮热区 44px；空列表文案；标题/副标题按 3.2 生成；自定义区间记录可跨多天，分组头显示每天小计。

## 5. 技术方案

### 5.1 领域层：`lib/domain/services/archive_analytics.dart`

新增：

```dart
enum ArchivePeriod { day, week, month, custom }

/// 含首尾的 dateOnly 区间；仅 period == custom 时使用。
/// 值对象：实现 == / hashCode，供 AnalyticsFilter 与 Riverpod 正确判等。
class ArchiveDateRange {
  const ArchiveDateRange({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
  int get dayCount; // 用 UTC 日历日差 + 1，避免夏令时 23/25 小时日导致少算一天
}
```

调整：

```dart
ArchiveRangeWindow window(
  ArchivePeriod period,
  DateTime now, {
  DateTime? anchorDate,
  ArchiveDateRange? customRange,
});

ArchiveAnalyticsData buildData({
  required List<FocusSession> sessions,
  required List<FocusTag> tags,
  required ArchivePeriod period,
  DateTime? anchorDate,
  ArchiveDateRange? customRange,
  required String tagFilter,
  required DateTime now,
});
```

- `ArchiveRangeWindow` 字段：`period`、`anchorDate`（日/周/月解析后的实际锚点；custom 为 null）、`customRange`、`start`、`end`、`previousStart`、`previousEnd`、`isCurrent`（仅日/周/月当前周期为 true）、`isCustom`、`endsToday`、`heatmapAnchorDate`。
- 不变量校验：`custom` 必须给 `customRange`，`start/end` 为 dateOnly、`end > start`、`dayCount` 2–366、`end <= today`；非 custom 忽略/拒绝 `customRange`；`anchorDate` 为未来时归一为 `null`。非法入参在 controller 侧拦截，domain 侧 `ArgumentError` 兜底。
- 日期加减一律用日历日（`DateTime(y, m, d ± n)`），跨度/天数用 UTC 日历日差计算；不要用 `Duration(days: n)` 或本地 `difference().inDays` 跨夏令时，避免前区间/天数少一天。
- `ArchiveSummary` 增加 `previousTotalMinutes`；保留 `deltaPct` 语义。
- `ArchiveTrendItem` 增加 `startDate`、`endDate`（含首尾）与 `bucketUnit`（hour/day/range/month 等，供 UI 格式化标签）；`key` 继续作为选中标识。自定义日桶 key `day-YYYY-MM-DD`，周段 key `span-i`，月桶 key `month-YYYY-MM`。
- `buildTrend` / `buildHourly` 改按 `startedAt.hour` 取小时；`buildHourly` 增加样本门槛与平局规则；`ArchiveHourlyDistribution` 暴露 `hasEnoughData`（必要时加 `sampleCount` / `distinctDays`）。
- `buildHeatmap` 增加 `anchorDate`（日历最后一天），由 `buildData` 传入 `heatmapAnchorDate`；`ArchiveHeatmapCell.isFuture` → `isDisabled`；新增 `topTagId`（保留 `topTagName` 仅作非本地化兜底或删除，调用方统一走 id）。
- 删除 `ArchiveAnalytics` 里的年分支与 `StatsRange` 依赖；`StatsRange` 保留在 `domain/models/enums.dart` 供旧引擎与对拍测试使用。
- 纯函数辅助：`startOfPeriod`、`previousAnchor`、`nextAnchor`、`normalizeAnchor`、`customTrendBucket`（供 controller 与测试复用，避免 UI 自己算日期）。

### 5.2 控制器：`features/archive/controller/archive_controller.dart`

```dart
class AnalyticsFilter {
  const AnalyticsFilter({
    this.period = ArchivePeriod.week,
    this.anchorDate,            // null = 当前周期；custom 时必须为 null
    this.customRange,           // 仅 period == custom 时非空
    this.tagFilter = ArchiveAnalytics.allTags,
    this.selectedBarKey,
    this.selectedHeatDayKey,
  });
  ...
}
```

`AnalyticsFilter` 的 `==` / `hashCode` 必须包含 `period`、`anchorDate`、`customRange`、`tagFilter`、`selectedBarKey`、`selectedHeatDayKey`；否则 Riverpod 可能不重建或错误复用旧数据。`selectedHeatDayKey` 在周期/区间变化后重置为新的 `heatmapAnchorDate`（当前周期为今天）。

控制器方法：

- `selectPeriod(ArchivePeriod)`：日/周/月之间保留锚点；从自定义切走取 `customRange.end` 为锚点；若新周期包含今天则归一为 `null`；清 `selectedBarKey`、重置 `selectedHeatDayKey`。传入 `custom` 时不直接改状态（由 `setCustomRange` 完成）。
- `setCustomRange(ArchiveDateRange)`：校验 2–366 天、end ≤ 今天；`period = custom, anchorDate = null, customRange = range`；清柱选中、重置日历选中。
- `previousPeriod()` / `nextPeriod()`：日/周/月用锚点前后移；自定义整体前后移 N 天，next 后若 `end > 今天` 则禁用（controller 侧 no-op）；`nextPeriod` 进入当前周期时归一为 `null`。
- `goToCurrent()`：日/周/月置 `anchorDate = null` 并保留粒度；自定义置 `period = week, anchorDate = null, customRange = null`（对应右上「回到今天/本周/本月/本周」）。
- `selectDate(DateTime date)`：按当前日/周/月粒度归一；清柱选中、重置日历选中。
- `selectTag(String)` / `clearTagFilter()` / `toggleBar(String)` / `selectHeatDay(String)` / `reset()`。
- `analyticsDataProvider` 改传 `period`、`anchorDate`、`customRange`；仍只读 `archiveSessionsProvider` / `archiveTagsProvider` / `clockProvider`。
- 状态只在内存中，不持久化；App 重启默认回到当前周；从自定义切走不保留上次区间。

### 5.3 UI 文件

新增：

- `ui/widgets/archive_period_navigator.dart`：左右箭头 + 中间周期按钮；处理禁用态、自定义区间标签、语义、44px 热区。
- `ui/widgets/archive_date_picker_sheet.dart`：日 / 周 / 月 / 自定义区间四种模式；日/周/月返回 `DateTime`，自定义返回 `ArchiveDateRange`（可用两个静态入口或统一结果类型）。
- `ui/widgets/archive_hero.dart`：无卡片主总结（总时长、同期对比、洞察、三项指标、查看记录）。
- `ui/widgets/archive_first_run.dart`：首次空态（插画 + 价值预览 + CTA）。
- `ui/widgets/archive_filter_banner.dart`：`只看「X」 清除` 状态条。

调整/替换：

- `ui/widgets/archive_header.dart`：只保留 H1「足迹」+ 条件显示的「回到今天/本周/本月/本周（自定义）」。
- `ui/widgets/archive_range_filter.dart` → 替换为 `archive_period_filter.dart`：日 / 周 / 月 / 自定义四项分段，无标签胶囊；点「自定义」只触发打开选择器，不直接改状态。
- `ui/widgets/archive_overview_card.dart` → 删除，由 `archive_hero.dart` 取代。
- `ui/widgets/archive_trend_card.dart`：去掉灰色提示条、峰值/选中数值标注、24 小时关键刻度、完整月/自定义分桶标签（用 `startDate/endDate` 格式化）。
- `ui/widgets/archive_tag_card.dart`：标题「时间去向」、行内进度条、选中筛选反馈。
- `ui/widgets/archive_hourly_card.dart`：样本门槛文案、按开始时间说明、新峰值高亮。
- `ui/widgets/archive_heatmap_card.dart`：锚点窗口、选中态 + 详情行 + 查看记录按钮、禁用格、本地化语义（`topTagId`）。
- `ui/widgets/archive_empty_state.dart`：拆成通用紧凑空态卡（周期/自定义空、筛选空），首次空态用 `archive_first_run.dart`。
- `ui/widgets/archive_records_sheet.dart`：按日分组、44px 关闭按钮、标题口径。
- `ui/archive_l10n.dart`：周期标签（含自定义区间/跨年）、对比文案、洞察、选择器、空态、记录标题的格式化函数。
- `ui/archive_view.dart`：唯一取数入口；按 `data` 分支组装；页面内不再出现标签胶囊；日视图隐藏时段卡；保留 `archiveDevMockBar`；自定义 Tab 的打开选择器流程在此协调。
- `ui/archive_palette.dart`：补充 44px 热区/间距常量（如需要）。

边界约束：所有卡片仍是纯展示组件，只收不可变数据与回调；不新增跨 feature import；不引入 Material 组件；选择器只用 `showAppSheet`。

### 5.4 文案与 i18n

- 人工维护 `lib/l10n/arb/app_zh.arb`、`app_en.arb`、`app_ja.arb`、`app_zh_Hant.arb`；同一提交执行 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n`。
- H1 复用 `tabArchive`，不新增重复标题 key；移除 `archiveDataLabel`、`archiveAnalysisTitle`、`archiveRangeYear`、`archivePeriodYear`、`archiveAllTags` 等不再使用的 key（先 grep 确认无调用）。
- 新增 key 分组：
  - 导航/当前周期：`archiveBackToCurrent`（回到今天/本周/本月）、`archiveBackToThisWeek`、`archiveCurrentToday/Week/Month`、`archivePeriodSemantics`、`archiveCustomPeriodTab`（自定义）。
  - 日期格式：`archiveWeekdayMondayFull`…`SundayFull`、`archiveYearMonth`、`archiveDayRange`、`archiveCrossYearRange`、`archiveCustomRangeDays(count)`（共 N 天）。
  - 选择器：日/周/月/区间四种标题、上/下月、上/下年、今天/本周/本月/最近 7 天/最近 30 天快捷、未来不可选语义、选中周范围语义、区间至少 2 天/最多 366 天提示、查看这 N 天按钮。
  - 对比：`archiveCompareTo(previous)`、`archiveSameAs(previous)`、日/周/月 6 个上期名称 + `archivePreviousDays(count)`（前 N 天）；英文用 ICU 复数。
  - 洞察与时段：最投入句式（`{label}最投入`、`今天 {range} 最投入`）、`常在 {window} 开始专注`、样本不足文案、样本说明。
  - 空态：首次/范围空/筛选空/自定义区间空标题与描述、`查看最近记录`、`开始专注`、`清除筛选`。
  - 记录：`查看这 {count} 段记录`、分组日总计时长/段数、自定义区间记录标题。
- 英文/日文/繁体长度检查；避免出现 `min`、`Work` 等未本地化词；自定义 Tab 文案（英 Custom / 日 カスタム / 繁 自訂）需在 390 宽四段下不溢出。

### 5.5 测试与基准

- 领域 `test/domain/archive_analytics_test.dart`（重写 archive 相关用例）：
  - 当前/过去窗口：日/周/月；同期截断；月末夹取（1/31 → 2/28、闰年 2/29）；跨年周；`anchorDate` 未来/越界归一。
  - 自定义窗口：2 天、15 天、跨月、跨年、366 天；`end = 今天` 的 `endsToday`；非法区间（1 天、367 天、end > 今天、start > end）抛错/归一；前区间 = 紧邻等长 N 天；`dayCount` 用日历日计算（含 DST 时区下仍为 N 天）；`ArchiveDateRange` 值相等。另测跨夏令时边界的日区间/周区间仍按日历日推进。
  - 对比：当前对同期、过去对完整上一期、自定义对前 N 天、上期为 0、持平、下降。
  - 趋势：日 24 根按开始小时；周 7 根；当前月分桶到 today；过去完整月按天数分桶（11 月 29–30）；自定义 31 天内按日、32–120 天按 7 天段（末段不足 7 天）、121–366 天按自然月裁剪；桶标签 start/end；桶数 >8 时轴刻度 ≤6 且首尾可见。
  - 时段：5 段/3 天门槛；不足不产出窗口；平局优先首小时有值的窗口；跨午夜归属（日期归结束日、小时取开始小时）。
  - 日历：日/周/月/自定义锚点；最后一列禁用（未来或晚于自定义结束日）；标签筛选；`topTagId`。
  - 标签占比、记录归属、空集合等既有行为回归。
- Widget `test/features/archive/archive_test.dart`：
  - 默认周、无「年」分段、有「自定义」、H1「足迹」、无「专注数据/专注分析/全部标签」。
  - 左/右翻页、右箭头在当前周期禁用、回到本周、切粒度归一、跨年标签。
  - 日期选择器：选日/选周/选月；自定义两击选范围、第二击早于开始日重选、未来禁用、1 天禁用确认、366 天上限、最近 7/30 天预设、跨月保留开始日、确认/取消。
  - 自定义 Tab：点 Tab 打开预填选择器、取消保持原 Tab、确认后切换；自定义左右箭头按 N 天平移、右箭头越界禁用；自定义切回周/月取结束日；回到本周退出自定义。
  - 空态三分类与动作：首次隐藏筛选；范围空/自定义空「查看最近记录」切到日粒度并定位；筛选空「清除筛选」。
  - 标签筛选唯一入口、筛选状态条、清除后恢复。
  - 趋势柱选中、日历选中 → 查看记录、日视图无时段卡、自定义 2 天无时段卡、自定义 3 天及以上显示时段卡、记录 Sheet 分组。
  - 2.0× 字号不溢出（沿用现有测试方式）。
- `test/features/archive/archive_mock_data_test.dart`、`archive_dev_mock_test.dart`：移除 `StatsRange.values` 含年的断言，改用 `ArchivePeriod`；补任意过去锚点、自定义区间（如 15 天/120 天/366 天）下有数据/空数据的用例。
- Golden：`test/golden/locale_golden_test.dart` 的 archive 视图基准（`archive_view_en.png` / `archive_view_ja.png` 等）在确认视觉变更后更新；如 harness 允许，补一张过去/自定义状态基准；仅更新确实变化的基准。
- 旧引擎测试（`analytics_summary_test.dart`、`golden_parity_test.dart`、`test/support/analytics_engine_reference.dart`）保持不动，继续覆盖 `StatsRange.year`。
- 验证命令（在 `focustrail_flutter/`）：
  - `flutter test test/domain/archive_analytics_test.dart test/features/archive`
  - `dart run tool/check_layers.dart`
  - `node tool/run_gates.mjs --changed`（每个批次）
  - `node tool/run_gates.mjs --skip-builds`（收尾提交前；不要求 Web/APK 构建）
- 根目录：`node tools/check_docs_links.mjs`。

### 5.6 文档与演示稿

- 更新 `focustrail_flutter/lib/features/archive/README.md`：新边界、锚点/自定义区间模型、窗口/对比/趋势分桶/时段/日历口径、空态、选择器、已知偏差。
- 更新 `docs/architecture.md` §3.1 足迹职责与 `focustrail_flutter/lib/features/README.md` 的足迹行。
- `docs/testing.md` 增加 archive 行（目标测试文件与 Golden 说明）。
- 同步 `design-demo/footprint-redesign.html`：去掉「年」、加四项分段（含自定义）、周期导航与日期/区间选择 Sheet、日历改为截至所选周期、空态改「查看最近记录」。
- `docs/README.md` 保留本计划链接并更新描述。

## 6. 执行批次

> 每批独立提交、独立验收、可单独回滚；B/C 都改 `archive_view.dart`，必须顺序执行，不并行。

| 批次 | 内容 | 主要文件 | 验收 |
|---|---|---|---|
| **A · 领域口径** | `ArchivePeriod`、锚点/自定义窗口、对比、趋势分桶、时段、日历口径、mock 测试适配 | `archive_analytics.dart`、`archive_analytics_test.dart`、`archive_mock_data_test.dart`、`archive_dev_mock_test.dart` | domain 相关测试全绿；`StatsRange.year` 与旧引擎测试不受影响 |
| **B · 交互骨架** | 页头「足迹」、四项分段、周期导航、日期/区间选择 Sheet、标签胶囊移除、筛选状态条、三分类空态、日视图隐藏时段卡、第一批 ARB/伪语言 | `archive_view.dart`、`archive_controller.dart`、`archive_header.dart`、`archive_period_filter.dart`、`archive_period_navigator.dart`、`archive_date_picker_sheet.dart`、`archive_empty_state.dart`、`archive_first_run.dart`、`archive_filter_banner.dart`、`archive_l10n.dart`、ARB、`archive_test.dart`、golden | widget 测试覆盖导航/选择器/自定义区间/空态；`--changed` 通过；golden 差异符合预期 |
| **C · 内容卡片** | Hero、趋势、时间去向、时段、日历选中与记录、记录 Sheet 分组、剩余 ARB/伪语言 | `archive_hero.dart`、`archive_trend_card.dart`、`archive_tag_card.dart`、`archive_hourly_card.dart`、`archive_heatmap_card.dart`、`archive_records_sheet.dart`、`archive_view.dart`、ARB、`archive_test.dart`、golden | 交互与数据口径测试全绿；2.0× 字号、四语言 golden 通过 |
| **D · 收尾** | 文档更新、演示稿同步、全量门禁 | `features/archive/README.md`、`features/README.md`、`docs/architecture.md`、`docs/testing.md`、`docs/README.md`、`design-demo/footprint-redesign.html` | `node tool/run_gates.mjs --skip-builds` 通过；`check_docs_links` 0 断链；演示稿与 Flutter 行为一致 |

## 7. 风险与回滚

| 风险 | 处理 |
|---|---|
| 去掉「年」被旧测试/旧对拍引用 | 只从 `ArchiveAnalytics` 与 UI 移除；`StatsRange.year` 与旧引擎/参考实现保留；A 批先改 domain 测试并确认旧引擎测试仍绿 |
| 自定义区间分桶/对比口径复杂，易与周/月混淆 | 领域层集中实现 `customTrendBucket` 与窗口计算；UI 用 Tab 明确当前口径；自定义不自动切换成周/月；文档与测试固定示例（7 天、15 天、31 天、45 天、120 天、121 天、366 天） |
| 自定义区间 end=今天时对比含未结束的今天 | 明确为「自然日等长」口径并在文档/文案说明；需要严格同时段时用日/周/月当前周期 |
| 时段改按开始时间，与「结束日归属」在跨午夜场景不一致 | 文档与测试固定：归属仍按 `endedAt`，小时按 `startedAt.hour`；副标题写明「按开始时间统计」 |
| 日历锚点改跟随所选周期，与演示稿旧文案「不受上方范围影响」不同 | 本计划与 D 批演示稿同步改为「截至所选周期」；自定义取结束日 |
| 自定义区间选择器交互/无障碍不达标 | 纯 widgets + 44px 网格 + 完整语义 + widget 测试；不引第三方包；上限 366 天避免极端滚动/柱数 |
| 文案变长导致英/日/繁体溢出（四项分段、区间标题、较前 N 天） | 四语言 ARB + 伪语言 + locale golden + 2.0× 字号测试；必要时 FittedBox/换行 |
| 批次间互相覆盖 | A→B→C→D 串行；每批独立提交；只暂存本批文件 |

## 8. 漏判 / 误判审查

本轮对原计划（只支持锚点 + 日/周/月）做了逐项复查，发现并修正以下问题：

| # | 原计划的问题 | 性质 | 修正 |
|---|---|---|---|
| 1 | 明确写了「本轮不做任意起止区间」，与最新需求冲突 | 漏判 | 新增 `custom` 粒度、`ArchiveDateRange`、区间选择器与完整口径 |
| 2 | 自定义区间没有趋势分桶规则，长区间会出现柱数过多/过少、轴标签挤爆 | 漏判 | 补 2–31 天按日、32–120 天按 7 天段、121–366 天按自然月裁剪；上限 366 天 |
| 3 | 自定义区间没有对比口径 | 漏判 | 补「紧邻等长前 N 天」对比与「较前 N 天」文案；说明 end=今天的自然日偏差 |
| 4 | 「查看最近记录」原写“保持当前粒度”，在自定义区间空态下可能又跳进另一个空区间 | 误判 | 改为切到「日」粒度并定位最近一段符合标签的会话；自定义空态同样走此出口 |
| 5 | 日历锚点只定义了日/周/月，未定义自定义取哪天 | 漏判 | 统一取所选范围最后一天；自定义取 `customRange.end`，晚于锚点的格子禁用 |
| 6 | 日历语义本地化只写“用本地化名”，但领域层只产出 `topTagName`，UI 拿不到 id 无法可靠本地化 | 漏判 | 领域层新增 `topTagId`，UI 按 id 解析当前语言标签名 |
| 7 | 自定义切回日/周/月时锚点未定义 | 漏判 | 取 `customRange.end`；若新周期包含今天则归一为 `null` |
| 8 | 未定义自定义 Tab 的进入/取消/预填 | 漏判 | 点 Tab 先开区间选择器并预填当前窗口；确认才切换，取消保持原 Tab；切走不保留上次区间 |
| 9 | 自定义区间 1 天会退化成「1 根柱 + 重复时段卡」 | 漏判 | 区间选择器要求至少 2 天；只看一天用「日」Tab |
| 10 | 7 天/31 天自定义与「周/月」Tab 口径不同，用户可能误以为一样 | 误判风险 | 不自动切换 Tab；文档与 Tab 状态明确「较前 N 天」vs「较上周同期/较前一周」「较上月同期/较前一月」 |
| 11 | 自定义区间右箭头直接按周期后移，可能移进未来 | 漏判 | 仅当移动后的结束日 ≤ 今天时可用，否则禁用 |
| 12 | 四项分段（日/周/月/自定义）在窄屏/英文/日文下可能溢出 | 漏判风险 | 保留等宽 44px 分段；英/日/繁文案纳入 locale golden 与 2.0× 字号测试 |
| 13 | 自定义区间结束日为今天时，当前数据含未结束的今天，而前区间是 N 个完整日 | 口径盲点 | 明确为「自然日等长」口径并写入文档/风险；不假装是严格同时段对比 |
| 14 | 原计划未说明自定义区间与年 Tab 的关系 | 漏判 | 年 Tab 仍移除；长跨度由自定义（≤366 天）承担，年度回顾仍另做 |
| 15 | 自定义 2 天区间仍渲染「专注时段」卡，但 3 天门槛永远达不到，只会显示“记录还不多” | 误判 | 自定义 N ≥ 3 才渲染时段卡；2 天区间直接隐藏 |
| 16 | `AnalyticsFilter` / 自定义区间若不做值判等，Riverpod 可能不重建或复用旧数据 | 漏判风险 | `ArchiveDateRange` 实现 `==/hashCode`；`AnalyticsFilter` 判等纳入 `period/anchorDate/customRange/...` |
| 17 | 天数/前区间若用 `Duration(days: n)` 或本地 `inDays`，跨夏令时可能少算一天 | 漏判风险 | 日期加减用日历日构造；`dayCount` 用 UTC 日历日差；测试覆盖 DST 边界 |
| 18 | 自定义区间等长右移在尾部可能越过今天；若截断会改变天数与对比口径 | 误判风险 | 越界时右箭头禁用，不截断；尾部区间用选择器/最近 7·30 天预设 |
| 19 | 过去周/自定义区间不在今年时标签未带年份，回看历史会歧义 | 漏判 | 日/周不在今年带年份；跨年范围两端带年份；过去月份始终带年份 |
| 20 | 自定义区间 15–31 根日柱、18 根周段柱若每根都标轴文，会互相重叠 | 漏判 | 桶数 >8 时轴标签最多 6 个刻度（首尾+等距）；峰值/选中完整标签在 meta/数值标注；密集柱收窄圆角 |

仍保留的边界（不是遗漏，是明确不做）：超过 366 天的区间、任意偏移对比、年度回顾、按小时自定义起止、跨时区/DST 重新分桶、Web 端功能。

## 9. 请确认的细节

主决策已按你的回复定案（标题「足迹」、本次全做、历史周期本次做、支持自定义区间）。执行前只需确认以下 3 个细节：

1. **自定义区间规则**：任意连续自然日，2–366 天，结束日不晚于今天；对比用紧邻的等长前 N 天（「较前 N 天」）；7 天/31 天自定义不自动切到周/月 Tab。上限 366 天是否接受？
2. **坚持日历锚点**：跟随所选范围最后一天（当前周期为今天，过去周期为周期末，自定义为结束日），不是永远看最近 16 周。
3. **空态出口**：「查看最近记录」统一切到「日」粒度并定位最近一段符合当前标签的会话。

确认无误（或指出要改的细节）后，按 A → B → C → D 顺序执行；执行期间不改 `web/`、不改数据库、不删除旧引擎对拍资产。
