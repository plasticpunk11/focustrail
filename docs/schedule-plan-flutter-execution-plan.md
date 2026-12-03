# 课表计划 · Flutter 迁移执行计划（本期：可运行页面）

> 版本 v1 · 2026-12-02 · 状态：待评审（**只出计划，不动代码**）
>
> 目标一句话：把 `design-demo/index.html` 里已经定稿的「课表计划（条目级）」三屏（课表 / 今日卡 / 编辑抽屉）**如实复刻进 Flutter 工程**，先让「看课表、加/改/删条目、看今日安排」这条主链路跑通并和 demo 视觉对齐，通知到点提醒与「点通知预填出发」放到下一期。

---

## 0. 这份文档是什么 / 不是什么

- **是**：从 demo 到 Flutter 的施工图。写清「改哪些文件、每步做到什么程度算完成、怎么验证、有哪些坑」。
- **不是**：设计文档。设计口径以 `docs/schedule-plan-design.md`（v3）为准，本文只在它基础上补 Flutter 落地细节和发现的缺口。
- **不改代码**：本文件评审通过后，再按 P 阶段逐块实施；每块做完用 sub agent 复查。

### 已确认的三条决策（本次评审定稿）

| 决策项 | 结论 |
|---|---|
| 迁移范围 | **分阶段，先做可运行页面**：数据表 + 课表 Tab + 课表页 + 编辑抽屉 + 设置每日目标入口 + 首页今日卡合并。**通知调度 / 点通知预填出发 → 下一期**。 |
| 设计文档 §10 三个待确认项 | **沿用文档默认值**：①每日目标每天统一一个数字；②自由条目勾选只标「做了」，不折算分钟进进度；③文案用「今天要专注 N 分钟」，不用「必须」。 |
| 底部 Tab 顺序 | **照 demo**：`首页 · 探索 · 课表 · 基地 · 足迹`（课表插第 3 位，基地/足迹顺延）。 |

---

## 1. 一句话讲清这个功能（第一性原理）

用户心里的一句话是「**我周三晚上 8 点想写 45 分钟代码**」。课表就是把这句话**记下来、到点轻轻提醒一下**，而不是像硬日程那样逼你每天按时打卡。所以数据上不按「今天是不是计划日」给整天贴标签，而是**每一条安排自己决定要不要定时间**：

- **填了时间**（星期 + 开始时刻 + 时长 + 标签）= **计划条目**：进时间轴、可到点提醒。
- **不填时间**（只有时长 + 标签）= **自由条目**：进「自由专注」区、不提醒、只记「想做多久」。

同一天、同一周，两种条目可以混着放。这条「条目级」范式是 v3 的核心，也是和 demo 对齐的第一准则——**不要退回到「计划日/自由日」整天二选一**。

---

## 2. Flutter 现状 vs 目标（缺口一览）

结论：**设计已完成、demo 已完成，但 Flutter 侧基本是白纸。** 只有「每日目标设置、标签体系、通知底座、今日分钟数」这几个零件现成可用。

| # | 模块 | 现在在哪 | 现状 | 本期要做什么 |
|---|---|---|---|---|
| 1 | `plan_blocks` 表/模型/仓库 | — | **完全没有** | 新建表 + 纯 Dart 模型 + 仓库 + 升 schema v4 |
| 2 | 每日目标 `dailyGoalMinutes` | `app_settings.dart:10`、`user_settings.dart:81`、`settings_repository.dart:32/49`、`settings_view.dart:89-120` | **已实现** | 直接复用，不改 |
| 3 | 课表页面 | `lib/features/` 下无 schedule 目录 | **完全没有** | 新建 `features/schedule`（ui + controller + README） |
| 4 | 今日分钟数 `todayMinutesProvider` | `providers_io.dart:197`、`providers_web.dart:160` | **已实现**（跨午夜按 endedAt） | 直接复用 |
| 5 | 首页今日卡 | `home_view.dart:508-636`（`_LiteBar`） | **半成品**：有数字、无进度条、无今日安排 | 换成「目标进度条 + 今日安排」合并卡 |
| 6 | 设置页每日目标行 | `settings_view.dart:89-120` | **已实现** | 保留（§3 的「每日目标入口」已天然满足） |
| 7 | 通知框架 | `core/services/notification_service_*.dart` | 仅 `focus_target` 一个 channel，无周重复调度 | **本期不做**（下一期） |
| 8 | 出发配置预填 | `departure_config_sheet.dart:47` 只收 routeId | 能力在、入口缺 | **本期不做**（下一期） |
| 9 | 标签体系 `focus_tags` | 表/模型/仓库/provider 齐全 | **完整可用** | 条目 `tagId` 直接关联；删标签置 null |
| 10 | 课表 Tab | `app_tab.dart:5-9`（4 Tab）、`router.dart:48-53` | **完全没有**（现 4 Tab） | 加 `schedule`，顺序改 5 Tab |
| 11 | 提醒总开关 `scheduleEnabled` | — | **完全没有** | 加列 + 课表页顶部视觉开关（本期只存不调度） |
| 12 | `FocusStore` 抽象门面 | `domain/services/focus_store.dart`（接口）、`data/store/io_focus_store.dart`、`data/store/web_focus_store.dart` | 接口 + IO/Web 双实现 | **新增 plan block 方法**（见 §3.3）——这是 IO/Web 数据接入的正确通道 |

