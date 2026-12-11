import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/l10n/app_locale.dart';
import '../core/utils/date_key.dart';
import '../domain/models/achievement.dart';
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
import '../domain/models/landmark.dart';
import '../domain/models/narrative.dart';
import '../domain/models/plan_item.dart';
import '../domain/models/plan_occurrence_override.dart';
import '../domain/models/route.dart';
import '../domain/models/trek.dart';
import '../domain/models/trip_photo.dart';
import '../domain/models/user_settings.dart';
import '../domain/services/cozy_room_store.dart';
import '../domain/services/focus_store.dart';
import '../domain/services/journal_composer.dart';
import '../domain/services/plan_occurrence_store.dart';
import '../domain/services/trek_progress_engine.dart';
import 'repositories/catalog_repository.dart';
import 'store/web_focus_store.dart';
import 'store/web_memory_cozy_room_store.dart';
import 'store/web_memory_state.dart';
import 'store/web_plan_occurrence_store.dart';

export 'content/route_search_index.dart'
    show RouteSearchIndex, routeSearchIndexProvider, searchIndexBundleProvider;
export 'store/web_memory_state.dart'
    show webMemoryAppStateProvider, webMemorySettingsProvider;

final Provider<CozyRoomStore> cozyRoomStoreProvider = Provider<CozyRoomStore>(
  (ref) => WebMemoryCozyRoomStore(clock: ref.watch(clockProvider)),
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

/// Web 预览：内存态 Provider（不持久化，刷新即重置）。
///
/// 对照 IO 的 `providers_io.dart`，业务代码只 import `app/providers.dart`。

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

final FutureProvider<TrailCatalog> catalogProvider =
    FutureProvider<TrailCatalog>((ref) {
      final ui.Locale locale =
          ref.watch(catalogLocaleProvider) ?? const ui.Locale('zh');
      return ref.watch(catalogRepositoryProvider).load(locale: locale);
    });

final StreamProvider<AppStateData> appStateProvider =
    StreamProvider<AppStateData>(
      (ref) => Stream<AppStateData>.value(ref.watch(webMemoryAppStateProvider)),
    );

final StreamProvider<UserSettings> settingsProvider =
    StreamProvider<UserSettings>(
      (ref) => Stream<UserSettings>.value(ref.watch(webMemorySettingsProvider)),
    );

/// 目录未就绪时退化为空目录；就绪后 Provider 重建并接入真实目录。
TrailCatalog _catalogOrEmpty(AsyncValue<TrailCatalog> value) {
  final TrailCatalog? loaded = value.valueOrNull;
  if (loaded != null) return loaded;
  return TrailCatalog(
    routes: const <Route>[],
    encounters: const <TrailEncounter>[],
    focusTags: const <FocusTag>[],
    narratives: const <String, List<NarrativeSegment>>{},
    landmarks: const <TrailLandmark>[],
    regionPresets: const <MapRegionPreset>[],
    routeShortPlaceLabels: const <String, String>{},
    achievements: const <AchievementDef>[],
  );
}

final Provider<WebPlanOccurrenceStore> _webOccurrenceMemoryProvider =
    Provider<WebPlanOccurrenceStore>((ref) => WebPlanOccurrenceStore());

final Provider<FocusStore> focusStoreProvider = Provider<FocusStore>((ref) {
  return WebFocusStore(
    catalog: _catalogOrEmpty(ref.watch(catalogProvider)),
    appState: ref.read(webMemoryAppStateProvider.notifier),
    settings: ref.read(webMemorySettingsProvider.notifier),
    overrides: ref.watch(_webOccurrenceMemoryProvider),
    onClearAllData: () => ref.read(_webOccurrenceMemoryProvider).deleteAll(),
  );
});

final StreamProvider<List<Trek>> treksProvider = StreamProvider<List<Trek>>(
  (ref) => ref.watch(focusStoreProvider).watchTreks(),
);

/// 已解锁路线 id（Web 预览：免费路线 + 内存态购买的付费路线）。
final StreamProvider<Set<String>> unlockedRouteIdsProvider =
    StreamProvider<Set<String>>((ref) {
      final TrailCatalog catalog = _catalogOrEmpty(ref.watch(catalogProvider));
      final Set<String> freeIds = <String>{
        for (final Route route in catalog.routes)
          if (route.priceType == RoutePriceType.free) route.id,
      };
      return ref
          .watch(focusStoreProvider)
          .watchUnlockedRouteIds()
          .map(
            (Set<String> purchased) =>
                Set<String>.unmodifiable(<String>{...freeIds, ...purchased}),
          );
    });

final StreamProvider<List<FocusSession>> sessionsProvider =
    StreamProvider<List<FocusSession>>(
      (ref) => ref.watch(focusStoreProvider).watchSessions(),
    );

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

/// 日程条目列表（经 FocusStore：Web 内存态）。
final StreamProvider<List<PlanItem>> planItemsProvider =
    StreamProvider<List<PlanItem>>(
      (ref) => ref.watch(focusStoreProvider).watchPlanItems(),
    );

final Provider<PlanOccurrenceStore> planOccurrenceStoreProvider =
    Provider<PlanOccurrenceStore>(
      (ref) => ref.watch(_webOccurrenceMemoryProvider),
    );

final StreamProvider<List<PlanOccurrenceOverride>>
planOccurrenceOverridesProvider = StreamProvider<List<PlanOccurrenceOverride>>(
  (ref) => ref.watch(planOccurrenceStoreProvider).watchAll(),
);

/// Web 预览：内存态（不持久化，刷新即重置）。
/// 读取层三级渲染（D5/P4-3）：renderRef 存在且 contentVersion 一致时，
/// 按当前目录语言重建标题/正文/位置标签；其余保持存储快照。
final StreamProvider<List<JournalEntry>> journalEntriesProvider =
    StreamProvider<List<JournalEntry>>((ref) async* {
      final TrailCatalog catalog = await ref.watch(catalogProvider.future);
      final JournalComposer composer = JournalComposer(catalog: catalog);
      await for (final List<JournalEntry> entries
          in ref.watch(focusStoreProvider).watchJournals()) {
        yield entries
            .map(composer.localizeEntry)
            .toList(growable: false);
      }
    });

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

final StreamProvider<List<UnlockedEncounter>> unlockedEncountersProvider =
    StreamProvider<List<UnlockedEncounter>>(
      (ref) => ref.watch(focusStoreProvider).watchUnlockedEncounters(),
    );

final StreamProvider<Set<String>> souvenirIdsProvider =
    StreamProvider<Set<String>>(
      (ref) => ref.watch(focusStoreProvider).watchSouvenirIds(),
    );

final Provider<Trek?> activeTrekProvider = Provider<Trek?>((ref) {
  final List<Trek> treks =
      ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
  for (final Trek trek in treks) {
    if (trek.status == TrekStatus.active) return trek;
  }
  return null;
});

final Provider<int> todayMinutesProvider = Provider<int>((ref) {
  final List<FocusSession> sessions =
      ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
  final Map<String, int> daily = const TrekProgressEngine().deriveDailyMinutes(
    sessions,
  );
  return daily[todayKey(now: ref.watch(clockProvider)())] ?? 0;
});

/// Web 预览不写数据库：仅延迟后把引导标记为已完成，便于走查 4 Tab。
final FutureProvider<void> onboardingSeedProvider = FutureProvider<void>((
  ref,
) async {
  await Future<void>.delayed(const Duration(milliseconds: 350));
  ref.read(webMemoryAppStateProvider.notifier).markOnboardingComplete();
});
