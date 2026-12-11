import 'dart:async';

import '../../../core/utils/date_key.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/plan_item.dart';
import '../../../domain/models/plan_occurrence_override.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/trip_photo.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/focus_tag_naming.dart';
import '../../../domain/services/narrative_engine.dart';
import '../../../domain/services/occurrence_key.dart';
import '../../../domain/services/plan_occurrence_store.dart';
import '../../../domain/services/settlement_engine.dart';
import '../../../domain/services/streak_engine.dart';
import '../../../domain/services/trek_progress_engine.dart';
import 'web_memory_state.dart';
import 'web_plan_occurrence_store.dart';

/// Web 预览用的内存 FocusStore（不持久化，迁移计划附录 A）。
///
/// 仅保留走查 Phase 3 全流程所需的状态：专注结束能产出 SettlementResult，
/// 会话 / trek / streak 在内存中更新，刷新即重置。
class WebFocusStore implements FocusStore {
  WebFocusStore({
    required TrailCatalog catalog,
    required WebMemoryAppState appState,
    required WebMemorySettings settings,
    Future<void> Function()? onClearAllData,
    PlanOccurrenceStore? overrides,
  }) : _catalog = catalog,
       _onClearAllData = onClearAllData,
       _appState = appState,
       _settings = settings,
       _overrides = overrides,
       _tags = List<FocusTag>.of(catalog.focusTags);

  final TrailCatalog _catalog;
  final WebMemoryAppState _appState;
  final WebMemorySettings _settings;
  final Future<void> Function()? _onClearAllData;
  final PlanOccurrenceStore? _overrides;

  static const SettlementEngine _settlement = SettlementEngine();
  static const TrekProgressEngine _progress = TrekProgressEngine();
  static const StreakEngine _streak = StreakEngine();

  final List<Trek> _treks = <Trek>[];
  final List<FocusSession> _sessions = <FocusSession>[];
  List<FocusTag> _tags;
  final Set<String> _encounterIds = <String>{};
  final Set<String> _souvenirIds = <String>{};
  final Set<String> _unlockedRouteIds = <String>{};
  final List<JournalEntry> _journals = <JournalEntry>[];
  final List<TripPhoto> _photos = <TripPhoto>[];
  final List<UnlockedEncounter> _encounters = <UnlockedEncounter>[];

  final StreamController<List<Trek>> _treksController =
      StreamController<List<Trek>>.broadcast();
  final StreamController<List<FocusSession>> _sessionsController =
      StreamController<List<FocusSession>>.broadcast();
  final StreamController<List<FocusTag>> _tagsController =
      StreamController<List<FocusTag>>.broadcast();
  final StreamController<List<JournalEntry>> _journalsController =
      StreamController<List<JournalEntry>>.broadcast();
  final StreamController<List<TripPhoto>> _photosController =
      StreamController<List<TripPhoto>>.broadcast();
  final StreamController<List<UnlockedEncounter>> _encountersController =
      StreamController<List<UnlockedEncounter>>.broadcast();
  final StreamController<Set<String>> _routeIdsController =
      StreamController<Set<String>>.broadcast();
  final StreamController<Set<String>> _souvenirIdsController =
      StreamController<Set<String>>.broadcast();

  @override
  Stream<List<Trek>> watchTreks() async* {
    yield List<Trek>.unmodifiable(_treks);
    yield* _treksController.stream;
  }

  @override
  Stream<List<FocusSession>> watchSessions() async* {
    yield List<FocusSession>.unmodifiable(_sessions);
    yield* _sessionsController.stream;
  }

  @override
  Stream<List<FocusTag>> watchFocusTags() async* {
    yield List<FocusTag>.unmodifiable(_tags);
    yield* _tagsController.stream;
  }

  @override
  Future<void> updateSettings(
    UserSettings Function(UserSettings current) transform,
  ) async {
    _settings.update(transform);
  }

  @override
  Future<FocusTag> addFocusTag(String name, {TagColorKey? colorKey}) async {
    final String trimmed = normalizeFocusTagName(name);
    for (final FocusTag tag in _tags) {
      if (tag.name == trimmed) return tag;
    }
    final FocusTag created = FocusTag(
      id: 'tag-custom-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      iconKey: FocusTagIcon.spark,
      colorKey: colorKey ?? nextFocusTagColor(_tags),
      isCustom: true,
    );
    _tags = <FocusTag>[..._tags, created];
    _tagsController.add(List<FocusTag>.unmodifiable(_tags));
    _appState.setLastTagId(created.id);
    return created;
  }

