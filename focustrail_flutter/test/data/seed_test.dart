import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/data/repositories/focus_tag_repository.dart';
import 'package:focustrail_flutter/data/repositories/plan_item_repository.dart';
import 'package:focustrail_flutter/data/repositories/session_repository.dart';
import 'package:focustrail_flutter/data/repositories/trek_repository.dart';
import 'package:focustrail_flutter/data/repositories/unlock_repository.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/achievement_engine.dart';
import 'package:focustrail_flutter/domain/services/trek_progress_engine.dart';

import '../helpers/catalog_fixture.dart';
import '../helpers/sqlite_native.dart';

void main() {
  setUpAll(configureTestSqlite);

  late AppDatabase db;
  late TrailCatalog catalog;
  final DateTime anchor = DateTime(2026, 11, 21, 10, 0);

  setUp(() {
    db = AppDatabase.memory();
    catalog = loadCatalogFromDisk();
  });

  tearDown(() async {
    await db.close();
  });

  group('DemoSeeder', () {
    test('各表条数与 Web createInitialState 一致', () async {
      final DemoSeeder seeder = DemoSeeder(db: db, catalog: catalog);
      final SeedSummary summary = await seeder.seed(now: anchor);

      expect(summary.sessions, 16);
      expect(summary.treks, 4);
      expect(summary.activeTreks, 1);
      expect(summary.pausedTreks, 1);
      expect(summary.finishedTreks, 2);
      expect(summary.encounters, 5);
      expect(summary.journals, 3);
      expect(summary.photos, 4);
      expect(summary.focusTags, 5);
      // 权益表只存付费解锁；免费路线由 RouteAccess 按 priceType 覆盖，不落库。
      expect(summary.unlockedRoutes, 0);
      expect(summary.souvenirs, 2);
      expect(summary.streakDays, 5);

      expect(await db.select(db.treks).get(), hasLength(4));
      expect(await db.select(db.focusSessions).get(), hasLength(16));
      expect(await db.select(db.unlockedEncounters).get(), hasLength(5));
      expect(await db.select(db.journalEntries).get(), hasLength(3));
      expect(await db.select(db.tripPhotos).get(), hasLength(4));
      expect(await db.select(db.focusTags).get(), hasLength(5));
      expect(await db.select(db.unlockedRoutes).get(), isEmpty);
      expect(await db.select(db.souvenirs).get(), hasLength(2));
    });

    test('trek 状态分布与里程/里程碑', () async {
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      final List<TrekRow> rows = await db.select(db.treks).get();
      final Map<String, TrekRow> byId = <String, TrekRow>{
        for (final TrekRow row in rows) row.id: row,
      };

      expect(byId['trek-wugong-demo']!.status, 'active');
      expect(byId['trek-wugong-demo']!.walkedMeters, 9800);
      expect(byId['trek-wugong-demo']!.hitMilestoneIndices, '[0]');
      expect(byId['trek-fuji-paused']!.status, 'paused');
      expect(byId['trek-fuji-paused']!.walkedMeters, 4200);
      expect(byId['trek-xiangshan-done']!.status, 'finished');
      expect(byId['trek-xiangshan-done']!.walkedMeters, 12000);
      expect(byId['trek-gedisi-done']!.status, 'finished');
      expect(byId['trek-gedisi-done']!.distractionCount, 2);
    });

    test('dailyMinutesByDate 派生值与 Web 一致（按 endedAt 本地日期）', () async {
      final SeedSummary summary = await DemoSeeder(
        db: db,
        catalog: catalog,
      ).seed(now: anchor);
      expect(summary.dailyMinutesByDate.values.reduce((a, b) => a + b), 750);
      expect(summary.dailyMinutesByDate, hasLength(16));

      const String today = '2026-11-21';
      expect(summary.dailyMinutesByDate[today], 25);
      expect(summary.dailyMinutesByDate['2026-11-20'], 48);
      expect(summary.dailyMinutesByDate['2026-11-19'], 25);
      expect(summary.dailyMinutesByDate['2026-11-17'], 60);
      expect(summary.dailyMinutesByDate['2026-09-10'], 50);
    });

    test('权益表只存付费解锁（seed 不写免费路线）、纪念品初值', () async {
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      final Set<String> unlocked = <String>{
        for (final row in await db.select(db.unlockedRoutes).get()) row.routeId,
      };
      expect(unlocked, isEmpty);

      final Set<String> souvenirs = <String>{
        for (final row in await db.select(db.souvenirs).get()) row.souvenirId,
      };
      expect(souvenirs, <String>{'souvenir-xiangshan', 'souvenir-gedisi'});
    });

    test('app_state 默认未看过引导；resetDemoData 保持 true', () async {
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      final AppStateRow first = await db.select(db.appState).getSingle();
      expect(first.hasSeenOnboarding, isFalse);
      expect(first.streakDays, 5);
      expect(first.lastActiveDate, '2026-11-21');
      expect(first.lastTagId, 'tag-work');
      expect(first.lastTimerMode, 'countdown');
      expect(first.isPro, isFalse);

      await DemoSeeder(db: db, catalog: catalog).resetDemoData(now: anchor);
      final AppStateRow reset = await db.select(db.appState).getSingle();
      expect(reset.hasSeenOnboarding, isTrue);
    });

    test('achievementProgress 初值正确', () async {
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      final sessions = await SessionRepository(db).getAll();
      final treks = await TrekRepository(db).getAll();
      const TrekProgressEngine engine = TrekProgressEngine();
      final progress = const AchievementEngine().progress(
        definitions: catalog.achievements,
        sessions: sessions,
        completedTreks: engine.completedTreks(treks),
        totalFocusSeconds: engine.totalFocusSeconds(treks),
        totalWalkedMeters: engine.totalWalkedMeters(treks),
      );
      final Map<String, bool> unlocked = <String, bool>{
        for (final p in progress) p.id: p.unlocked,
      };
      final Map<String, int> current = <String, int>{
        for (final p in progress) p.id: p.current,
      };
      expect(current, <String, int>{
        'ach-first-step': 1,
        'ach-first-finish': 1,
        'ach-three-peaks': 2,
        'ach-ten-hours': 10,
        'ach-hundred-km': 36,
        'ach-zero-distract': 5,
      });
      expect(unlocked, <String, bool>{
        'ach-first-step': true,
        'ach-first-finish': true,
        'ach-three-peaks': false,
        'ach-ten-hours': true,
        'ach-hundred-km': false,
        'ach-zero-distract': true,
      });
    });

    test('内置标签保持 Web 顺序', () async {
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      final tags = await FocusTagRepository(db).getAll();
      expect(
        tags.map((t) => t.id).toList(),
        catalog.focusTags.map((t) => t.id).toList(),
      );
    });

    test('settings 默认值与 Web 一致', () async {
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      final AppSettingsRow settings = await db
          .select(db.appSettings)
          .getSingle();
      // 重设计后默认浅色（明亮黑白），见 UserSettings.defaults。
      expect(settings.theme, 'light');
      expect(settings.mapStyle, 'auto');
      expect(settings.convertRate, 100);
      expect(settings.dailyGoalMinutes, 60);
      expect(settings.graceSeconds, 20);
      expect(settings.focusModeSync, isTrue);
      expect(settings.nickname, '');
      expect(settings.screenAlwaysOn, isTrue);
    });

    test('seedIfEmpty：只建日程的库重播引导不会被清空', () async {
      final DemoSeeder seeder = DemoSeeder(db: db, catalog: catalog);
      await seeder.seed(now: anchor, hasSeenOnboarding: true);
      await PlanItemRepository(db).upsert(
        const PlanItem(
          id: 'plan-user-1',
          title: '用户自己的日程',
          startDate: '2026-11-21',
          startMinute: 540,
          durationMinutes: 30,
          createdAt: '2026-11-21T00:00:00.000Z',
        ),
      );

      final SeedSummary? summary = await seeder.seedIfEmpty(
        now: anchor,
        hasSeenOnboarding: true,
      );

      expect(summary, isNull);
      expect(await db.select(db.planItems).get(), hasLength(1));
      final AppStateRow state = await db.select(db.appState).getSingle();
      expect(state.hasSeenOnboarding, isTrue);
      expect(state.seededAt, isNotNull);
    });

    test('seedIfEmpty：清空后（seededAt 仍在）不会再次铺底', () async {
      final DemoSeeder seeder = DemoSeeder(db: db, catalog: catalog);
      await seeder.seed(now: anchor, hasSeenOnboarding: true);
      await db.clearAllData();
      await AppStateRepository(db).setSeededAt('2026-11-21T00:00:00.000Z');

      final SeedSummary? summary = await seeder.seedIfEmpty(now: anchor);
      expect(summary, isNull);
      expect(await db.select(db.focusSessions).get(), isEmpty);
    });

    test('seed / resetDemoData / clearAllData 不清权益与设置', () async {
      final AppStateRepository appState = AppStateRepository(db);
      final UnlockRepository unlocks = UnlockRepository(db);
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      await appState.setPro(true);
      await unlocks.addRouteIds(<String>['route-paid-x']);
      await db
          .update(db.appSettings)
          .write(
            const AppSettingsCompanion(
              nickname: Value<String>('示例用户'),
              theme: Value<String>('dark'),
            ),
          );

      await DemoSeeder(db: db, catalog: catalog).resetDemoData(now: anchor);
      expect((await appState.get()).isPro, isTrue);
      expect(await unlocks.getRouteIds(), contains('route-paid-x'));
      expect((await db.select(db.appSettings).getSingle()).nickname, '示例用户');
      expect((await db.select(db.appSettings).getSingle()).theme, 'dark');

      await db.clearAllData();
      expect((await appState.get()).isPro, isTrue);
      expect(await unlocks.getRouteIds(), contains('route-paid-x'));
      expect((await db.select(db.appSettings).getSingle()).theme, 'dark');
    });

    test('trek 聚合列 == sessions 派生值（含路线封顶）', () async {
      await DemoSeeder(db: db, catalog: catalog).seed(now: anchor);
      final List<Trek> treks = await TrekRepository(db).getAll();
      final List<FocusSession> sessions = await SessionRepository(db).getAll();
      final Map<String, double> routeTotals = <String, double>{
        for (final route in catalog.routes) route.id: route.totalMeters,
      };
      for (final Trek trek in treks) {
        final List<FocusSession> own = sessions
            .where((FocusSession s) => s.trekId == trek.id)
            .toList();
        final double meters = own.fold<double>(
          0,
          (double sum, FocusSession s) => sum + s.metersEarned,
        );
        expect(
          trek.walkedMeters,
          closeTo(math.min(routeTotals[trek.routeId]!, meters), 1e-6),
          reason: trek.id,
        );
        expect(
          trek.focusSecondsTotal,
          closeTo(
            own.fold<double>(
              0,
              (double sum, FocusSession s) => sum + s.effectiveSeconds,
            ),
            1e-6,
          ),
          reason: trek.id,
        );
        for (final FocusSession s in own) {
          expect(
            s.metersEarned,
            lessThanOrEqualTo(routeTotals[trek.routeId]! + 1e-6),
            reason: s.id,
          );
        }
      }
    });

    test('重复 seed 为幂等操作（先清空再写入）', () async {
      final DemoSeeder seeder = DemoSeeder(db: db, catalog: catalog);
      await seeder.seed(now: anchor);
      await seeder.seed(now: anchor);
      expect(await db.select(db.focusSessions).get(), hasLength(16));
      expect(await db.select(db.treks).get(), hasLength(4));
    });
  });
}
