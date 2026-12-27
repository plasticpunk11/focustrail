# 契约：数据层 Provider 入口（providers）

> 基线：`1a341fa`（2026-12-25）；2026-12-27 增补漫游仓库（M2）、`roamSessionsProvider`（M3）与 `roamJournalRequestProvider`（M4）；2026-12-28 增补心愿 / 未来信 / 世界明信片存储与派生 provider（此刻的远方 P1）。源码真源：`focustrail_flutter/lib/data/providers.dart`、`providers_platform.dart`、`providers_io.dart`、`providers_web.dart`、`derived_providers.dart`、`content/route_search_index.dart`。
> 相关：[architecture.md](../architecture.md) §6、[ADR-0006](../decisions/0006-providers-platform-split.md)、[data-schema.md](data-schema.md)。

## 1. 入口与条件导出（当前实测）

```dart
// lib/data/providers.dart（B3 后）
export 'derived_providers.dart';
export 'providers_platform.dart';

// lib/data/providers_platform.dart
export 'providers_web.dart' if (dart.library.io) 'providers_io.dart';
```

- 移动/桌面（`dart:io`）→ `providers_io.dart`（drift + repositories + `IoFocusStore`）。
- Web → `providers_web.dart`（内存 store，**不持久化**，仅预览/对拍）。
- feature 只允许 import `lib/data/providers.dart`（`check_layers` 规则 9）；禁止直接 import `providers_io/web/derived` 或 drift/repository。
- B3 已拆出 `providers_platform.dart` 承载条件导出，`providers.dart` 只 re-export，`derived_providers.dart` 改 import `providers_platform.dart`（消除 `providers ↔ derived` 循环）。

## 2. 当前实测清单

> 口径：按 `final ...Provider =` 声明逐条清点（2026-12-25，基线 `1a341fa`；2026-12-27 增补漫游仓库与 `roamSessionsProvider`）。审计 v1.2 §18.1 记为 51（io 26 / web 21 / derived 4）；按源码清点为 **io 32 / web 25（含 1 个私有）/ derived 9**，另 `route_search_index.dart` 2 个经 `providers.dart` 导出。差异为审计计数口径遗漏，以本清单为准。

### 2.1 `providers_io.dart`（32）

| 类型 | 名称 |
|---|---|
| `Provider`（19） | `databaseProvider`、`catalogRepositoryProvider`、`roamRepositoryProvider`、`catalogLocaleProvider`、`appStateRepositoryProvider`、`settingsRepositoryProvider`、`unlockRepositoryProvider`、`trekRepositoryProvider`、`sessionRepositoryProvider`、`journalStoreProvider`、`focusTagRepositoryProvider`、`planOccurrenceStoreProvider`、`focusStoreProvider`、`selectableFocusTagsProvider`、`activeTrekProvider`、`todayMinutesProvider`、`aspirationStoreProvider`、`futureLetterStoreProvider`、`worldPostcardStoreProvider` |
| `StreamProvider`（12） | `appStateProvider`、`unlockedRouteIdsProvider`、`settingsProvider`、`journalPagesProvider`、`journalDraftProvider`、`journalCreativeStatsProvider`、`journalClaimedAchievementsProvider`、`planOccurrenceOverridesProvider`、`treksProvider`、`sessionsProvider`、`focusTagsProvider`、`planItemsProvider` |
| `FutureProvider`（4） | `catalogProvider`、`roamCatalogProvider`、`demoSeederProvider`、`onboardingSeedProvider` |

### 2.2 `providers_web.dart`（25：24 公开 + 1 私有）

| 类型 | 名称 |
|---|---|
| `Provider`（13） | `catalogRepositoryProvider`、`roamRepositoryProvider`、`catalogLocaleProvider`、`_webOccurrenceMemoryProvider`（私有）、`focusStoreProvider`、`journalStoreProvider`、`selectableFocusTagsProvider`、`planOccurrenceStoreProvider`、`activeTrekProvider`、`todayMinutesProvider`、`aspirationStoreProvider`、`futureLetterStoreProvider`、`worldPostcardStoreProvider` |
| `StreamProvider`（12） | `appStateProvider`、`settingsProvider`、`treksProvider`、`unlockedRouteIdsProvider`、`sessionsProvider`、`journalPagesProvider`、`journalDraftProvider`、`journalCreativeStatsProvider`、`journalClaimedAchievementsProvider`、`focusTagsProvider`、`planItemsProvider`、`planOccurrenceOverridesProvider` |
| `FutureProvider`（3） | `catalogProvider`、`roamCatalogProvider`、`onboardingSeedProvider` |

