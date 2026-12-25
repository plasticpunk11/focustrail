# A3-G3 子批审查报告：features/archive · features/cabin · features/collection

范围：`lib/features/archive/`（15 文件 2801 行）、`lib/features/cabin/`（6 文件 2036 行）、`lib/features/collection/`（5 文件 1182 行）。方法：全量通读三模块源码 + 交叉核对 `lib/domain/services/archive_analytics.dart`、`lib/data/providers*.dart`、`lib/app/derived_providers.dart`、`lib/core/widgets/app_sheet.dart`、`lib/core/l10n/focus_tag_label.dart`、`assets/data/achievements.json`；每条发现落到已 Read 核实的文件:行号。已知问题按编号引用不重复展开。

---

## 一、模块结构概述

### 1. archive（统计档案）
- 页面：`archive_view.dart`（ArchiveView，ConsumerWidget，主页）；`trek_report_view.dart`（TrekReportView，旅程回放报告覆盖层）。
- 控制器/状态：`controller/archive_controller.dart` — `AnalyticsFilter`（range/tagFilter/selectedBarKey，含 ==/hash）+ `AnalyticsFilterController`（Notifier）+ `analyticsFilterProvider` + 派生 `analyticsDataProvider`。
- 领域引擎：`domain/services/archive_analytics.dart`（ArchiveAnalytics：window/summary/trend/heatmap/tagBreakdown/hourly 纯函数派生）。
- 子件：header / range_filter / overview / trend / heatmap / hourly / tag / records_sheet / empty_state / card / palette / l10n。
- 入口：底部 Tab（AppTab）经 router 挂载。

### 2. cabin（基地）
- 页面：`ui/modals/base_stats_modal.dart`（基地档案页，FullscreenPage 覆盖层）；`journal_modal.dart`（日记本）；`photo_album_modal.dart`（影集）。
- 控制器/状态：`controller/cabin_controller.dart` — `CabinStats` + `cabinStatsProvider`（只读聚合）、`CabinLabelsController`、`cabinHourProvider`/`cabinIsNightProvider`；`controller/base_overview_controller.dart` — `BaseOverview` + `baseOverviewProvider`（「最近拾光」跨源聚合）。
- 数据：`ui/journal_presets.dart`（mood/weather 持久化值 ↔ ARB 标签映射）。

### 3. collection（收集）
- 页面：`ui/souvenir_book_view.dart`（纪念品册）、`achievement_book_view.dart`（成就书）、`encounter_book_view.dart`（奇遇明信片册）+ `widgets/encounter_postcard_card.dart`。
- 控制器/状态：`controller/collection_controller.dart` — EncounterBookFilter / EncounterSelection / SouvenirSelection 三个 Notifier。
- 无独立页面，均以 `BookOverlay`/覆盖层形式从基地打开。

---

## 二、发现清单

### A3-archive（archive 模块）

**A3-archive-01（P2 · 死代码/性能）热力图「当日最热标签」全链路死代码。**
`archive_analytics.dart:362-390` 为每个 session 维护 `tagMinutesByDate` 三层 Map 并在 `:423-435` 扫描选出 `topTagName`，`ArchiveHeatmapCell.topTagName`（`:75,:83`）由 `buildData` 每次会话/筛选变化都重算，但全仓库无任何 UI 消费（`archive_heatmap_card.dart` 只用 dateKey/minutes/level/isFuture；grep 证实仅 analytics_engine.dart 同名死代码引用）。本质原因：字段随 Web 版迁移进来后 UI 未接，纯函数却持续为 112 个格子做冗余聚合。建议：删除该字段与聚合段，或接回热力单元格语义提示。

**A3-archive-02（P2 · 一致性/健壮性）记录 sheet 标签名可能渲染为空串。**
`archive_records_sheet.dart:131-135`：`archiveTagName(l10n, tagId, tagNames[tagId] ?? '')`——自定义标签被删除后 session 仍持其 tagId，`tagNames` 缺失时 fallback 传空串，经 `builtInTagLabel`（`focus_tag_label.dart:31` default→fallback）最终显示空白行标题。同仓库既有正确兜底可参照：`trek_report_view.dart:255` 回落 `l10n.settlementDefaultTag`、`focus_tag_label.dart:36-37` 提供 `focusTagLabelById`（回落 `focusDefaultTagName`）。改法：`tagNames[...] ?? l10n.focusDefaultTagName` 或直接用 `focusTagLabelById`。

