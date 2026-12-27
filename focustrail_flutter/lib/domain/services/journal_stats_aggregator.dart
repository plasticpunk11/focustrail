import 'dart:math' as math;

import '../models/enums.dart';
import '../models/focus_session.dart';
import '../models/journal_models.dart';
import '../models/route.dart';
import '../models/trek.dart';
import 'roam_route_resolver.dart';

/// Aggregated real activity and persistent creative counters.
///
/// All counters start at zero. Page-derived fields describe the currently
/// saved pages, while creative counters come from the append-only input and
/// therefore do not decrease when a page is deleted.
class JournalAchievementStats {
  const JournalAchievementStats({
    this.remixCount = 0,
    this.usedTemplates = const <JournalTemplateId>[],
    this.strokeCountTotal = 0,
    this.stickerAddCount = 0,
    this.frameChangeCount = 0,
    this.exportCount = 0,
    this.focusSessions = 0,
    this.effectiveMinutesTotal = 0,
    this.maxSingleMinutes = 0,
    this.zeroDistractSessions = 0,
    this.maxZeroDistractSingleMinutes = 0,
    this.maxDailyMinutes = 0,
    this.streakDays = 0,
    this.activeDaysIn7 = 0,
    this.hasDawnSession = false,
    this.hasNightSession = false,
    this.completedRoutesCount = 0,
    this.walkedKm = 0,
    this.maxRouteRepeat = 0,
    this.singleRunRouteDone = false,
    this.savedPageCount = 0,
    this.distinctSavedTripCount = 0,
    this.savedPhotoCount = 0,
  });

  final int remixCount;
  final List<JournalTemplateId> usedTemplates;
  final int strokeCountTotal;
  final int stickerAddCount;
  final int frameChangeCount;
  final int exportCount;

  final int focusSessions;
  final num effectiveMinutesTotal;
  final num maxSingleMinutes;
  final int zeroDistractSessions;

  /// Longest distraction-free effective duration in one session.
  final num maxZeroDistractSingleMinutes;
  final num maxDailyMinutes;
  final int streakDays;
  final int activeDaysIn7;
  final bool hasDawnSession;
  final bool hasNightSession;

  final int completedRoutesCount;
  final num walkedKm;
  final int maxRouteRepeat;
  final bool singleRunRouteDone;

  final int savedPageCount;
  final int distinctSavedTripCount;
  final int savedPhotoCount;

  int get pageCount => savedPageCount;
  int get journalCount => savedPageCount;
  int get uniqueTripCount => distinctSavedTripCount;
  int get photoCount => savedPhotoCount;

  bool get hasNinetyMinuteZeroDistractSession =>
      maxZeroDistractSingleMinutes >= 90;

  JournalAchievementStats copyWith({
    int? remixCount,
    List<JournalTemplateId>? usedTemplates,
    int? strokeCountTotal,
    int? stickerAddCount,
    int? frameChangeCount,
    int? exportCount,
    int? focusSessions,
    num? effectiveMinutesTotal,
    num? maxSingleMinutes,
    int? zeroDistractSessions,
    num? maxZeroDistractSingleMinutes,
    num? maxDailyMinutes,
    int? streakDays,
    int? activeDaysIn7,
    bool? hasDawnSession,
    bool? hasNightSession,
    int? completedRoutesCount,
    num? walkedKm,
    int? maxRouteRepeat,
    bool? singleRunRouteDone,
    int? savedPageCount,
    int? distinctSavedTripCount,
    int? savedPhotoCount,
  }) {
    return JournalAchievementStats(
      remixCount: remixCount ?? this.remixCount,
      usedTemplates: usedTemplates ?? this.usedTemplates,
      strokeCountTotal: strokeCountTotal ?? this.strokeCountTotal,
      stickerAddCount: stickerAddCount ?? this.stickerAddCount,
      frameChangeCount: frameChangeCount ?? this.frameChangeCount,
      exportCount: exportCount ?? this.exportCount,
      focusSessions: focusSessions ?? this.focusSessions,
      effectiveMinutesTotal:
          effectiveMinutesTotal ?? this.effectiveMinutesTotal,
      maxSingleMinutes: maxSingleMinutes ?? this.maxSingleMinutes,
      zeroDistractSessions: zeroDistractSessions ?? this.zeroDistractSessions,
      maxZeroDistractSingleMinutes:
          maxZeroDistractSingleMinutes ?? this.maxZeroDistractSingleMinutes,
      maxDailyMinutes: maxDailyMinutes ?? this.maxDailyMinutes,
      streakDays: streakDays ?? this.streakDays,
      activeDaysIn7: activeDaysIn7 ?? this.activeDaysIn7,
      hasDawnSession: hasDawnSession ?? this.hasDawnSession,
      hasNightSession: hasNightSession ?? this.hasNightSession,
      completedRoutesCount: completedRoutesCount ?? this.completedRoutesCount,
      walkedKm: walkedKm ?? this.walkedKm,
      maxRouteRepeat: maxRouteRepeat ?? this.maxRouteRepeat,
      singleRunRouteDone: singleRunRouteDone ?? this.singleRunRouteDone,
      savedPageCount: savedPageCount ?? this.savedPageCount,
      distinctSavedTripCount:
          distinctSavedTripCount ?? this.distinctSavedTripCount,
      savedPhotoCount: savedPhotoCount ?? this.savedPhotoCount,
    );
  }
}

