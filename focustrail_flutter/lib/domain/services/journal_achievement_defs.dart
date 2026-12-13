import 'dart:math' as math;

import '../models/journal_achievement_ids.dart';
import 'journal_stats_aggregator.dart';

enum JournalAchievementDomain {
  focus('focus'),
  rhythm('rhythm'),
  route('route'),
  collection('collection');

  const JournalAchievementDomain(this.wire);

  final String wire;
  String get id => wire;
}

enum JournalAchievementRhythm {
  firstDay('first-day'),
  firstWeek('first-week'),
  firstMonth('first-month'),
  midTerm('mid-term'),
  longTerm('long-term');

  const JournalAchievementRhythm(this.wire);

  final String wire;
  String get id => wire;
}

/// Stable machine-readable units. UI layers map these to localized labels.
enum JournalAchievementUnit {
  sessions('focus-sessions'),
  minutes('minutes'),
  zeroDistractSessions('zero-distract-sessions'),
  days('days'),
  dawnSessions('dawn-sessions'),
  nightSessions('night-sessions'),
  routes('routes'),
  kilometers('kilometers'),
  revisits('revisits'),
  routeRuns('route-runs'),
  strokes('brush-strokes'),
  exports('exports'),
  journalPages('journal-pages'),
  photos('photos');

  const JournalAchievementUnit(this.wire);

  final String wire;
  String get id => wire;
}

enum JournalAchievementRewardType {
  sticker('sticker'),
  paper('paper');

  const JournalAchievementRewardType(this.wire);

  final String wire;
}

enum JournalAchievementMetric {
  focusSessions,
  effectiveMinutes,
  zeroDistractSessions,
  maxSingleMinutes,
  maxZeroDistractSingleMinutes,
  maxDailyMinutes,
  longestStreakDays,
  activeDaysIn7,
  dawnSession,
  nightSession,
  completedRoutes,
  threePeaksProgress,
  walkedKm,
  maxRouteRepeat,
  singleRunRoute,
  strokeCount,
  exportCount,
  savedPages,
  savedPhotos,
}

class JournalAchievementDefinition {
  const JournalAchievementDefinition({
    required this.id,
    required this.code,
    required this.domain,
    required this.rhythm,
    required this.target,
    required this.unit,
    required this.metric,
    required this.stampColor,
    this.rewardType,
    this.rewardId,
  });

  final String id;
  final String code;
  final JournalAchievementDomain domain;
  final JournalAchievementRhythm rhythm;
  final int target;
  final JournalAchievementUnit unit;
  final JournalAchievementMetric metric;
  final String stampColor;
  final JournalAchievementRewardType? rewardType;
  final String? rewardId;

  /// The pre-baked sticker manifest is keyed by achievement ID.
  String get stickerAssetId => id;
  String get stickerAssetPath => 'assets/journal/stickers/$id.png';

  bool get hasReward => rewardType != null && rewardId != null;

  JournalAchievementEvaluation evaluate(
    JournalAchievementStats stats, {
    DateTime? claimedAt,
  }) {
    final num raw = switch (metric) {
      JournalAchievementMetric.focusSessions => stats.focusSessions,
      JournalAchievementMetric.effectiveMinutes => stats.effectiveMinutesTotal,
      JournalAchievementMetric.zeroDistractSessions =>
        stats.zeroDistractSessions,
      JournalAchievementMetric.maxSingleMinutes => stats.maxSingleMinutes,
      JournalAchievementMetric.maxZeroDistractSingleMinutes =>
        stats.maxZeroDistractSingleMinutes,
      JournalAchievementMetric.maxDailyMinutes => stats.maxDailyMinutes,
      JournalAchievementMetric.longestStreakDays => stats.streakDays,
      JournalAchievementMetric.activeDaysIn7 => stats.activeDaysIn7,
      JournalAchievementMetric.dawnSession => stats.hasDawnSession ? 1 : 0,
      JournalAchievementMetric.nightSession => stats.hasNightSession ? 1 : 0,
      JournalAchievementMetric.completedRoutes => stats.completedRoutesCount,
      JournalAchievementMetric.threePeaksProgress => math.max(
        stats.completedRoutesCount,
        stats.distinctSavedTripCount,
      ),
      JournalAchievementMetric.walkedKm => stats.walkedKm,
      JournalAchievementMetric.maxRouteRepeat => stats.maxRouteRepeat,
      JournalAchievementMetric.singleRunRoute =>
        stats.singleRunRouteDone ? 1 : 0,
      JournalAchievementMetric.strokeCount => stats.strokeCountTotal,
      JournalAchievementMetric.exportCount => stats.exportCount,
      JournalAchievementMetric.savedPages => stats.savedPageCount,
      JournalAchievementMetric.savedPhotos => stats.savedPhotoCount,
    };

    final bool unlocked = raw >= target;
    final num current = raw < 0 ? 0 : (raw > target ? target : raw);
    return JournalAchievementEvaluation(
      id: id,
      code: code,
      current: current,
      target: target,
      unlocked: unlocked,
      claimedAt: claimedAt,
    );
  }
}