> 两个易踩的坑先记住：①当前是 **4 Tab**，加课表会动 `StatefulShellRoute` 分支索引，枚举顺序、图标、路由、测试断言要一起改；②**自由条目的「完成」标记需要落库**（见 §3.2 的字段补充说明）。

---

## 3. 数据层设计（先有地基）

### 3.1 表 `plan_blocks`（统一存 plan / free 两类）

新增文件 `lib/data/database/tables/plan_blocks.dart`，字段对齐设计 §5.1：

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | text PK | uuid |
| `kind` | text | `plan` / `free` |
| `weekday` | int | **1=周一 … 7=周日**（注意：demo 用 0 基，迁移时 `demoWeekday + 1`） |
| `startMinute` | int? | 计划条目必填（如 20:00=1200）；自由条目 null |
| `durationMinutes` | int | 5–240 |
| `tagId` | text? | 关联 `focus_tags.id`；删标签置 null |
| `groupId` | text? | 重复组 id，null=独立条目 |
| `enabled` | bool | 恒 true（设计 §5.1 预留字段，编辑抽屉不再暴露单条开关） |
| `createdAt` | text | ISO 时间，自由条目排序用 |
| **`done`** | bool | **补充字段**：自由条目「做了」勾选状态，默认 false。见下 |

> **为什么补 `done`**：设计文档 §5.1 的表格漏了这个字段，但 demo 的自由条目（`index.html:1746-1747` 的 `done:false/true`）确实要记住「勾没勾」。§10 又确认「勾选只标做了、不折算分钟」，所以必须持久化一个布尔位。这是对设计文档的合理补漏，请评审时确认。

**约束**：`kind=plan` ⇒ `startMinute` 非空；`kind=free` ⇒ `startMinute` 为空。排序键 `(weekday, startMinute)`，自由条目按 `createdAt`。

### 3.2 纯 Dart 模型

新增 `lib/domain/models/plan_block.dart`（**纯 Dart，禁 import Flutter**，遵守迁移计划 §3）：

- `enum PlanBlockKind { plan, free }`
- `class PlanBlock { id, kind, weekday(1-7), startMinute?, durationMinutes, tagId?, groupId?, enabled, createdAt, done }`
- 便利方法：`bool get isPlan`、`int? get endMinute`、`PlanBlock copyWith(...)`

### 3.3 仓库

新增 `lib/data/repositories/plan_block_repository.dart`，参照 `focus_tag_repository.dart` 的写法（`select/watch` + `_toModel/_toCompanion`）：

- `Stream<List<PlanBlock>> watchAll()`、`Future<List<PlanBlock>> getAll()`
- `Future<void> upsert(PlanBlock)`、`Future<void> upsertAll(List<PlanBlock>)`
- `Future<void> deleteById(String)`、`Future<void> deleteByGroupId(String)`（整组删）
- `Future<void> replaceGroup(String groupId, List<PlanBlock>)`（整组改，事务内删旧插新）
- `Future<void> clearTag(String tagId)`（删标签时把相关条目 `tagId` 置 null）

