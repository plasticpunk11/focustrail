import 'dart:math' as math;

import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/departure_config.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trek.dart';
import '../../../../domain/services/narrative_engine.dart';
import '../../../../domain/services/track_geometry.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/focus_session_controller.dart';

/// 专注会话的一次性展示派生值。
///
/// 计时状态机仍在 [FocusSessionController]；这里只把 route/state/config
/// 映射成场景与浮层直接消费的文案与数值，避免 `build()` 承载计算。
class FocusSessionPresentation {
  const FocusSessionPresentation({
    required this.sessionMeters,
    required this.currentWalkedMeters,
    required this.progressPct,
    required this.position,
    required this.weather,
    required this.nextMilestone,
    required this.isOvertime,
    required this.modeCopy,
    required this.timerText,
    required this.taskLine,
    required this.remainingMeters,
  });

  factory FocusSessionPresentation.from({
    required Route route,
    required TrailCatalog catalog,
    required FocusSessionState state,
    required List<Trek> treks,
    required DepartureConfig config,
    required bool isParty,
    required AppLocalizations l10n,
  }) {
    final Trek? baseTrek = _findBaseTrek(treks, route.id);
    final double baseWalkedMeters = isParty ? 0 : (baseTrek?.walkedMeters ?? 0);
    final double sessionMeters = state.sessionMeters;
    final double totalRouteMeters = route.totalMeters;
    final double currentWalkedMeters = math.min(
      totalRouteMeters,
      baseWalkedMeters + sessionMeters,
    );
    final double progressPct = totalRouteMeters <= 0
        ? 0
        : math.min(100.0, currentWalkedMeters / totalRouteMeters * 100);
    final CumulativeTrack track = buildCumulativeTrack(
      route.coordinates,
      route.distanceKm,
    );
    final TrackPosition position = getPositionAtMeters(
      track,
      currentWalkedMeters,
    );
    final NarrativeEngine narrative = NarrativeEngine(catalog: catalog);
    final int segmentIndex = narrative.segmentIndexForProgress(
      currentWalkedMeters,
      totalRouteMeters,
    );
    final String weather = narrative.weatherForRouteElevation(
      route.id,
      position.ele,
      segmentIndex,
    );
    final int targetSeconds = config.durationMinutes * 60;
    final bool isOvertime =
        config.timerMode == TimerMode.countdown &&
        state.effectiveSeconds > targetSeconds;
    final double displaySeconds = switch (config.timerMode) {
      TimerMode.countdown =>
        state.overtimeAccepted || state.effectiveSeconds > targetSeconds
            ? state.effectiveSeconds - targetSeconds
            : math.max(0.0, targetSeconds - state.effectiveSeconds),
      TimerMode.countup => state.effectiveSeconds,
      TimerMode.pomodoro => state.pomodoroRemainingSeconds,
    };
    final String modeCopy = switch (config.timerMode) {
      TimerMode.countdown =>
        isOvertime
            ? l10n.focusSessionOvertime
            : l10n.focusSessionTargetMode(config.durationMinutes),
      TimerMode.countup => l10n.focusSessionCountupMode,
      TimerMode.pomodoro => l10n.focusSessionPomodoroRound(
        state.pomodoroRound,
        state.pomodoroCycles,
        state.pomodoroBreak
            ? state.pomodoroPhaseLabel
            : l10n.focusSessionPhaseFocus,
      ),
    };
    final String timerText = isOvertime
        ? '+${formatTimerMmSs(displaySeconds)}'
        : formatTimerMmSs(displaySeconds);
    return FocusSessionPresentation(
      sessionMeters: sessionMeters,
      currentWalkedMeters: currentWalkedMeters,
      progressPct: progressPct,
      position: position,
      weather: weather.isEmpty
          ? narrative.weatherForAltitude(position.ele)
          : weather,
      nextMilestone: _findNextMilestone(route, currentWalkedMeters),
      isOvertime: isOvertime,
      modeCopy: modeCopy,
      timerText: timerText,
      taskLine: isParty
          ? l10n.focusSessionPartyTag(state.tagName)
          : '${state.tagName} · $modeCopy',
      remainingMeters: math.max(0.0, totalRouteMeters - currentWalkedMeters),
    );
  }

  final double sessionMeters;
  final double currentWalkedMeters;
  final double progressPct;
  final TrackPosition position;
  final String weather;
  final Milestone? nextMilestone;
  final bool isOvertime;
  final String modeCopy;
  final String timerText;
  final String taskLine;
  final double remainingMeters;

  static Trek? _findBaseTrek(List<Trek> treks, String routeId) {
    Trek? paused;
    for (final Trek trek in treks) {
      if (trek.routeId != routeId || trek.status == TrekStatus.finished) {
        continue;
      }
      if (trek.status == TrekStatus.active) return trek;
      paused ??= trek;
    }
    return paused;
  }

  static Milestone? _findNextMilestone(Route route, double walkedMeters) {
    for (final Milestone milestone in route.milestones) {
      if (milestone.km * 1000 > walkedMeters + 1) return milestone;
    }
    return null;
  }
}