**A3-archive-03（P2 · i18n）概览卡计量单位硬编码英文。**
`archive_overview_card.dart:93`（`unit: ' min'`）、`:104`（`unit: ' km'`）、`:221,:226`（`'h'`/`'m'`）未走 ARB；同文件 `:82` 的会话数单位已用 `l10n.archiveSessionCountUnit`，同卡片内中英混杂。英文语境无感，但与其他已本地化单位（如 home_view.dart:322 用 ARB）口径不一。建议并入 ARB 或统一经 `format.dart` 的单位 helper。

**A3-archive-04（P2 · 性能/维护性）记录 sheet 全量渲染 + 二次排序。**
`archive_records_sheet.dart:51-54` 对传入 sessions 重新排序——而 `analyticsDataProvider` 产出的 `periodSessions` 与 `sessionsOnDate`（archive_analytics.dart:557,622）已 `_sortedByEndedDesc`，排序白做一遍；且 sheet 正文以 `Column` + `AppSheet` 内层 `SingleChildScrollView`（app_sheet.dart:71）逐行构建全部 `_RecordRow`，年/月视图下数百条记录无虚拟化（非溢出问题，是构建成本）。建议：sheet 改 `ListView.builder`（AppSheet 的 Flexible+Scrollable 可容纳），删除重复排序或注明依赖前置排序。

**A3-archive-05（P3 · 引用已知问题）会话分钟第三处口径分叉实例。**
`trek_report_view.dart:406`：`(session.effectiveSeconds / 60).round()` 未带 `max(1,…)` 下限，与 `archive_analytics.dart:221` 的 `sessionMinutes` 不一致（<30 秒的会话在报告里显示 0 分钟、档案里显示 1 分钟）。属 A1-09 的又一处命中点，修复 A1-09 时应一并替换此处。

**A3-archive-06（P3 · 引用已知问题）报告页指标取 trek 聚合而明细取 session。**
`trek_report_view.dart:190-203` 总投入/分心/放弃直接读 `trek.focusSecondsTotal/distractionCount/abandonCount`（trek 聚合列），下方分段明细按 `sessionsProvider` 过滤 trekId 逐条渲染——聚合未重算时与明细对不上，为 A1-02 在本模块的表现点，此处确认不另行开新编号。

### archive 纵向数据流核对（UI → controller → provider → store → DB）

`ArchiveView`(archive_view.dart:42-49) → `analyticsDataProvider`(archive_controller.dart:79-96) → `sessionsProvider`/`focusTagsProvider`(data/providers stream) → `focusStoreProvider.watch*` → drift DB。派生链无越界：UI 不直连 store，全部经 ArchiveAnalytics 纯函数；filter==/hash 正确保证 Provider 复用；`clockProvider` 注入保证可测。**未发现断链**。记录 sheet 的 `data.periodSessions`、热力单元格 `openDayRecords` 的 `sessionsOnDate(… tagFilter)` 与 heatmap `buildHeatmap(tagFilter)` 口径一致（archive_view.dart:108-132 vs archive_analytics.dart:365-368）。

### archive「明确不用改」确认清单