> ⚠️ **架构修正（务必按此走）**：本项目 UI 不直接依赖 repository，而是统一依赖 `FocusStore` 抽象门面（`domain/services/focus_store.dart`），IO 由 `IoFocusStore` 落到 drift、Web 由 `WebFocusStore` 落到内存（`providers.dart` 用 `export 'providers_web.dart' if (dart.library.io) 'providers_io.dart';` 条件切换）。**Web 端没有 drift、没有 `databaseProvider`、也没有任何 `*RepositoryProvider`**，所以不能"io/web 两处都加 PlanBlockRepository provider"。正确做法：
>
> 1. 新建 `PlanBlockRepository`（drift，仅 IO 内部使用，与 `FocusTagRepository` 同理）。
> 2. 在 `FocusStore` 接口新增（供控制器/页面调用）：
>    - `Stream<List<PlanBlock>> watchPlanBlocks()`
>    - `Future<void> upsertPlanBlock(PlanBlock block)`
>    - `Future<void> upsertPlanBlocks(List<PlanBlock> blocks)`
>    - `Future<void> deletePlanBlock(String id)`
>    - `Future<void> deletePlanBlockGroup(String groupId)`
>    - `Future<void> replacePlanBlockGroup(String groupId, List<PlanBlock> blocks)`
>    - `Future<void> clearPlanBlockTag(String tagId)`
> 3. `IoFocusStore` 内部委托 `PlanBlockRepository` 实现；`WebFocusStore` 用内存 `List<PlanBlock>` + `StreamController` 实现（照 `watchFocusTags/addFocusTag` 现有写法）。
> 4. `planBlocksProvider` 两端都基于 `focusStoreProvider.watchPlanBlocks()` 暴露（io/web 各自一行，**不暴露 PlanBlockRepository provider 到 web**）。

### 3.4 数据库接线

改 `lib/data/database/app_database.dart`：

- `@DriftDatabase(tables: [...])` 末尾加 `PlanBlocks`
- `schemaVersion` **3 → 4**
- `onUpgrade` 加分支：`if (from < 4) { await m.createTable(planBlocks); }`
- 跑代码生成：`flutter pub run build_runner build --delete-conflicting-outputs`（生成 `app_database.g.dart`）

### 3.5 设置字段

`lib/data/database/tables/app_settings.dart` 新增 `scheduleEnabled`（bool，**默认 false**，课表提醒总开关——对齐设计 §5.3，且本期不调度、默认关更符合「计划是提醒不是强制、默认不打扰」）。新增字段需贯穿全链路：`app_settings.dart` 表列 + `user_settings.dart`（`defaults()` / `fromJson` / `toJson` / `copyWith` / `==` / `hashCode`）+ `settings_repository.dart`（`_toModel` / `_toCompanion`）；Web 端 `web_memory_state.dart` 的 `WebMemorySettings.build()` 走 `UserSettings.defaults()` 会自动带上默认值。**顺带清理**设计 §5.3 要求删除的遗留字段 `dailyReminderEnabled / dailyReminderTime`（`app_settings.dart:15-18`、`user_settings.dart:87-88`、`settings_repository.dart:36-37`、`user_settings.dart` 的 `toJson`/`copyWith`/`==`/`hashCode` 一并删）。若担心改动面太大可放到「收尾」单独一小步，但本期应完成。

> 迁移注意：当前迁移没有用 `stepBy`，是 `if (from < n)` 递进式。加 v4 时保持同风格即可。测试用的 `AppDatabase.memory()` 走 `onCreate`，会自动建新表。迁移 v3→v4 只 `createTable(planBlocks)`，`scheduleEnabled` 属于 `_添加列`——同样需 `m.addColumn(appSettings, appSettings.scheduleEnabled)`。

### 3.6 依赖注入（经 `FocusStore`，非直接 repository）

按 §3.3 架构修正：**跨平台只新增一个 `planBlocksProvider`**，两端都从 `focusStoreProvider` 派生：

- `providers_io.dart`：`final planBlocksProvider = StreamProvider<List<PlanBlock>>((ref) => ref.watch(focusStoreProvider).watchPlanBlocks());`
- `providers_web.dart`：同签名，由 `WebFocusStore` 提供内存实现。

位置分别紧挨各自文件的 `focusTagsProvider`（`providers_io.dart:181` / `providers_web.dart:125`）。**不要在 Web 暴露 `PlanBlockRepository` / `databaseProvider`**；IO 端可另加 `planBlockRepositoryProvider`（仅供 `IoFocusStore` 内部装配），Web 端没有。

---

## 4. 导航接入（4 Tab → 5 Tab）

