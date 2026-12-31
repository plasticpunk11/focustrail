# journal（旅记）

> 第 4 个主 Tab：日记本 / 成就护照 / 明信片 三分区。入口：`ui/journal_page.dart`。
> 执行计划见 [docs/journal-diary-postcards-execution-plan.md](../../../../docs/journal-diary-postcards-execution-plan.md)；总图见 [docs/architecture.md](../../../../docs/architecture.md) §3；视觉原型见 [design-demo/journal-notebook-demo.html](../../../../design-demo/journal-notebook-demo.html)。

## 职责

- **日记**（`ui/diary/`）：一次完成的徒步 / 漫游会话 = 一篇只读日记；山径手记（`diary_notebook_view.dart`：衬线刊头 + 路标尺 + 行山记录卡，不显示路迹条；月历为底部弹窗 `diary_focus_calendar_sheet.dart`，选日滚动定位）；内页（`diary_detail_view.dart`）经 `DiaryDetailOverlay` 打开，含横滑照片印画廊、全屏预览层与固定页脚翻页；「关于这页内容」浮层由刊头说明钮打开（`diary_info_sheet.dart`）。组件拆分：`diary_masthead.dart`、`diary_waypoint_rail.dart`、`diary_log_card.dart`、`diary_entry_parts.dart`、`diary_photo_print.dart`、`diary_photo_gallery.dart`、`diary_round_button.dart`、`diary_l10n.dart`；配色全部取自 `core/theme/design_tokens.dart`，标题用 `AppTextStyles.editorial`，数字用 `AppTextStyles.mono`。
- **明信片**（`ui/postcards/`）：由日记派生，画廊（`postcard_gallery_view.dart`，全部 / 行程 / 路过筛选）+ 详情（`postcard_detail_view.dart`，正反面翻面 + 左右切换上一张 / 下一张），经 `PostcardDetailOverlay` 打开；本轮只做显示 + 翻面，不做导出/分享。正面为奶油纸卡（`postcard_paper.dart`：邮票齿边、点阵纸底、细内框、真实轨迹插画、衬线短句引文、路线 · 里程 / 日期），背面保留邮戳 / 邮票框 / 正文 / To 未来的自己。
- **成就护照**（`ui/passport/`、`controller/journal_achievements_controller.dart`）：贴纸墙为 2-1 错落拼贴（头部摘要 + 状态筛选），点击贴纸经 `AchievementDetailOverlay` 打开全屏轮播详情（中间贴纸放大、左右邻贴纸缩小露边，左右滑动或点击侧边切换，保留 3D 倾斜）；详情只做展示与既有「揭开并收录」，不提供穿戴/分享/奖励使用/去创作台入口。
- **派生数据**（`controller/diary_providers.dart`）：`diaryBookProvider / diaryByDateProvider / diaryPostcardsProvider / diaryLoadingProvider / diaryErrorProvider`，只经 `data/providers.dart` 读会话 / 漫游会话 / 目录与 l10n 文案适配。

## 非职责

- 不写日记、不新建表、不迁移 schema（`journal_pages / journal_draft / journal_creative_stats / journal_claimed_achievements` 四张表与 `JournalStore / JournalRepository` 仅保留供成就数据源，停止写入）。
- 不实现布局引擎/模板算法/画布/导出（旧手账创作台已随 B6 下线）。
- 不直接访问 drift/repository；不 import 其他 feature；不注册路由（内容详情是 `AppOverlay`）。
- 不手工编辑生成物/ARB 生成文件。

## 依赖

- `core/`（主题、组件、overlay、feedback）、`domain/`（`diary.dart`、`diary_composer.dart`、`diary_postcard_composer.dart`、`journal_composer.dart`、`narrative_engine.dart`、`roam_journal_composer.dart`）、`data/providers.dart`、`shared/l10n/`（`roam_journal_copy_l10n.dart`、`roam_place_copy.dart`）、`shared/overlay/`、`l10n/generated`。
- 不依赖 `features/` 其他模块；结算通过 `data/providers.dart` 的 `roamJournalRequestProvider` 协作。

## 测试