  @override
  Future<void> updateFocusTag(FocusTag tag) async {
    for (int i = 0; i < _tags.length; i += 1) {
      if (_tags[i].id == tag.id) {
        _tags[i] = tag;
        _tagsController.add(List<FocusTag>.unmodifiable(_tags));
        return;
      }
    }
  }

  @override
  Future<void> deleteFocusTag(String id) async {
    final List<FocusTag> remaining = _tags
        .where((FocusTag tag) => tag.id != id && !tag.isArchived)
        .toList(growable: false);
    final String fallback = remaining.isEmpty ? 'tag-work' : remaining.first.id;
    final bool referenced =
        _sessions.any((FocusSession session) => session.tagId == id) ||
        _planItems.any((PlanItem item) => item.tagId == id);

    if (referenced) {
      _tags = <FocusTag>[
        for (final FocusTag tag in _tags)
          tag.id == id
              ? tag.copyWith(
                  archivedAt: DateTime.now().toUtc().toIso8601String(),
                )
              : tag,
      ];
      await clearPlanItemTag(id);
    } else {
      _tags = _tags
          .where((FocusTag tag) => tag.id != id)
          .toList(growable: false);
    }
    _tagsController.add(List<FocusTag>.unmodifiable(_tags));
    if (_appState.lastTagId == id) _appState.setLastTagId(fallback);
  }

  @override
  Future<void> setLastDeparturePrefs(String tagId, TimerMode timerMode) async {
    _appState.setDeparturePrefs(tagId, timerMode);
  }

  @override
  Future<void> saveSnapshot(ActiveFocusSnapshot snapshot) async {
    _appState.saveSnapshot(snapshot);
  }

  @override
  Future<void> clearSnapshot() async {
    _appState.clearSnapshot();
  }

  @override
  Future<TrekSelectionResult> selectOrResumeRoute(
    String routeId, {
    required bool isPro,
    DateTime? now,
  }) async {
    final DateTime localNow = (now ?? DateTime.now()).toLocal();
    final TrekSelectionResult result = _progress.selectOrResumeRoute(
      treks: _treks,
      routeId: routeId,
      isPro: isPro,
      now: localNow,
    );
    if (!result.ok) return result;
    _treks
      ..clear()
      ..addAll(result.treks);
    _treksController.add(List<Trek>.unmodifiable(_treks));
    return result;
  }

  @override
  Future<List<Trek>> restartCompletedRoute(
    String routeId, {
    DateTime? now,
  }) async {
    final DateTime localNow = (now ?? DateTime.now()).toLocal();
    final List<Trek> updated = _progress.restartCompletedRoute(
      treks: _treks,
      routeId: routeId,
      now: localNow,
    );
    _treks
      ..clear()
      ..addAll(updated);
    _treksController.add(List<Trek>.unmodifiable(_treks));
    return updated;
  }

