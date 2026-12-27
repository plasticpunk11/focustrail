import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/journal_stats_aggregator.dart';
import 'package:focustrail_flutter/domain/services/route_access.dart';
import 'package:focustrail_flutter/domain/services/trek_progress_engine.dart';

String _iso(DateTime value) => value.toUtc().toIso8601String();

Trek _trek({
  required String id,
  required String routeId,
  TrekStatus status = TrekStatus.finished,
  double walkedMeters = 1000,
  double focusSeconds = 600,
  String? finishedAt,
}) {
  final DateTime timestamp = DateTime.utc(2026, 12, 27, 10);
  return Trek(
    id: id,
    routeId: routeId,
    status: status,
    walkedMeters: walkedMeters,
    focusSecondsTotal: focusSeconds,
    distractionCount: 0,
    abandonCount: 0,
    startedAt: _iso(timestamp),
    updatedAt: _iso(timestamp),
    finishedAt: status == TrekStatus.finished
        ? (finishedAt ?? _iso(timestamp))
        : null,
    hitMilestoneIndices: const <int>[],
  );
}

FocusSession _session({
  required String id,
  required String routeId,
  required DateTime endedAt,
  double effectiveSeconds = 900,
  double metersEarned = 1500,
}) => FocusSession(
  id: id,
  trekId: 'trek-$id',
  routeId: routeId,
  startedAt: _iso(
    endedAt.subtract(Duration(seconds: effectiveSeconds.round())),
  ),
  endedAt: _iso(endedAt),
  effectiveSeconds: effectiveSeconds,
  metersEarned: metersEarned,
  pauseSeconds: 0,
  distractSeconds: 0,
  distractCount: 0,
  convertRate: ConvertRate.rate100,
);

Route _route(String id, double distanceKm) => Route(
  id: id,
  name: id,
  englishName: id,
  region: 'region',
  country: 'country',
  mountainRange: '',
  themes: const <String>[],
  difficulty: 1,
  distanceKm: distanceKm,
  elevationGainM: 0,
  daysSuggested: 1,
  coverImage: 'cover.png',
  priceType: RoutePriceType.free,
  intro: '',
  bestSeason: '',
  disclaimer: '',
  coordinates: const <LatLngPoint>[],
  milestones: const <Milestone>[],
);

void main() {
  const TrekProgressEngine progress = TrekProgressEngine();
  const JournalStatsAggregator aggregator = JournalStatsAggregator();

  group('漫游统计口径隔离', () {
    test('RouteAccess.completedRouteIds 过滤 roam: 前缀', () {
      final List<Trek> treks = <Trek>[
        _trek(id: 'official', routeId: 'wugongshan-classic'),
        _trek(id: 'roam-1', routeId: 'roam:paris:seed-a'),
        _trek(id: 'roam-2', routeId: 'roam:kyoto:seed-b'),
        _trek(
          id: 'active-roam',
          routeId: 'roam:paris:seed-c',
          status: TrekStatus.active,
        ),
      ];
      expect(RouteAccess.completedRouteIds(treks), <String>{
        'wugongshan-classic',
      });
    });

    test('TrekProgressEngine.completedTreks 过滤 roam: 并保留官方排序', () {
      final List<Trek> treks = <Trek>[
        _trek(
          id: 'official-a',
          routeId: 'wugongshan-classic',
          finishedAt: '2026-12-20T10:00:00.000Z',
        ),
        _trek(
          id: 'roam-a',
          routeId: 'roam:paris:seed-a',
          finishedAt: '2026-12-27T10:00:00.000Z',
        ),
        _trek(
          id: 'official-b',
          routeId: 'xiangshan-loop',
          finishedAt: '2026-12-25T10:00:00.000Z',
        ),
      ];
      expect(
        progress.completedTreks(treks).map((Trek t) => t.id).toList(),
        <String>['official-b', 'official-a'],
      );
    });

    test('漫游计入里程/专注/连续天数，不计入完成路线数与重复次数', () {
      final DateTime day1 = DateTime(2026, 12, 26, 10);
      final DateTime day2 = DateTime(2026, 12, 27, 10);
      final JournalAchievementStats stats = aggregator.aggregate(
        treks: <Trek>[
          _trek(
            id: 'official-1',
            routeId: 'wugongshan-classic',
            walkedMeters: 2000,
            focusSeconds: 600,
          ),
          _trek(
            id: 'roam-1',
            routeId: 'roam:paris:seed-a',
            walkedMeters: 1500,
            focusSeconds: 900,
          ),
          _trek(
            id: 'roam-2',
            routeId: 'roam:paris:seed-b',
            walkedMeters: 1500,
            focusSeconds: 900,
          ),
        ],
        sessions: <FocusSession>[
          _session(
            id: 's-official',
            routeId: 'wugongshan-classic',
            endedAt: day1,
            effectiveSeconds: 600,
            metersEarned: 1000,
          ),
          _session(
            id: 's-roam-1',
            routeId: 'roam:paris:seed-a',
            endedAt: day2,
            effectiveSeconds: 900,
            metersEarned: 1500,
          ),
          _session(
            id: 's-roam-2',
            routeId: 'roam:paris:seed-b',
            endedAt: day2,
            effectiveSeconds: 900,
            metersEarned: 1500,
          ),
        ],
        routes: <Route>[
          _route('wugongshan-classic', 5),
          _route('roam:paris:seed-a', 1.5),
        ],
      );

      expect(stats.completedRoutesCount, 1);
      expect(stats.maxRouteRepeat, 1);
      expect(stats.singleRunRouteDone, isFalse);
      expect(stats.walkedKm, 5);
      expect(stats.focusSessions, 3);
      expect(stats.effectiveMinutesTotal, 40);
      expect(stats.streakDays, 2);
      expect(stats.activeDaysIn7, 2);
    });

    test('TrekProgressEngine 总里程/总专注/每日分钟包含漫游', () {
      final List<Trek> treks = <Trek>[
        _trek(
          id: 'official',
          routeId: 'wugongshan-classic',
          walkedMeters: 2000,
        ),
        _trek(
          id: 'roam',
          routeId: 'roam:paris:seed-a',
          walkedMeters: 1500,
          focusSeconds: 900,
        ),
      ];
      expect(progress.totalWalkedMeters(treks), 3500);
      expect(progress.totalFocusSeconds(treks), 1500);

      final DateTime endedAt = DateTime(2026, 12, 27, 10);
      final Map<String, int> daily = progress.deriveDailyMinutes(<FocusSession>[
        _session(
          id: 's-roam',
          routeId: 'roam:paris:seed-a',
          endedAt: endedAt,
          effectiveSeconds: 900,
        ),
      ]);
      expect(daily.values.single, 15);
    });
  });
}