class JournalAchievementEvaluation {
  const JournalAchievementEvaluation({
    required this.id,
    required this.code,
    required this.current,
    required this.target,
    required this.unlocked,
    this.claimedAt,
  });

  final String id;
  final String code;
  final num current;
  final int target;
  final bool unlocked;
  final DateTime? claimedAt;

  bool get claimed => claimedAt != null;

  /// Claimability is deliberately independent of the persisted claim time.
  bool get canClaim => unlocked && !claimed;

  double get progress => target == 0 ? 1 : current / target;

  @override
  bool operator ==(Object other) =>
      other is JournalAchievementEvaluation &&
      other.id == id &&
      other.code == code &&
      other.current == current &&
      other.target == target &&
      other.unlocked == unlocked &&
      other.claimedAt == claimedAt;

  @override
  int get hashCode =>
      Object.hash(id, code, current, target, unlocked, claimedAt);

  @override
  String toString() =>
      'JournalAchievementEvaluation($id, $current/$target, '
      'unlocked: $unlocked, claimed: $claimed)';
}

class JournalTravelerRank {
  const JournalTravelerRank({
    required this.id,
    required this.minClaimed,
    required this.passportCode,
    required this.titleKey,
  });

  final String id;
  final int minClaimed;
  final String passportCode;

  /// Localization key suffix; no user-visible copy lives in the domain layer.
  final String titleKey;

  String get code => passportCode;
}

const JournalTravelerRank kJournalTravelerRankTrail = JournalTravelerRank(
  id: 'trail-01',
  minClaimed: 0,
  passportCode: 'FT-TRAIL-01',
  titleKey: 'journalTravelerRankTrail01',
);
const JournalTravelerRank kJournalTravelerRankVoyager = JournalTravelerRank(
  id: 'voyager-06',
  minClaimed: 6,
  passportCode: 'FT-VOYAGER-06',
  titleKey: 'journalTravelerRankVoyager06',
);
const JournalTravelerRank kJournalTravelerRankRanger = JournalTravelerRank(
  id: 'ranger-12',
  minClaimed: 12,
  passportCode: 'FT-RANGER-12',
  titleKey: 'journalTravelerRankRanger12',
);
const JournalTravelerRank kJournalTravelerRankSummit = JournalTravelerRank(
  id: 'summit-24',
  minClaimed: 20,
  passportCode: 'FT-SUMMIT-24',
  titleKey: 'journalTravelerRankSummit24',
);

const List<JournalTravelerRank> kJournalTravelerRanks = <JournalTravelerRank>[
  kJournalTravelerRankTrail,
  kJournalTravelerRankVoyager,
  kJournalTravelerRankRanger,
  kJournalTravelerRankSummit,
];