1. `ArchiveRangeWindow` 只产结构化边界、展示串由 `archive_l10n.dart` 还原的分层（archive_analytics.dart:9-12 注释即设计意图）——正确，勿把 l10n 串塞回引擎。
2. `sessionDateKey` 归结束日本地日（date_key.dart:23-25）+ `parseIsoLocal` 统一 toLocal——跨午夜归属口径全仓一致，勿改。
3. `AnalyticsFilter` 的 `clearSelectedBarKey` sentinel 模式（archive_controller.dart:27-34）——正确解决了「copyWith 无法置 null」问题，勿改为可空包装。
4. 标签卡占比条 `math.max(1, item.pct)` 防零 flex（archive_tag_card.dart:56）与 `entries.where(value > 0)` 预过滤（archive_analytics.dart:473）——勿「简化」掉，round 后 pct 可为 0。
5. `_PurityRing` 的 pct==null 分支（archive_overview_card.dart:317）与 count==0/avg==0/meters==0 的 '—' 兜底（:81,:90,:101）——空态完整，勿删。
6. `buildHourly` 峰值窗口扫描 `hour < 23`（配对 hour+1）边界正确（archive_analytics.dart:514-519），勿改 `< 24`。
7. `ArchiveHeatmapCard` 月标签用 `monthKeys[week].isEmpty` + 首格 dateKey 解析（archive_heatmap_card.dart:96-101）——与引擎 monthKeys 生成逻辑配对正确。
8. 热力图色阶基于 token 的 `inkPrimary.withValues(alpha)`（archive_heatmap_card.dart:191-204）——是 A2-12 指出的可参照实现，勿动。

---

### A3-cabin（cabin 模块）

**A3-cabin-01（P1 · 正确性）三条写路径 await 无 try/catch、失败后状态永久卡死。**
本质原因：UI 层直接 `await focusStore` 写库且把「复位 UI 状态」写在 await 之后，无 finally——一旦 store 抛错（DB 锁、约束冲突），异常穿透到 unhandled zone，按钮/编辑态永不复位，用户无任何反馈。三个命中点：
- `base_stats_modal.dart:344-354` `_saveName`：失败后 `_editingName` 恒 true，名字编辑框无法退出（无取消按钮）。
- `journal_modal.dart:297-316` `_save`：失败后 `_saving` 恒 true，保存按钮永久 isBusy，且表单不能退出 composing。
- `photo_album_modal.dart:528-548` `_save`：同上。
改前→改后示意（以 _saveName 为例）：
```dart
// 改前
await ref.read(focusStoreProvider).updateSettings(...);
if (!mounted) return;
setState(() => _editingName = false);
// 改后
try {
  await ref.read(focusStoreProvider).updateSettings(...);
} catch (e) {
  if (mounted) setState(() => _error = l10n.saveFailed); // 或 toast
} finally {
  if (mounted) setState(() { _saving = false; }); // 编辑态按成功与否复位
}
```
对照组：`encounter_book_view.dart:348-374` `_savePostcard` 是本仓库正确写法（try/catch/finally + toast），三处应向其对齐。

**A3-cabin-02（P2 · 分层越界）UI 直连 focusStore 写库，写路径完全绕过 controller。**
cabin 有清晰的只读聚合层（cabin_controller.dart:107-149、base_overview_controller.dart:82-211），但所有写操作由 UI 直接调 `ref.read(focusStoreProvider)`：base_stats_modal.dart:347-351（updateSettings）、journal_modal.dart:301-309/319-320（add/deleteJournalEntry）、photo_album_modal.dart:532-540/551-555（add/deleteTripPhoto）。对比 collection/encounter 的覆盖层与 archive 的纯派生链，cabin 是三模块中唯一 UI→store 直写的模块；与 A3-cabin-01 互为因果（没有 controller 层就没有统一的错误处理/加载态位置）。建议：抽 `CabinMutationController`（或至少 features/cabin/controller 下的 use-case 函数）承载写路径。

**A3-cabin-03（P1 · 数据一致性，A1-02 表现点）同一页面并存两套「总专注时长」口径。**
`base_stats_modal.dart:53` 取 `totalFocusSecondsProvider`（derived_providers.dart:28-32，= treks.focusSecondsTotal 求和）用于「累计专注」大数字；`:121` 取 `stats.fireLevel`，而 `cabinStatsProvider.totalFocusSeconds`（cabin_controller.dart:143-146）= sessions.effectiveSeconds 直加——壁炉等级用 session 口径、总时长用 trek 聚合口径，同一屏两数可矛盾（如种子数据 A1-02 场景：trek 聚合偏大而 session 直加偏小，壁炉等级反而低）。本质原因：CabinStats 与 derived_providers 各自实现了同一语义的聚合，未共享。修复应统一到单一 provider（建议 sessions 直算或统一走 TrekProgressEngine）。