  @override
  Future<SettlementResult> settle(
    SettlementRequest request, {
    DateTime? now,
  }) async {
    final DateTime localNow = (now ?? DateTime.now()).toLocal();
    final String nowIso = localNow.toUtc().toIso8601String();

    final Trek? targetTrek = _findTargetTrek(request.route.id);
    final double prevWalkedMeters = targetTrek?.walkedMeters ?? 0;
    final Set<int> prevHits = <int>{
      ...(targetTrek?.hitMilestoneIndices ?? const <int>[0]),
    };

    final double effectiveSeconds = _settlement.effectiveSecondsForSettlement(
      effectiveSeconds: request.effectiveSeconds,
      abandoned: request.abandoned,
    );

    final SettlementNumbers numbers = _settlement.compute(
      route: request.route,
      effectiveSeconds: effectiveSeconds,
      sessionMeters: request.sessionMeters,
      prevWalkedMeters: prevWalkedMeters,
      prevHitMilestoneIndices: prevHits,
    );

    final FocusSession session = _settlement.buildSession(
      id: 'sess-${localNow.microsecondsSinceEpoch}',
      trekId: targetTrek?.id ?? 'trek-${localNow.microsecondsSinceEpoch}',
      routeId: request.route.id,
      startedAt: request.startedAtIso,
      endedAt: nowIso,
      effectiveSeconds: effectiveSeconds,
      metersEarned: numbers.metersEarned,
      pauseSeconds: request.pauseSeconds,
      distractSeconds: request.distractSeconds,
      distractCount: request.distractCount,
      tagId: request.config.tagId,
      planOccurrenceId: request.config.planOccurrenceId,
      timerMode: request.config.timerMode,
      plannedSeconds: request.config.plannedSeconds,
    );

    final List<TrailEncounter> newlyUnlocked = _progress
        .newlyUnlockedEncounters(
          route: request.route,
          allEncounters: _catalog.encounters,
          newWalkedMeters: numbers.newWalkedMeters,
          ownedEncounterIds: _encounterIds,
        );
    _encounterIds.addAll(newlyUnlocked.map((TrailEncounter e) => e.id));
    if (newlyUnlocked.isNotEmpty) {
      final double focusAtUnlock =
          (targetTrek?.focusSecondsTotal ?? 0) + effectiveSeconds;
      _encounters.insertAll(
        0,
        newlyUnlocked.map(
          (TrailEncounter enc) => UnlockedEncounter(
            encounterId: enc.id,
            routeId: enc.routeId,
            obtainedAt: nowIso,
            focusSecondsAtUnlock: focusAtUnlock,
          ),
        ),
      );
      _encountersController.add(
        List<UnlockedEncounter>.unmodifiable(_encounters),
      );
    }

    FocusTag? resolvedTag;
    for (final FocusTag tag in _tags) {
      if (tag.id == request.config.tagId) {
        resolvedTag = tag;
        break;
      }
    }

    final MomentOutputs moments = NarrativeEngine(catalog: _catalog)
        .assembleMomentOutputs(
          route: request.route,
          pendingMoments: request.pendingMoments,
          focusTag: resolvedTag,
          effectiveSeconds: effectiveSeconds,
          sessionId: session.id,
          abandoned: request.abandoned,
          now: localNow,
        );

    final Trek updatedTrek = _settlement.buildTrekAfterSettlement(
      targetTrek: targetTrek,
      route: request.route,
      numbers: numbers,
      session: session,
      abandoned: request.abandoned,
      now: localNow,
    );

    final int index = _treks.indexWhere((Trek t) => t.id == updatedTrek.id);
    if (index >= 0) {
      _treks[index] = updatedTrek;
    } else {
      _treks.insert(0, updatedTrek);
    }
    _sessions.insert(0, session);

    final String today = todayKey(now: localNow);
    final int nextStreak = _streak.nextStreakDays(
      lastActiveDate: _appState.lastActiveDate,
      currentStreakDays: _appState.streakDays,
      today: today,
      yesterday: yesterdayKey(now: localNow),
    );

    final String? souvenirId = _settlement.souvenirToAward(
      route: request.route,
      justFinished: numbers.justFinished,
      obtainedSouvenirIds: _souvenirIds,
    );
    if (souvenirId != null) _souvenirIds.add(souvenirId);

    // 与 IO 实现对齐：结算产出的拾光（日记/照片）同样落入内存集。
    if (moments.journals.isNotEmpty) {
      _journals.insertAll(0, moments.journals);
      _journalsController.add(List<JournalEntry>.unmodifiable(_journals));
    }
    if (moments.photos.isNotEmpty) {
      _photos.insertAll(0, moments.photos);
      _photosController.add(List<TripPhoto>.unmodifiable(_photos));
    }

    _appState.applySettlement(streakDays: nextStreak, lastActiveDate: today);
    _treksController.add(List<Trek>.unmodifiable(_treks));
    _sessionsController.add(List<FocusSession>.unmodifiable(_sessions));
    if (souvenirId != null) {
      _souvenirIdsController.add(Set<String>.unmodifiable(_souvenirIds));
    }

    return SettlementResult(
      session: session,
      route: request.route,
      prevWalkedMeters: numbers.prevWalkedMeters,
      newWalkedMeters: numbers.newWalkedMeters,
      newlyHitMilestones: _settlement.newlyHitMilestones(
        route: request.route,
        numbers: numbers,
      ),
      newlyUnlockedEncounters: newlyUnlocked,
      newlyGeneratedJournals: moments.journals,
      newlyCapturedPhotos: moments.photos,
      moments: moments.moments,
      justFinished: numbers.justFinished,
      overflowMeters: numbers.overflowMeters,
    );
  }