const List<JournalAchievementDefinition> kJournalAchievementDefinitions =
    <JournalAchievementDefinition>[
      JournalAchievementDefinition(
        id: 'ach-first-step',
        code: 'NO.01',
        domain: JournalAchievementDomain.focus,
        rhythm: JournalAchievementRhythm.firstDay,
        target: 1,
        unit: JournalAchievementUnit.sessions,
        metric: JournalAchievementMetric.focusSessions,
        stampColor: '#395A4F',
      ),
      JournalAchievementDefinition(
        id: 'ach-ten-hours',
        code: 'NO.02',
        domain: JournalAchievementDomain.focus,
        rhythm: JournalAchievementRhythm.firstMonth,
        target: 600,
        unit: JournalAchievementUnit.minutes,
        metric: JournalAchievementMetric.effectiveMinutes,
        stampColor: '#9E5B24',
      ),
      JournalAchievementDefinition(
        id: 'ach-zero-distract',
        code: 'NO.03',
        domain: JournalAchievementDomain.focus,
        rhythm: JournalAchievementRhythm.firstMonth,
        target: 5,
        unit: JournalAchievementUnit.zeroDistractSessions,
        metric: JournalAchievementMetric.zeroDistractSessions,
        stampColor: '#2B4C65',
      ),
      JournalAchievementDefinition(
        id: 'ach-fifty-minutes',
        code: 'NO.04',
        domain: JournalAchievementDomain.focus,
        rhythm: JournalAchievementRhythm.firstWeek,
        target: 50,
        unit: JournalAchievementUnit.minutes,
        metric: JournalAchievementMetric.maxSingleMinutes,
        stampColor: '#A66E1E',
      ),
      JournalAchievementDefinition(
        id: 'ach-ninety-zen',
        code: 'NO.05',
        domain: JournalAchievementDomain.focus,
        rhythm: JournalAchievementRhythm.midTerm,
        target: 90,
        unit: JournalAchievementUnit.minutes,
        metric: JournalAchievementMetric.maxZeroDistractSingleMinutes,
        stampColor: '#395A4F',
      ),
      JournalAchievementDefinition(
        id: 'ach-day-four-hours',
        code: 'NO.06',
        domain: JournalAchievementDomain.focus,
        rhythm: JournalAchievementRhythm.longTerm,
        target: 240,
        unit: JournalAchievementUnit.minutes,
        metric: JournalAchievementMetric.maxDailyMinutes,
        stampColor: '#264B6E',
      ),
      JournalAchievementDefinition(
        id: 'ach-fifty-sessions',
        code: 'NO.07',
        domain: JournalAchievementDomain.focus,
        rhythm: JournalAchievementRhythm.longTerm,
        target: 50,
        unit: JournalAchievementUnit.sessions,
        metric: JournalAchievementMetric.focusSessions,
        stampColor: '#9E5B24',
      ),
      JournalAchievementDefinition(
        id: 'ach-three-day-streak',
        code: 'NO.08',
        domain: JournalAchievementDomain.rhythm,
        rhythm: JournalAchievementRhythm.firstWeek,
        target: 3,
        unit: JournalAchievementUnit.days,
        metric: JournalAchievementMetric.longestStreakDays,
        stampColor: '#395A4F',
      ),
      JournalAchievementDefinition(
        id: 'ach-seven-day-streak',
        code: 'NO.09',
        domain: JournalAchievementDomain.rhythm,
        rhythm: JournalAchievementRhythm.firstMonth,
        target: 7,
        unit: JournalAchievementUnit.days,
        metric: JournalAchievementMetric.longestStreakDays,
        stampColor: '#C83E37',
      ),
      JournalAchievementDefinition(
        id: 'ach-five-days-week',
        code: 'NO.10',
        domain: JournalAchievementDomain.rhythm,
        rhythm: JournalAchievementRhythm.firstMonth,
        target: 5,
        unit: JournalAchievementUnit.days,
        metric: JournalAchievementMetric.activeDaysIn7,
        stampColor: '#395A4F',
      ),
      JournalAchievementDefinition(
        id: 'ach-dawn-focus',
        code: 'NO.11',
        domain: JournalAchievementDomain.rhythm,
        rhythm: JournalAchievementRhythm.firstWeek,
        target: 1,
        unit: JournalAchievementUnit.dawnSessions,
        metric: JournalAchievementMetric.dawnSession,
        stampColor: '#C79238',
        rewardType: JournalAchievementRewardType.sticker,
        rewardId: 'st-daisy',
      ),
      JournalAchievementDefinition(
        id: 'ach-night-focus',
        code: 'NO.12',
        domain: JournalAchievementDomain.rhythm,
        rhythm: JournalAchievementRhythm.firstWeek,
        target: 1,
        unit: JournalAchievementUnit.nightSessions,
        metric: JournalAchievementMetric.nightSession,
        stampColor: '#264B6E',
        rewardType: JournalAchievementRewardType.paper,
        rewardId: 'cyanotype-star',
      ),
      JournalAchievementDefinition(
        id: 'ach-first-finish',
        code: 'NO.13',
        domain: JournalAchievementDomain.route,
        rhythm: JournalAchievementRhythm.firstDay,
        target: 1,
        unit: JournalAchievementUnit.routes,
        metric: JournalAchievementMetric.completedRoutes,
        stampColor: '#C83E37',
        rewardType: JournalAchievementRewardType.sticker,
        rewardId: 'st-boarding-pass',
      ),
      JournalAchievementDefinition(
        id: 'ach-three-peaks',
        code: 'NO.14',
        domain: JournalAchievementDomain.route,
        rhythm: JournalAchievementRhythm.firstWeek,
        target: 3,
        unit: JournalAchievementUnit.routes,
        metric: JournalAchievementMetric.threePeaksProgress,
        stampColor: '#395A4F',
        rewardType: JournalAchievementRewardType.paper,
        rewardId: 'parchment-map',
      ),
      JournalAchievementDefinition(
        id: 'ach-hundred-km',
        code: 'NO.15',
        domain: JournalAchievementDomain.route,
        rhythm: JournalAchievementRhythm.firstMonth,
        target: 100,
        unit: JournalAchievementUnit.kilometers,
        metric: JournalAchievementMetric.walkedKm,
        stampColor: '#A66E1E',
        rewardType: JournalAchievementRewardType.sticker,
        rewardId: 'st-star-orbit',
      ),
      JournalAchievementDefinition(
        id: 'ach-route-revisit',
        code: 'NO.16',
        domain: JournalAchievementDomain.route,
        rhythm: JournalAchievementRhythm.midTerm,
        target: 5,
        unit: JournalAchievementUnit.revisits,
        metric: JournalAchievementMetric.maxRouteRepeat,
        stampColor: '#C83E37',
      ),
      JournalAchievementDefinition(
        id: 'ach-route-single-run',
        code: 'NO.17',
        domain: JournalAchievementDomain.route,
        rhythm: JournalAchievementRhythm.midTerm,
        target: 1,
        unit: JournalAchievementUnit.routeRuns,
        metric: JournalAchievementMetric.singleRunRoute,
        stampColor: '#395A4F',
      ),
      JournalAchievementDefinition(
        id: 'ach-five-routes',
        code: 'NO.18',
        domain: JournalAchievementDomain.route,
        rhythm: JournalAchievementRhythm.longTerm,
        target: 5,
        unit: JournalAchievementUnit.routes,
        metric: JournalAchievementMetric.completedRoutes,
        stampColor: '#2B4C65',
      ),
      JournalAchievementDefinition(
        id: 'ach-thousand-km',
        code: 'NO.19',
        domain: JournalAchievementDomain.route,
        rhythm: JournalAchievementRhythm.longTerm,
        target: 1000,
        unit: JournalAchievementUnit.kilometers,
        metric: JournalAchievementMetric.walkedKm,
        stampColor: '#A66E1E',
      ),
      JournalAchievementDefinition(
        id: 'ach-ten-encounters',
        code: 'NO.20',
        domain: JournalAchievementDomain.collection,
        rhythm: JournalAchievementRhythm.firstMonth,
        target: 10,
        unit: JournalAchievementUnit.strokes,
        metric: JournalAchievementMetric.strokeCount,
        stampColor: '#2B4C65',
        rewardType: JournalAchievementRewardType.sticker,
        rewardId: 'st-post-pigeon',
      ),
      JournalAchievementDefinition(
        id: 'ach-five-souvenirs',
        code: 'NO.21',
        domain: JournalAchievementDomain.collection,
        rhythm: JournalAchievementRhythm.midTerm,
        target: 3,
        unit: JournalAchievementUnit.exports,
        metric: JournalAchievementMetric.exportCount,
        stampColor: '#395A4F',
      ),
      JournalAchievementDefinition(
        id: 'ach-first-journal',
        code: 'NO.22',
        domain: JournalAchievementDomain.collection,
        rhythm: JournalAchievementRhythm.firstDay,
        target: 1,
        unit: JournalAchievementUnit.journalPages,
        metric: JournalAchievementMetric.savedPages,
        stampColor: '#C83E37',
        rewardType: JournalAchievementRewardType.sticker,
        rewardId: 'st-wax-seal',
      ),
      JournalAchievementDefinition(
        id: 'ach-ten-journals',
        code: 'NO.23',
        domain: JournalAchievementDomain.collection,
        rhythm: JournalAchievementRhythm.midTerm,
        target: 10,
        unit: JournalAchievementUnit.journalPages,
        metric: JournalAchievementMetric.savedPages,
        stampColor: '#9E5B24',
        rewardType: JournalAchievementRewardType.paper,
        rewardId: 'sakura-letter',
      ),
      JournalAchievementDefinition(
        id: 'ach-ten-photos',
        code: 'NO.24',
        domain: JournalAchievementDomain.collection,
        rhythm: JournalAchievementRhythm.firstMonth,
        target: 10,
        unit: JournalAchievementUnit.photos,
        metric: JournalAchievementMetric.savedPhotos,
        stampColor: '#395A4F',
      ),
    ];