按已确认顺序：`home · explore · schedule · cabin · archive`。

| 文件 | 改动 |
|---|---|
| `lib/core/navigation/app_tab.dart` | 枚举按新顺序重排，新增 `schedule('/schedule', '课表')`；`iconAsset` 加 `schedule => 'assets/icons/tabbar/calendar.svg'`（新增日历图标资源，风格对齐现有 tabbar 灰底黑线） |
| `lib/app/router.dart` | `_viewFor` 加 `AppTab.schedule => const ScheduleView()`；`branches` 已按 `AppTab.values` 循环，顺序自动跟随 |
| `lib/core/widgets/bottom_nav.dart` | 遍历 `AppTab.values`，一般无需改逻辑；核对数量/间距在 5 个下是否仍美观 |
| `lib/app/app_shell.dart` | 核对是否有硬编码的 tab 索引/数量 |
| 受影响测试 | 全仓搜 `AppTab.values.length == 4`、`/archive` 索引、bottom nav 断言，逐一更新为 5 |

> 风险最高的一处：**archive 和 cabin 的相对位置会互换**（原来是 …archive、cabin，新顺序 cabin 在前、archive 在后）。凡是用「第 N 个 tab」「索引 2/3」定位的代码或测试都要重新核对。

---

## 5. 课表页 UI（对齐 demo `#schedule`）

新建 `lib/features/schedule/`，结构照 archive 模板：`ui/schedule_view.dart`（唯一取数 + 布局）、`ui/widgets/*`（纯展示卡片）、`controller/schedule_controller.dart`（选中星期等瞬态状态 + 派生数据）、`README.md`。视觉真源：`design-demo/index.html` 的 `#schedule`（`1075`）+ `renderSchedule()`（`1769`）+ 相关 CSS（`689-822`）。

页面自上而下：

1. **头部**：kicker「每周课表 · 计划是提醒，不是强制」+ 标题「专注课表」+ 右上提醒总开关（黑色 pill `st-switch`）。本期开关只写 `scheduleEnabled` 字段、不接通知。
2. **理念说明条** `sch-note`：「定好时间的到点轻提醒，没定时间的随手记下——课表帮你省下决定的时间，而不是约束你。」
3. **周概览**：7 个 tab（`sch-days`，44→52px 高），每个显示星期 + 小字概览 `x计·y自` / `空`；今天带圆点高亮；点击切 `selectedWeekday`。
4. **时间轴**（只渲染 `kind=plan`）：
   - 可视 06:00–24:00，整点刻度，每小时 **54px**，竖向滚动。
   - 定位：`top = (startMinute-360)/60*54`、`height = max(18, duration/60*54)`。
   - **重叠并排**：按 demo `assignSchCols`（`index.html:1832`）的聚类（`start >= 当前簇 maxEnd` 才新开簇）+ 簇内贪心分列算法移植；宽度 = `1/ncols`。**注意 demo 实际按并行列数 ncols 均分、并不硬截断到 3 列**（设计文档「最多 3 列」是视觉预期，若同日并行块 >3 仍继续均分，只是过窄可考虑最小宽度/横向滚动，迁移先如实照 demo）。
   - 今天显示**当前时刻线** `sch-tl-now`；状态 `past / now / next`（next 显示「下一个」小胶囊）。
   - 空态：`今天还没有带时间的安排` + 副文案（有自由条目时提示「下方自由专注可随时出发」，否则「点右下角 ＋ 添加一个条目」）。
5. **自由专注区** `sch-free-wrap`（时间轴下方）：
   - 顶部小标题「自由专注 · 今日目标 / 周X」+「改目标」按钮（弹出改 `dailyGoalMinutes`）。
   - **每日目标小卡**：`今日目标 N 分` + 进度条（`已专注/目标`）+ 按时段变化的引导语（移植 `goalHint`，`index.html:1750`）。
   - **自由条目列表**：每条 勾选圈 + 标签 + 时长；勾选切换 `done`；点条目进编辑抽屉。
   - 空态：`还没有自由条目 · 不设时段，随手记下今天想专注的事`。
6. **右下 FAB**：新建条目（`sch-add-fab`，圆形黑底 +）。

**瞬态状态放 controller**（仿 `archive_controller.dart`）：`ScheduleFilter { selectedWeekday }` + `ScheduleFilterController extends Notifier`；`scheduleDayDataProvider` 从 `planBlocksProvider` + `todayMinutesProvider` + `settingsProvider` + `clockProvider` 派生「当天 plan 列表 / free 列表 / 目标进度 / 概览计数」。

