import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/domain/services/journal_achievement_defs.dart';
import 'package:focustrail_flutter/domain/services/journal_stats_aggregator.dart';

String _iso(DateTime value) => value.toUtc().toIso8601String();

FocusSession _session({
  required String id,
  required DateTime endedAt,
  DateTime? startedAt,
  double effectiveSeconds = 3600,
  double metersEarned = 0,
  int distractCount = 0,
  String routeId = 'route-a',
}) {
  return FocusSession(
    id: id,
    trekId: 'trek-$id',
    routeId: routeId,
    startedAt: _iso(
      startedAt ??
          endedAt.subtract(Duration(seconds: effectiveSeconds.round())),
    ),
    endedAt: _iso(endedAt),
    effectiveSeconds: effectiveSeconds,
    metersEarned: metersEarned,
    pauseSeconds: 0,
    distractSeconds: distractCount == 0 ? 0 : 30,
    distractCount: distractCount,
    convertRate: ConvertRate.rate100,
  );
}

Trek _trek({
  required String id,
  required String routeId,
  required double walkedMeters,
  TrekStatus status = TrekStatus.finished,
}) {
  final DateTime timestamp = DateTime.utc(2026, 1, 1);
  return Trek(
    id: id,
    routeId: routeId,
    status: status,
    walkedMeters: walkedMeters,
    focusSecondsTotal: 0,
    distractionCount: 0,
    abandonCount: 0,
    startedAt: _iso(timestamp),
    updatedAt: _iso(timestamp),
    finishedAt: status == TrekStatus.finished ? _iso(timestamp) : null,
    hitMilestoneIndices: const <int>[],
  );
}

