# 旅记 · 日记本 / 明信片 / 三分区切换 · 执行计划

> 状态：**B0–B7 已实施并合并 `master`（2026-12-29）**；后续成就改版与人工走查见 [§10](#10-风险与待确认) / [§12](#12-文档同步清单)
> 日期：2026-12-28
> 视觉原型：[`design-demo/journal-notebook-demo.html`](../design-demo/journal-notebook-demo.html)（JOURNAL 05）
> 评审依据：[`docs/review/journal-notebook-demo-review-2026-12-28.md`](review/journal-notebook-demo-review-2026-12-28.md)
> 范围：`focustrail_flutter/` 的 `journal` 与 `settlement` 入口；`web/`、`server/` 不动。
> 硬约束：**不修改 Flutter 项目成就页的页面内容**（`ui/passport/**`、`achievement_passport_view.dart`、成就定义与护照文案保持原样）。

---

## 0. 一句话结论

把旅记 Tab 从「手账创作台 + 成就护照」改成「**日记 / 成就 / 明信片**」三分区：

1. **日记**：每次完成的徒步 / 漫游会话 → 一篇只读日记；**读时派生**（不新建表、不改 schema），时间流 + 日历双视图 + 摊开纸页详情。
2. **明信片**：由日记派生（徒步 1 张行程明信片；漫游每路过 1 张路过明信片），本轮只做**显示 + 翻面**，不做导出/分享。
3. **三分区切换**：`journal_page.dart` 容器顶部改为三段分段（日记 / 成就 / 明信片），日记分区右侧保留「时间流 / 日历」二级图标切换；**成就页原样接入，零内容改动**。

---

## 1. 现状核对（代码事实）

| 模块 | 现状 | 对本计划的影响 |
|---|---|---|
| `ui/journal_page.dart` | 顶部 Wrap（`journalHubTitle` + `_SectionSwitch` 2 段：手账 N / 成就护照 badge）+ `DirectionalViewSwap`；section 0 = `MasterFlipbookView` + 创作台/导出，section 1 = `AchievementPassportView(onUseReward, onGoToStudio)`。**注**：工作区已有一处并行改动删除了顶部「+ 创作」`AppButton`（未提交），本计划直接基于该状态继续 | 改为 3 分区容器；`AchievementPassportView` 原样保留 |
| 手账创作台 | `ui/studio/**`（注意 `journal_tool_panels.dart` 是 `journal_tool_dock.dart` 的 `part` 文件，随所属库一起删）、`ui/canvas/**`、`ui/flipbook/**`、`ui/export/**`、`ui/journal_export_coordinator.dart`、`controller/journal_studio_*`、`domain/services/journal_layout_engine.dart` + `journal_templates/**` + `journal_trip_factory.dart` + `roam_journal_trip_factory.dart` + `journal_generation_copy.dart` | 全部删除（B6）；`journal_generation_copy_l10n.dart` 仅被 studio 引用、整删；`journal_studio_state.dart` 仅保留 `JournalRewardTarget`（成就页引用）；日记文案适配改用现有 `shared/l10n/roam_journal_copy_l10n.dart` / `roam_place_copy.dart` |
| 数据表（schema v13） | `focus_sessions`、`treks`、`roam_sessions`、`journal_pages`、`journal_draft`、`journal_creative_stats`、`journal_claimed_achievements`；v11 迁移已 `DROP` `journal_entries / trip_photos / unlocked_encounters / souvenirs` | **不新增表、不迁移**；日记从 `focus_sessions / treks / roam_sessions` + catalog 读时派生 |
| 结算写入 | `SettlementRepository.apply` 只写 `trek / session / roamSession / streak`；`SettlementResult.newlyGeneratedJournals / newlyCapturedPhotos` 只在结算页内存中使用，**不落库** | 日记必须读时重建（D1）；不能假设存在 `JournalEntry` 历史行 |
| 漫游 | `RoamSession`（`routeId / placeId / seed / startedAt / endedAt / distanceM / effectiveSeconds / durationMinutes / encounters / routeSnapshotJson / sessionId / journalPageId`）；漫游同时写一条 `FocusSession`（`routeId` 以 `roam:` 开头，`id == roamSession.sessionId`） | 派生时排除漫游的 `FocusSession`，避免一篇漫游出两条日记 |
| 明信片 | **未实装**：旧「奇遇明信片」体系已随 v11 迁移下线（`unlocked_encounters` 已 DROP、`postcard_painter.dart` 不在仓库、奇遇册随 cabin 移除）；现仅 `RoamEncounter`（存 `roam_sessions.encountersJson`）出现在漫游结算与日记正文 | 新做显示层（画廊 + 翻面详情），无旧实现可复用；导出/分享无实现，本轮不做 |
| 成就页 | `AchievementPassportView` + `ui/passport/**` + `journal_achievements_controller.dart`；依赖 `journalPagesProvider / journalCreativeStatsProvider / journalClaimedAchievementsProvider`；24 枚成就、6 章、4 域、4 等级；`NO.20–NO.24` 的 metric 是手账统计（`strokeCount / exportCount / savedPages / savedPhotos`），`NO.14` 描述含「或为 3 条路线保存手账」（实现为 `threePeaksProgress = max(completedRoutesCount, distinctSavedTripCount)`） | 成就页与数据源**全部保留不动**；`NO.20–NO.24` 与 `NO.14` 的「保存手账」分支停更，按 §10 #1 结论记录为已知债务，奖励回调降级（D6） |
| 结算入口 | `roam_settlement_view.dart` 的 `_viewJournal()` 写 `roamJournalRequestProvider(session)` → `JournalPage` 监听后 `startWithRoam` 开创作台；ARB `roamSettlementViewJournal` =「查看手账」 | 改为切到日记分区并打开该漫游日记详情；文案改「查看日记」 |
| 覆盖层 | `sealed class AppOverlay`（`shared/overlay/overlay_controller.dart`）+ `OverlayHost._buildLayer`（`app/overlay_host.dart`，共享文件） | 新增 `DiaryDetailOverlay`、`PostcardDetailOverlay` 两个覆盖层 |
| 分层 | `dart run tool/check_layers.dart`：domain 零 Flutter 依赖；feature 不交叉 import；feature 只经 `lib/data/providers.dart` 取数 | 新代码按此落位；文案适配放 `shared/l10n` 或 feature 内 controller |

---

## 2. 范围

**本轮做**

- 旅记页「手账本」整体替换为「日记本」：时间流、日历、日记内页（只读、固定翻页条、「关于这页内容」浮层）、空状态。
- 新增「明信片」分区：画廊（全部 / 行程 / 路过筛选）、明信片详情（正面 / 背面翻面）。
- 旅记页一级三分区切换 + 日记内二级时间流/日历切换。
- 漫游结算「查看手账」→「查看日记」联动。
- 删除旧手账创作台 / 画布 / 翻页书 / 导出代码与测试，清理对应 ARB 键。

**本轮不做**

- 不改成就页任何页面内容、文案、成就定义、护照组件与 golden（`ui/passport/**`、`achievement_passport_view.dart` 零 diff）。
- 不改数据库 schema、不新增迁移、不删表（`journal_pages` 等旧表与 `JournalStore` 保留）。
- 不做明信片导出（720×900 PNG）/ 保存相册 / 分享（旧 `postcard_painter` 已删，需新绘制与测试；按 §10 #6 结论列为后续 B8 可选，不在本轮）。
- 不做日记编辑 / 补写 / 删除 / 相册导入 / 搜索。
- 不改 `web/`（冻结期只跟随数据）、`server/`、底部导航与路由名。

---

## 3. 关键决策与规则

### D1 日记数据来源：读时派生（derive-on-read）

- **输入**：`sessionsProvider` + `treksProvider` + `catalogProvider`（`Route` + `narratives`）+ `roamSessionsProvider` + `roamCatalogProvider` + l10n 文案接口。
- **理由**：不改 schema / 不迁移；IO 与 Web 同源；已有会话立即可见；只读产品不需要写入。
- **代价（已知偏差）**：徒步的「拾光」段落由会话事实按 `NarrativeEngine` 规则重建（见 D3），触发时刻/天气与真实会话内 `pendingMoments` 可能有分钟级差异；文字、地点、图片全部来自 catalog 与 `JournalComposer`，不编造。
- **备选（不在本轮）**：新建 `diary_entries` 表（schema v14），在 `SettlementRepository` 结算事务里写入真实 `pendingMoments`；仅当产品要求逐字还原时启用。

### D2 日记单元、过滤与归属

- **一次结算会话 = 一篇日记**：徒步取 `FocusSession`（非 roam）；漫游取 `RoamSession`。
- **排除**：`routeId.startsWith('roam:')` 的 `FocusSession`，以及 `id ∈ roamSessions.sessionId` 的会话；有效专注 `< kDiaryMinEffectiveSeconds`（已定 `180` 秒，与引擎「放弃且 <3 分钟」门槛一致，见 §10 #4）。
- **降级**：找不到路线 / 漫游地点的会话仍生成「事实页」（时间、时长、里程），不崩溃、不丢弃。
- **日期归属**：按 `endedAt` 转本地日历日（与足迹/归档口径一致）；跨午夜归结束日。
- **排序**：`endedAt` 倒序；同一天可多篇；「第 N 次来」= 同 `routeId` 中 `endedAt` 更早的会话数 + 1。
- **稳定 ID**：`diary-<sessionId>` / `diary-<roamSessionId>`（可被明信片与深链引用）。

### D3 徒步日记内容重建（纯函数 `DiaryComposer`）

- **标题 / 正文**：沿用 `JournalComposer.composeTitle / composeContent`（catalog 词池，与多语言重建口径一致）；不新增生成模板。
- **拾光数量**：`n = clamp(1 + floor((effectiveSeconds - 600) / 480), 1, 4)`（对齐 `NarrativeEngine`：首篇 600s、间隔 480s、上限 4 段）。
  - **与引擎实际分支的对齐（修订）**：`NarrativeEngine.assembleMomentOutputs` 在 `effectiveSeconds < 600 && pendingMoments.isEmpty` 时返回空，但读时派生没有 `pendingMoments`（不落库，见 §1）；因此本规则视为「无途中记录时的确定性重建」：
    - `effectiveSeconds < 600`：拾光数 0（仅事实页）；
    - `effectiveSeconds >= 600`：拾光数按上式 ≥1，最多 4 段；若路线/通用叙事段为空，同样退化为事实页。
  - 重建拾光的 `triggerMeters` 取 `route.totalMeters × checkpoint[i]`（夹在 `[0, totalMeters]`）；不依赖会话里不存在的途中记录。
- **第 i 段**：
  - 进度 checkpoint `[0.25, 0.55, 0.85, 1.0]`；时刻 = `startedAt + effectiveSeconds × checkpoint`（本地 `HH:mm` 标签，日期取 `endedAt` 本地日）。
  - `segmentIndex = NarrativeEngine.segmentIndexForProgress`；地点 = `segment.placeLabel`，为空取最近 milestone 名（按 `triggerMeters` 找最近）。
  - **天气（修订）** = `segment.weatherPool.isEmpty ? weatherForRouteElevation(route.id, eleM, segIdx) : segment.weatherPool[i % segment.weatherPool.length]`（对齐 `pickPendingMomentIfDue` 的 `count % pool.length`；文档旧稿写死 `[0]` 仅对 i=0 成立）。
  - **图片（修订）** = 与 `_pickPhotoUrl` 同规则：`segment.photoUrl` 为空取 `route.coverImage`；若与已选图片重复，按 narratives 顺序回退到第一个未用过的可用图片，最终仍可重复。
  - 海拔 = `route.coordinates` 按进度线性插值 `ele`（取整；无坐标时用 `route` 起始海拔或 1000 兜底）。
  - **文案**：`variantIndex = i`、`daypartLabel = catalog.dayparts.labelForHour(时刻.hour)?.label ?? ''`；标题用 `composeTitle`，若与本次已用标题重复，按引擎口径回退 `forceFallback: true`（`catalog.dayparts.fallbackJournalTitle`）。
- **页面元信息**：路线名、`route.region`、天气（取首段天气）、次数、`startedAt — endedAt`、时长（`effectiveSeconds` 取整分钟）、里程（`session.metersEarned`）、最高海拔（`route.coordinates` 最大 `ele`，无坐标不显示）。
- **短会话（< 600s 且无拾光）**：仍生成「事实页」——只有事实行 + 路线封面，不伪造正文。
- **文案语言**：全部来自 catalog / `JournalComposer` 当前语言词池；日期、时长、里程由 UI 用 ARB 占位符与 `intl` 格式化，不在领域层拼中文。

### D4 漫游日记内容

- 复用 `RoamJournalComposer.composeFromSnapshot(RoamJournalSnapshot.fromSession(session, place: place, placeName: copy.name, placeRegion: copy.region), copy: roamJournalCopy(l10n))`。
- 标题 / 开篇 / 路过句 / 收尾取 `RoamJournalDraft`；`encounters` 渲染为「路过」段；封面 = `RoamPlace.coverAsset`；事实 = `durationMinutes / distanceM / effectiveSeconds`。
- 未知 `placeId`（目录缺失）：用 `RoamJournalSnapshot` 字段降级，不崩溃。

### D5 明信片模型与来源

- **来源**：徒步日记 → 1 张「行程明信片」；漫游日记 → 每个 `RoamEncounter` 1 张「路过明信片」（无路过时 1 张行程明信片兜底；已采纳，见 §10 #5）。**注意**：漫游的 `RoamEncounter` 是会话内已触发事件（`session.encounters`），不是 catalog 全量 POI；`RoamJournalComposer` 的 `maxEncounters=4` 只约束正文路过句，不截断明信片张数。
- **字段**：`id / type(trip|encounter) / diaryId / date / title / routeName / region / image / message / stampLabel / facts / postmarkDate`。
  - `id`：徒步 `postcard-<diaryId>-trip`；漫游 `postcard-<diaryId>-enc-<poiId>`（同一 POI 多次触发不重复，按 `poiId` 稳定去重；若需区分多次触发加 `atM`）。
  - `image`：徒步 `route.coverImage`；漫游 `place.coverAsset`（缺失时回退为空串，不崩）。
  - `message`：徒步取首段正文；漫游取该路过的路过句（从 `RoamJournalDraft.encounterLines` 按 encounter 顺序对齐；不足时回退 `copy.noEncounterLine`）。
  - `stampLabel`：徒步「第 N 次来」或「徒步」；漫游「路过」。
- **只做显示**：画廊 + 详情正反面翻面；导出 / 保存相册 / 分享不做（§10 #6 已确认）。
- **不伪造**：未获得的明信片不做灰位（不沿用旧奇遇册灰位）；图片统一按原型口径标注为「沿途示意图」。

### D6 三分区切换与成就页边界

- `journal_page.dart` 顶部：标题「旅记」+ 三段分段「**日记 N / 成就 (badge) / 明信片 N**」；选中「日记」时同一行右侧出现 44dp 图标按钮「时间流 / 日历」。
- 分段顺序：`0 日记`、`1 成就`、`2 明信片`；继续用 `DirectionalViewSwap` 按方向切换。
- **成就页零改动**：`ui/passport/**`、`achievement_passport_view.dart`、`journal_achievements_controller.dart`、`journal_achievement_defs.dart`、`journal_stats_aggregator.dart` 不改；`AchievementPassportView(onUseReward: …, onGoToStudio: …)` 构造参数不变。
  - **工作区注记**：当前未提交的并行改动（图标迁移 `lucide_icons_flutter → kubai_icons`）已触达 `achievement_passport_view.dart`（仅 import 与 icon 构造替换，非本轮改动）；本轮不新增任何对该目录的修改，提交时只带本任务文件。
- **回调降级**（因创作台删除，不改成就页文案）：
  - `onGoToStudio` → 切到日记分区（`_selectSection(0)`）。
  - `onUseReward` → 用现有 `JournalFeedbackHost` 轻提示「手账创作台已下线，奖励暂不可用」。
  - 成就页里的「去创作台 / 去创作台使用」文案保留原样，记为后续成就页改版债务（§10 #1/#2）。
- **数据保留**：`journal_pages / journal_draft / journal_creative_stats / journal_claimed_achievements` 四张表、`JournalStore / JournalRepository`、`journalPagesProvider / journalDraftProvider / journalCreativeStatsProvider / journalClaimedAchievementsProvider` **全部保留**（只停止写入）；collection 成就 `NO.20–NO.24` 因此停更，本轮不擅改判据（§10 #1 已定：不变更，列为后续独立改版）。

### D7 旧手账代码处置

- **删除（UI）**：`ui/studio/**`、`ui/canvas/**`、`ui/flipbook/**`、`ui/export/**`、`ui/journal_export_coordinator.dart`、`controller/journal_studio_controller.dart`。
- **裁剪保留（修订）**：`controller/journal_studio_state.dart` **不删除**——成就页文件（`achievement_passport_view.dart`、`ui/passport/passport_sticker_detail.dart`、`ui/passport/journal_passport_l10n.dart`）与 `test/features/journal/journal_achievements_flow_test.dart` 都引用该文件里的 `JournalRewardTarget`，且硬约束要求 `ui/passport/**`、`achievement_passport_view.dart` 零 diff、成就测试不改；B6 把该文件裁到**只保留 `JournalRewardTarget`**（去掉 `JournalStudioMode / JournalStudioState / JournalTool` 等 studio 类型），导入路径不变。
- **删除（domain）**：`services/journal_layout_engine.dart`、`services/journal_templates/**`、`services/journal_trip_factory.dart`、`services/roam_journal_trip_factory.dart`、`services/journal_generation_copy.dart`；`models/journal_models.dart` 中仅 studio 使用的类型（`JournalEditorSnapshot / TripData / JournalTemplateId / JournalElement / JournalBrushStroke / JournalPaperStyle / JournalFontStyle / JournalPhotoFrameStyle / JournalSticker*` 等）在 B6 用 analyzer 确认无引用后清理（**`JournalRewardTarget` 不在 `journal_models.dart`**，无需在该文件保留）。
- **删除（feature 文案适配，修订）**：`controller/journal_generation_copy_l10n.dart` **整删**——`journalGenerationCopy / journalTemplateLabel / journalTemplateDescription / journalGenreLabel / journalOptionLabel / journalVariantLabel` 仅被 `journal_studio_controller.dart` 与 `ui/studio/journal_tool_dock.dart` 引用，日记/明信片改用已存在的 `shared/l10n/roam_journal_copy_l10n.dart`（`roamJournalCopy`）、`shared/l10n/roam_place_copy.dart`（`roamPlaceCopy`）与 `AppLocalizations` 新键，不再需要 `journalDiaryCopy`。
- **保留**：`ui/passport/**`、`ui/journal_feedback.dart`、`controller/journal_achievements_controller.dart`、`domain` 的 `JournalComposer / NarrativeEngine / RoamJournalComposer / RoamJournalSnapshot / journal_entry / trip_photo / trail_moment / journal_render_ref`，以及 `journal_models.dart` 中 `SavedJournalPage / JournalPageBatch / JournalDraft / JournalCreativeStats` 等仍被 store / 成就引用的类型。
- **不删表、不迁移、不改 `journal_store.dart` 接口**（成就页编译与数据源不动）。
- 素材：`assets/journal/stickers/**`（成就护照贴纸）保留；手账模板/纸张/相框素材在 B6 确认无引用后删除（`journal_assets_test` 同步调整）。

### D8 结算联动

- **漫游**：`roam_settlement_view.dart` 仍写 `roamJournalRequestProvider(session)`（不改 provider 契约，只改消费语义）；`JournalPage` 监听后：切到日记分区 → 打开 `diary-<roamSession.id>` 详情。ARB `roamSettlementViewJournal` 由「查看手账」改「查看日记」（四语言 + 伪语言）。
- **徒步**：结算页不加新入口；日记自动出现在旅记日记本（时间流 / 日历）。

### D9 入口、返回与覆盖层

- 新增 `DiaryDetailOverlay({required String diaryId})`、`PostcardDetailOverlay({required String postcardId})`，注册到 `shared/overlay/overlay_controller.dart` 与 `app/overlay_host.dart`（含语义标题）。
- Android 返回键由现有覆盖层栈处理：先关详情，再回到所在分区（保留原滚动位置）。
- 日记详情内「上一篇 / 下一篇」通过 overlay 载荷替换（沿用 `OverlayStage` 同类型载荷替换能力，不新增路由）。
- 明信片详情：点击卡片或「翻到背面」做 3D 翻面；`MediaQuery.disableAnimationsOf` / 低动效质量下不做旋转（直接切面或 120ms 淡入）。

---

## 4. 目标结构与文件清单

### 新增

```text
lib/domain/models/diary.dart                      # DiaryEntry / DiaryMoment / DiaryPostcard / DiaryBook
lib/domain/services/diary_composer.dart           # 纯函数：会话 → DiaryEntry（徒步 / 漫游）
lib/domain/services/diary_postcard_composer.dart  # 纯函数：日记 → DiaryPostcard 列表
lib/features/journal/controller/diary_providers.dart
    # diaryBookProvider / diaryByDateProvider / diaryPostcardsProvider
    # 依赖 data/providers.dart + shared/l10n 适配；聚合逻辑全在 domain
lib/features/journal/ui/diary/diary_notebook_view.dart   # 时间流（月份/日期分组、卡片、空态）
lib/features/journal/ui/diary/diary_calendar_view.dart   # 月历（四态、选中日预览、回本月）
lib/features/journal/ui/diary/diary_detail_view.dart     # 纸页内页 + 固定页脚翻页 + 关于这页浮层
lib/features/journal/ui/postcards/postcard_gallery_view.dart
lib/features/journal/ui/postcards/postcard_detail_view.dart
```

### 修改

```text
lib/features/journal/ui/journal_page.dart         # 三分区 + 二级模式切换；移除 studio 入口与导出
lib/shared/overlay/overlay_controller.dart        # + DiaryDetailOverlay / PostcardDetailOverlay
lib/app/overlay_host.dart                         # 新覆盖层构建 + 语义标题
lib/features/settlement/ui/roam_settlement_view.dart   # 注释/联动说明（写 provider 不变）
lib/l10n/arb/app_{zh,en,ja,zh_Hant}.arb + 生成物 + app_zh_XA.arb
```

### 删除（B6，确认无引用后）

```text
lib/features/journal/ui/{studio,canvas,flipbook,export}/**、ui/journal_export_coordinator.dart
lib/features/journal/controller/journal_studio_controller.dart（保留 journal_studio_state.dart，仅裁到 JournalRewardTarget）
lib/features/journal/controller/journal_generation_copy_l10n.dart（整删，仅 studio 引用）
lib/domain/services/{journal_layout_engine.dart,journal_templates/**,journal_trip_factory.dart,
                     roam_journal_trip_factory.dart,journal_generation_copy.dart}
lib/domain/models/journal_models.dart 中仅 studio 使用的类型（按 analyzer 结果）
test/features/journal/{journal_canvas,journal_editor_interaction,journal_export,journal_studio_flow,
                       journal_tools_flow,journal_variant_flow,journal_recovery_reward,roam_journal_studio}_test.dart
test/features/journal/journal_{visual_preview,screen_preview,evidence_capture}_test.dart（手动工具）
test/domain/{journal_layout_*,journal_trip_factory_test}.dart
```

### 保留（不动）

```text
lib/features/journal/ui/passport/**、ui/journal_feedback.dart
lib/features/journal/controller/journal_achievements_controller.dart
lib/domain/services/{journal_achievement_defs,journal_stats_aggregator,journal_composer,
                     narrative_engine,roam_journal_composer,roam_journal_copy}.dart
lib/domain/models/{journal_achievement_ids,journal_sticker_assets,roam_journal,journal_render_ref}.dart
lib/domain/services/journal_store.dart、lib/data/repositories/journal_repository.dart、四张 journal_* 表
assets/journal/stickers/**
```

---

## 5. 数据流

```text
sessionsProvider ─┐
treksProvider ────┤
catalogProvider ──┤  (route + narratives + genericSegments)
roamSessionsProvider ─┼─► diaryBookProvider ──► DiaryNotebookView / DiaryCalendarView / DiaryDetailView
roamCatalogProvider ──┤        │
l10n 文案适配 ────┘        └─► diaryPostcardsProvider ──► PostcardGalleryView / PostcardDetailView
```

- 归组、排序、日历索引全部放 `domain`（纯函数 + 单测），不在 `build()` 里计算。
- 只读派生：无写库、无草稿、无编辑入口。
- 性能：`ListView.builder` / Sliver；封面与正文图片传 `cacheWidth`；单篇最多 4 段；provider 只在依赖变化时重算。

---

## 6. 分批执行计划

| 批次 | 范围 | 主要文件 | 验收 | 回滚 |
|---|---|---|---|---|
| **B0 决策与基线** | 确认 §10 待确认项；跑 `node tool/run_gates.mjs --fast` 与 `--smoke` 记录基线；清点 journal 测试/ARB 引用。**本地仅做轻量检查**（`node tools/gate_loop.mjs --plan`、`dart analyze <改动文件>`、定向单测），全量测试 / golden / 构建交给 GitHub Actions `flutter-ci.yml` | 无代码改动 | 基线全绿（以 CI 为准）；待确认项有结论 | — |
| **B1 领域层** | `DiaryEntry / DiaryMoment / DiaryPostcard / DiaryBook` + `DiaryComposer` + `DiaryPostcardComposer` + 单测 | `domain/models/diary.dart`、`domain/services/diary_composer.dart`、`diary_postcard_composer.dart`、`test/domain/diary_*` | `flutter test test/domain/diary_*`；`dart run tool/check_layers.dart` | 删除新增文件 |
| **B2 派生层** | `diaryBookProvider / diaryByDateProvider / diaryPostcardsProvider`；l10n 文案适配（`roamJournalCopy` + `roamPlaceCopy`）；单测（含 roam 排除、跨午夜、空数据） | `features/journal/controller/diary_providers.dart`（**不动** `journal_generation_copy_l10n.dart`，B6 整删） | 新增 provider 单测；定向 `flutter test test/features/journal/diary_providers_test.dart` | 删除新增 provider |
| **B3 日记 UI** | 时间流 + 日历 + 空态 + 日记详情（纸页、固定页脚、翻页、关于这页）+ 两个 overlay 注册；**暂不接线**（用测试 harness 驱动） | `ui/diary/**`、`overlay_controller.dart`、`overlay_host.dart` | 新增 widget 测试；`--fast` | 删除新增 UI / overlay 两项 |
| **B4 明信片 UI** | 画廊（筛选、空态）+ 详情（翻面、reduce motion）+ 测试 | `ui/postcards/**` | 新增 widget 测试；`--fast` | 删除新增 UI |
| **B5 三分区接线** | `journal_page.dart` 三段切换 + 模式切换；`AchievementPassportView` 原样接入；回调降级；结算「查看日记」联动；ARB 改 `roamSettlementViewJournal` | `journal_page.dart`、`roam_settlement_view.dart`、ARB 四语言 + 生成物 | 新测试 + `journal_achievements_flow_test` / `journal_passport_wall_test` / `passport_golden_test` 全绿；`--skip-builds` | 回滚 `journal_page.dart` 与 ARB 一处 |
| **B6 清理旧手账** | 删除 D7 所列 UI/controller/domain/测试/素材；清理无引用 ARB 键；`journal_models.dart` 裁剪；README 更新 | D7 清单 | `flutter analyze` 0；`check_layers`；`dart run tool/i18n.dart check-all`；相关测试全绿 | 按文件回滚（建议独立提交） |
| **B7 收尾** | 四语言文案走查、320/大字号/深色/减弱动效、手动预览（`tool\use-flutter.cmd run -d chrome`）、全量门禁、CI、文档同步 | ARB、docs、README | `node tool/run_gates.mjs --skip-builds`；CI `flutter-ci.yml` 全绿；`node tools/check_docs_links.mjs` 0 断链 | — |

> 顺序理由：先做纯领域与 UI（B1–B4，不影响现有入口），B5 一次性切换入口，B6 再删旧代码；每一步都能单独回滚。
> 低内存本机按 AGENTS 降级路径：`node tools/gate_loop.mjs`，全量/golden 交 GitHub Actions。用户 2026-12-28 明确：**本地只跑轻量检查**（`--fast` / 定向 `flutter test <file>` / `dart analyze <files>` / `dart run tool/check_layers.dart` / `node --check`），**不再本地跑 `--smoke` / `--skip-builds` 全量**；全量测试、golden、构建推送后由 CI 兜底。
> **B6 前置依赖**：B5 接线后，旧 `journal_page_lifecycle_test.dart`、`journal_section_switch_test.dart`、`journal_accessibility_layout_test.dart` 中依赖 `MasterFlipbookView` / `JournalStudioPage` / `AppButton(+创作)` 的断言须同步改写（见 §7），否则旧测试无法编译；旧 studio/canvas/flipbook/export 测试随 B6 删除。`journal_tool_panels.dart` 是 `part of 'journal_tool_dock.dart'`，删除时随所属库一起处理，不要单独保留。

---

## 7. 测试计划

**新增**

- `test/domain/diary_composer_test.dart`：徒步拾光数量/时刻/段落索引；短会话事实页；`第 N 次来` 计数；跨午夜归结束日；漫游日记（快照 + 路过）；roam 会话排除；未知路线/地点降级；排序稳定。
- `test/domain/diary_postcard_composer_test.dart`：行程/路过张数与字段；漫游无路过兜底；ID 稳定。
- `test/features/journal/journal_diary_notebook_test.dart`：时间流卡片、月份/日期分组、空态、点击进详情、翻页（第 N 篇 / 共 M 篇）。
- `test/features/journal/journal_diary_calendar_test.dart`：四态（今天 / 有日记 / 多篇 / 选中）、点多篇日展开/收起、回本月、空月。
- `test/features/journal/journal_diary_detail_test.dart`：纸页内容、`ⓘ` 浮层、固定页脚、返回栈、减弱动效。
- `test/features/journal/journal_postcards_test.dart`：画廊筛选、详情翻面、返回。
- 重写 `journal_section_switch_test.dart`：3 段切换 + 徽标 + 模式切换；`journal_page_lifecycle_test.dart`、`journal_accessibility_layout_test.dart`（390×844 / 320 / 大字号）。

**保持原样并必须继续通过**

- `test/features/journal/journal_achievements_flow_test.dart`、`journal_passport_wall_test.dart`、`passport_golden_test.dart`（成就页不改）。
- `test/domain/journal_achievement_defs_test.dart`、`journal_stats_aggregator_test.dart`、`journal_composer_test.dart`、`roam_journal_composer_test.dart`。
- 结算相关 `test/features/settlement/**`（仅入口文案/行为断言按需更新）。

**删除（B6）**

- 见 §4「删除」清单；`journal_assets_test.dart` 视素材去留调整（护照贴纸保留则保留该断言）。
- 手动预览工具（`journal_visual_preview / journal_screen_preview / journal_evidence_capture`）替换为日记/明信片手动预览（`manual` tag），默认不执行。

**Golden**：`passport_golden_test.dart` 不动；若新增日记/明信片 golden，打 `golden` tag 并按 `docs/testing.md` 更新 Windows 基准；CI golden job 仍只跑 5 个 tagged 文件。

---

## 8. i18n 与文案

**新增 ARB 键（zh / en / ja / zh_Hant + 伪语言；`app_zh.arb` 带 `@` 元数据）**

| 分组 | 键（示例） |
|---|---|
| 分区 | `journalSectionDiary`、`journalSectionPostcards`（成就沿用 `journalSectionAchievements`） |
| 日记视图 | `journalDiaryModeTimeline`、`journalDiaryModeCalendar` |
| 时间流 | `journalDiaryEmptyTitle`、`journalDiaryEmptyBody`、`journalDiaryEmptyCta`、`journalDiaryMonthCount`、`journalDiaryDateCount` |
| 日历 | `journalDiaryCalendarLegendEntry`、`…Multi`、`…Today`、`journalDiaryBackToThisMonth`、`journalDiaryLatestOne`、`journalDiaryAllCount`、`journalDiaryCollapse` |
| 内页 | `journalDiaryPageOfTotal`（`第 {index} 篇 / 共 {total} 篇`）、`journalDiaryPrevAria`、`journalDiaryNextAria`、`journalDiaryVisitOrdinal`、`journalDiaryKindHike`、`journalDiaryKindRoam`、`journalDiaryPassBy`、`journalDiaryEncounterHeading`、`journalDiarySourceNote` |
| 事实格式 | `journalDiaryDurationHoursMinutes`、`journalDiaryDurationMinutes`、`journalDiaryDistanceKm`、`journalDiaryElevationApprox`（占位符，不拼中文语序） |
| 关于这页 | `journalDiaryInfoTitle`、`journalDiaryInfoSubtitle`、`journalDiaryInfoFactsTitle/Body`、`…Text…`、`…Image…`、`…Readonly…` |
| 明信片 | `journalPostcardIntro`、`journalPostcardFilterAll/Trip/Encounter`、`journalPostcardEmpty`、`journalPostcardDetailTitle`、`journalPostcardFlipToBack/Front`、`journalPostcardStampTrip/PassBy`、`journalPostcardToLabel`、`journalPostcardToSelf` |

**修改**：`roamSettlementViewJournal`「查看手账」→「查看日记」（四语言 + 伪语言）。

**清理（B6）**：旧 studio / 模板 / 纸张 / 相框 / 导出 / 删除确认等键（`journalTpl*`、`journalPaper*`、`journalFrame*`、`journalStudio*`、`journalTool*`、`journalExport*`、`journalDeletePage*`、`journalDraft*`、`journalHub*` 等）逐项 grep 确认无引用后删除；`journalAch*`、`journalPassport*`、`journalTravelerRank*` 保留。

**流程**：改完真实 ARB → `dart run tool/i18n.dart pseudo` → `flutter gen-l10n`；`dart run tool/i18n.dart check-all`；日期 / 月份 / 次数 / 时长 / 里程用 `intl` 或占位符，禁止硬编码「12 月 26 日」。

---

## 9. 视觉与可访问性验收（对齐原型 JOURNAL 05）

- **颜色**：只用 `DesignTokens`；纸 = `bgSurface` 混 `warning` 4%，深色纸 = `bgElevated` 混 `warning` 4%；无皮革、无点阵、无横线底纹；深色层级 `bgCanvas < bgSurface < bgElevated`。
- **字体**：统一无衬线（`PlusJakartaSans` + 当前 locale CJK 链）；页面标题 `sans 34 / w600 / ls -1.19`；日记标题 `22 / w600` 为内页最大字；正文 `15 / 1.8` 左对齐；辅助 `12`；脚注 ≥ `11.5`。
- **形状**：圆角 8 / 12 / 16 / 999；`sheet` 26 沿用现有。
- **触摸与对比度**：所有可点区域 ≥ 44×44dp；文本对比度 ≥ 4.5:1；320dp 无横向溢出；大字号（系统 200%）不重叠、可滚动。
- **动效**：按 `MotionTokens`（切页 180ms、页内 160ms、详情推入 320ms、翻页 180ms、位移 12dp）；只动 opacity / transform；`disableAnimations` 时仅淡入或直接切换；明信片翻面在减弱动效下不做 3D 旋转。
- **页面细节**：
  - 首页/日历：标题行 + 三段分段（+ 日记模式图标）→ 首个内容约 150dp 起；卡片 meta 单行（时间 · 时长 · 里程）；缩略图 56dp 仅伴摘录。
  - 日历：四态用形状与字重区分（今天实心圆 / 有日记加粗 + 单点 / 多篇双点 / 选中中性底）；计数只出现一处；非本月显示「回本月」；空月给说明。
  - 内页：无 `Notes` / `MONTH` / 图片说明文字；固定页脚条「旅记 + ‹ 第 N 篇 / 共 M 篇 ›」（按时间正序编号）；`ⓘ` 打开「关于这页内容」；「那天遇见」左 accent 竖线实线卡。
  - 明信片：2 列 4:3 网格；详情 3:2 卡片翻面（正面图 + 标题 + 日期 + 印章；背面邮戳 / 邮票框 / 正文 / 事实 / To 未来的自己）。

---

## 10. 风险与待确认

| # | 事项 | 建议 / 说明 | 状态 |
|---|---|---|---|
| 1 | **成就页 collection 成就停更**：`NO.20–NO.24` 依赖手账统计（笔触 / 导出 / 保存页数 / 照片），`NO.14` 描述含「或为 3 条路线保存手账」 | **决策（最优解）：本轮严守硬约束，成就页与判据零改动，停更记为已知债务，另立后续独立改版计划**。理由：改判据必然动 `journal_achievement_defs.dart` / `journal_stats_aggregator.dart` / 成就文案（`journalAch*` 与 `ui/passport/journal_achievement_l10n.dart`），与「成就页页面内容零 diff」直接冲突，且会连带 `passport_golden` 与成就流程测试重写。**自然收敛**：停写手账后 `distinctSavedTripCount` 不再增长，`NO.14` 的 `max(completedRoutesCount, distinctSavedTripCount)` 实际等价于「走完 3 条不同路线」，与原型口径一致，无需改代码。后续改版候选判据（对齐原型 `achDefs`）：`NO.20` 路过数 10、`NO.21` 明信片数 3（或 10，原型未定稿）、`NO.22` 日记数 1、`NO.23` 日记数 10、`NO.24` 图数 10；B2 派生层预留统计输出（`DiaryBook` 已含日记数 / 明信片数 / 路过数 / 图片数），后续接入时只需改聚合器与定义 | **已定（本轮不改，后续独立计划）** |
| 2 | 成就页「去创作台 / 去创作台使用」按钮文案与奖励目标 | 回调降级为「切日记分区」+「轻提示暂不可用」；文案遗留记入成就页后续改版 | 已知债务 |
| 3 | 拾光重建时刻与真实 `pendingMoments` 的分钟级偏差 | **决策（最优解）：接受读时派生偏差，不改 schema、不建 v14 表**。偏差来源已收敛为三类并在 D3 写明：① 触发时刻用 `startedAt + effectiveSeconds × checkpoint[i]` 近似（真实触发由「到达进度检查点」或「时间兜底 `600 + count×480`」二者先到决定，可能早于/晚于 checkpoint）；② 天气索引取 `i % weatherPool.length`（引擎为 `count % pool.length`，同规则）；③ 无途中记录时 `effectiveSeconds < 600` 不重建拾光（引擎对 `pendingMoments.isNotEmpty` 的短会话仍会产出，读时不可得）。影响仅限拾光时刻标签与个别天气词，标题 / 正文 / 地点 / 图片 / 事实行不受影响。若产品后续要求逐字还原，再启用「结算事务写入 `diary_entries`（schema v14）」备选方案 | **已定（接受偏差）** |
| 4 | 日记最小有效时长 `kDiaryMinEffectiveSeconds` | `180` 秒；不足不生成（避免误触/秒退产生空日记），与 `assembleMomentOutputs` 的「放弃且 <3 分钟」门槛一致 | **已采纳：180** |
| 5 | 明信片来源细节 | 徒步 1 张行程卡 + 漫游每个 `RoamEncounter` 1 张路过卡；漫游无路过时 1 张行程卡兜底；`maxEncounters` 不截断明信片张数（见 D5 修订） | **已采纳** |
| 6 | 明信片导出 / 分享（720×900 PNG、保存相册、分享） | 本轮只做显示 + 翻面；导出需新 painter + 测试，单列 B8 可选 | **已采纳：本轮不做** |
| 7 | 旧手账数据 `journal_pages` 等四张表 | 本轮保留不删（成就页与 `JournalStore` 仍引用）；开发期无用户，后续可单独删表 | 默认保留 |
| 8 | 数据缺失降级：未知路线 / 未知漫游地点 / 无封面 / 无叙事段 | 生成事实页或回退封面，不崩溃、不编造 | 设计已覆盖 |
| 9 | Web 预览为内存态、不持久化 | 持久化/重启行为以 IO 真机或集成测试为准 | 已知限制 |
| 10 | 共享文件并行冲突 | `journal_page.dart`、`overlay_controller.dart`、`overlay_host.dart`、ARB、docs 按 `docs/agent-workflow.md` 串行修改 | 流程约束 |

---

## 11. 验收清单

**领域与派生（B1–B2）**

- [ ] 同一路线同一天两次完成 → 两篇日记；不同路线/日期不合并。
- [ ] 漫游只出 1 篇日记，不重复计入徒步。
- [ ] 跨午夜会话归结束日；`endedAt` 倒序稳定。
- [ ] 短会话（< 阈值）不生成；无拾光但 ≥ 阈值的会话生成事实页。
- [ ] 未知路线 / 未知漫游地点 / 缺叙事段 / 缺封面时降级且不崩溃。
- [ ] 明信片：徒步 1 张行程卡；漫游每个路过 1 张；无路过兜底 1 张行程卡。
- [ ] 多语言：切语言后日记标题/正文/路过句随 catalog 词池重建；日期/数字用 `intl`。

**UI 与交互（B3–B5）**

- [ ] 旅记顶部三段切换：日记 / 成就 / 明信片；日记右侧时间流/日历图标切换；状态保留滚动位置。
- [ ] 成就页组件零 diff；`passport_golden_test` 与 `journal_achievements_flow_test` 不改期望通过；可领取徽标仍显示。
- [ ] 时间流：月份/日期分组、卡片、空态「第一页，还空着」；点击进详情。
- [ ] 日历：四态可区分、点多篇日展开当天列表、回本月、空月说明。
- [ ] 内页：固定页脚翻页 44dp、上一篇/下一篇与禁用态、`ⓘ` 浮层、返回键回原分区。
- [ ] 明信片：筛选（全部/行程/路过）、详情翻面、减弱动效无旋转。
- [ ] 漫游结算「查看日记」→ 切到旅记日记分区并打开对应漫游日记。
- [ ] 空态、加载态、局部失败态（provider 任一失败不整页空白）。

**可访问性与视觉（B7）**

- [ ] 390×844 首内容起点 ≤ 150dp；320dp 无横向溢出。
- [ ] 可见文本无 < 11.5dp；正文 ≥ 15dp；对比度全部 ≥ 4.5:1（浅/深）。
- [ ] 触摸目标全部 ≥ 44×44dp。
- [ ] 深色层级正确；无横线/点阵/皮革；字体统一无衬线。
- [ ] 系统大字号 200% 不重叠；减弱动效仅淡入。
- [ ] `node tool/run_gates.mjs --skip-builds` 全绿；`dart run tool/check_layers.dart` 0；`flutter analyze` 0；`dart run tool/i18n.dart check-all` 通过；CI `flutter-ci.yml` 全绿。

---

## 12. 文档同步清单

- [ ] `docs/architecture.md`：§3 旅记行改为「日记本 / 成就护照 / 明信片」；主链路漫游段「查看手账 → 创作台」改为「查看日记 → 日记分区」；`shared/overlay` 补两个新覆盖层；`domain/` 补 `diary_composer / diary_postcard_composer`。
- [ ] `focustrail_flutter/lib/features/journal/README.md`：重写职责 / 边界 / 依赖 / 测试 / 常见改动。
- [ ] `focustrail_flutter/lib/features/settlement/README.md`：漫游结算「查看手账」→「查看日记」联动说明。
- [ ] `docs/travel-journal-design.md`：顶部标注「手账方案已被本计划取代，仅作历史参考」。
- [ ] `docs/contracts/providers.md`：`roamJournalRequestProvider` 语义（不再开创作台）。
- [ ] `docs/testing.md`：如覆盖率基线变化，记录新实测值。
- [ ] `docs/agent-workflow.md`：共享文件清单补充 `overlay_controller.dart` / `overlay_host.dart`（如未列）。
- [ ] `docs/README.md`：§3 登记本计划；`node tools/check_docs_links.mjs` 0 断链。
