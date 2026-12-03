import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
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
import '../domain/models/plan_block.dart';
import '../domain/models/route.dart';
import '../domain/models/trek.dart';
import '../domain/models/trip_photo.dart';
import '../domain/models/user_settings.dart';
import '../domain/services/cozy_room_store.dart';
import '../domain/services/focus_store.dart';
import '../domain/services/trek_progress_engine.dart';
import 'repositories/catalog_repository.dart';
import 'store/web_focus_store.dart';
import 'store/web_memory_cozy_room_store.dart';
import 'store/web_memory_state.dart';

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

final FutureProvider<TrailCatalog> catalogProvider =
    FutureProvider<TrailCatalog>(
      (ref) => ref.watch(catalogRepositoryProvider).load(),
    );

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

final Provider<FocusStore> focusStoreProvider = Provider<FocusStore>((ref) {
  return WebFocusStore(
    catalog: _catalogOrEmpty(ref.watch(catalogProvider)),
    appState: ref.read(webMemoryAppStateProvider.notifier),
    settings: ref.read(webMemorySettingsProvider.notifier),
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

/// 课表条目列表（经 FocusStore：Web 内存态）。
final StreamProvider<List<PlanBlock>> planBlocksProvider =
    StreamProvider<List<PlanBlock>>(
      (ref) => ref.watch(focusStoreProvider).watchPlanBlocks(),
    );

/// Web 预览：内存态（不持久化，刷新即重置）。
final StreamProvider<List<JournalEntry>> journalEntriesProvider =
    StreamProvider<List<JournalEntry>>(
      (ref) => ref.watch(focusStoreProvider).watchJournals(),
    );

final StreamProvider<List<TripPhoto>> tripPhotosProvider =
    StreamProvider<List<TripPhoto>>(
      (ref) => ref.watch(focusStoreProvider).watchPhotos(),
    );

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