> 复用点：`todayMinutesProvider` 已算好今日分钟数，直接用；`focusTagsProvider` 取标签；`clockProvider` 取「现在」以便时间轴画当前线（测试可固定时钟）。

---

## 6. 编辑抽屉（对齐 demo v4，`#schEditor` `1081`）

新建 `ui/widgets/schedule_editor_sheet.dart`，用项目既有的半屏 sheet 机制（参考出发配置/设置用的 `showAppSheet` 或对应 overlay 组件）。结构按用户心智排序：**做什么 → 时间方式 → 开始时刻 → 时长 → 重复到这些天 → 保存**。

控件清单（逐条对齐 demo）：

1. **标签 chips**：来自 `focusTagsProvider`，可空，点已选中的可反选取消；chip 高度 44px。
2. **时间方式分段**（`sch-mode-seg`，二选一）：`定时提醒` / `自由目标`。切换 hint 文案：`到点轻提醒，跟着课表走。` / `不设时间，只记录时长；到点不提醒，想做就做。`；CTA 文案随模式变：`保存提醒` / `记下目标`。
3. **开始时刻横向标尺**（仅 plan 模式显示）：范围 06:00–23:45，**步进 15 分钟**，实时显示区间 `20:00 → 20:45`，结束 >24:00 时标红并拦截保存。默认值 = **下一个整点**（移植 `nextStartMinute`，`index.html:1900`）。
4. **专注时长横向标尺**：5–240 min，步进 5，显示 `h:mm`。
5. **改动范围**（仅编辑「属于重复组」的条目时出现；demo 的 DOM 位置在「重复到这些天」**之前**）：`整组一起改`（默认）/ `仅改这一天`（脱组，`groupId=null`）；选「仅改这一天」时隐藏「重复到这些天」行。
6. **重复到这些天**：7 个 chip 多选，默认选中当前星期；选 1 天=独立条目，选 ≥2 天=同一 `groupId`；编辑重复组且选「仅改这一天」时本行隐藏。
7. **底部按钮**：删除（编辑时显示）+ 保存主按钮。
8. **删除**：二次确认对话框；重复条目默认整组删；删完弹「撤销」toast，撤销按删除前快照恢复（含顺序）。
9. **重叠提示**：保存 plan 条目时若与同日已有 plan 区间相交，弹「时段重叠提醒」，可选「仍然保存」。
10. **关闭**：点遮罩 / Esc 关闭；有未保存改动先确认「放弃这次编辑？」；关闭后焦点归还触发处。

**横向标尺视觉**：偏好参考 bencho.dev 的 time-scrubber（只取视觉、不引库）。⚠️ 实测：`departure_config_sheet.dart` 里的标尺 `_DurationScrubber` 是 **private 类**（`_` 前缀，不可直接复用），且它**只有「时长」刻度**（5–240 步进 5，`h:mm`），**没有「开始时刻」刻度**（06:00–23:45 步进 15，`hh:mm` + 区间显示）。因此本期必须：①把 `_DurationScrubber` 抽成公共组件 `shared/widgets/app_scrubber.dart`（参数化 min/max/step/px/majorEvery/格式化/初始值），时长标尺与时刻标尺共用；②新增一个「时刻格式化 + 区间尾标」的配置，供开始时刻标尺使用；③把出发配置页改用抽取后的公共组件，避免两套。

**保存逻辑**（移植 `saveSchBlock / doSaveSchBlock`，`index.html:1970-2015`）：
- 计算 `kind = 定时提醒 ? plan : free`；`start = plan ? 选中时刻 : null`。
- 校验：天数非空、plan 结束不超 24:00、重叠冲突确认。
- 写入：整组改 → `replaceGroup`；单天改 → 删该天旧条 + 新建脱组条；新建多天 → 生成新 `groupId` 批量插。
- 完成后刷新课表页/首页今日卡/toast 提示。

**无障碍**：抽屉 `dialog + aria-modal` 语义、chip 支持 Enter/Space、Esc 关闭、焦点陷阱与归还、分段用选中态语义——Flutter 用 `Semantics` + `FocusTraversalGroup`/`FocusScope` 落地。

---

## 7. 首页今日卡合并

