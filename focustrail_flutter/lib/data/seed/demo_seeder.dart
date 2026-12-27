import 'package:drift/drift.dart';

import '../../domain/models/app_state_data.dart';
import '../../domain/models/catalog.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/route.dart';
import '../../domain/models/trek.dart';
import '../../domain/services/trek_aggregate_rebuilder.dart';
import '../../domain/services/trek_progress_engine.dart';
import '../../domain/support/date_key.dart';
import '../database/app_database.dart';
import '../repositories/app_state_repository.dart';
import '../repositories/focus_tag_repository.dart';
import '../repositories/session_repository.dart';
import '../repositories/trek_repository.dart';

/// seed 结果摘要（供断言与日志）。
class SeedSummary {
  const SeedSummary({
    required this.sessions,
    required this.treks,
    required this.activeTreks,
    required this.pausedTreks,
    required this.finishedTreks,
    required this.focusTags,
    required this.unlockedRoutes,
    required this.streakDays,
    required this.dailyMinutesByDate,
  });

  final int sessions;
  final int treks;
  final int activeTreks;
  final int pausedTreks;
  final int finishedTreks;
  final int focusTags;
  final int unlockedRoutes;
  final int streakDays;
  final Map<String, int> dailyMinutesByDate;
}

/// `createInitialState()` 的 Dart 等价物（相对今天生成，禁止硬编码绝对日期）。
class DemoSeeder {
  DemoSeeder({required AppDatabase db, required TrailCatalog catalog})
    : _db = db,
      _catalog = catalog;

  final AppDatabase _db;
  final TrailCatalog _catalog;

