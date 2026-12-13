# 旅记手账 · AC-1~AC-10 验收证据清单

> 面向独立 reviewer。每条给出「验收口径 → 命令 → 关键文件 → 证据」。
> 所有命令在 `<repo>\focustrail_flutter` 下、Windows PowerShell 5 执行。
> 最后更新：2026-12-13。

## 0. 通用命令

```powershell
& "D:\flutter-3.47.9\bin\flutter.bat" analyze --no-pub lib/features/journal
& "D:\flutter-3.47.9\bin\flutter.bat" test --no-pub test/features/journal test/data/journal_repository_test.dart test/domain/journal_achievement_defs_test.dart test/domain/journal_assets_test.dart test/domain/journal_composer_test.dart test/domain/journal_layout_golden_test.dart test/domain/journal_stats_aggregator_test.dart test/domain/journal_trip_factory_test.dart
& "D:\flutter-3.47.9\bin\dart.bat" run tool/i18n.dart --path journal_
& "D:\flutter-3.47.9\bin\dart.bat" run tool/check_layers.dart
& "D:\flutter-3.47.9\bin\flutter.bat" gen-l10n
```

2026-12-13 实测：定向 142 项全绿；analyze 对旅记路径 No issues found；i18n = ok；check_layers = ok；gen-l10n 无错误。

截图重生成（仅在需要更新证据时执行，产物已入库在工作区）：

```powershell
& "D:\flutter-3.47.9\bin\flutter.bat" test --no-pub --update-goldens --dart-define=JOURNAL_EVIDENCE=true test/features/journal/journal_evidence_capture_test.dart
& "D:\flutter-3.47.9\bin\flutter.bat" test --no-pub --update-goldens --dart-define=JOURNAL_PREVIEW=true test/features/journal/journal_visual_preview_test.dart
& "D:\flutter-3.47.9\bin\flutter.bat" test --no-pub --update-goldens --dart-define=JOURNAL_SCREEN_PREVIEW=true test/features/journal/journal_screen_preview_test.dart
```

| 证据目录 | 内容 |
| --- | --- |
| `test/features/journal/journal-evidence/` | 21 张：`hub-empty` / `hub-single-page` / `hub-multi-pages` / `hub-{en,ja,zh-hant,large-text,narrow,dark}` / `studio` / `studio-dark` / `dock-{trip,template,sticker,frame,brush,style}` / `passport-top` / `passport-states` / `passport-dark` / `holo-states` |
| `test/features/journal/journal-preview/` | 9 张模板画布（第 10 个 `postcardCutout` 是展示别名，映射到 `vintagePostcard`） |
| `test/features/journal/journal-screen-preview/` | 7 张（Hub / 护照 / 创作台 / 四个抽屉） |

## AC-1 真实路线可生成并完整保存（rule）

- 命令：`flutter test --no-pub test/data/journal_repository_test.dart test/domain/journal_trip_factory_test.dart test/features/journal/journal_page_lifecycle_test.dart`
- 关键文件：`lib/domain/models/journal_models.dart`（`JournalEditorSnapshot` / `JournalDraft`）、`lib/domain/services/journal_trip_factory.dart`、`lib/data/repositories/journal_repository.dart`、`lib/data/database/app_database.dart`（v11）
- 证据：repository 5 项（完整 TripData + styleVariant + 元素 + 笔迹经 model→JSON→row→model 往返相等、更新保留 savedAt）；lifecycle 4 项（保存后重开同一页）；快照冻结后修改目录/会话不回写历史页（`journal_page_lifecycle_test` 的重开用例断言快照内容）。
- 状态：通过。

## AC-2 全量创作能力可用（rule）

- 命令：`flutter test --no-pub test/features/journal/journal_canvas_test.dart test/features/journal/journal_editor_interaction_test.dart test/features/journal/journal_tools_flow_test.dart test/domain/journal_layout_golden_test.dart`
- 关键文件：`lib/features/journal/ui/canvas/journal_element_views.dart`、`lib/domain/services/journal_layout_engine.dart`、`lib/features/journal/ui/studio/journal_tool_dock.dart`
- 证据：27 组模板×变体渲染 + 12 类元素断言；黄金对拍 9 项；工具流测试覆盖文本编辑/拖动/旋转/层级/删除/相框/胶带/照片替换/图贴/画笔/撤销重做。
- 状态：通过。

## AC-3 拖动与手势跟手（rubric，阈值 ≥4）

- 命令：`flutter test --no-pub test/features/journal/journal_editor_interaction_test.dart`
- 关键文件：`lib/features/journal/ui/canvas/journal_canvas_stage.dart`（RawGestureDetector + EagerGestureRecognizer 抢占外层 PageView）
- 证据：拖动过程坐标连续、手势结束无跳位、缩放视口命中与逻辑坐标一致、外层 PageView 不抢手势。
- 状态：**部分**。widget 层证据充分（自评 4/5），但 spec 要求「Chrome 或真机连续操作录屏」，本机未录制，需人工补。

## AC-4 草稿与页面生命周期可靠（rule）

- 命令：`flutter test --no-pub test/features/journal/journal_page_lifecycle_test.dart test/data/journal_repository_test.dart test/features/journal/journal_studio_flow_test.dart`
- 证据：150ms 防抖落库、重启恢复同一编辑页与全部画布数据、更新不复制新页、删除后索引合法、坏页隔离不拖垮列表、写入失败有可见错误并可重试。
- 状态：通过。

