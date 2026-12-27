import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/l10n/app_locale.dart';
import '../core/l10n/app_locale_pref.dart';
import '../domain/models/app_state_data.dart';
import '../domain/models/catalog.dart';
import '../domain/models/enums.dart';
import '../domain/models/focus_session.dart';
import '../domain/models/focus_tag.dart';
import '../domain/models/journal_models.dart';
import '../domain/models/plan_item.dart';
import '../domain/models/plan_occurrence_override.dart';
import '../domain/models/roam_catalog.dart';
import '../domain/models/trek.dart';
import '../domain/models/user_settings.dart';
import '../domain/services/aspiration_store.dart';
import '../domain/services/focus_store.dart';
import '../domain/services/future_letter_store.dart';
import '../domain/services/journal_store.dart';
import '../domain/services/plan_occurrence_store.dart';
import '../domain/services/trek_progress_engine.dart';
import '../domain/services/world_postcard_store.dart';
import '../domain/support/date_key.dart';
import 'database/app_database.dart';
import 'repositories/app_state_repository.dart';
import 'repositories/aspiration_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/focus_tag_repository.dart';
import 'repositories/future_letter_repository.dart';
import 'repositories/journal_repository.dart';
import 'repositories/plan_occurrence_override_repository.dart';
import 'repositories/roam_repository.dart';
import 'repositories/session_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/trek_repository.dart';
import 'repositories/unlock_repository.dart';
import 'repositories/world_postcard_repository.dart';
import 'seed/demo_seeder.dart';
import 'store/io_focus_store.dart';

export 'content/route_search_index.dart'
    show RouteSearchIndex, routeSearchIndexProvider, searchIndexBundleProvider;

/// 应用级依赖组装层（迁移计划 §4.3）：IO 平台实现。
///
/// 测试通过 `databaseProvider.overrideWithValue(AppDatabase.memory())` 替换数据库。

/// 生产环境数据库（懒连接；首次查询时才真正打开文件）。
final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>((ref) {
  final AppDatabase database = AppDatabase(AppDatabase.openConnection());
  ref.onDispose(database.close);
  return database;
});

final Provider<CatalogRepository> catalogRepositoryProvider =
    Provider<CatalogRepository>((ref) => CatalogRepository());

/// 漫游资产仓库（`assets/data/roam/places.json` + 紧凑图）。
final Provider<RoamRepository> roamRepositoryProvider =
    Provider<RoamRepository>((ref) => RoamRepository());

/// 启动加载一次的只读漫游目录（地点 + 紧凑图，fail-fast 校验）。
final FutureProvider<RoamCatalog> roamCatalogProvider =
    FutureProvider<RoamCatalog>(
      (ref) => ref.watch(roamRepositoryProvider).load(),
    );

/// 内容目录语言：手选优先；「跟随系统」按系统首选语言解析（与 UI 同一套规则）。
final Provider<ui.Locale?> catalogLocaleProvider = Provider<ui.Locale?>((ref) {
  final AppLocalePref pref = ref.watch(
    settingsProvider.select(
      (AsyncValue<UserSettings> value) =>
          value.valueOrNull?.locale ?? AppLocalePref.system,
    ),
  );
  final ui.Locale? override = appLocaleOverride(pref);
  if (override != null) return override;
  // 用 binding 的 platformDispatcher：它才是 WidgetsApp 解析 locale 时读的那份，
  // 保证「界面语言」与「内容/通知语言」始终一致（测试里会被固定为 zh_CN）。
  final List<ui.Locale> system =
      fw.WidgetsBinding.instance.platformDispatcher.locales;
  return resolveAppLocale(
    system.isEmpty ? null : system.first,
    kSupportedAppLocales,
  );
});

/// 启动加载一次的只读目录（routes / focus_tags / narratives / landmarks）。
///
/// 语言变化时重建（D10）：内容在切换语言后跟随刷新。
final FutureProvider<TrailCatalog> catalogProvider =
    FutureProvider<TrailCatalog>((ref) {
      final ui.Locale locale =
          ref.watch(catalogLocaleProvider) ?? const ui.Locale('zh');
      return ref.watch(catalogRepositoryProvider).load(locale: locale);
    });

final Provider<AppStateRepository> appStateRepositoryProvider =
    Provider<AppStateRepository>(
      (ref) => AppStateRepository(ref.watch(databaseProvider)),
    );

/// 单行应用状态流（引导、Pro、streak、偏好、专注快照）。
final StreamProvider<AppStateData> appStateProvider =
    StreamProvider<AppStateData>(
      (ref) => ref.watch(appStateRepositoryProvider).watch(),
    );

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>(
      (ref) => SettingsRepository(ref.watch(databaseProvider)),
    );

/// 解锁状态仓库（已解锁付费路线）。
final Provider<UnlockRepository> unlockRepositoryProvider =
    Provider<UnlockRepository>(
      (ref) => UnlockRepository(ref.watch(databaseProvider)),
    );

/// 已解锁路线 id（免费路线之外的 IAP/Pro 路线）。
final StreamProvider<Set<String>> unlockedRouteIdsProvider =
    StreamProvider<Set<String>>(
      (ref) => ref.watch(focusStoreProvider).watchUnlockedRouteIds(),
    );

final StreamProvider<UserSettings> settingsProvider =
    StreamProvider<UserSettings>(
      (ref) => ref.watch(settingsRepositoryProvider).watch(),
    );

final Provider<TrekRepository> trekRepositoryProvider =
    Provider<TrekRepository>(
      (ref) => TrekRepository(ref.watch(databaseProvider)),
    );

