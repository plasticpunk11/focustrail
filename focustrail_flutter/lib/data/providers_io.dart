import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/l10n/app_locale.dart';
import '../core/utils/date_key.dart';
import '../domain/models/app_state_data.dart';
import '../domain/models/catalog.dart';
import '../domain/models/cozy_diary_entry.dart';
import '../domain/models/cozy_furniture.dart';
import '../domain/models/cozy_profile.dart';
import '../domain/models/encounter.dart';
import '../domain/models/enums.dart';
import '../domain/models/focus_session.dart';
import '../domain/models/focus_tag.dart';
import '../domain/models/journal_entry.dart';
import '../domain/models/plan_item.dart';
import '../domain/models/plan_occurrence_override.dart';
import '../domain/models/trek.dart';
import '../domain/models/trip_photo.dart';
import '../domain/models/user_settings.dart';
import '../domain/services/cozy_room_store.dart';
import '../domain/services/focus_store.dart';
import '../domain/services/journal_composer.dart';
import '../domain/services/plan_occurrence_store.dart';
import '../domain/services/trek_progress_engine.dart';
import 'database/app_database.dart';
import 'repositories/app_state_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/encounter_repository.dart';
import 'repositories/focus_tag_repository.dart';
import 'repositories/journal_repository.dart';
import 'repositories/photo_repository.dart';
import 'repositories/plan_occurrence_override_repository.dart';
import 'repositories/session_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/trek_repository.dart';
import 'repositories/unlock_repository.dart';
import 'seed/demo_seeder.dart';
import 'store/drift_cozy_room_store.dart';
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

/// 启动加载一次的只读目录（routes / encounters / narratives / landmarks / achievements）。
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

final Provider<CozyRoomStore> cozyRoomStoreProvider = Provider<CozyRoomStore>(
  (ref) => DriftCozyRoomStore(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);
final StreamProvider<CozyProfile> cozyProfileProvider =
    StreamProvider<CozyProfile>(
      (ref) => ref.watch(cozyRoomStoreProvider).watchProfile(),
    );
final StreamProvider<List<CozyFurnitureItem>> cozyFurnitureProvider =
    StreamProvider<List<CozyFurnitureItem>>(
      (ref) => ref.watch(cozyRoomStoreProvider).watchFurniture(),
    );
final StreamProvider<Set<String>> cozyUnlockedCollectibleIdsProvider =
    StreamProvider<Set<String>>(
      (ref) => ref.watch(cozyRoomStoreProvider).watchUnlockedCollectibleIds(),
    );
final StreamProvider<List<CozyDiaryEntry>> cozyDiaryEntriesProvider =
    StreamProvider<List<CozyDiaryEntry>>(
      (ref) => ref.watch(cozyRoomStoreProvider).watchDiaryEntries(),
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

/// 解锁状态仓库（已解锁路线 + 已获得纪念品）。
final Provider<UnlockRepository> unlockRepositoryProvider =
    Provider<UnlockRepository>(
      (ref) => UnlockRepository(ref.watch(databaseProvider)),
    );

/// 已解锁路线 id（免费路线之外的 IAP/Pro 路线）。
final StreamProvider<Set<String>> unlockedRouteIdsProvider =
    StreamProvider<Set<String>>(
      (ref) => ref.watch(focusStoreProvider).watchUnlockedRouteIds(),
    );

/// 已获得纪念品 id（基地陈列柜与图鉴使用）。
final StreamProvider<Set<String>> souvenirIdsProvider =
    StreamProvider<Set<String>>(
      (ref) => ref.watch(focusStoreProvider).watchSouvenirIds(),
    );

final Provider<JournalRepository> journalRepositoryProvider =
    Provider<JournalRepository>(
      (ref) => JournalRepository(ref.watch(databaseProvider)),
    );

/// 日记列表（基地日记本、徽标与档案统计共用）。
/// 读取层三级渲染（D5/P4-3）：renderRef 存在且 contentVersion 一致时，
/// 按当前目录语言重建标题/正文/位置标签；其余保持存储快照。
final StreamProvider<List<JournalEntry>> journalEntriesProvider =
    StreamProvider<List<JournalEntry>>((ref) async* {
      final TrailCatalog catalog = await ref.watch(catalogProvider.future);
      final JournalComposer composer = JournalComposer(catalog: catalog);
      await for (final List<JournalEntry> entries
          in ref.watch(focusStoreProvider).watchJournals()) {
        yield entries.map(composer.localizeEntry).toList(growable: false);
      }
    });

final Provider<PhotoRepository> photoRepositoryProvider =
    Provider<PhotoRepository>(
      (ref) => PhotoRepository(ref.watch(databaseProvider)),
    );

/// 足迹照片列表。
/// 照片说明同样按 renderRef 重建（P4-3）。
final StreamProvider<List<TripPhoto>> tripPhotosProvider =
    StreamProvider<List<TripPhoto>>((ref) async* {
      final TrailCatalog catalog = await ref.watch(catalogProvider.future);
      final JournalComposer composer = JournalComposer(catalog: catalog);
      await for (final List<TripPhoto> photos
          in ref.watch(focusStoreProvider).watchPhotos()) {
        yield photos.map(composer.localizePhoto).toList(growable: false);
      }
    });

final Provider<EncounterRepository> encounterRepositoryProvider =
    Provider<EncounterRepository>(
      (ref) => EncounterRepository(ref.watch(databaseProvider)),
    );

/// 已解锁奇遇记录（基地摆件与徽标使用）。
final StreamProvider<List<UnlockedEncounter>> unlockedEncountersProvider =
    StreamProvider<List<UnlockedEncounter>>(
      (ref) => ref.watch(focusStoreProvider).watchUnlockedEncounters(),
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
