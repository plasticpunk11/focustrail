import 'package:drift/drift.dart';

import '../../core/utils/date_key.dart';
import '../../domain/models/app_state_data.dart';
import '../../domain/models/catalog.dart';
import '../../domain/models/encounter.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/journal_entry.dart';
import '../../domain/models/route.dart';
import '../../domain/models/trek.dart';
import '../../domain/models/trip_photo.dart';
import '../../domain/services/trek_aggregate_rebuilder.dart';
import '../../domain/services/trek_progress_engine.dart';
import '../database/app_database.dart';
import '../repositories/app_state_repository.dart';
import '../repositories/encounter_repository.dart';
import '../repositories/focus_tag_repository.dart';
import '../repositories/journal_repository.dart';
import '../repositories/photo_repository.dart';
import '../repositories/session_repository.dart';
import '../repositories/trek_repository.dart';
import '../repositories/unlock_repository.dart';

/// seed 结果摘要（供断言与日志）。
class SeedSummary {
  const SeedSummary({
    required this.sessions,
    required this.treks,
    required this.activeTreks,
    required this.pausedTreks,
    required this.finishedTreks,
    required this.encounters,
    required this.journals,
    required this.photos,
    required this.focusTags,
    required this.unlockedRoutes,
    required this.souvenirs,
    required this.streakDays,
    required this.dailyMinutesByDate,
  });

  final int sessions;
  final int treks;
  final int activeTreks;
  final int pausedTreks;
  final int finishedTreks;
  final int encounters;
  final int journals;
  final int photos;
  final int focusTags;
  final int unlockedRoutes;
  final int souvenirs;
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        'gedisi-canyon',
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
        routeId: 'gedisi-canyon',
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

    final List<UnlockedEncounter> encounters = <UnlockedEncounter>[
      UnlockedEncounter(
        encounterId: 'enc-xiangshan-1',
        routeId: 'xiangshan-loop',
        obtainedAt: iso(past(6, 10, 45)),
        focusSecondsAtUnlock: 2700,
      ),
      UnlockedEncounter(
        encounterId: 'enc-xiangshan-2',
        routeId: 'xiangshan-loop',
        obtainedAt: iso(past(4, 15, 35)),
        focusSecondsAtUnlock: 5400,
      ),
      UnlockedEncounter(
        encounterId: 'enc-xiangshan-3',
        routeId: 'xiangshan-loop',
        obtainedAt: iso(past(4, 16, 0)),
        focusSecondsAtUnlock: 7200,
      ),
      UnlockedEncounter(
        encounterId: 'enc-gedisi-1',
        routeId: 'gedisi-canyon',
        obtainedAt: iso(past(14, 10, 40)),
        focusSecondsAtUnlock: 3200,
      ),
      UnlockedEncounter(
        encounterId: 'enc-gedisi-2',
        routeId: 'gedisi-canyon',
        obtainedAt: iso(past(9, 9, 45)),
        focusSecondsAtUnlock: 6000,
      ),
    ];