  Future<SeedSummary> seed({
    required DateTime now,
    bool hasSeenOnboarding = false,
  }) async {
    final DateTime localNow = now.toLocal();
    final String nowIso = localNow.toUtc().toIso8601String();

    String iso(DateTime local) => local.toUtc().toIso8601String();
    DateTime past(int daysAgo, int hour, int minute) =>
        localMomentDaysAgo(daysAgo, hour, minute, now: localNow);

    final DateTime twoDaysAgo = past(2, 10, 15);
    final DateTime threeDaysAgo = past(3, 17, 20);

    final List<_SessionSpec> specs = <_SessionSpec>[
      const _SessionSpec(
        'sess-demo-0',
        'trek-wugong-demo',
        'wugongshan-classic',
        0,
        9,
        25,
        'tag-work',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-1',
        'trek-wugong-demo',
        'wugongshan-classic',
        1,
        20,
        48,
        'tag-read',
        1,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-2',
        'trek-wugong-demo',
        'wugongshan-classic',
        2,
        9,
        25,
        'tag-work',
        0,
        TimerMode.countup,
      ),
      const _SessionSpec(
        'sess-demo-3',
        'trek-fuji-paused',
        'fuji-yoshida',
        3,
        21,
        42,
        'tag-study',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-4',
        'trek-xiangshan-done',
        'xiangshan-loop',
        4,
        15,
        60,
        'tag-write',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-5',
        'trek-xiangshan-done',
        'xiangshan-loop',
        6,
        10,
        60,
        'tag-work',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-6',
        'trek-gedisi-done',
        'xiangshan-loop',
        9,
        9,
        45,
        'tag-study',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-7',
        'trek-gedisi-done',
        'xiangshan-loop',
        11,
        14,
        55,
        'tag-read',
        1,
        TimerMode.countup,
      ),
      const _SessionSpec(
        'sess-demo-8',
        'trek-gedisi-done',
        'xiangshan-loop',
        14,
        10,
        40,
        'tag-work',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-9',
        'trek-gedisi-done',
        'xiangshan-loop',
        18,
        20,
        35,
        'tag-write',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-10',
        'trek-gedisi-done',
        'xiangshan-loop',
        23,
        9,
        50,
        'tag-study',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-11',
        'trek-gedisi-done',
        'xiangshan-loop',
        29,
        16,
        30,
        'tag-explore',
        0,
        TimerMode.countup,
      ),
      const _SessionSpec(
        'sess-demo-12',
        'trek-gedisi-done',
        'xiangshan-loop',
        35,
        10,
        65,
        'tag-work',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-13',
        'trek-gedisi-done',
        'xiangshan-loop',
        44,
        21,
        45,
        'tag-read',
        0,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-14',
        'trek-gedisi-done',
        'xiangshan-loop',
        56,
        9,
        75,
        'tag-study',
        1,
        TimerMode.countdown,
      ),
      const _SessionSpec(
        'sess-demo-15',
        'trek-gedisi-done',
        'xiangshan-loop',
        72,
        11,
        50,
        'tag-work',
        0,
        TimerMode.countup,
      ),
    ];

    final Map<String, double> totalMetersByRoute = <String, double>{
      for (final Route route in _catalog.routes) route.id: route.totalMeters,
    };

    final List<FocusSession> rawSessions = <FocusSession>[];
    for (final _SessionSpec spec in specs) {
      final DateTime start = past(spec.daysAgo, spec.hour, 0);
      final DateTime end = past(spec.daysAgo, spec.hour, spec.minutes);
      final double effSec = spec.minutes * 60.0;
      rawSessions.add(
        FocusSession(
          id: spec.id,
          trekId: spec.trekId,
          routeId: spec.routeId,
          startedAt: iso(start),
          endedAt: iso(end),
          effectiveSeconds: effSec,
          metersEarned: spec.minutes * 100.0,
          pauseSeconds: 0,
          distractSeconds: spec.distractCount * 24.0,
          distractCount: spec.distractCount,
          convertRate: ConvertRate.rate100,
          tagId: spec.tagId,
          timerMode: spec.timerMode,
          plannedSeconds: spec.timerMode == TimerMode.countdown ? effSec : null,
        ),
      );
    }

    // 同一路线里程累计受路线总里程约束（与真实结算一致）；超出部分记 0 米。
    final List<FocusSession> sessions =
        TrekAggregateRebuilder.clampSessionMeters(
          sessions: rawSessions,
          routeTotalMetersById: totalMetersByRoute,
        );

    final Map<String, int> dailyMinutes = <String, int>{};
    for (final FocusSession session in sessions) {
      final String key = sessionDateKey(
        endedAt: session.endedAt,
        startedAt: session.startedAt,
      );
      final int minutes = const TrekProgressEngine().sessionMinutes(session);
      dailyMinutes.update(key, (int v) => v + minutes, ifAbsent: () => minutes);
    }

    final List<Trek> treks = <Trek>[
      Trek(
        id: 'trek-wugong-demo',
        routeId: 'wugongshan-classic',
        status: TrekStatus.active,
        walkedMeters: 9800,
        focusSecondsTotal: 5880,
        distractionCount: 1,
        abandonCount: 0,
        startedAt: iso(twoDaysAgo),
        updatedAt: nowIso,
        hitMilestoneIndices: const <int>[0],
      ),
      Trek(
        id: 'trek-fuji-paused',
        routeId: 'fuji-yoshida',
        status: TrekStatus.paused,
        walkedMeters: 4200,
        focusSecondsTotal: 2520,
        distractionCount: 0,
        abandonCount: 0,
        startedAt: iso(threeDaysAgo),
        updatedAt: iso(twoDaysAgo),
        hitMilestoneIndices: const <int>[0],
      ),
      Trek(
        id: 'trek-xiangshan-done',
        routeId: 'xiangshan-loop',
        status: TrekStatus.finished,
        walkedMeters: 12000,
        focusSecondsTotal: 7200,
        distractionCount: 0,
        abandonCount: 0,
        startedAt: iso(past(6, 9, 0)),
        updatedAt: iso(past(4, 16, 0)),
        finishedAt: iso(past(4, 16, 0)),
        hitMilestoneIndices: const <int>[0, 1, 2, 3],
      ),
      Trek(
        id: 'trek-gedisi-done',
        routeId: 'xiangshan-loop',
        status: TrekStatus.finished,
        walkedMeters: 10000,
        focusSecondsTotal: 6000,
        distractionCount: 2,
        abandonCount: 0,
        startedAt: iso(past(72, 11, 0)),
        updatedAt: iso(past(9, 9, 45)),
        finishedAt: iso(past(9, 9, 45)),
        hitMilestoneIndices: const <int>[0, 1, 2],
      ),
    ];

    // trek 聚合列是 sessions 的派生缓存：按唯一规则重建，避免两套累计互相打脸。
    final List<Trek> derivedTreks = TrekAggregateRebuilder.rebuild(
      treks: treks,
      sessions: sessions,
      routeTotalMetersById: totalMetersByRoute,
    );

    late final SeedSummary summary;
    await _db.transaction(() async {
      // 只清「内容表」：app_state / app_settings / unlocked_routes（权益）保留。
      for (final TableInfo<Table, dynamic> table in _db.allTables) {
        if (!AppDatabase.contentTableNames.contains(table.actualTableName)) {
          continue;
        }
        await _db.delete(table).go();
      }
      await _db.ensureSingletonRows();

      await AppStateRepository(_db).resetUserState(
        hasSeenOnboarding: hasSeenOnboarding,
        streakDays: 5,
        lastActiveDate: todayKey(now: localNow),
      );
      await AppStateRepository(
        _db,
      ).setSeededAt(localNow.toUtc().toIso8601String());
      await TrekRepository(_db).insertAll(derivedTreks);
      await SessionRepository(_db).insertAll(sessions);
      await FocusTagRepository(_db).insertAll(_catalog.focusTags);
      // 权益表不动：解锁路线只存付费解锁（免费路线由 RouteAccess 按 priceType 覆盖）。

      summary = SeedSummary(
        sessions: sessions.length,
        treks: treks.length,
        activeTreks: derivedTreks
            .where((Trek t) => t.status == TrekStatus.active)
            .length,
        pausedTreks: derivedTreks
            .where((Trek t) => t.status == TrekStatus.paused)
            .length,
        finishedTreks: derivedTreks
            .where((Trek t) => t.status == TrekStatus.finished)
            .length,
        focusTags: _catalog.focusTags.length,
        unlockedRoutes: 0,
        streakDays: 5,
        dailyMinutesByDate: dailyMinutes,
      );
    });
    return summary;
  }

