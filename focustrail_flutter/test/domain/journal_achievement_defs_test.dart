import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/journal_achievement_ids.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/services/journal_achievement_defs.dart';
import 'package:focustrail_flutter/domain/services/journal_stats_aggregator.dart';

const Map<String, int> _expectedTargets = <String, int>{
  'ach-first-step': 1,
  'ach-ten-hours': 600,
  'ach-zero-distract': 5,
  'ach-fifty-minutes': 50,
  'ach-ninety-zen': 90,
  'ach-day-four-hours': 240,
  'ach-fifty-sessions': 50,
  'ach-three-day-streak': 3,
  'ach-seven-day-streak': 7,
  'ach-five-days-week': 5,
  'ach-dawn-focus': 1,
  'ach-night-focus': 1,
  'ach-first-finish': 1,
  'ach-three-peaks': 3,
  'ach-hundred-km': 100,
  'ach-route-revisit': 5,
  'ach-route-single-run': 1,
  'ach-five-routes': 5,
  'ach-thousand-km': 1000,
  'ach-ten-encounters': 10,
  'ach-five-souvenirs': 3,
  'ach-first-journal': 1,
  'ach-ten-journals': 10,
  'ach-ten-photos': 10,
};

JournalAchievementStats _unlockedStatsFor(String id) {
  return switch (id) {
    'ach-first-step' => const JournalAchievementStats(focusSessions: 2),
    'ach-ten-hours' => const JournalAchievementStats(
      effectiveMinutesTotal: 601,
    ),
    'ach-zero-distract' => const JournalAchievementStats(
      zeroDistractSessions: 6,
    ),
    'ach-fifty-minutes' => const JournalAchievementStats(maxSingleMinutes: 51),
    'ach-ninety-zen' => const JournalAchievementStats(
      maxZeroDistractSingleMinutes: 91,
    ),
    'ach-day-four-hours' => const JournalAchievementStats(maxDailyMinutes: 241),
    'ach-fifty-sessions' => const JournalAchievementStats(focusSessions: 51),
    'ach-three-day-streak' => const JournalAchievementStats(streakDays: 4),
    'ach-seven-day-streak' => const JournalAchievementStats(streakDays: 8),
    'ach-five-days-week' => const JournalAchievementStats(activeDaysIn7: 6),
    'ach-dawn-focus' => const JournalAchievementStats(hasDawnSession: true),
    'ach-night-focus' => const JournalAchievementStats(hasNightSession: true),
    'ach-first-finish' => const JournalAchievementStats(
      completedRoutesCount: 2,
    ),
    'ach-three-peaks' => const JournalAchievementStats(
      distinctSavedTripCount: 4,
    ),
    'ach-hundred-km' => const JournalAchievementStats(walkedKm: 101),
    'ach-route-revisit' => const JournalAchievementStats(maxRouteRepeat: 6),
    'ach-route-single-run' => const JournalAchievementStats(
      singleRunRouteDone: true,
    ),
    'ach-five-routes' => const JournalAchievementStats(completedRoutesCount: 6),
    'ach-thousand-km' => const JournalAchievementStats(walkedKm: 1001),
    'ach-ten-encounters' => const JournalAchievementStats(strokeCountTotal: 11),
    'ach-five-souvenirs' => const JournalAchievementStats(exportCount: 4),
    'ach-first-journal' => const JournalAchievementStats(savedPageCount: 2),
    'ach-ten-journals' => const JournalAchievementStats(savedPageCount: 11),
    'ach-ten-photos' => const JournalAchievementStats(savedPhotoCount: 11),
    _ => throw StateError('Missing positive fixture for $id'),
  };
}

