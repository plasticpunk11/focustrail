import '../../../core/utils/date_key.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/plan_block.dart';
import '../../../domain/models/settlement_result.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/trip_photo.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/narrative_engine.dart';
import '../../../domain/services/settlement_engine.dart';
import '../../../domain/services/streak_engine.dart';
import '../../../domain/services/trek_progress_engine.dart';
import '../database/app_database.dart';
import '../repositories/app_state_repository.dart';
import '../repositories/encounter_repository.dart';
import '../repositories/focus_tag_repository.dart';
import '../repositories/journal_repository.dart';
import '../repositories/photo_repository.dart';
import '../repositories/plan_block_repository.dart';
import '../repositories/session_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/settlement_repository.dart';
import '../repositories/trek_repository.dart';
import '../repositories/unlock_repository.dart';
import '../seed/demo_seeder.dart';

/// IO 平台的 FocusStore：drift 持久化。
class IoFocusStore implements FocusStore {
  IoFocusStore({
    required AppDatabase db,
    required Future<TrailCatalog> Function() catalog,
  }) : _db = db,
       _catalog = catalog;

  final AppDatabase _db;
  final Future<TrailCatalog> Function() _catalog;

  static const SettlementEngine _settlement = SettlementEngine();
  static const TrekProgressEngine _progress = TrekProgressEngine();
  static const StreakEngine _streak = StreakEngine();

  TrekRepository get _treks => TrekRepository(_db);
  AppStateRepository get _appState => AppStateRepository(_db);
  FocusTagRepository get _tags => FocusTagRepository(_db);

  @override
  Stream<List<Trek>> watchTreks() => _treks.watchAll();

  @override
  Stream<List<FocusSession>> watchSessions() =>
      SessionRepository(_db).watchAll();

  @override
  Stream<List<FocusTag>> watchFocusTags() => _tags.watchAll();

  @override
  Future<void> updateSettings(
    UserSettings Function(UserSettings current) transform,
  ) async {
    final SettingsRepository repository = SettingsRepository(_db);
    final UserSettings current = await repository.get();
    await repository.save(transform(current));
  }

  @override
  Future<FocusTag> addFocusTag(String name) async {
    final String clean = name.trim();
    final String trimmed = clean.length > 10 ? clean.substring(0, 10) : clean;
    final List<FocusTag> existing = await _tags.getAll();
    for (final FocusTag tag in existing) {
      if (tag.name == trimmed) return tag;
    }
    final FocusTag created = FocusTag(
      id: 'tag-custom-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      iconKey: FocusTagIcon.spark,
      isCustom: true,
    );
    await _tags.insert(created);
    return created;
  }

  @override
  Future<void> deleteFocusTag(String id) async {
    final bool removed = await _tags.deleteCustom(id);
    if (!removed) return;
    await clearPlanBlockTag(id);
    final AppStateData state = await _appState.get();
    if (state.lastTagId != id) return;
    final List<FocusTag> remaining = await _tags.getAll();
    final String fallback = remaining.isEmpty ? 'tag-work' : remaining.first.id;
    await _appState.setLastDeparturePrefs(fallback, state.lastTimerMode);
  }

  @override
  Future<void> setLastDeparturePrefs(String tagId, TimerMode timerMode) =>
      _appState.setLastDeparturePrefs(tagId, timerMode);

  @override
  Future<void> saveSnapshot(ActiveFocusSnapshot snapshot) =>
      _appState.saveSnapshot(snapshot);

  @override
  Future<void> clearSnapshot() => _appState.clearSnapshot();

  @override
  Future<TrekSelectionResult> selectOrResumeRoute(
    String routeId, {
    required bool isPro,
    DateTime? now,
  }) async {
    final DateTime localNow = (now ?? DateTime.now()).toLocal();
    final TrekSelectionResult result = _progress.selectOrResumeRoute(
      treks: await _treks.getAll(),
      routeId: routeId,
      isPro: isPro,
      now: localNow,
    );
    if (result.ok) {
      await _treks.replaceAll(result.treks);
    }
    return result;
  }

  @override
  Future<List<Trek>> restartCompletedRoute(
    String routeId, {
    DateTime? now,
  }) async {
    final DateTime localNow = (now ?? DateTime.now()).toLocal();
    final List<Trek> updated = _progress.restartCompletedRoute(
      treks: await _treks.getAll(),
      routeId: routeId,
      now: localNow,
    );
    await _treks.replaceAll(updated);
    return updated;
  }