  Trek? _findTargetTrek(String routeId) {
    Trek? paused;
    for (final Trek trek in _treks) {
      if (trek.routeId != routeId) continue;
      if (trek.status == TrekStatus.active) return trek;
      if (trek.status == TrekStatus.paused) paused ??= trek;
    }
    return paused;
  }

  // ---------------------------------------------------------------------------
  // Phase 7：日记 / 影集 / 图鉴 / 商店设置（内存态）。
  // ---------------------------------------------------------------------------

  @override
  Stream<List<JournalEntry>> watchJournals() async* {
    yield List<JournalEntry>.unmodifiable(_journals);
    yield* _journalsController.stream;
  }

  @override
  Stream<List<TripPhoto>> watchPhotos() async* {
    yield List<TripPhoto>.unmodifiable(_photos);
    yield* _photosController.stream;
  }

  @override
  Stream<List<UnlockedEncounter>> watchUnlockedEncounters() async* {
    yield List<UnlockedEncounter>.unmodifiable(_encounters);
    yield* _encountersController.stream;
  }

  @override
  Stream<Set<String>> watchUnlockedRouteIds() async* {
    yield Set<String>.unmodifiable(_unlockedRouteIds);
    yield* _routeIdsController.stream;
  }

  @override
  Stream<Set<String>> watchSouvenirIds() async* {
    yield Set<String>.unmodifiable(_souvenirIds);
    yield* _souvenirIdsController.stream;
  }

  @override
  Future<JournalEntry> addJournalEntry({
    required String routeId,
    required String title,
    required String content,
    required String mood,
    required String weather,
  }) async {
    final DateTime now = DateTime.now();
    final JournalEntry entry = JournalEntry(
      id: 'journal-${now.microsecondsSinceEpoch}',
      routeId: routeId,
      title: title.trim(),
      content: content.trim(),
      mood: mood,
      weather: weather,
      createdAt: now.toUtc().toIso8601String(),
    );
    _journals.insert(0, entry);
    _journalsController.add(List<JournalEntry>.unmodifiable(_journals));
    return entry;
  }

  @override
  Future<void> deleteJournalEntry(String id) async {
    _journals.removeWhere((JournalEntry entry) => entry.id == id);
    _journalsController.add(List<JournalEntry>.unmodifiable(_journals));
  }

  @override
  Future<TripPhoto> addTripPhoto({
    required String routeId,
    required String imageUrl,
    required String caption,
    required String locationLabel,
    double? elevationM,
  }) async {
    final DateTime now = DateTime.now();
    final TripPhoto photo = TripPhoto(
      id: 'photo-${now.microsecondsSinceEpoch}',
      routeId: routeId,
      imageUrl: imageUrl,
      caption: caption.trim(),
      locationLabel: locationLabel.trim(),
      takenAt: now.toUtc().toIso8601String(),
      elevationM: elevationM,
    );
    _photos.insert(0, photo);
    _photosController.add(List<TripPhoto>.unmodifiable(_photos));
    return photo;
  }

  @override
  Future<void> deleteTripPhoto(String id) async {
    _photos.removeWhere((TripPhoto photo) => photo.id == id);
    _photosController.add(List<TripPhoto>.unmodifiable(_photos));
  }

  @override
  Future<void> unlockRoute(String routeId) async {
    if (!_unlockedRouteIds.add(routeId)) return;
    _routeIdsController.add(Set<String>.unmodifiable(_unlockedRouteIds));
  }

  @override
  Future<void> activateProDemo(List<String> allRouteIds) async {
    _appState.setPro(true);
    // 与 IO 一致：权益集合只记录付费路线。
    final Set<String> paid = <String>{
      for (final Route route in _catalog.routes)
        if (route.priceType != RoutePriceType.free) route.id,
    };
    _unlockedRouteIds.addAll(allRouteIds.where(paid.contains));
    _routeIdsController.add(Set<String>.unmodifiable(_unlockedRouteIds));
  }

  @override
  Future<int> restorePurchases() async => _unlockedRouteIds.length;

  @override
  Future<void> setHasSeenOnboarding(bool value) async {
    _appState.setHasSeenOnboarding(value);
  }

  @override
  Future<void> resetDemoData() async {
    _clearMemory();
    _appState.resetForDemo();
  }

