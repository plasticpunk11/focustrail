part of 'focus_session_controller.dart';

class FocusSessionArgs {
  const FocusSessionArgs({
    required this.route,
    required this.catalog,
    required this.config,
    this.restoredSnapshot,
    this.isParty = false,
    this.roamSpec,
    this.roamGraph,
  });

  final Route route;
  final TrailCatalog catalog;
  final DepartureConfig config;
  final ActiveFocusSnapshot? restoredSnapshot;

  /// 结伴模式：本场里程从 0 起，不叠加历史 `Trek.walkedMeters`（可重走已完成路线）。
  final bool isParty;

  /// 漫游会话规格（非空即漫游分支：不查 `catalog.routeById`、不 clamp、不自动结算）。
  final RoamSessionSpec? roamSpec;

  /// 漫游紧凑图（走超路线时延伸用；版本变化/未加载时为 null）。
  final RoamGraph? roamGraph;

  bool get isRoam => roamSpec != null;

  int? get restoredSnapshotSavedAtMs => restoredSnapshot?.savedAtMs;

  @override
  bool operator ==(Object other) =>
      other is FocusSessionArgs &&
      other.route.id == route.id &&
      other.config == config &&
      other.restoredSnapshotSavedAtMs == restoredSnapshotSavedAtMs &&
      other.isParty == isParty &&
      other.roamSpec == roamSpec &&
      other.roamGraph == roamGraph;

  @override
  int get hashCode => Object.hash(
    route.id,
    config,
    restoredSnapshotSavedAtMs,
    isParty,
    roamSpec,
    roamGraph,
  );
}

/// 专注视图的状态快照（每 500ms 刷新一次）。
class FocusSessionState {
  const FocusSessionState({
    required this.effectiveSeconds,
    required this.sessionMeters,
    required this.pauseSeconds,
    required this.distractSeconds,
    required this.distractCount,
    required this.isPaused,
    required this.targetReached,
    required this.overtimeAccepted,
    required this.speedMultiplier,
    required this.ambientMix,
    required this.soundMuted,
    required this.tagName,
    required this.pomodoroActive,
    required this.pomodoroBreak,
    required this.pomodoroPhaseLabel,
    required this.pomodoroRemainingSeconds,
    required this.pomodoroRound,
    required this.pomodoroCycles,
    this.awayNotice,
    this.encounterToastTitle,
    this.encounterToastSubtitle,
    this.settling = false,
    this.finished = false,
    this.errorMessage,
    this.roamRoute,
    this.roamEncounters = const <RoamEncounter>[],
  });

  final double effectiveSeconds;
  final double sessionMeters;
  final double pauseSeconds;
  final double distractSeconds;
  final int distractCount;
  final bool isPaused;
  final bool targetReached;
  final bool overtimeAccepted;
  final int speedMultiplier;
  final AmbientMixLevels ambientMix;
  final bool soundMuted;
  final String tagName;
  final bool pomodoroActive;
  final bool pomodoroBreak;
  final String pomodoroPhaseLabel;
  final double pomodoroRemainingSeconds;
  final int pomodoroRound;
  final int pomodoroCycles;
  final String? awayNotice;
  final String? encounterToastTitle;
  final String? encounterToastSubtitle;
  final bool settling;
  final bool finished;
  final String? errorMessage;

  /// 漫游当前路线（走超延伸后会更新；非漫游为 null）。
  final RoamRoute? roamRoute;

  /// 已触发的漫游 encounter（按触发顺序；恢复会话时从快照还原）。
  final List<RoamEncounter> roamEncounters;

  bool get targetPromptVisible => targetReached && !overtimeAccepted;

  bool get hasAnySound =>
      ambientMix.wind > 0.05 ||
      ambientMix.stream > 0.05 ||
      ambientMix.campfire > 0.05 ||
      ambientMix.rain > 0.05 ||
      ambientMix.birds > 0.05 ||
      ambientMix.footsteps > 0.05 ||
      ambientMix.leaves > 0.05 ||
      ambientMix.snowwind > 0.05 ||
      ambientMix.crickets > 0.05;
}

final AutoDisposeNotifierProviderFamily<
  FocusSessionController,
  FocusSessionState,
  FocusSessionArgs
>
focusSessionControllerProvider = NotifierProvider.autoDispose
    .family<FocusSessionController, FocusSessionState, FocusSessionArgs>(
      FocusSessionController.new,
    );

/// 专注会话控制器：计时状态机 + 生命周期 + 快照 + 里程碑 + 结算。
///
/// UI 只读 [FocusSessionState] 并调用本控制器的方法；业务数值全部来自
/// `FocusTimerEngine` / `NarrativeEngine` / `FocusStore`（附录 C.1/C.2）。