**真源澄清（重要，避免误判）**：demo 里 `#home-plan` 与 `#home-free` 两个屏**都**调用同一个 `renderHomeToday(elId)`（`index.html:2131`，见 `renderHomePlan/renderHomeFree` 在 `2166-2167`），输出的是**一整页「今日卡主导」**内容：品牌栏 `jtop` + 「今日 · 周X」标题 + `gcard`（大数字 `已专注/目标` + 进度条 + `goalHint` 文案）+ `sch-entry`（`N 项安排 · 已完成 M`）+ `current-strip`（正在进行路线条）+ 引言 + 成就条。demo 真正的「旅程画册」是另外三屏 `#home / #home-b / #home-c`（`renderA/B/C`）。**Flutter 现状 `#home` = 旅程画册 + `_LiteBar`（`home_view.dart:508-636`），并非 demo 的今日卡屏。**

所以「首页今日卡」有两种落法，需拍板（见 §11-3）：
- **A（计划当前默认，范围可控）**：只把 `_LiteBar` 替换成「合并今日卡」区块，保留画册主体。主区=大数字 `已专注/目标` + 进度条 + `goalHint` 文案（注意 demo `gcard` **没有独立「有空就出发」按钮**，只有 `goalHint` 文案内嵌「有空就出发」；`current-strip` 是路线进行条）；再加 `sch-entry`（`N 项安排 · 已完成 M`，点击跳课表）+ 今日安排列表。
- **B（完全对齐 demo 今日屏）**：把 `#home` 整页改成 `renderHomeToday` 那种今日卡主导布局（会替换现有旅程画册，属大改版，需另开范围）。

> 本节默认按 **A** 执行；若选 B 请明确指出，否则先保留画册。

---

## 8. 设置页

- **每日目标行已存在**（`settings_view.dart:89-120`，步进 15–240），直接沿用，作为设计 §4.4「每日目标入口」。
- 本期**不加**通知/提醒相关设置（下一期随通知一起做，包括设计 §6 的「课表与提醒」入口）。
- 清理遗留 `dailyReminder*` UI/字段（见 §3.5）。

---

## 9. 任务拆解与验收标准

> 每块做完：`flutter analyze` 零新增告警 + 相关测试绿 + 手动对拍 demo；完成后再进入下一块。

### T1 数据层
- 产出：`tables/plan_blocks.dart`、`domain/models/plan_block.dart`、`repositories/plan_block_repository.dart`、`app_database.dart`（注册 + v4 迁移）、`app_settings.dart`（+scheduleEnabled，清 dailyReminder*）、`FocusStore` 接口 + `IoFocusStore`/`WebFocusStore` 实现、`planBlocksProvider`（经 `focusStoreProvider`，两端各一）、跑 build_runner。
- **验收**：`AppDatabase.memory()` 建库含 `plan_blocks`；CRUD 全绿；**v3→v4 迁移单测**（旧库升级后新表存在、老数据不丢）；`flutter analyze` 通过。

### T2 导航 5 Tab
- 产出：`app_tab.dart`（顺序 + schedule + 图标）、`router.dart`（`_viewFor` + 占位页）、`assets/icons/tabbar/calendar.svg`、更新受影响测试。
- **验收**：底部 5 个图标顺序 = 首页·探索·课表·基地·足迹；点课表进入（先放占位页）；archive/cabin 内容仍对应正确；相关 widget 测试更新后全绿。

### T3 课表页（只读先跑通）
- 产出：`features/schedule/ui/schedule_view.dart` + widgets + controller + README；时间轴、周概览、自由区、空态、目标卡、FAB（暂接空动作）。
- **验收**：用 seed 数据能渲染出与 demo 一致的时间轴（刻度/54px/重叠并排/当前线/past-now-next）；周切换正常；自由区目标进度与条目正确；空态文案一致；`test/features/schedule/` widget 测试（固定时钟）通过。

### T4 编辑抽屉 + 增删改
- 产出：`schedule_editor_sheet.dart` + 标尺组件（复用/抽取）+ 保存/删除/撤销/冲突逻辑。
- **验收**：新建 plan/free 两种条目正确落库并即时刷新；改整组 / 改单天（脱组）行为正确；删除二次确认 + 撤销恢复顺序；重叠冲突弹窗、跨午夜拦截、默认下一个整点、区间显示全部生效；无障碍（键盘/Esc/焦点）可操作；抽屉专项测试通过。

