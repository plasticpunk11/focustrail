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
import '../domain/models/landmark.dart';
import '../domain/models/narrative.dart';
import '../domain/models/plan_item.dart';
import '../domain/models/plan_occurrence_override.dart';
import '../domain/models/roam_catalog.dart';
import '../domain/models/route.dart';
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
import 'repositories/catalog_repository.dart';
import 'repositories/roam_repository.dart';
import 'store/web_focus_store.dart';
import 'store/web_memory_journal_store.dart';
import 'store/web_memory_state.dart';
import 'store/web_memory_world_now_stores.dart';
import 'store/web_plan_occurrence_store.dart';

export 'content/route_search_index.dart'
    show RouteSearchIndex, routeSearchIndexProvider, searchIndexBundleProvider;
export 'store/web_memory_state.dart'
    show webMemoryAppStateProvider, webMemorySettingsProvider;

/// Web 预览：内存态 Provider（不持久化，刷新即重置）。
///
/// 对照 IO 的 `providers_io.dart`，业务代码只 import `app/providers.dart`。

final Provider<CatalogRepository> catalogRepositoryProvider =
    Provider<CatalogRepository>((ref) => CatalogRepository());

/// 漫游资产仓库（Web 预览：只读资产 + 内存缓存，不持久化）。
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
    focusTags: const <FocusTag>[],
    narratives: const <String, List<NarrativeSegment>>{},
    landmarks: const <TrailLandmark>[],
    regionPresets: const <MapRegionPreset>[],
    routeShortPlaceLabels: const <String, String>{},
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

final Provider<AspirationStore> aspirationStoreProvider =
    Provider<AspirationStore>((ref) => WebMemoryAspirationStore());

final Provider<FutureLetterStore> futureLetterStoreProvider =
    Provider<FutureLetterStore>((ref) => WebMemoryFutureLetterStore());

final Provider<WorldPostcardStore> worldPostcardStoreProvider =
    Provider<WorldPostcardStore>((ref) => WebMemoryWorldPostcardStore());

final Provider<JournalStore> journalStoreProvider = Provider<JournalStore>(
  (ref) => WebMemoryJournalStore(),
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
