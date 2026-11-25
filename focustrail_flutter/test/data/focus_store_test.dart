import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/data/repositories/focus_tag_repository.dart';
import 'package:focustrail_flutter/data/repositories/unlock_repository.dart';
import 'package:focustrail_flutter/data/store/io_focus_store.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/focus_store.dart';

import '../helpers/catalog_fixture.dart';
import '../helpers/sqlite_native.dart';

DepartureConfig _config({TimerMode mode = TimerMode.countdown}) =>
    DepartureConfig(
      durationMinutes: 25,
      timerMode: mode,
      tagId: 'tag-work',
      convertRate: ConvertRate.rate100,
      ambientSound: AmbientSoundType.none,
      ambientMix: const AmbientMixLevels(),
      focusModeSync: true,
      demoSpeedMultiplier: 1,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  late AppDatabase db;
  late TrailCatalog catalog;
  late IoFocusStore store;
  late Route route;

  setUp(() async {
    db = AppDatabase.memory();
    catalog = loadCatalogFromDisk();
    store = IoFocusStore(db: db, catalog: () async => catalog);
    route = catalog.requireRoute('wugongshan-classic');
    await db.ensureSingletonRows();
  });

  tearDown(() async {
    await db.close();
  });

  test('结算落库：会话 / trek / 日记 / streak / 快照清理', () async {
    final DateTime now = DateTime(2026, 11, 21, 10, 30);
    await store.saveSnapshot(
      ActiveFocusSnapshot(
        routeId: route.id,
        config: _config(),
        sessionStartedAtIso: now
            .subtract(const Duration(minutes: 10))
            .toUtc()
            .toIso8601String(),
        effectiveSeconds: 120,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        savedAtMs: now.millisecondsSinceEpoch,
      ),
    );

    final result = await store.settle(
      SettlementRequest(
        route: route,
        config: _config(),
        effectiveSeconds: 600,
        pauseSeconds: 12,
        distractSeconds: 30,
        distractCount: 1,
        startedAtIso: now
            .subtract(const Duration(minutes: 10))
            .toUtc()
            .toIso8601String(),
      ),
      now: now,
    );

    expect(result.session.effectiveSeconds, 600);
    expect(result.session.metersEarned, 1000);
    expect(result.newWalkedMeters, 1000);
    expect(result.justFinished, isFalse);
    expect(result.newlyGeneratedJournals, hasLength(1));
    expect(result.newlyCapturedPhotos, hasLength(1));
    expect(result.moments, hasLength(1));

    final List<FocusSessionRow> sessions = await db
        .select(db.focusSessions)
        .get();
    expect(sessions, hasLength(1));
    expect(sessions.single.effectiveSeconds, 600);
    expect(sessions.single.distractCount, 1);

    final List<TrekRow> treks = await db.select(db.treks).get();
    expect(treks, hasLength(1));
    expect(treks.single.status, TrekStatus.active.wire);
    expect(treks.single.walkedMeters, 1000);
    expect(treks.single.focusSecondsTotal, 600);
    expect(treks.single.hitMilestoneIndices, '[0]');

    final AppStateData appState = await AppStateRepository(db).get();
    expect(appState.streakDays, 1);
    expect(appState.lastActiveDate, '2026-11-21');
    expect(appState.activeFocusSnapshot, isNull);
  });

  test('放弃且 < 3 分钟不产出日记，abandonCount +1', () async {
    final DateTime now = DateTime(2026, 11, 21, 11);
    final result = await store.settle(
      SettlementRequest(
        route: route,
        config: _config(mode: TimerMode.countup),
        effectiveSeconds: 100,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        startedAtIso: now
            .subtract(const Duration(minutes: 2))
            .toUtc()
            .toIso8601String(),
        abandoned: true,
      ),
      now: now,
    );

    expect(result.session.effectiveSeconds, 100);
    expect(result.newlyGeneratedJournals, isEmpty);
    expect(result.newlyCapturedPhotos, isEmpty);

    final List<TrekRow> treks = await db.select(db.treks).get();
    expect(treks.single.abandonCount, 1);
    expect(treks.single.walkedMeters, closeTo(166.67, 0.01));
  });

  test('抵达终点：trek finished、发放纪念品、overflow 为 0', () async {
    final DateTime now = DateTime(2026, 11, 21, 12);
    final double totalSeconds = route.totalMeters / 100 * 60;
    final result = await store.settle(
      SettlementRequest(
        route: route,
        config: _config(),
        effectiveSeconds: totalSeconds,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        startedAtIso: now
            .subtract(Duration(seconds: totalSeconds.round()))
            .toUtc()
            .toIso8601String(),
      ),
      now: now,
    );

    expect(result.justFinished, isTrue);
    expect(result.newWalkedMeters, route.totalMeters);
    expect(result.overflowMeters, 0);

    final List<TrekRow> treks = await db.select(db.treks).get();
    expect(treks.single.status, TrekStatus.finished.wire);
    expect(treks.single.finishedAt, isNotNull);

    final Set<String> souvenirs = await UnlockRepository(db).getSouvenirIds();
    expect(souvenirs, contains(route.souvenir.id));
  });
  test('自定义标签：名称截断 10 且删除仅允许自定义', () async {
    final FocusTagRepository tags = FocusTagRepository(db);
    await tags.insert(catalog.focusTags.first);

    final created = await store.addFocusTag('论文修改与文献综述写作练习');
    expect(created.name, '论文修改与文献综述写作练习'.substring(0, 10));
    expect(created.isCustom, isTrue);
    expect(await db.select(db.focusTags).get(), hasLength(2));

    await store.deleteFocusTag('tag-work');
    expect(await db.select(db.focusTags).get(), hasLength(2));

    await store.deleteFocusTag(created.id);
    final List<FocusTagRow> remaining = await db.select(db.focusTags).get();
    expect(remaining, hasLength(1));
    expect(remaining.single.id, 'tag-work');
  });
}