Route _route(String id, double distanceKm) {
  return Route(
    id: id,
    name: id,
    englishName: id,
    region: 'region',
    country: 'country',
    mountainRange: 'range',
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
}

TripData _trip(String id) {
  return TripData(
    id: id,
    title: id,
    location: '',
    regionTag: '',
    coordinates: '',
    weatherNote: '',
    dayNumber: '',
    dateLabel: '',
    stampMain: '',
    stampSub: '',
    routeDistance: '',
    routeStops: const <JournalRouteStop>[],
    mapTowns: const <JournalMapTown>[],
    mapTerrain: TripMapTerrain.alpine,
    highlightsTitle: '',
    highlights: const <String>[],
    schedule: const <JournalScheduleItem>[],
    editorialHeading: '',
    editorialProse: '',
    minimalCaption: '',
    stickyQuote: '',
    tornNote: '',
    ticketTitle: '',
    ticketNo: '',
    photos: const <JournalTripPhoto>[],
  );
}

JournalPhotoElement _photo(String id) {
  return JournalPhotoElement(
    id: id,
    x: 0,
    y: 0,
    width: 100,
    rotation: 0,
    zIndex: 1,
    src: 'photo.png',
    alt: '',
    caption: '',
    frameStyle: JournalPhotoFrameStyle.polaroid,
    tapeStyle: JournalTapeStyle.yellowDots,
    height: 100,
  );
}

SavedJournalPage _page({
  required String id,
  required String tripId,
  int photoCount = 0,
}) {
  final DateTime timestamp = DateTime.utc(2026, 1, 1);
  return SavedJournalPage(
    id: id,
    trip: _trip(tripId),
    templateId: JournalTemplateId.routeGuide,
    styleVariant: 0,
    paperStyle: JournalPaperStyle.creamDots,
    fontStyle: JournalFontStyle.handwriting,
    elements: <JournalElement>[
      for (int i = 0; i < photoCount; i += 1) _photo('$id-photo-$i'),
    ],
    strokes: const <JournalBrushStroke>[],
    savedAt: _iso(timestamp),
    updatedAt: _iso(timestamp),
  );
}

void main() {
  const aggregator = JournalStatsAggregator();

  group('empty aggregate', () {
    test('all real and creative values start at zero', () {
      final stats = aggregator.aggregate();
      expect(stats.focusSessions, 0);
      expect(stats.effectiveMinutesTotal, 0);
      expect(stats.maxSingleMinutes, 0);
      expect(stats.zeroDistractSessions, 0);
      expect(stats.maxZeroDistractSingleMinutes, 0);
      expect(stats.maxDailyMinutes, 0);
      expect(stats.streakDays, 0);
      expect(stats.activeDaysIn7, 0);
      expect(stats.hasDawnSession, isFalse);
      expect(stats.hasNightSession, isFalse);
      expect(stats.completedRoutesCount, 0);
      expect(stats.walkedKm, 0);
      expect(stats.maxRouteRepeat, 0);
      expect(stats.singleRunRouteDone, isFalse);
      expect(stats.savedPageCount, 0);
      expect(stats.distinctSavedTripCount, 0);
      expect(stats.savedPhotoCount, 0);
      expect(stats.remixCount, 0);
      expect(stats.usedTemplates, isEmpty);
      expect(stats.strokeCountTotal, 0);
      expect(stats.stickerAddCount, 0);
      expect(stats.frameChangeCount, 0);
      expect(stats.exportCount, 0);

      for (final evaluation in evaluateAllJournalAchievements(stats)) {
        expect(evaluation.current, 0, reason: evaluation.id);
        expect(evaluation.unlocked, isFalse, reason: evaluation.id);
      }
    });
  });

  group('focus aggregation', () {
    test('sessions, total minutes, max single and zero-distract count', () {
      final stats = aggregator.aggregate(
        sessions: <FocusSession>[
          _session(
            id: 'a',
            endedAt: DateTime(2026, 6, 1, 10),
            effectiveSeconds: 30 * 60,
          ),
          _session(
            id: 'b',
            endedAt: DateTime(2026, 6, 1, 12),
            effectiveSeconds: 50 * 60,
            distractCount: 2,
          ),
          _session(
            id: 'c',
            endedAt: DateTime(2026, 6, 2, 10),
            effectiveSeconds: 70 * 60,
          ),
        ],
      );

      expect(stats.focusSessions, 3);
      expect(stats.effectiveMinutesTotal, 150);
      expect(stats.maxSingleMinutes, 70);
      expect(stats.zeroDistractSessions, 2);
      expect(stats.maxZeroDistractSingleMinutes, 70);
    });

    test('one 90-minute zero-distract session unlocks NO.05', () {
      final stats = aggregator.aggregate(
        sessions: <FocusSession>[
          _session(
            id: 'long-distracted',
            endedAt: DateTime(2026, 6, 1, 10),
            effectiveSeconds: 100 * 60,
            distractCount: 1,
          ),
          _session(
            id: 'zero-short',
            endedAt: DateTime(2026, 6, 2, 10),
            effectiveSeconds: 60 * 60,
          ),
          _session(
            id: 'zero-long',
            endedAt: DateTime(2026, 6, 3, 10),
            effectiveSeconds: 90 * 60,
          ),
        ],
      );
      final evaluation = evaluateJournalAchievement('ach-ninety-zen', stats);
      expect(evaluation.unlocked, isTrue);
      expect(evaluation.current, 90);
    });

    test('two sessions cannot be combined for NO.05', () {
      final stats = aggregator.aggregate(
        sessions: <FocusSession>[
          _session(
            id: 'a',
            endedAt: DateTime(2026, 6, 1, 10),
            effectiveSeconds: 60 * 60,
          ),
          _session(
            id: 'b',
            endedAt: DateTime(2026, 6, 1, 12),
            effectiveSeconds: 60 * 60,
          ),
        ],
      );
      expect(stats.effectiveMinutesTotal, 120);
      expect(stats.maxZeroDistractSingleMinutes, 60);
      expect(
        evaluateJournalAchievement('ach-ninety-zen', stats).unlocked,
        isFalse,
      );
    });
  });

  group('local calendar days', () {
    test('cross-midnight effective time is split by actual local duration', () {
      final stats = aggregator.aggregate(
        sessions: <FocusSession>[
          _session(
            id: 'cross-midnight',
            startedAt: DateTime(2026, 6, 1, 23, 30),
            endedAt: DateTime(2026, 6, 2, 0, 30),
            effectiveSeconds: 120 * 60,
          ),
        ],
      );

      expect(stats.effectiveMinutesTotal, 120);
      expect(stats.maxDailyMinutes, 60);
      expect(stats.streakDays, 2);
      expect(stats.activeDaysIn7, 2);
    });

    test('a same-day session remains assigned to its local end day', () {
      final stats = aggregator.aggregate(
        sessions: <FocusSession>[
          _session(
            id: 'same-day',
            startedAt: DateTime(2026, 6, 1, 9),
            endedAt: DateTime(2026, 6, 1, 10),
            effectiveSeconds: 60 * 60,
          ),
        ],
      );
      expect(stats.maxDailyMinutes, 60);
      expect(stats.streakDays, 1);
    });

    test(
      'activeDaysIn7 is the maximum over any rolling seven calendar days',
      () {
        final List<DateTime> activeDates = <DateTime>[
          DateTime(2026, 1, 3, 10),
          DateTime(2026, 1, 4, 10),
          DateTime(2026, 1, 5, 10),
          DateTime(2026, 1, 8, 10),
          DateTime(2026, 1, 9, 10),
        ];
        final stats = aggregator.aggregate(
          sessions: <FocusSession>[
            for (int i = 0; i < activeDates.length; i += 1)
              _session(id: 'd$i', endedAt: activeDates[i]),
          ],
        );

        // Jan 3 through Jan 9 is seven natural days and contains five active
        // dates; neither fixed calendar week contains all five.
        expect(stats.activeDaysIn7, 5);
        expect(
          evaluateJournalAchievement('ach-five-days-week', stats).unlocked,
          isTrue,
        );
      },
    );

    test('streakDays is the longest historical run, not the current run', () {
      final List<DateTime> dates = <DateTime>[
        for (int day = 1; day <= 3; day += 1) DateTime(2026, 1, day, 10),
        for (int day = 10; day <= 16; day += 1) DateTime(2026, 1, day, 10),
        DateTime(2026, 2, 1, 10),
        DateTime(2026, 2, 2, 10),
      ];
      final stats = aggregator.aggregate(
        sessions: <FocusSession>[
          for (int i = 0; i < dates.length; i += 1)
            _session(id: 's$i', endedAt: dates[i]),
        ],
      );
      expect(stats.streakDays, 7);
      expect(
        evaluateJournalAchievement('ach-seven-day-streak', stats).unlocked,
        isTrue,
      );
    });

    test('dawn uses local end time 05:00 inclusive to 08:00 exclusive', () {
      expect(
        aggregator
            .aggregate(
              sessions: <FocusSession>[
                _session(id: 'dawn-start', endedAt: DateTime(2026, 6, 1, 5)),
              ],
            )
            .hasDawnSession,
        isTrue,
      );
      expect(
        aggregator
            .aggregate(
              sessions: <FocusSession>[
                _session(
                  id: 'dawn-last-minute',
                  endedAt: DateTime(2026, 6, 1, 7, 59),
                ),
              ],
            )
            .hasDawnSession,
        isTrue,
      );
      final endedAtEight = aggregator.aggregate(
        sessions: <FocusSession>[
          _session(
            id: 'not-dawn',
            startedAt: DateTime(2026, 6, 1, 7),
            endedAt: DateTime(2026, 6, 1, 8),
          ),
        ],
      );
      expect(endedAtEight.hasDawnSession, isFalse);
    });

    test('night uses local end time 22:00 through 02:00 exclusive', () {
      expect(
        aggregator
            .aggregate(
              sessions: <FocusSession>[
                _session(id: 'night', endedAt: DateTime(2026, 6, 1, 22)),
              ],
            )
            .hasNightSession,
        isTrue,
      );
      expect(
        aggregator
            .aggregate(
              sessions: <FocusSession>[
                _session(
                  id: 'night-last-minute',
                  endedAt: DateTime(2026, 6, 1, 1, 59),
                ),
              ],
            )
            .hasNightSession,
        isTrue,
      );
      expect(
        aggregator
            .aggregate(
              sessions: <FocusSession>[
                _session(
                  id: 'not-night',
                  startedAt: DateTime(2026, 6, 1, 1),
                  endedAt: DateTime(2026, 6, 1, 2),
                ),
              ],
            )
            .hasNightSession,
        isFalse,
      );
    });
  });

  group('route aggregation', () {
    test('finished Treks determine unique routes and maximum repeat', () {
      final stats = aggregator.aggregate(
        treks: <Trek>[
          _trek(id: 'a1', routeId: 'a', walkedMeters: 1000),
          _trek(id: 'a2', routeId: 'a', walkedMeters: 2000),
          _trek(id: 'b1', routeId: 'b', walkedMeters: 3000),
          _trek(
            id: 'a-active',
            routeId: 'a',
            walkedMeters: 4000,
            status: TrekStatus.active,
          ),
          _trek(
            id: 'c-paused',
            routeId: 'c',
            walkedMeters: 5000,
            status: TrekStatus.paused,
          ),
        ],
      );

      expect(stats.completedRoutesCount, 2);
      expect(stats.maxRouteRepeat, 2);
      expect(stats.walkedKm, 15);
    });

    test('walkedKm only sums Trek meters, never session meters twice', () {
      final stats = aggregator.aggregate(
        treks: <Trek>[_trek(id: 'a1', routeId: 'a', walkedMeters: 1000)],
        sessions: <FocusSession>[
          _session(
            id: 's1',
            endedAt: DateTime(2026, 6, 1, 10),
            metersEarned: 9000,
          ),
        ],
      );
      expect(stats.walkedKm, 1);
      expect(evaluateJournalAchievement('ach-hundred-km', stats).current, 1);
    });

    test('single-run requires one session at that route full distance', () {
      final routes = <Route>[_route('a', 5)];
      final split = aggregator.aggregate(
        routes: routes,
        sessions: <FocusSession>[
          _session(
            id: 'half-1',
            endedAt: DateTime(2026, 6, 1, 10),
            metersEarned: 3000,
          ),
          _session(
            id: 'half-2',
            endedAt: DateTime(2026, 6, 1, 11),
            metersEarned: 3000,
          ),
        ],
      );
      expect(split.singleRunRouteDone, isFalse);

      final exact = aggregator.aggregate(
        routes: routes,
        sessions: <FocusSession>[
          _session(
            id: 'full',
            routeId: 'a',
            endedAt: DateTime(2026, 6, 2, 10),
            metersEarned: 5000,
          ),
        ],
      );
      expect(exact.singleRunRouteDone, isTrue);
      expect(
        evaluateJournalAchievement('ach-route-single-run', exact).unlocked,
        isTrue,
      );

      final unknownRoute = aggregator.aggregate(
        routes: routes,
        sessions: <FocusSession>[
          _session(
            id: 'unknown',
            routeId: 'missing',
            endedAt: DateTime(2026, 6, 2, 10),
            metersEarned: 50000,
          ),
        ],
      );
      expect(unknownRoute.singleRunRouteDone, isFalse);
    });
  });

  group('pages and creative counters', () {
    test(
      'page counts use current pages, distinct trip IDs and photo elements',
      () {
        final stats = aggregator.aggregate(
          pages: <SavedJournalPage>[
            _page(id: 'p1', tripId: 'trip-a', photoCount: 6),
            _page(id: 'p2', tripId: 'trip-a', photoCount: 4),
            _page(id: 'p3', tripId: 'trip-b'),
          ],
          treks: <Trek>[
            _trek(id: 'a1', routeId: 'a', walkedMeters: 0),
            _trek(id: 'a2', routeId: 'a', walkedMeters: 0),
          ],
        );

        expect(stats.savedPageCount, 3);
        expect(stats.distinctSavedTripCount, 2);
        expect(stats.savedPhotoCount, 10);
        expect(evaluateJournalAchievement('ach-three-peaks', stats).current, 2);
        expect(
          evaluateJournalAchievement('ach-ten-photos', stats).unlocked,
          isTrue,
        );
        expect(
          evaluateJournalAchievement('ach-first-journal', stats).unlocked,
          isTrue,
        );
      },
    );

    test('deleting pages does not reduce persisted creative totals', () {
      const creative = JournalCreativeStats(
        remixCount: 4,
        usedTemplates: <JournalTemplateId>[
          JournalTemplateId.routeGuide,
          JournalTemplateId.filmDarkroom,
        ],
        strokeCountTotal: 10,
        stickerAddCount: 7,
        frameChangeCount: 5,
        exportCount: 3,
      );
      final pages = <SavedJournalPage>[_page(id: 'p1', tripId: 'trip-a')];
      final beforeDelete = aggregator.aggregate(
        pages: pages,
        creativeStats: creative,
      );
      final afterDelete = aggregator.aggregate(
        pages: const <SavedJournalPage>[],
        creativeStats: creative,
      );

      for (final stats in <JournalAchievementStats>[
        beforeDelete,
        afterDelete,
      ]) {
        expect(stats.remixCount, 4);
        expect(stats.usedTemplates, hasLength(2));
        expect(stats.strokeCountTotal, 10);
        expect(stats.stickerAddCount, 7);
        expect(stats.frameChangeCount, 5);
        expect(stats.exportCount, 3);
        expect(
          evaluateJournalAchievement('ach-ten-encounters', stats).unlocked,
          isTrue,
        );
        expect(
          evaluateJournalAchievement('ach-five-souvenirs', stats).unlocked,
          isTrue,
        );
      }

      expect(beforeDelete.savedPageCount, 1);
      expect(afterDelete.savedPageCount, 0);
      expect(
        evaluateJournalAchievement('ach-first-journal', afterDelete).unlocked,
        isFalse,
      );
    });

    test('convenience top-level aggregator has the same zero defaults', () {
      final stats = aggregateJournalStats();
      expect(stats.focusSessions, 0);
      expect(stats.savedPageCount, 0);
      expect(stats.exportCount, 0);
    });
  });
}
