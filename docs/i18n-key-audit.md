# i18n Key 盘点（S4）

> 日期：2026-12-15  
> 范围：4 份真实语言 ARB（`app_zh` / `app_en` / `app_ja` / `app_zh_Hant`），不含伪语言 `app_zh_XA`。  
> 性质：只读盘点报告；本轮不修改任何 ARB key。

## 结论

- 4 份 ARB 各 **1069** 个消息 key，key 集合完全一致；JSON 的 1,286 个条目还包含 `@@locale` / `@key` 元数据。
- 全部 4 种语言文案完全相同的重复组：**26 组 / 31 个冗余 key**。若全合并，key 数 `1069 → 1038`（**−2.9%**）。
- 其中 **A 类高置信候选 14 组 / 16 个冗余 key**，**B 类需语境确认 12 组 / 15 个冗余 key**。
- 单语言内精确重复更多，但其他语言译文已分化，不能直接作为合并依据；本报告只用「4 语言同时相同」作为低歧义池。

## 单语言精确重复统计

| 语言 | 重复组 | 冗余 key |
|---|---:|---:|
| `zh` | 43 | 53 |
| `en` | 43 | 57 |
| `ja` | 51 | 62 |
| `zh_Hant` | 40 | 51 |

## A 类：高置信合并候选（4 语言完全一致）

| 成员数 | key | 当前 zh 文案 | 可省 key |
|---:|---|---|---:|
| 2 | `scheduleDurationMinutesShort` / `settingsDailyGoalValue` | `{minutes} 分` | 1 |
| 3 | `focusSessionDurationMinutes` / `partyCreateMinutesValue` / `scheduleDurationMinutes` | `{minutes} 分钟` | 2 |
| 2 | `partySettleTeamWalked` / `posterPartyFooter` | `今天，你们一起走了 {distance}` | 1 |
| 2 | `commonSave` / `journalSave` | `保存` | 1 |
| 2 | `archiveRangeWeek` / `scheduleModeWeek` | `周` | 1 |
| 3 | `commonDone` / `journalOk` / `scheduleFilterDone` | `完成` | 2 |
| 2 | `settingsRestoreTitle` / `storeRestorePurchases` | `恢复购买` | 1 |
| 2 | `journalUndo` / `scheduleUndoAction` | `撤销` | 1 |
| 2 | `exploreLoadingRoutes` / `journalLoadingRoutes` | `正在加载路线…` | 1 |
| 2 | `commonAdd` / `scheduleTagManagerAddButton` | `添加` | 1 |
| 2 | `journalFrame` / `journalToolFrame` | `相框` | 1 |
| 2 | `partySettleHeroLabel` / `posterPartyLabel` | `结伴合影 · PARTY TREK` | 1 |
| 2 | `journalFramePostcard` / `journalTplPostcard` | `航空明信片` | 1 |
| 2 | `focusSessionTeammateFallback` / `partySettleTeammateFallback` | `队友` | 1 |

## B 类：需语境确认后再合并（4 语言完全一致）

| 成员数 | key | 当前 zh 文案 | 可省 key |
|---:|---|---|---:|
| 3 | `archiveDateMedium` / `archiveMonthShort` / `scheduleDateMonthDay` | `{date}` | 2 |
| 4 | `focusDefaultTagName` / `scheduleEditorQuickFocus` / `scheduleNowFocus` / `settingsSectionFocus` | `专注` | 3 |
| 2 | `scheduleFilterScheduledPrefix` / `scheduleNowLegendPlanned` | `已排␠` | 1 |
| 2 | `scheduleApplyAll` / `scheduleScopeAll` | `整个系列` | 1 |
| 2 | `archiveRangeDay` / `scheduleModeDay` | `日` | 1 |
| 2 | `exploreBestSeason` / `journalGenBestSeason` | `最佳季节：{season}` | 1 |
| 2 | `homeJourneyCountUnit` / `homeRouteCountUnit` | `条` | 1 |
| 2 | `journalTextTitle` / `scheduleEditorTitleLabel` | `标题` | 1 |
| 2 | `onboardingBeginStamp` / `onboardingCoverVolume` | `第一卷` | 1 |
| 2 | `exploreMilestoneFinish` / `onboardingPrivacyEnd` | `终点` | 1 |
| 2 | `exploreMilestoneStart` / `onboardingPrivacyStart` | `起点` | 1 |
| 2 | `journalPaperSageMatte` / `journalTapeSageKraft` | `鼠尾草` | 1 |

## 合并约束（后续执行时）

- 保留语义最通用、已有 `common*` 优先；其余按 feature-neutral 命名统一。
- 合并前核对 `@key` 的 placeholder 类型/示例是否兼容；合并后更新所有 Dart 调用点，不保留同义旧 key 双写。
- 修改任一真实 ARB 后必须同提交执行 `dart run tool/i18n.dart pseudo` 与 `flutter gen-l10n`，并跑全量门禁与 golden。
- `app_zh_XA.arb` 是生成物，不参与人工去重；它的新鲜度由 CI 校验。
