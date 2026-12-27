# journal（旅记）

> 第 4 个主 Tab：手账本 + 成就护照。入口：`ui/journal_page.dart`；创作台：`ui/studio/journal_studio_page.dart`。
> 总图见 [docs/architecture.md](../../../../docs/architecture.md) §3；设计见 [docs/travel-journal-design.md](../../../../docs/travel-journal-design.md)。

## 职责

- 手账 Hub：翻页书（`ui/flipbook/master_flipbook_view.dart`）、分段切换（手账/成就）、空态与继续编辑。
- 创作台：模板/贴纸/画笔/文字/相框/胶带/纸底；画布渲染（`ui/canvas/`）、工具 dock（`ui/studio/journal_tool_dock.dart`）。
- 成就护照：贴纸墙、筛选、详情领取、奖励回调（`ui/passport/`、`controller/journal_achievements_controller.dart`）。
- 导出：单页/整本 PNG、相册保存、系统分享（`ui/export/`、`ui/journal_export_coordinator.dart`）。
- 草稿/成品页/创作统计/成就领取的读写经 `data/providers.dart`（`journalStoreProvider` 等）。
- 世界信箱：`ui/world_mailbox_overlay.dart`（`WorldMailboxView`，由 `WorldMailboxOverlay` 打开；列表 / 详情 / 横版 3:2 / 寄语编辑 / 保存分享删除；数据经 `worldPostcardsProvider` 与 `worldPostcardStoreProvider`）。

## 非职责

- 不实现布局引擎/模板算法（入口 `domain/services/journal_layout_engine.dart`，9 模板实现在 `domain/services/journal_templates/`；行程数据在 `journal_trip_factory.dart`）。
- 不直接访问 drift/repository；不 import 其他 feature；不注册路由（创作台是根 Navigator 覆盖页，不是 `AppOverlay`）。
- 不手工编辑生成物/ARB 生成文件。

## 依赖

- `core/`（主题、组件、overlay/confirm、feedback）、`domain/`（journal models/services）、`data/providers.dart`、`shared/painting/export.dart`（导出网关）、`l10n/generated`。
- 不依赖 `features/` 其他模块；结伴/结算通过覆盖层与 `data/providers.dart` 协作。

## 测试

- Widget/流程：`test/features/journal/`（16 文件：画布、编辑器交互、导出、护照墙、成就、生命周期、无障碍布局等；`journal_test_harness.dart` 为 harness）。
- 纯领域：`test/domain/journal_*`（布局、成就定义、统计、旅行工厂、资源、composer）。
- Golden：`test/features/journal/passport_golden_test.dart`（`@Tags('golden')`）。
- 手动预览/证据（默认不执行，已打 `manual` tag）：`journal_visual_preview_test.dart`（`JOURNAL_PREVIEW`）、`journal_screen_preview_test.dart`（`JOURNAL_SCREEN_PREVIEW`）、`journal_evidence_capture_test.dart`（`JOURNAL_EVIDENCE`）。

## 漫游手账（M4）

- 领域层：`domain/services/roam_journal_composer.dart`（`RoamJournalComposer`，确定性选句/选路过/槽位替换）、`roam_journal_copy.dart`（领域文案接口，不 import l10n）、`roam_journal_trip_factory.dart`（`buildRoamJournalTripData` 映射为现有 `TripData`）、`domain/models/roam_journal.dart`（`RoamJournalSnapshot`）。
- 文案适配：`shared/l10n/roam_journal_copy_l10n.dart` 从 ARB 构造 `RoamJournalCopy`（每类 3 句，`|` 分隔；四语言 + 伪语言）。
- 创作台：`JournalStudioController.startWithRoam(RoamSession)` 生成漫游手账并写入 `TripData.roam` 快照；`JournalRenderRef.kind = 'roam'` 携带快照，`JournalComposer.rebuildText/localizeEntry/localizePhoto` 走 `RoamJournalComposer` 重建（不查 `TrailCatalog`）。
- 入口联动：结算页「查看手账」写 `roamJournalRequestProvider` 并跳旅记页；`JournalPage` 监听后调用 `startWithRoam` 并打开创作台，消费后清空请求。
- 回写：`JournalStudioController.save()` 保存漫游手账后把 `journalPageId` 回写到对应 `roam_sessions` 行（按快照 `sessionId` 匹配，失败不阻塞保存）。
- 沉浸式虚构：允许第一人称体验句，不标注想象；只使用真实 POI 名称/类别，不编造价格、具体人物身份、营业状态/交易事实；用户可在创作台继续编辑。
- 手账页仍复用 `journal_pages` 表，`tripSnapshotJson` 随 `TripData.toJson()` 保存 `roam` 快照。

## 常见改动

- 改模板/布局（B8b 已拆）：改对应 `domain/services/journal_templates/<template>.dart`（内容抽取袋在 `journal_content_bag.dart`、几何助手在 `journal_layout_geometry.dart`），分发入口在 `journal_layout_engine.dart`；跑 `test/domain/journal_layout_*` + 画布测试 + golden。
- 改创作台工具：`ui/studio/journal_tool_dock.dart` / `journal_canvas_stage.dart` + `controller/journal_studio_controller.dart`；跑 `journal_tools_flow_test` / `journal_editor_interaction_test`。
- 改导出：`ui/export/` + `journal_export_test.dart`；注意失败不计数、busy 防重入。
- 改成就/护照：`domain/services/journal_achievement_defs.dart` + `ui/passport/` + `journal_passport_wall_test` / `journal_achievements_flow_test`。
- 改文案：按 `AGENTS.md` i18n 流程；跑 `test/features/i18n_overflow_test.dart` 与相关 journal 测试。