void main() {
  group('24 achievement definitions', () {
    test('IDs, order, codes and targets match the frozen catalog', () {
      expect(kJournalAchievementDefinitions, hasLength(24));
      expect(
        kJournalAchievementDefinitions.map((d) => d.id).toList(),
        kJournalAchievementIds,
      );
      expect(
        kJournalAchievementDefinitions.map((d) => d.code).toList(),
        <String>[
          for (int i = 1; i <= 24; i += 1) 'NO.${i.toString().padLeft(2, '0')}',
        ],
      );

      for (final definition in kJournalAchievementDefinitions) {
        expect(definition.target, _expectedTargets[definition.id]);
        expect(definition.unit.wire, isNotEmpty);
        expect(definition.domain.wire, isNotEmpty);
        expect(definition.rhythm.wire, isNotEmpty);
        expect(definition.stampColor, startsWith('#'));
        expect(definition.stickerAssetId, definition.id);
        expect(
          definition.stickerAssetPath,
          'assets/journal/stickers/${definition.id}.png',
        );
      }

      expect(
        journalAchievementDefinitionById('ach-ten-encounters')!.metric,
        JournalAchievementMetric.strokeCount,
      );
      expect(journalAchievementDefinitionById('ach-five-souvenirs')!.target, 3);
      expect(
        journalAchievementDefinitionById('ach-five-souvenirs')!.metric,
        JournalAchievementMetric.exportCount,
      );
    });

    test('domains and rhythm groups retain their positions', () {
      final List<JournalAchievementDomain> domains =
          kJournalAchievementDefinitions.map((d) => d.domain).toList();
      expect(
        domains.sublist(0, 7),
        everyElement(JournalAchievementDomain.focus),
      );
      expect(
        domains.sublist(7, 12),
        everyElement(JournalAchievementDomain.rhythm),
      );
      expect(
        domains.sublist(12, 19),
        everyElement(JournalAchievementDomain.route),
      );
      expect(
        domains.sublist(19, 24),
        everyElement(JournalAchievementDomain.collection),
      );

      final Map<String, JournalAchievementRhythm> rhythms =
          <String, JournalAchievementRhythm>{
            for (final d in kJournalAchievementDefinitions) d.id: d.rhythm,
          };
      expect(rhythms['ach-first-step'], JournalAchievementRhythm.firstDay);
      expect(rhythms['ach-ten-hours'], JournalAchievementRhythm.firstMonth);
      expect(rhythms['ach-fifty-minutes'], JournalAchievementRhythm.firstWeek);
      expect(rhythms['ach-ninety-zen'], JournalAchievementRhythm.midTerm);
      expect(rhythms['ach-fifty-sessions'], JournalAchievementRhythm.longTerm);
      expect(
        rhythms['ach-ten-encounters'],
        JournalAchievementRhythm.firstMonth,
      );
      expect(rhythms['ach-five-souvenirs'], JournalAchievementRhythm.midTerm);
    });

    test('stable rewards are retained', () {
      final Map<String, String?> rewards = <String, String?>{
        for (final d in kJournalAchievementDefinitions) d.id: d.rewardId,
      };
      expect(rewards['ach-dawn-focus'], 'st-daisy');
      expect(rewards['ach-night-focus'], 'cyanotype-star');
      expect(rewards['ach-first-finish'], 'st-boarding-pass');
      expect(rewards['ach-three-peaks'], 'parchment-map');
      expect(rewards['ach-hundred-km'], 'st-star-orbit');
      expect(rewards['ach-ten-encounters'], 'st-post-pigeon');
      expect(rewards['ach-first-journal'], 'st-wax-seal');
      expect(rewards['ach-ten-journals'], 'sakura-letter');
      expect(rewards['ach-five-souvenirs'], isNull);
      expect(rewards['ach-ten-photos'], isNull);

      expect(
        journalAchievementDefinitionById('ach-dawn-focus')!.rewardType,
        JournalAchievementRewardType.sticker,
      );
      expect(
        journalAchievementDefinitionById('ach-night-focus')!.rewardType,
        JournalAchievementRewardType.paper,
      );
    });

    for (final definition in kJournalAchievementDefinitions) {
      test('${definition.code} ${definition.id} is locked at zero', () {
        final evaluation = definition.evaluate(const JournalAchievementStats());
        expect(evaluation.current, 0);
        expect(evaluation.target, definition.target);
        expect(evaluation.unlocked, isFalse);
        expect(evaluation.canClaim, isFalse);
        expect(evaluation.claimed, isFalse);
      });

      test('${definition.code} ${definition.id} unlocks and clamps', () {
        final evaluation = definition.evaluate(
          _unlockedStatsFor(definition.id),
        );
        expect(evaluation.current, definition.target);
        expect(evaluation.target, definition.target);
        expect(evaluation.unlocked, isTrue);
        expect(evaluation.canClaim, isTrue);
      });
    }

    test('NO.05 uses the same zero-distract session, not total time', () {
      final evaluation = evaluateJournalAchievement(
        'ach-ninety-zen',
        const JournalAchievementStats(
          maxSingleMinutes: 120,
          zeroDistractSessions: 2,
          maxZeroDistractSingleMinutes: 60,
        ),
      );
      expect(evaluation.unlocked, isFalse);
      expect(evaluation.current, 60);
    });

    test('NO.14 takes the maximum of completed routes and saved trips', () {
      final fromPages = evaluateJournalAchievement(
        'ach-three-peaks',
        const JournalAchievementStats(
          completedRoutesCount: 1,
          distinctSavedTripCount: 3,
        ),
      );
      final fromRoutes = evaluateJournalAchievement(
        'ach-three-peaks',
        const JournalAchievementStats(
          completedRoutesCount: 3,
          distinctSavedTripCount: 1,
        ),
      );
      expect(fromPages.unlocked, isTrue);
      expect(fromPages.current, 3);
      expect(fromRoutes.unlocked, isTrue);
      expect(fromRoutes.current, 3);
    });
  });

  group('evaluation and claim state', () {
    test('evaluates all definitions and preserves independent claim times', () {
      final claimedAt = DateTime.utc(2026, 12, 13, 8);
      final evaluations = evaluateAllJournalAchievements(
        const JournalAchievementStats(focusSessions: 1),
        claimedAtById: <String, DateTime>{'ach-first-step': claimedAt},
      );
      expect(evaluations, hasLength(24));
      expect(evaluations.first.unlocked, isTrue);
      expect(evaluations.first.claimedAt, claimedAt);
      expect(evaluations.first.claimed, isTrue);
      expect(evaluations.first.canClaim, isFalse);
      expect(evaluations[1].claimedAt, isNull);
      expect(
        canClaimJournalAchievement(
          id: 'ach-first-step',
          stats: const JournalAchievementStats(focusSessions: 1),
          claimedAt: claimedAt,
        ),
        isFalse,
      );
    });

    test('unknown IDs cannot be evaluated or claimed', () {
      const unknown = 'ach-unknown';
      expect(journalAchievementDefinitionById(unknown), isNull);
      expect(
        () => requireJournalAchievementDefinition(unknown),
        throwsArgumentError,
      );
      expect(
        () => evaluateJournalAchievement(
          unknown,
          const JournalAchievementStats(),
        ),
        throwsArgumentError,
      );
      expect(
        canClaimJournalAchievement(
          id: unknown,
          stats: const JournalAchievementStats(focusSessions: 100),
        ),
        isFalse,
      );
    });
  });

  group('traveler rank', () {
    test('uses the source claim thresholds and passport codes', () {
      expect(getTravelerRank(-1).passportCode, 'FT-TRAIL-01');
      expect(getTravelerRank(0).passportCode, 'FT-TRAIL-01');
      expect(getTravelerRank(5).passportCode, 'FT-TRAIL-01');
      expect(getTravelerRank(6).passportCode, 'FT-VOYAGER-06');
      expect(getTravelerRank(11).passportCode, 'FT-VOYAGER-06');
      expect(getTravelerRank(12).passportCode, 'FT-RANGER-12');
      expect(getTravelerRank(19).passportCode, 'FT-RANGER-12');
      expect(getTravelerRank(20).passportCode, 'FT-SUMMIT-24');
      expect(getTravelerRank(24).passportCode, 'FT-SUMMIT-24');
      expect(getTravelerRank(24).titleKey, isNotEmpty);
    });
  });

  test('creative model defaults remain zero', () {
    const creative = JournalCreativeStats();
    expect(creative.remixCount, 0);
    expect(creative.usedTemplates, isEmpty);
    expect(creative.strokeCountTotal, 0);
    expect(creative.stickerAddCount, 0);
    expect(creative.frameChangeCount, 0);
    expect(creative.exportCount, 0);
  });
}