  /// 首启铺底：仅在「从未初始化」时执行，绝不清空已有数据。
  ///
  /// 判据是安装级标记 `app_state.seeded_at`，而不是「业务表是否为空」——
  /// 用户可能只用了日程/日记、清空过数据，这些都会让「空」与「首启」脱钩。
  Future<SeedSummary?> seedIfEmpty({
    required DateTime now,
    bool hasSeenOnboarding = false,
  }) async {
    final AppStateRepository repo = AppStateRepository(_db);
    final AppStateData state = await repo.get();
    if (state.seededAt != null) {
      // 已初始化：只补引导标记，不碰任何内容。
      if (hasSeenOnboarding && !state.hasSeenOnboarding) {
        await repo.setHasSeenOnboarding(true);
      }
      return null;
    }
    return seed(now: now, hasSeenOnboarding: hasSeenOnboarding);
  }

  /// 设置页「重置 demo 数据」：重建演示内容，保留权益与用户设置。
  Future<SeedSummary> resetDemoData({required DateTime now}) =>
      seed(now: now, hasSeenOnboarding: true);
}

class _SessionSpec {
  const _SessionSpec(
    this.id,
    this.trekId,
    this.routeId,
    this.daysAgo,
    this.hour,
    this.minutes,
    this.tagId,
    this.distractCount,
    this.timerMode,
  );

  final String id;
  final String trekId;
  final String routeId;
  final int daysAgo;
  final int hour;
  final int minutes;
  final String tagId;
  final int distractCount;
  final TimerMode timerMode;
}