### T5 首页合并今日卡
- 产出：`home_view.dart` 的 `_LiteBar` → 合并今日卡（进度条 + 今日课表入口 + 今日安排）。
- **验收**：目标进度随 `todayMinutesProvider` 更新；无条目时只显示目标 + 轻引导；「N 项安排·已完成 M」计数正确；点击入口跳课表；既有首页测试更新后绿。

### T6 收尾
- 产出：设置页遗留字段清理落地、各 feature README、`docs/schedule-plan-design.md` 回写补充（`done` 字段、`scheduleEnabled`、weekday 1 基口径）。
- **验收**：`flutter analyze` 干净；`flutter test` 全绿（含基线既有红灯的甄别，见 §10）；与 demo 逐屏对拍通过。

---

## 10. 测试策略

- **数据层**：drift schema 测试（新表结构）+ v3→v4 迁移测试；仓库 CRUD/整组改/删标签置 null。
- **状态/派生**：`scheduleDayDataProvider` 的纯派生逻辑单测（plan/free 分流、概览计数、next 判定、目标进度）。
- **Widget**：`test/features/schedule/` 用 `pumpSeededApp`（`test/helpers/app_harness.dart`，内存库 + 固定 `clockProvider` + demo seed）覆盖：时间轴渲染、周切换、自由区勾选、编辑抽屉新建/编辑/删除/撤销。⚠️ **当前 `DemoSeeder` / `pumpSeededApp` 不含 `plan_blocks` 种子**，T3/T4 会没有初始课表数据——需在测试中用 `planBlocksProvider.overrideWith((ref) => Stream.value(夹具))` 注入课表样例（或用 `focusStoreProvider.overrideWithValue` 的测试桩）。**生产首启不默认塞课表**（保持空态，符合「计划是提醒不是强制」）；如确需示例，另行讨论。
- **回归**：改 5 Tab 后跑全量 `flutter test`，重点看 bottom nav / router / 各页导航断言。
- **对拍**：与 `design-demo/index.html` 逐屏目视对齐（时间轴密度、抽屉分段、标尺、今日卡）。
- **已知基线红灯**：仓库存在与本页无关的旧用例红灯（旧文案/旧导航），改动前先跑一遍记录基线，**别把基线红当成本次回归**；本次只对新增/受影响用例负责。
- 环境提醒：本机跑 flutter 用 `D:\flutter-3.47.9` + PowerShell + 大 timeout；C 盘临时目录满会导致测试卡住。

---

## 11. 开放问题 / 下一期

**本期不做，明确挂起：**
1. **到点本地通知**：`focus_plan` channel + 周重复调度（`zonedSchedule` + `matchDateTimeComponents: dayOfWeekAndTime`）+ 抑制规则。当前 `flutter_local_notifications 17.2.4` 已引入，但 `timezone` 未直接声明、无 `TimeZone` 初始化、无点击回调——是下一期的核心新增，工作量不小。
2. **点通知/点条目 → 选路线 → 出发配置预填时长+标签**：需给 `DepartureConfigOverlay` / `DepartureConfigSheet` 增加 `initialDurationMinutes` / `initialTagId` 入参（能力在 `DepartureConfig` 模型里已齐，只是入口没暴露）。

**需你拍板：**
3. **首页落法 A / B**（详见 §7）：A＝只在现有画册首页顶部嵌入合并今日卡（计划默认）；B＝把 `#home` 整页改成 demo 今日屏那种「今日卡主导」布局（大改版，会替换旅程画册）。默认走 A。
4. **`done` 字段补漏**：设计文档 §5.1 未列，本计划据 demo（`done:false/true`）与设计 §10②「勾选只标做了、不折算分钟」补了 `done` bool，请确认。
5. **`scheduleEnabled` 默认值**：已按设计 §5.3 定为 **false**（不采用原计划的 true），本期不调度、默认不打扰；如希望默认开启请提出。

---

## 12. 新增 / 改动文件清单（速查）