**A3-cabin-04（P2 · UX 破坏性操作）删除日记/照片无确认。**
journal_modal.dart:384-399（trash 图标 onTap → `_delete(entry.id)` 直删）、photo_album_modal.dart:333-358（「移除」按钮 → `_delete(photo.id)` 直删，:551-555）。无二次确认、无撤销、无 toast。误触即永久丢数据。建议：`showAppSheet` 确认层或至少加撤销 toast。

**A3-cabin-05（P3 · 边界）`catalog.routes.first` 空列表崩溃风险。**
journal_modal.dart:77、photo_album_modal.dart:114：`_routeId ??= catalog.routes.first.id`——catalog 非 null 但 routes 为空时抛 `StateError: No element`。catalog 内置资源正常时不可达，属低概率防御缺口，标注待核实（未构造空 routes 复现）。

### cabin 纵向数据流核对

读路径：`base_stats_modal` / `baseOverviewProvider` / `cabinStatsProvider` → `journalEntriesProvider`/`tripPhotosProvider`/`unlockedEncountersProvider`/`souvenirIdsProvider`(providers_io.dart:144-195) → `focusStore.watch*` → drift。读链干净、UI 不直连 DB 查询。徽标计数（cabin_controller.dart:83-100）与档案页/图鉴页分母见下节核对，读侧无断链；断链风险全部集中在**写侧**（A3-cabin-01/02）。

### cabin「明确不用改」确认清单

1. `base_overview_controller.dart:214-218` `_compareDatesDesc` 把 null/无效时间恒排末尾——语义正确（注释明确「不冒充最新」），勿改成 null 比较 crash。
2. `base_overview_controller.dart:16` 明确不把纪念品混入「最近拾光」（纪念品表无获得时间）——勿「补齐」伪造时间。
3. `journal_presets.dart` 中文持久化值 + ARB 展示映射（未知值原样返回）——数据/展示分离的正确范式，勿把存储值改英文。
4. `cabin_controller.dart:59-74` 的 baseTier/fireLevel/cabinetItems/flagCount 纯派生 + `Set.unmodifiable`（:147）——勿在 UI 里重算这些口径。
5. `photo_album_modal.dart` 图片统一 `cacheWidth`（171/205/378/596）+ errorBuilder 兜底 + 预设图路径作为持久化值（:34-42 注释）——图片加载实践正确。
6. `base_stats_modal.dart:297` 纪念品分母 `catalog.routes.length` 与 `souvenir_book_view.dart:41-44` 完全一致（纪念品=路线完成授予），两处口径统一，勿单边改。
7. `cabinHourProvider`/`cabinIsNightProvider`（cabin_controller.dart:166-175）经 clockProvider 注入、由页面定时 invalidate——勿改成页面内 DateTime.now() 直读。

---

### A3-coll（collection 模块）

**A3-coll-01（P2 · 死代码/双轨状态）encounterSelectionProvider 全仓库零消费。**
`collection_controller.dart:21-32` 定义 `EncounterSelectionController`/`encounterSelectionProvider`（注释称「当前打开的奇遇明信片 id」），但 `encounter_book_view.dart:42` 实际用局部 `_selectedEncounterId` + setState 自管选择态（:211-213,:266），grep 证实该 Provider 无任何引用。与 SouvenirSelectionProvider（souvenir_book_view.dart:27 真正在用）形成不对称的双轨。本质原因：迁移 Web 版时建了 provider 后改用局部 state，忘删。建议删除该 Provider，或让 encounter_book_view 改用它（与 souvenir 册对齐，便于外部跳转指定卡片）。