  @override
  Future<void> clearAllData() async {
    _clearMemory();
    await _onClearAllData?.call();
    _appState.resetForDemo();
  }

  void _clearMemory() {
    _treks.clear();
    _sessions.clear();
    _encounterIds.clear();
    _souvenirIds.clear();
    // 已购路线（权益）不随「清空数据 / 重置演示」消失。
    _journals.clear();
    _photos.clear();
    _encounters.clear();
    _planItems.clear();
    _treksController.add(const <Trek>[]);
    _sessionsController.add(const <FocusSession>[]);
    _journalsController.add(const <JournalEntry>[]);
    _photosController.add(const <TripPhoto>[]);
    _encountersController.add(const <UnlockedEncounter>[]);
    _souvenirIdsController.add(const <String>{});
    _planItemsController.add(const <PlanItem>[]);
  }

  // ---------------------------------------------------------------------------
  // 日程条目（内存态）。
  // ---------------------------------------------------------------------------

  final List<PlanItem> _planItems = <PlanItem>[];
  final StreamController<List<PlanItem>> _planItemsController =
      StreamController<List<PlanItem>>.broadcast();

  void _emitPlanItems() =>
      _planItemsController.add(List<PlanItem>.unmodifiable(_planItems));

  @override
  Stream<List<PlanItem>> watchPlanItems() async* {
    yield List<PlanItem>.unmodifiable(_planItems);
    yield* _planItemsController.stream;
  }

  @override
  Future<void> markPlanItemStarted(String itemId, {DateTime? now}) async {
    _appState.markPlanStarted(itemId, now: now);
  }

  @override
  Future<void> upsertPlanItem(PlanItem item) async {
    final int i = _planItems.indexWhere(
      (PlanItem existing) => existing.id == item.id,
    );
    if (i >= 0) {
      _planItems[i] = item;
    } else {
      _planItems.add(item);
    }
    _emitPlanItems();
  }

  @override
  Future<void> savePlanItem(
    PlanItem item, {
    List<PlanOccurrenceOverride> upsertOverrides =
        const <PlanOccurrenceOverride>[],
    List<String> deleteOverrideIds = const <String>[],
  }) async {
    await upsertPlanItem(item);
    await _applyOverrideMutations(upsertOverrides, deleteOverrideIds);
  }

  @override
  Future<void> splitPlanItem({
    required PlanItem updatedOld,
    required PlanItem newItem,
    List<PlanOccurrenceOverride> upsertOverrides =
        const <PlanOccurrenceOverride>[],
    List<String> deleteOverrideIds = const <String>[],
  }) async {
    await upsertPlanItem(updatedOld);
    await upsertPlanItem(newItem);
    await _applyOverrideMutations(upsertOverrides, deleteOverrideIds);
  }

  @override
  Future<void> deletePlanItem(String id) async {
    _planItems.removeWhere((PlanItem item) => item.id == id);
    _emitPlanItems();
    await _overrides?.deleteForItem(id);
  }

  @override
  Future<void> clearPlanItemTag(String tagId) async {
    final List<FocusTag> remaining = _tags
        .where((FocusTag tag) => tag.id != tagId && !tag.isArchived)
        .toList(growable: false);
    final String fallback = remaining.isEmpty ? 'tag-work' : remaining.first.id;
    for (int i = 0; i < _planItems.length; i += 1) {
      if (_planItems[i].tagId == tagId) {
        _planItems[i] = _planItems[i].copyWith(tagId: fallback);
      }
    }
    _emitPlanItems();
    final PlanOccurrenceStore? overrides = _overrides;
    if (overrides is WebPlanOccurrenceStore) {
      await overrides.reassignTag(tagId, fallback);
    }
  }

  Future<void> _applyOverrideMutations(
    List<PlanOccurrenceOverride> upsertOverrides,
    List<String> deleteOverrideIds,
  ) async {
    final PlanOccurrenceStore? overrides = _overrides;
    if (overrides == null) return;
    for (final PlanOccurrenceOverride override in upsertOverrides) {
      await overrides.upsert(override);
    }
    for (final String id in deleteOverrideIds) {
      final ({String itemId, String date})? key = parseOccurrenceKey(id);
      if (key == null) continue;
      await overrides.delete(key.itemId, key.date);
    }
  }
}