## AC-5 24 项成就口径真实且不可作弊（rule）

- 命令：`flutter test --no-pub test/domain/journal_achievement_defs_test.dart test/domain/journal_stats_aggregator_test.dart test/features/journal/journal_achievements_flow_test.dart`
- 关键文件：`lib/domain/services/journal_achievement_defs.dart`、`lib/domain/services/journal_stats_aggregator.dart`
- 证据：24 项正/反例；同场 90 分钟零分心、跨午夜、任意 7 日活跃、历史最长 streak、单场贯通、里程不重复；删页/重启后已领取与累计不回退；未知 ID 不可领取。
- 注意：NO.20/NO.21 保留稳定 ID `ach-ten-encounters` / `ach-five-souvenirs`，语义已是「10 条笔迹」「成功导出 3 次」，不要按字面还原。
- 状态：通过。

## AC-6 奖励回路完整（rule）

- 命令：`flutter test --no-pub test/features/journal/journal_recovery_reward_test.dart test/features/journal/journal_achievements_flow_test.dart`
- 证据：领取→去使用→打开对应抽屉→添加→保存（纸张与图贴各一条）；未解锁不可绕过；已解锁未领取显示待领取与解锁条件。
- 状态：通过。

## AC-7 单页和整本导出真实成功（rule）

- 命令：`flutter test --no-pub test/features/journal/journal_export_test.dart`
- 关键文件：`lib/features/journal/ui/export/journal_export.dart`、`journal_export_service.dart`、`journal_export_gateway.dart`
- 证据：真实 PNG 解码，单页 484×838、空页 484×174、页序采样、标题/页码正确；成功只计一次；失败不计数且有提示。
- 状态：**部分**。TR-9.2「至少一个实际平台/Web 保存成功」未执行（见下节平台限制）。

## AC-8 旧体系无残留功能与虚假反馈（rule）

- 命令：`dart run tool/check_layers.dart`；`flutter test --no-pub test/data/database_test.dart test/features/settings test/features/settlement`
- 证据：`lib/domain` 11 个 cozy 文件、3 个死枚举、ARB 390 个旧体系 key 已删除；`app_database.dart` 仅保留 v11 的 8 条 DROP 语句；v10→v11 断言死表不存在、活表可读写；结算页「打开旅记看看这趟旅程」；`clearAllData()` 清旅记三表 + 草稿 + 创作累计 + 领取。
- 说明：引导页（onboarding）文案仍提到「基地/纪念品」，属并行的 onboarding 改版范围（AC-8 的遍历范围不含引导页），未在本轮改动。
- 状态：通过（范围说明见上）。

## AC-9 视觉复刻与 FocusTrail 风格统一（rubric，阈值 ≥4）

- 证据：`journal-preview/` 9 张模板 + `journal-evidence/` Hub（空/单/多页）、创作台、六抽屉、护照、深色、窄屏、大字号。
- 自评 4/5；扣分项：route-guide 照片叠压地图下半属拼贴设计还是错位，需与参考站人工对照；Holo 动效只有静态截图。
- 状态：**待人工复核**（截图齐全，评分由 reviewer 判定）。

## AC-10 本地化、无障碍与运行质量达标（rule）

- 命令：`flutter gen-l10n`；`dart run tool/i18n.dart --path journal_`；`flutter test --no-pub test/features/journal/journal_accessibility_layout_test.dart`
- 证据：5 份 ARB 键集合一致（各 1029）；无新增裸中文；zh/en/ja/zh_Hant × 1.3 字号无 overflow、图标按钮有语义、48dp 触达；`hub-{en,ja,zh-hant}.png` 与 `hub-dark.png` 可见四语言与深色排版。
- 状态：通过。

## 既有红灯（非旅记，本轮未触碰、未扩大）

| 测试 | 原因 | 归属 |
| --- | --- | --- |
| `test/features/i18n_overflow_test.dart` zh/ja ×2.0 四 Tab | Home 右侧溢出 133px | 并行首页改版 |
| `test/features/focus_session/focus_flow_test.dart` 切后台宽限 | 找不到「刚刚离开页面 40 秒…」提示 | 并行专注改动 |
| `test/golden/locale_golden_test.dart` en/ja 探索页 | 基线图与并行 explore 改版不一致 | 并行 explore 改版 |
| `test/features/schedule`（7 项） | `ScheduleUndoController.push` 的 5s 定时器在 widget 树销毁后仍挂起 | 并行日程改动（已用「临时回退本轮改动→复跑仍失败」确认与我方无关） |

## 平台限制与未闭合项

1. **TR-9.2 / AC-7 平台保存**：需要在 Chrome 或真机执行 `flutter run -d chrome`（或 `-d <device>`）→ 旅记 → 导出当前页/整本 → 确认浏览器下载或相册出现 PNG。本机未执行，属于证据缺口而非实现缺口。
2. **TR-5.3 / AC-3 手感**：需要真机或 Chrome 上连续拖拽/画笔/翻页录屏。
3. **CJK 子集字形**：`assets/fonts/NotoSans{SC,TC,JP}-Subset.ttf` 未覆盖全部繁体/日文用字（如「獨」「徑」），真机由系统字体兜底，测试截图里由 `msyh.ttc` 补位。若要与真机完全一致，需要用 `tool/fonts/subset_fonts.py` 在具备 `build/i18n/fonts-src/` 源字体的机器上重新子集化。