另 `providers_web.dart` 额外导出 `store/web_memory_state.dart` 的 `webMemoryAppStateProvider`、`webMemorySettingsProvider`（仅 Web 预览）。

### 2.3 `derived_providers.dart`（9）

`completedTreksProvider`、`totalFocusSecondsProvider`、`totalWalkedMetersProvider`、`isProProvider`、`isRouteUnlockedProvider`（`ProviderFamily<bool, Route>`）、`roamPlacesProvider`（`FutureProvider<List<RoamPlace>>`）、`roamPlaceByIdProvider`（`ProviderFamily<RoamPlace?, String>`）、`roamGraphProvider`（`ProviderFamily<RoamGraph?, String>`）、`roamSessionsProvider`（`StreamProvider<List<RoamSession>>`，经 `focusStoreProvider.watchRoamSessions()`；IO 落 drift `roam_sessions`，Web 内存态）、`aspirationsProvider` / `futureLettersProvider` / `worldPostcardsProvider`（`StreamProvider`，分别经 `aspirationStoreProvider` / `futureLetterStoreProvider` / `worldPostcardStoreProvider`；IO 落 drift v14 三表，Web 走 `WebMemory*Store` 内存态）。

### 2.4 经 `providers.dart` 导出的搜索索引（2）

`searchIndexBundleProvider`、`routeSearchIndexProvider`（定义在 `content/route_search_index.dart`，io/web 均导出）。

### 2.5 经 `providers.dart` 导出的跨 feature 请求（1）

`roamJournalRequestProvider`（`StateProvider<RoamSession?>`，定义在 `data/roam_journal_request.dart`）：结算页写入一次漫游会话，旅记页监听后打开漫游手账创作台并清空；避免 `features/settlement` 直接 import `features/journal`。

### 2.6 平台差异（必须保持语义一致）

| Provider | IO | Web |
|---|---|---|
| `focusStoreProvider` | `IoFocusStore`（drift） | `WebFocusStore`（内存） |
| `journalStoreProvider` | `JournalRepository`（drift） | `WebMemoryJournalStore` |
| `planOccurrenceStoreProvider` | `PlanOccurrenceOverrideRepository` | `WebPlanOccurrenceStore` |
| `appStateProvider` / `settingsProvider` | drift stream | `Stream.value`（内存 notifier） |
| `unlockedRouteIdsProvider` | store 查询 | 免费路线 + 内存购买合并 |
| `onboardingSeedProvider` | `DemoSeeder.seedIfEmpty` | 延迟 350ms 标记完成（不落库） |
| `roamRepositoryProvider` / `roamCatalogProvider` | `RoamRepository`（rootBundle 资产 + 内存缓存，`validateOrThrow` fail-fast） | 同一只读资产仓库 + 内存缓存（不持久化） |
| `aspirationStoreProvider` / `futureLetterStoreProvider` / `worldPostcardStoreProvider` | `AspirationRepository` / `FutureLetterRepository` / `WorldPostcardRepository`（drift v14） | `WebMemoryAspirationStore` / `WebMemoryFutureLetterStore` / `WebMemoryWorldPostcardStore`（内存态，不持久化） |
| `demoSeederProvider` / `databaseProvider` / 各 repository | 仅 IO | 不存在 |

## 3. 变更规则

1. 新增平台无关派生值 → 加在 `derived_providers.dart`；平台相关 → 同时补 `providers_io.dart` 与 `providers_web.dart`（或明确仅 IO 并在本文件登记）。
2. 新增/改名 provider 必须同步更新本文件、`docs/architecture.md` §6 与相关测试；feature 不得新增对 `providers_io/web/derived` 的直接 import。
3. 保持 io/web 同名同类型；行为差异必须有 parity 测试或明确文档说明。
4. 不把持久化逻辑写进 provider 工厂；写路径走 `FocusStore` / repository。
5. 不手工编辑生成物（`*.g.dart`）。

## 4. 验证方式

```bash
cd focustrail_flutter
dart run tool/check_layers.dart
flutter analyze
flutter test test/data test/app test/features
flutter test --exclude-tags golden
grep -rn "data/providers_io\|data/providers_web\|data/derived_providers\|data/providers_platform" lib/features
```

- 最后一条应无输出（feature 只能 import `data/providers.dart`）。
- 平台一致性：`flutter test test/data/focus_store_parity_test.dart`。