**新增**
- `lib/data/database/tables/plan_blocks.dart`
- `lib/domain/models/plan_block.dart`
- `lib/data/repositories/plan_block_repository.dart`（drift，仅 IO 内部用）
- `lib/shared/widgets/app_scrubber.dart`（从 `departure_config_sheet.dart` 的 private `_DurationScrubber` 抽取的公共横向标尺，时长/时刻两用）
- `lib/features/schedule/README.md`
- `lib/features/schedule/controller/schedule_controller.dart`
- `lib/features/schedule/ui/schedule_view.dart`
- `lib/features/schedule/ui/widgets/*`（时间轴、周概览、自由区、目标卡、编辑抽屉）
- `assets/icons/tabbar/calendar.svg`
- `test/data/plan_block_repository_test.dart`、`test/data/app_database_migration_test.dart`
- `test/features/schedule/schedule_test.dart`（+ 抽屉测试 + 课表夹具 fixtures）

**改动**
- `lib/data/database/app_database.dart`（注册表 + schemaVersion 4 + v4 迁移：`createTable(planBlocks)` + `addColumn(appSettings, scheduleEnabled)`）
- `lib/data/database/tables/app_settings.dart`（+`scheduleEnabled` 默认 false，清 `dailyReminder*`）
- `lib/domain/models/user_settings.dart`（+`scheduleEnabled`，清 `dailyReminder*`；defaults/fromJson/toJson/copyWith/==/hashCode 全改）/ `lib/data/repositories/settings_repository.dart`（`_toModel`/`_toCompanion` 同步）
- `lib/domain/services/focus_store.dart`（接口新增 7 个 plan 方法，见 §3.3）
- `lib/data/store/io_focus_store.dart`（委托 `PlanBlockRepository` 实现）/ `lib/data/store/web_focus_store.dart`（内存 `List<PlanBlock>` + controller 实现）
- `lib/data/providers_io.dart` / `lib/data/providers_web.dart`（各加 `planBlocksProvider`，经 `focusStoreProvider`；Web 不加 repository provider）
- `lib/data/store/web_memory_state.dart`（若 `WebMemorySettings` 显式构造字段则同步；走 `UserSettings.defaults()` 则自动）
- `lib/core/navigation/app_tab.dart`（顺序 + schedule + 图标）
- `lib/app/router.dart`（`_viewFor` 加 schedule）
- `lib/core/widgets/bottom_nav.dart` / `lib/app/app_shell.dart`（核对 5 Tab；更新「4 Tab / 四个等宽」文案注释）
- `lib/features/home/ui/home_view.dart`（`_LiteBar` → 合并今日卡，按 §7 落法 A）
- `lib/features/focus_session/ui/departure_config_sheet.dart`（改用具抽取后的公共标尺 `app_scrubber.dart`，删除私有实现）
- `lib/features/settings/ui/settings_view.dart`（若有每天提醒遗留 UI 一并清）
- `docs/schedule-plan-design.md`（回写 §5.1 done、§5.3 scheduleEnabled、weekday 1 基口径）
- 受 5 Tab 影响的既有测试

**参照模板**
- `lib/features/archive/`（controller→ui→widgets 分层范式）
- `lib/features/focus_session/ui/departure_config_sheet.dart`（横向标尺组件复用来源，抽取前）

---

## 13. 施工顺序建议（一句话）

**T1 数据层 → T2 导航 5 Tab → T3 课表页只读 → T4 编辑抽屉增删改 → T5 首页今日卡 → T6 收尾**。每步单独验收、逐步对拍 demo，不一次性全铺开。
---

## 14. 二期实施记录（2026-12-03）

执行计划 §11 挂起项已实装：

1. **到点本地通知**：`focus_plan` 频道 + 未来 7 天逐次调度 + 重排前取消旧 `schedule:` 通知；抑制（开关关闭 / 专注中 / 当天已出发）；点击回调与冷启动 payload。
2. **点通知 / 课表条目「出发」** → 预填时长+标签 → 探索页选路线 → 出发配置预填（倒计时模式）。
3. **收尾**：设置页「课表与提醒」分组 + 权限申请；时刻线每 20 秒自动刷新；删除撤销条；出发配置标尺切换公共 `AppScrubber`。
4. **数据**：`app_state.plan_started_json`（schema v5，`planStarted` 模型/仓库/IO/Web 两 store）。
5. **Android**：manifest 补 `ScheduledNotificationReceiver` / `ScheduledNotificationBootReceiver` 与 `RECEIVE_BOOT_COMPLETED`。

**已知限制**：时区默认 Asia/Shanghai（未接设备时区插件）；`inexactAllowWhileIdle` 非精确闹钟（Doze 可能延迟）；撤销条 4 秒后自动消失。