  @override
  Future<SettlementResult> settle(
    SettlementRequest request, {
    DateTime? now,
  }) async {
    final DateTime localNow = (now ?? DateTime.now()).toLocal();
    final String nowIso = localNow.toUtc().toIso8601String();
    final TrailCatalog catalog = await _catalog();

    final List<Trek> allTreks = await _treks.getAll();
    final Trek? targetTrek = _findTargetTrek(allTreks, request.route.id);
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

    final String trekId =
        targetTrek?.id ?? 'trek-${localNow.microsecondsSinceEpoch}';
    final FocusSession session = _settlement.buildSession(
      id: 'sess-${localNow.microsecondsSinceEpoch}',
      trekId: trekId,
      routeId: request.route.id,
      startedAt: request.startedAtIso,
      endedAt: nowIso,
      effectiveSeconds: effectiveSeconds,
      metersEarned: numbers.metersEarned,
      pauseSeconds: request.pauseSeconds,
      distractSeconds: request.distractSeconds,
      distractCount: request.distractCount,
      tagId: request.config.tagId,
      timerMode: request.config.timerMode,
      plannedSeconds: request.config.plannedSeconds,
    );

    final List<UnlockedEncounter> owned = await EncounterRepository(
      _db,
    ).getAll();
    final List<TrailEncounter> newlyUnlocked = _progress
        .newlyUnlockedEncounters(
          route: request.route,
          allEncounters: catalog.encounters,
          newWalkedMeters: numbers.newWalkedMeters,
          ownedEncounterIds: owned
              .map((UnlockedEncounter e) => e.encounterId)
              .toSet(),
        );

    final List<FocusTag> allTags = await _tags.getAll();
    FocusTag? resolvedTag;
    for (final FocusTag tag in allTags) {
      if (tag.id == request.config.tagId) {
        resolvedTag = tag;
        break;
      }
    }

    final MomentOutputs moments = NarrativeEngine(catalog: catalog)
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

    final AppStateData appState = await _appState.get();
    final String today = todayKey(now: localNow);
    final int nextStreak = _streak.nextStreakDays(
      lastActiveDate: appState.lastActiveDate,
      currentStreakDays: appState.streakDays,
      today: today,
      yesterday: yesterdayKey(now: localNow),
    );

    final Set<String> souvenirs = await UnlockRepository(_db).getSouvenirIds();
    final String? souvenirId = _settlement.souvenirToAward(
      route: request.route,
      justFinished: numbers.justFinished,
      obtainedSouvenirIds: souvenirs,
    );

    final List<UnlockedEncounter> unlockRecords = _progress
        .buildUnlockedEncounters(
          encounters: newlyUnlocked,
          prevFocusSecondsTotal: targetTrek?.focusSecondsTotal ?? 0,
          effectiveSeconds: effectiveSeconds,
          now: localNow,
        );

    await SettlementRepository(_db).apply(
      trek: updatedTrek,
      session: session,
      journals: moments.journals,
      photos: moments.photos,
      encounters: unlockRecords,
      souvenirId: souvenirId,
      streakDays: nextStreak,
      lastActiveDate: today,
    );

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

  Trek? _findTargetTrek(List<Trek> treks, String routeId) {
    Trek? paused;
    for (final Trek trek in treks) {
      if (trek.routeId != routeId) continue;
      if (trek.status == TrekStatus.active) return trek;
      if (trek.status == TrekStatus.paused) paused ??= trek;
    }
    return paused;
  }

  // ---------------------------------------------------------------------------
  // Phase 7：日记 / 影集 / 图鉴 / 商店设置。
  // ---------------------------------------------------------------------------

  @override
  Stream<List<JournalEntry>> watchJournals() =>
      JournalRepository(_db).watchAll();

  @override
  Stream<List<TripPhoto>> watchPhotos() => PhotoRepository(_db).watchAll();

  @override
  Stream<List<UnlockedEncounter>> watchUnlockedEncounters() =>
      EncounterRepository(_db).watchAll();

  @override
  Stream<Set<String>> watchUnlockedRouteIds() =>
      UnlockRepository(_db).watchRouteIds();

  @override
  Stream<Set<String>> watchSouvenirIds() =>
      UnlockRepository(_db).watchSouvenirIds();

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
    await JournalRepository(_db).insert(entry);
    return entry;
  }

  @override
  Future<void> deleteJournalEntry(String id) =>
      JournalRepository(_db).delete(id);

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
    await PhotoRepository(_db).insert(photo);
    return photo;
  }

  @override
  Future<void> deleteTripPhoto(String id) => PhotoRepository(_db).delete(id);

  @override
  Future<void> unlockRoute(String routeId) =>
      UnlockRepository(_db).addRouteIds(<String>[routeId]);

  @override
  Future<void> activateProDemo(List<String> allRouteIds) async {
    await _appState.setPro(true);
    await UnlockRepository(_db).replaceRouteIds(allRouteIds);
  }

  @override
  Future<int> restorePurchases() async =>
      (await UnlockRepository(_db).getRouteIds()).length;

  @override
  Future<void> setHasSeenOnboarding(bool value) =>
      _appState.setHasSeenOnboarding(value);

  @override
  Future<void> resetDemoData() async {
    final TrailCatalog catalog = await _catalog();
    await DemoSeeder(
      db: _db,
      catalog: catalog,
    ).resetDemoData(now: DateTime.now());
  }

  @override
  Future<void> clearAllData() async {
    await _db.clearAllData();
    await _appState.setHasSeenOnboarding(true);
  }

  // ---------------------------------------------------------------------------
  // 课表条目（条目级范式）：计划 / 自由两类统一存储。
  // ---------------------------------------------------------------------------

  PlanBlockRepository get _planBlocks => PlanBlockRepository(_db);

  @override
  Stream<List<PlanBlock>> watchPlanBlocks() => _planBlocks.watchAll();

  @override
  Future<void> markPlanBlockStarted(String blockId, {DateTime? now}) =>
      _appState.markPlanStarted(blockId, now: now);

  @override
  Future<void> upsertPlanBlock(PlanBlock block) => _planBlocks.upsert(block);

  @override
  Future<void> upsertPlanBlocks(List<PlanBlock> blocks) =>
      _planBlocks.upsertAll(blocks);

  @override
  Future<void> deletePlanBlock(String id) => _planBlocks.deleteById(id);

  @override
  Future<void> deletePlanBlockGroup(String groupId) =>
      _planBlocks.deleteByGroupId(groupId);

  @override
  Future<void> replacePlanBlockGroup(String groupId, List<PlanBlock> blocks) =>
      _planBlocks.replaceGroup(groupId, blocks);

  @override
  Future<void> clearPlanBlockTag(String tagId) => _planBlocks.clearTag(tagId);
}