- 领域：`test/domain/diary_composer_test.dart`、`diary_postcard_composer_test.dart`、`journal_composer_test.dart`、`roam_journal_composer_test.dart`、`journal_achievement_defs_test.dart`、`journal_stats_aggregator_test.dart`、`journal_assets_test.dart`。
- 派生：`test/features/journal/diary_providers_test.dart`。
- Widget/流程：`test/features/journal/`（`journal_diary_{notebook,calendar,detail}_test.dart`、`journal_postcards_test.dart`、`journal_section_switch_test.dart`、`journal_page_lifecycle_test.dart`、`journal_accessibility_layout_test.dart`、`journal_achievements_flow_test.dart`、`journal_passport_wall_test.dart`；`diary_ui_harness.dart` / `journal_test_harness.dart` 为 harness）。
- Golden：`test/features/journal/passport_golden_test.dart`（`@Tags('golden')`，成就拼贴墙 / 待揭筛选 / 全屏详情）。
- 手动预览工具已随旧手账下线；本地只跑 `--fast` 与定向单测，全量/golden/构建交 GitHub Actions `flutter-ci.yml`。

## 读时派生口径（D1–D5）

- 徒步：取非漫游 `FocusSession`（`routeId` 不以 `roam:` 开头、排除 `roamSessions.sessionId`），有效专注 ≥ 180 秒；由 `DiaryComposer` 复用 `JournalComposer` + `NarrativeEngine` 规则重建 0–4 段拾光（<600s 为事实页）。
- 漫游：取 `RoamSession`，复用 `RoamJournalComposer.composeFromSnapshot`；一天可多篇，按 `endedAt` 归本地日并倒序。
- 稳定 ID：`diary-<sessionId>` / `diary-<roamSessionId>`；「第 N 次来」= 同 `routeId` 更早会话数 + 1。
- 派生字段：`DiaryEntry.focusTag`（徒步取 `session.tagId`，漫游经 `RoamSession.sessionId` 关联 `FocusSession.tagId`，缺失为 null；`diaryBookProvider` 监听 `focusTagsProvider` 解析名称与 `colorKey`）；`DiaryEntry.imageUrls`（徒步取拾光配图去重、空则回退封面；漫游取地点封面）；`summarizeDiaryMonth` 供月历弹窗汇总；`DiaryCalendarCell.focusMinutes` 供竖条高度与无障碍文案。
- 明信片：徒步 1 张行程卡；漫游每个 `RoamEncounter` 1 张路过卡（无路过时 1 张行程卡兜底）；ID 稳定。轨迹取真实坐标（徒步 `Route.coordinates`，漫游路线快照 `routeSnapshotJson`），进度为徒步 `本次里程 / 路线总里程`、路过 `atM / 本次总里程`；纸卡绘制时先旋转到等比缩放后最贴合固定轨迹框的倾角，再缩放居中，保证不越出明信片。
- 明信片正面引文：与日记内容无关，从 ARB `journalPostcardQuote1..12` 鼓舞短句池按明信片 ID 稳定选取（CJK 每条 ≤ 13 字、英文 ≤ 50 字符，正面最多 2 行）；日记正文仍显示在背面。
- 多语言：切语言后标题 / 正文 / 路过句随 catalog 词池重建；日期 / 时长 / 里程由 UI 用占位符与 `intl` 格式化。

## 开发者模拟数据（仅 debug）

- 入口：旅记页顶部 `DevMockBar`（`journalDevToolsEnabledProvider`，仅 `kDebugMode` 为 true；测试 harness 默认关闭）。
- 填充：`journalMockEnabledProvider.notifier.fill()` 在当前页面内存中覆盖日记 / 明信片的会话来源（`diarySessionsProvider`），**不写数据库**，也不影响其它页面。
- 清除：`clear()` 一键撤销覆盖，真实数据原样恢复。
- 数据：与足迹页模拟数据同源（`lib/dev/archive_mock_data.dart` 的 `ArchiveMockData.sessions`），相对 `now` 确定性生成；所有徒步会话都会派生出日记与行程明信片。

## 常见改动

- 改日记派生规则：`domain/services/diary_composer.dart` + `test/domain/diary_composer_test.dart`；跑 `dart run tool/check_layers.dart`。
- 改明信片来源：`domain/services/diary_postcard_composer.dart` + `test/domain/diary_postcard_composer_test.dart`。
- 改日记 / 明信片 UI：`ui/diary/**`、`ui/postcards/**` + 对应 `journal_diary_{notebook,calendar,detail}_test.dart` / `journal_postcards_test.dart`；日记卡片与详情不得再引入路迹条。
- 改成就/护照：`domain/services/journal_achievement_defs.dart` + `ui/passport/` + `journal_passport_wall_test` / `journal_achievements_flow_test`；详情覆盖层改动同步 `docs/contracts/overlay.md`。
- 改文案：按 `AGENTS.md` i18n 流程；跑 `dart run tool/i18n.dart pseudo` + `flutter gen-l10n` + `dart tool/i18n.dart check-all`。