    final List<JournalEntry> journals = <JournalEntry>[
      JournalEntry(
        id: 'journal-demo-1',
        routeId: 'wugongshan-classic',
        title: '发云界的晨雾与草甸脊线', // i18n-ignore: demo 种子内容
        content:
            '今天连续专注了 50 分钟，轨迹正好越过龙山村后的竹林陡坡，踏上发云界的起伏草甸。屏幕里走完 5 公里的时候，刚好合上书页喝完一杯热茶，这种把注意力变成真实海拔爬升的感觉很安静、也很踏实。', // i18n-ignore: demo 种子内容
        mood: '沉静心流', // i18n-ignore: demo 种子内容
        weather: '山脊薄雾', // i18n-ignore: demo 种子内容
        createdAt: iso(twoDaysAgo),
      ),
      JournalEntry(
        id: 'journal-demo-2',
        routeId: 'xiangshan-loop',
        title: '西山松林的一日轻穿越', // i18n-ignore: demo 种子内容
        content:
            '用两段深度工作走完了香八拉全线 12 公里。穿过好汉坡和打鹰洼的时候把手机彻底放到一边，结束时基地柜子里多了第一枚「西山松果刻章」，像是替今天忙碌的下午留下一枚实体邮戳。', // i18n-ignore: demo 种子内容
        mood: '充实舒展', // i18n-ignore: demo 种子内容
        weather: '晴朗微风', // i18n-ignore: demo 种子内容
        createdAt: iso(threeDaysAgo),
      ),
      JournalEntry(
        id: 'journal-demo-3',
        routeId: 'fuji-yoshida',
        title: '五合目夜色下的断点扎营', // i18n-ignore: demo 种子内容
        content:
            '在海拔 2305 米林线边缘停了下来，走完 4.2 公里。虽然没有一口气爬到七合目，但把断点留在火山砾石坡上，明天打开电脑就能从原地继续向上。', // i18n-ignore: demo 种子内容
        mood: '从容蓄力', // i18n-ignore: demo 种子内容
        weather: '星夜清寒', // i18n-ignore: demo 种子内容
        createdAt: iso(past(1, 22, 0)),
      ),
    ];

    final List<TripPhoto> photos = <TripPhoto>[
      TripPhoto(
        id: 'photo-demo-1',
        routeId: 'wugongshan-classic',
        imageUrl: 'assets/images/route_wugongshan_1795256401142.jpg',
        caption: '发云界向金顶延伸的高山草甸脊线，风把云海吹开一道光。', // i18n-ignore: demo 种子内容
        locationLabel: '江西 · 武功山发云界', // i18n-ignore: demo 种子内容
        elevationM: 1620,
        takenAt: iso(twoDaysAgo),
      ),
      TripPhoto(
        id: 'photo-demo-2',
        routeId: 'xiangshan-loop',
        imageUrl: 'assets/images/route_pilgrim_valley_1795256400874.jpg',
        caption: '穿过西山松林防火道时看到的安静山谷，秋叶把石阶铺得很软。', // i18n-ignore: demo 种子内容
        locationLabel: '北京 · 香八拉北线', // i18n-ignore: demo 种子内容
        elevationM: 520,
        takenAt: iso(threeDaysAgo),
      ),
      TripPhoto(
        id: 'photo-demo-3',
        routeId: 'fuji-yoshida',
        imageUrl: 'assets/images/route_alpine_snow_1795256401267.jpg',
        caption: '林线之上的火山砾石坡与远处的雪线轮廓，静待黎明御来光。', // i18n-ignore: demo 种子内容
        locationLabel: '山梨 · 富士吉田线五合目', // i18n-ignore: demo 种子内容
        elevationM: 2390,
        takenAt: iso(past(1, 18, 0)),
      ),
      TripPhoto(
        id: 'photo-demo-4',
        routeId: 'gedisi-canyon',
        imageUrl: 'assets/images/splash_mist_forest_1795256401111.jpg',
        caption: '折多山背后的冷杉谷地，雾气漫过木桥时的寂静时刻。', // i18n-ignore: demo 种子内容
        locationLabel: '川西 · 格底斯峡谷', // i18n-ignore: demo 种子内容
        elevationM: 3210,
        takenAt: iso(past(5, 16, 0)),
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
      await EncounterRepository(_db).insertAll(encounters);
      await JournalRepository(_db).insertAll(journals);
      await PhotoRepository(_db).insertAll(photos);
      await FocusTagRepository(_db).insertAll(_catalog.focusTags);
      // 权益表不动：解锁路线只存付费解锁（免费路线由 RouteAccess 按 priceType 覆盖）。
      await UnlockRepository(_db).replaceSouvenirIds(const <String>[
        'souvenir-xiangshan',
        'souvenir-gedisi',
      ]);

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
        encounters: encounters.length,
        journals: journals.length,
        photos: photos.length,
        focusTags: _catalog.focusTags.length,
        unlockedRoutes: 0,
        souvenirs: 2,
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