class JournalStatsAggregator {
  const JournalStatsAggregator();

  JournalAchievementStats aggregate({
    List<FocusSession> sessions = const <FocusSession>[],
    List<Trek> treks = const <Trek>[],
    List<Route> routes = const <Route>[],
    List<SavedJournalPage> pages = const <SavedJournalPage>[],
    JournalCreativeStats creativeStats = const JournalCreativeStats(),
  }) {
    final Map<DateTime, double> dailySeconds = <DateTime, double>{};
    final Set<DateTime> activeDays = <DateTime>{};
    final Map<String, Route> routesById = <String, Route>{
      for (final Route route in routes) route.id: route,
    };

    double totalEffectiveSeconds = 0;
    double maxSingleSeconds = 0;
    double maxZeroDistractSingleSeconds = 0;
    int zeroDistractSessions = 0;
    bool hasDawnSession = false;
    bool hasNightSession = false;
    bool singleRunRouteDone = false;

    for (final FocusSession session in sessions) {
      final double effectiveSeconds = _nonNegativeDouble(
        session.effectiveSeconds,
      );
      totalEffectiveSeconds += effectiveSeconds;
      maxSingleSeconds = math.max(maxSingleSeconds, effectiveSeconds);

      final bool zeroDistract = session.distractCount == 0;
      if (zeroDistract) {
        zeroDistractSessions += 1;
        maxZeroDistractSingleSeconds = math.max(
          maxZeroDistractSingleSeconds,
          effectiveSeconds,
        );
      }

      final DateTime? startedAt = DateTime.tryParse(
        session.startedAt,
      )?.toLocal();
      final DateTime? endedAt = DateTime.tryParse(session.endedAt)?.toLocal();

      if (endedAt != null) {
        final int hour = endedAt.hour;
        if (hour >= 5 && hour < 8) hasDawnSession = true;
        if (hour >= 22 || hour < 2) hasNightSession = true;
        _allocateToLocalDays(
          startedAt: startedAt,
          endedAt: endedAt,
          effectiveSeconds: effectiveSeconds,
          dailySeconds: dailySeconds,
          activeDays: activeDays,
        );
      }

      final Route? route = routesById[session.routeId];
      if (!RoamRouteResolver.isRoamRouteId(session.routeId) &&
          route != null &&
          _nonNegativeDouble(session.metersEarned) >= route.totalMeters) {
        singleRunRouteDone = true;
      }
    }

    final Map<String, int> finishedPerRoute = <String, int>{};
    double walkedMeters = 0;
    for (final Trek trek in treks) {
      walkedMeters += _nonNegativeDouble(trek.walkedMeters);
      if (trek.status == TrekStatus.finished &&
          !RoamRouteResolver.isRoamRouteId(trek.routeId)) {
        finishedPerRoute.update(
          trek.routeId,
          (int count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }

    int maxRouteRepeat = 0;
    for (final int count in finishedPerRoute.values) {
      maxRouteRepeat = math.max(maxRouteRepeat, count);
    }

    final Set<String> savedTripIds = <String>{};
    int savedPhotoCount = 0;
    for (final SavedJournalPage page in pages) {
      savedTripIds.add(page.tripId);
      savedPhotoCount += page.elements.whereType<JournalPhotoElement>().length;
    }

    double maxDailySeconds = 0;
    for (final double seconds in dailySeconds.values) {
      maxDailySeconds = math.max(maxDailySeconds, seconds);
    }

    final List<DateTime> sortedActiveDays = activeDays.toList()..sort();
    final Set<JournalTemplateId> usedTemplates = creativeStats.usedTemplates
        .toSet();

    return JournalAchievementStats(
      remixCount: _nonNegativeInt(creativeStats.remixCount),
      usedTemplates: List<JournalTemplateId>.unmodifiable(usedTemplates),
      strokeCountTotal: _nonNegativeInt(creativeStats.strokeCountTotal),
      stickerAddCount: _nonNegativeInt(creativeStats.stickerAddCount),
      frameChangeCount: _nonNegativeInt(creativeStats.frameChangeCount),
      exportCount: _nonNegativeInt(creativeStats.exportCount),
      focusSessions: sessions.length,
      effectiveMinutesTotal: totalEffectiveSeconds / 60,
      maxSingleMinutes: maxSingleSeconds / 60,
      zeroDistractSessions: zeroDistractSessions,
      maxZeroDistractSingleMinutes: maxZeroDistractSingleSeconds / 60,
      maxDailyMinutes: maxDailySeconds / 60,
      streakDays: _longestStreakDays(sortedActiveDays),
      activeDaysIn7: _maxActiveDaysInSevenDayWindow(sortedActiveDays),
      hasDawnSession: hasDawnSession,
      hasNightSession: hasNightSession,
      completedRoutesCount: finishedPerRoute.length,
      walkedKm: walkedMeters / 1000,
      maxRouteRepeat: maxRouteRepeat,
      singleRunRouteDone: singleRunRouteDone,
      savedPageCount: pages.length,
      distinctSavedTripCount: savedTripIds.length,
      savedPhotoCount: savedPhotoCount,
    );
  }

  void _allocateToLocalDays({
    required DateTime? startedAt,
    required DateTime endedAt,
    required double effectiveSeconds,
    required Map<DateTime, double> dailySeconds,
    required Set<DateTime> activeDays,
  }) {
    if (startedAt == null || !endedAt.isAfter(startedAt)) {
      _addSecondsToDay(endedAt, effectiveSeconds, dailySeconds, activeDays);
      return;
    }

    final int totalMicros = endedAt.difference(startedAt).inMicroseconds;
    if (totalMicros <= 0) {
      _addSecondsToDay(endedAt, effectiveSeconds, dailySeconds, activeDays);
      return;
    }

    DateTime cursor = startedAt;
    while (cursor.isBefore(endedAt)) {
      final DateTime nextDay = DateTime(
        cursor.year,
        cursor.month,
        cursor.day + 1,
      );
      final DateTime segmentEnd = nextDay.isBefore(endedAt) ? nextDay : endedAt;
      final int segmentMicros = segmentEnd.difference(cursor).inMicroseconds;

      if (segmentMicros > 0) {
        final double allocated = effectiveSeconds * segmentMicros / totalMicros;
        final DateTime day = _calendarDay(cursor);
        dailySeconds.update(
          day,
          (double value) => value + allocated,
          ifAbsent: () => allocated,
        );
        activeDays.add(day);
      }
      cursor = segmentEnd;
    }
  }

  void _addSecondsToDay(
    DateTime localTimestamp,
    double seconds,
    Map<DateTime, double> dailySeconds,
    Set<DateTime> activeDays,
  ) {
    final DateTime day = _calendarDay(localTimestamp);
    dailySeconds.update(
      day,
      (double value) => value + seconds,
      ifAbsent: () => seconds,
    );
    activeDays.add(day);
  }

  DateTime _calendarDay(DateTime localTimestamp) {
    return DateTime.utc(
      localTimestamp.year,
      localTimestamp.month,
      localTimestamp.day,
    );
  }

  int _longestStreakDays(List<DateTime> sortedDays) {
    if (sortedDays.isEmpty) return 0;
    int longest = 1;
    int current = 1;
    for (int i = 1; i < sortedDays.length; i += 1) {
      final int distance = sortedDays[i].difference(sortedDays[i - 1]).inDays;
      current = distance == 1 ? current + 1 : 1;
      longest = math.max(longest, current);
    }
    return longest;
  }

  int _maxActiveDaysInSevenDayWindow(List<DateTime> sortedDays) {
    int maximum = 0;
    int left = 0;
    for (int right = 0; right < sortedDays.length; right += 1) {
      while (sortedDays[right].difference(sortedDays[left]).inDays > 6) {
        left += 1;
      }
      maximum = math.max(maximum, right - left + 1);
    }
    return maximum;
  }

  double _nonNegativeDouble(double value) {
    if (value.isNaN) return 0;
    return math.max(0, value);
  }

  int _nonNegativeInt(int value) => math.max(0, value);
}

JournalAchievementStats aggregateJournalStats({
  List<FocusSession> sessions = const <FocusSession>[],
  List<Trek> treks = const <Trek>[],
  List<Route> routes = const <Route>[],
  List<SavedJournalPage> pages = const <SavedJournalPage>[],
  JournalCreativeStats creativeStats = const JournalCreativeStats(),
}) {
  return const JournalStatsAggregator().aggregate(
    sessions: sessions,
    treks: treks,
    routes: routes,
    pages: pages,
    creativeStats: creativeStats,
  );
}