**A3-coll-02（P2 · 一致性）obtainedAt 覆盖 map 取值可能非最新。**
`encounter_book_view.dart:76-79`：`{ for (item in unlocked) item.encounterId: item.obtainedAt }`——同一 encounterId 若有多条解锁记录（重走路线重复解锁，插入路径未验证幂等），map 静默保留流中最后一条而非 obtainedAt 最新一条；明信片详情/分享页展示的获得日期随之可能偏旧。`base_overview_controller.dart:169-175` 同源数据则做了排序再取 top2，两处口径不同。建议 map 构建时按 `obtainedAt` 取 max（待核实 watchUnlockedEncounters 的排序保证）。

**A3-coll-03（P3 · i18n 兜底遗留）日期解析失败时 substring 截断兜底。**
`encounter_postcard_card.dart:203-204`：`value.substring(0, 10)`——与 A1-11（标签 substring）同款兜底写法；此处输入源是 DB `obtained_at` ISO 串，风险低，但在 A1-11 统一治理时应一并纳入。

### collection 纵向数据流核对（重点：解锁状态来源与展示同步）

三本「册」的解锁状态来源全部收口到同一批 Provider，跨页面同步**良好**：
- 纪念品：`route.souvenir.id ∈ souvenirIdsProvider`（providers_io.dart:144-147，DB souvenirs 表）→ souvenir_book_view.dart:81 与 base_stats_modal.dart:297 分子分母一致。
- 奇遇：`unlockedEncountersProvider`（providers_io.dart:192-195）→ encounter_book_view.dart:62-64,130 与 base_stats_modal.dart:320、base_overview_controller.dart:101-102 同源。
- 成就：`achievementProgressProvider`（derived_providers.dart:55-67，catalog.achievements 驱动）→ achievement_book_view.dart:26-28 与 base_stats_modal.dart:308、base_overview_controller.dart:202-206 同源；unit 字段经 content_schema.dart:135-144 翻译管线本地化（assets/data/l10n/*/achievements.json），展示无 i18n 缺口。
**结论：collection 模块「解锁状态展示同步」无断链，问题仅在 encounter 选择态双轨（A3-coll-01）与日期覆盖（A3-coll-02）。**

### collection「明确不用改」确认清单

1. 未解锁纪念品完全隐藏名称/副标题只显示 `collectionSouvenirLocked` + 解锁提示（souvenir_book_view.dart:257-273）——防剧透设计正确。
2. 未解锁奇遇瓦片只显示里程碑名与路线提示（encounter_book_view.dart:463-475），解锁瓦片才可点进详情（:209-223 闸门）——闸门逻辑正确。
3. `_savePostcard` 的 try/catch/finally + `GalleryPermissionDenied` 细分提示（encounter_book_view.dart:348-374）——本仓库异步写路径的标杆实现，A3-cabin-01 修复时应以此为模板。
4. `_resolveInitialSelection`/`_resolveInitialPhoto` 的「resolved 一次」守卫（encounter_book_view.dart:44-55；photo_album_modal.dart:75-86）——initial 参数只生效一次且校验存在性，正确。
5. 明信片卡画布分层（渐变 + EncounterPostcardArtPainter + 底部遮罩，encounter_postcard_card.dart:47-78）与 save/share 双通道（:348-397）——勿拆散，painter 是与导出 PNG 共用的单一来源。
6. achievement 卡 `achievement.target <= 0` 除零防护（achievement_book_view.dart:87-89）与 `clamp(0.0,100.0)`——勿简化。
7. 空态瓦片（`row.length == 1` 时补 `Spacer()`，souvenir_book_view.dart:98 / encounter_book_view.dart:243 / photo_album_modal.dart:509）三处一致的双列收尾写法——保持一致，勿只改一处。

---

## 三、总结

- **正确性主风险集中在 cabin 写路径**（无错误兜底 + UI 直写 store，A3-cabin-01/02），collection 与 archive 的读链均为纯派生、无断链。
- archive 引擎（ArchiveAnalytics）边界条件（周一起始、月份滚动、DST 由 DateTime 归一化、tag 过滤一致性）核对通过，主要欠账是死代码（topTagName）与单位 i18n。
- P0：无。P1：A3-cabin-01（写失败状态卡死）、A3-cabin-03（同屏双时长口径，A1-02 表现点）。