final Provider<SessionRepository> sessionRepositoryProvider =
    Provider<SessionRepository>(
      (ref) => SessionRepository(ref.watch(databaseProvider)),
    );

final Provider<AspirationStore> aspirationStoreProvider =
    Provider<AspirationStore>(
      (ref) => AspirationRepository(ref.watch(databaseProvider)),
    );

final Provider<FutureLetterStore> futureLetterStoreProvider =
    Provider<FutureLetterStore>(
      (ref) => FutureLetterRepository(ref.watch(databaseProvider)),
    );

final Provider<WorldPostcardStore> worldPostcardStoreProvider =
    Provider<WorldPostcardStore>(
      (ref) => WorldPostcardRepository(ref.watch(databaseProvider)),
    );

final Provider<JournalStore> journalStoreProvider = Provider<JournalStore>(
  (ref) => JournalRepository(ref.watch(databaseProvider)),
);

final StreamProvider<JournalPageBatch> journalPagesProvider =
    StreamProvider<JournalPageBatch>(
      (ref) => ref.watch(journalStoreProvider).watchPages(),
    );

final StreamProvider<JournalDraft?> journalDraftProvider =
    StreamProvider<JournalDraft?>(
      (ref) => ref.watch(journalStoreProvider).watchDraft(),
    );

final StreamProvider<JournalCreativeStats> journalCreativeStatsProvider =
    StreamProvider<JournalCreativeStats>(
      (ref) => ref.watch(journalStoreProvider).watchCreativeStats(),
    );

final StreamProvider<Map<String, DateTime>> journalClaimedAchievementsProvider =
    StreamProvider<Map<String, DateTime>>(
      (ref) => ref.watch(journalStoreProvider).watchClaimedAchievements(),
    );

final Provider<FocusTagRepository> focusTagRepositoryProvider =
    Provider<FocusTagRepository>(
      (ref) => FocusTagRepository(ref.watch(databaseProvider)),
    );

final Provider<PlanOccurrenceStore> planOccurrenceStoreProvider =
    Provider<PlanOccurrenceStore>(
      (ref) => PlanOccurrenceOverrideRepository(ref.watch(databaseProvider)),
    );

final StreamProvider<List<PlanOccurrenceOverride>>
planOccurrenceOverridesProvider = StreamProvider<List<PlanOccurrenceOverride>>(
  (ref) => ref.watch(planOccurrenceStoreProvider).watchAll(),
);

/// Phase 3 专注闭环门面（IoFocusStore）。
final Provider<FocusStore> focusStoreProvider = Provider<FocusStore>((ref) {
  final Future<TrailCatalog> catalog = ref.watch(catalogProvider.future);
  return IoFocusStore(db: ref.watch(databaseProvider), catalog: () => catalog);
});

final StreamProvider<List<Trek>> treksProvider = StreamProvider<List<Trek>>(
  (ref) => ref.watch(focusStoreProvider).watchTreks(),
);

final StreamProvider<List<FocusSession>> sessionsProvider =
    StreamProvider<List<FocusSession>>(
      (ref) => ref.watch(focusStoreProvider).watchSessions(),
    );

/// 全部专注标签（含归档），供历史会话解析名称与颜色。
final StreamProvider<List<FocusTag>> focusTagsProvider =
    StreamProvider<List<FocusTag>>(
      (ref) => ref.watch(focusStoreProvider).watchFocusTags(),
    );

/// 未归档标签：编辑器、筛选器、出发配置使用。
final Provider<List<FocusTag>> selectableFocusTagsProvider =
    Provider<List<FocusTag>>((ref) {
      final List<FocusTag> all =
          ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
      return all
          .where((FocusTag tag) => !tag.isArchived)
          .toList(growable: false);
    });

/// 日程条目列表（经 FocusStore：IO 落 drift）。
final StreamProvider<List<PlanItem>> planItemsProvider =
    StreamProvider<List<PlanItem>>(
      (ref) => ref.watch(focusStoreProvider).watchPlanItems(),
    );

/// 当前 active trek（无则 null）。
final Provider<Trek?> activeTrekProvider = Provider<Trek?>((ref) {
  final List<Trek> treks =
      ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
  for (final Trek trek in treks) {
    if (trek.status == TrekStatus.active) return trek;
  }
  return null;
});

/// 今日累计专注分钟（由 sessions 派生，跨午夜归结束日）。
final Provider<int> todayMinutesProvider = Provider<int>((ref) {
  final List<FocusSession> sessions =
      ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
  final Map<String, int> daily = const TrekProgressEngine().deriveDailyMinutes(
    sessions,
  );
  return daily[todayKey(now: ref.watch(clockProvider)())] ?? 0;
});

/// Demo seed 需要已通过校验的目录；首次读取时加载。
final FutureProvider<DemoSeeder> demoSeederProvider =
    FutureProvider<DemoSeeder>((ref) async {
      final TrailCatalog catalog = await ref.watch(catalogProvider.future);
      return DemoSeeder(db: ref.watch(databaseProvider), catalog: catalog);
    });

/// 首次引导完成后的落库动作（仅 IO 平台）。
///
/// 只铺底不重置：重播引导后杀进程再进来，真实数据必须还在。
final FutureProvider<void> onboardingSeedProvider = FutureProvider<void>((
  ref,
) async {
  final DemoSeeder seeder = await ref.watch(demoSeederProvider.future);
  await seeder.seedIfEmpty(now: DateTime.now(), hasSeenOnboarding: true);
});