final Map<String, JournalAchievementDefinition>
_kJournalAchievementDefinitionsById = <String, JournalAchievementDefinition>{
  for (final JournalAchievementDefinition definition
      in kJournalAchievementDefinitions)
    definition.id: definition,
};

JournalAchievementDefinition? journalAchievementDefinitionById(String id) =>
    _kJournalAchievementDefinitionsById[id];

JournalAchievementDefinition requireJournalAchievementDefinition(String id) {
  final JournalAchievementDefinition? definition =
      journalAchievementDefinitionById(id);
  if (definition == null) {
    throw ArgumentError.value(id, 'id', 'Unknown journal achievement ID');
  }
  return definition;
}

JournalAchievementEvaluation evaluateJournalAchievement(
  String id,
  JournalAchievementStats stats, {
  DateTime? claimedAt,
}) {
  return requireJournalAchievementDefinition(
    id,
  ).evaluate(stats, claimedAt: claimedAt);
}

List<JournalAchievementEvaluation> evaluateAllJournalAchievements(
  JournalAchievementStats stats, {
  Map<String, DateTime> claimedAtById = const <String, DateTime>{},
}) {
  return kJournalAchievementDefinitions
      .map(
        (JournalAchievementDefinition definition) =>
            definition.evaluate(stats, claimedAt: claimedAtById[definition.id]),
      )
      .toList(growable: false);
}

bool canClaimJournalAchievement({
  required String id,
  required JournalAchievementStats stats,
  DateTime? claimedAt,
}) {
  if (!kJournalAchievementIdSet.contains(id)) return false;
  return evaluateJournalAchievement(id, stats, claimedAt: claimedAt).canClaim;
}

JournalTravelerRank getTravelerRank(int claimedCount) {
  final int count = claimedCount < 0 ? 0 : claimedCount;
  if (count >= 20) return kJournalTravelerRankSummit;
  if (count >= 12) return kJournalTravelerRankRanger;
  if (count >= 6) return kJournalTravelerRankVoyager;
  return kJournalTravelerRankTrail;
}
