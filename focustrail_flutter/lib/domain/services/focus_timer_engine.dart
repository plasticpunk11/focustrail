import 'dart:math' as math;

import '../models/active_focus_snapshot.dart';
import '../models/departure_config.dart';
import '../models/enums.dart';
import '../models/pending_moment.dart';
import '../models/route.dart';

/// 番茄阶段：行军 / 短歇 / 长歇。
enum PomodoroPhase { focus, shortBreak, longBreak }

PomodoroPhase _pomodoroPhaseFromWire(String value) => switch (value) {
  'shortBreak' => PomodoroPhase.shortBreak,
  'longBreak' => PomodoroPhase.longBreak,
  _ => PomodoroPhase.focus,
};

/// 离开页面后的处理结果。
class AwayOutcome {
  const AwayOutcome({
    required this.awaySeconds,
    required this.counted,
    required this.triggeredPause,
  });

  final int awaySeconds;
  final bool counted;
  final bool triggeredPause;

  static const AwayOutcome none = AwayOutcome(
    awaySeconds: 0,
    counted: false,
    triggeredPause: false,
  );
}

/// 专注计时状态机（附录 C.2）。
///
/// - 500ms tick（60x 时 250ms）；墙钟差值 × 倍速累加，小数余量保留；
/// - 暂停累加 `pauseSeconds`；
/// - 离开 ≤ 宽限计入；> 宽限不补、暂停、记分心；
/// - countdown 达目标 / countup 240min / 抵达终点自动结算。
class FocusTimerEngine {
  FocusTimerEngine({
    required this.config,
    required DateTime startedAt,
    DateTime? wallNow,
    this.effectiveSeconds = 0,
    this.pauseSeconds = 0,
    this.distractSeconds = 0,
    this.distractCount = 0,
    this.isPaused = false,
    this.targetReached = false,
    this.overtimeAccepted = false,
    this.lastAnnouncedMilestoneIndex = -1,
    int? speedMultiplier,
    this.baseEffectiveSeconds = 0,
    this.baseMetersEarned = 0,
    this.pomodoroPhase = PomodoroPhase.focus,
    this.pomodoroPhaseSeconds = 0,
    this.pomodoroCycle = 0,
  }) : startedAt = startedAt.toLocal(),
       speedMultiplier = speedMultiplier ?? config.demoSpeedMultiplier,
       _lastWall = wallNow ?? DateTime.now();

  /// 从崩溃快照恢复。
  factory FocusTimerEngine.restore(
    ActiveFocusSnapshot snapshot, {
    DateTime? wallNow,
  }) => FocusTimerEngine(
    config: snapshot.config,
    startedAt: DateTime.parse(snapshot.sessionStartedAtIso),
    wallNow: wallNow,
    effectiveSeconds: snapshot.effectiveSeconds,
    pauseSeconds: snapshot.pauseSeconds,
    distractSeconds: snapshot.distractSeconds,
    distractCount: snapshot.distractCount,
    baseEffectiveSeconds: snapshot.baseEffectiveSeconds,
    baseMetersEarned: snapshot.baseMetersEarned,
    pomodoroPhase: _pomodoroPhaseFromWire(snapshot.pomodoroPhase),
    pomodoroPhaseSeconds: snapshot.pomodoroPhaseSeconds,
    pomodoroCycle: snapshot.pomodoroCycle,
    isPaused: snapshot.isPaused,
    overtimeAccepted: snapshot.overtimeAccepted,
    targetReached:
        snapshot.config.timerMode == TimerMode.countdown &&
        snapshot.effectiveSeconds >= snapshot.config.durationMinutes * 60,
  );

  static const int countupAutoSettleMinutes = 240;

  final DepartureConfig config;

  /// 会话开始时刻（本地）。
  final DateTime startedAt;

  /// 当前演示倍速（会话内可切换，默认取配置）。
  int speedMultiplier;

  double effectiveSeconds;

  /// 旧档位快照的迁移基准；新会话均为 0。
  final double baseEffectiveSeconds;
  final double baseMetersEarned;

  /// 番茄计时状态（仅 pomodoro 模式使用）。
  PomodoroPhase pomodoroPhase;
  double pomodoroPhaseSeconds;
  int pomodoroCycle;

  double pauseSeconds;
  double distractSeconds;
  int distractCount;
  bool isPaused;
  bool targetReached;
  bool overtimeAccepted;
  int lastAnnouncedMilestoneIndex;

  DateTime _lastWall;
  DateTime? _awaySince;
  double _fractionalSeconds = 0;
  int _lastSnapshotBucket = -1;

  double? get targetSeconds => config.timerMode == TimerMode.countdown
      ? config.durationMinutes * 60.0
      : null;

  bool get isOvertime =>
      targetSeconds != null &&
      targetReached &&
      effectiveSeconds > targetSeconds!;

  double get overtimeSeconds => targetSeconds == null
      ? 0
      : math.max(0, effectiveSeconds - targetSeconds!);

  bool get countupLimitReached =>
      config.timerMode == TimerMode.countup &&
      effectiveSeconds >= countupAutoSettleMinutes * 60;

  /// 本次会话新增里程（未含路线累计里程，clamp 由调用方处理）。
  double sessionMeters() {
    final double newSeconds = effectiveSeconds > baseEffectiveSeconds
        ? effectiveSeconds - baseEffectiveSeconds
        : 0;
    return baseMetersEarned + newSeconds / 60 * kMetersPerFocusMinute;
  }

  /// 单次 tick 允许结算的最大墙钟差。
  ///
  /// tick 是「单调累加」模型：系统挂起 / Doze / 进程冻结后，下一次 tick
  /// 的 delta 会吞掉整段后台时间。这里设上限做保守结算（超出部分不计入，
  /// 宁可少算也不虚增），离场时长的正确归属由生命周期回调负责
  /// （A3-focus-01 / A3-focus-09）。
  static const Duration maxTickGap = Duration(minutes: 2);

  /// 按墙钟推进（tick 间隔由 UI 控制：1x 500ms / 60x 250ms）。
  void tick(DateTime wallNow) {
    final int deltaMs = wallNow
        .difference(_lastWall)
        .inMilliseconds
        .clamp(0, maxTickGap.inMilliseconds);
    final double realDelta = deltaMs / 1000;
    _lastWall = wallNow;

    if (isPaused) {
      _fractionalSeconds += realDelta;
      final int whole = _fractionalSeconds.floor();
      if (whole >= 1) {
        _fractionalSeconds -= whole;
        pauseSeconds += whole;
      }
      return;
    }

    final double scaled = realDelta * speedMultiplier;
    _fractionalSeconds += scaled;
    final int whole = _fractionalSeconds.floor();
    if (whole >= 1) {
      _fractionalSeconds -= whole;
      if (isPomodoro) {
        _advancePomodoro(whole.toDouble());
      } else {
        effectiveSeconds += whole;
      }
    }
    if (!isPomodoro) _checkTargetReached();
  }

  bool get isPomodoro => config.timerMode == TimerMode.pomodoro;

  double get pomodoroPhaseTotalSeconds => switch (pomodoroPhase) {
    PomodoroPhase.focus => config.pomodoroFocusMinutes * 60.0,
    PomodoroPhase.shortBreak => config.pomodoroBreakMinutes * 60.0,
    PomodoroPhase.longBreak => config.pomodoroLongBreakMinutes * 60.0,
  };

  double get pomodoroPhaseRemainingSeconds {
    final double remain = pomodoroPhaseTotalSeconds - pomodoroPhaseSeconds;
    return remain < 0 ? 0 : remain;
  }

  bool get isPomodoroBreak => pomodoroPhase != PomodoroPhase.focus;

  /// 当前进行到第几轮（1..cycles）。
  int get pomodoroRound {
    final int per = config.pomodoroCycles <= 0 ? 4 : config.pomodoroCycles;
    final int base = pomodoroPhase == PomodoroPhase.focus
        ? pomodoroCycle + 1
        : (pomodoroCycle <= 0 ? 1 : pomodoroCycle);
    return ((base - 1) % per) + 1;
  }

  /// 推进番茄阶段：行军计入有效时长，歇脚不计入；跨阶段用剩余秒续算。
  void _advancePomodoro(double seconds) {
    double remaining = seconds;
    int guard = 0;
    while (remaining > 0 && guard < 10000) {
      guard += 1;
      if (pomodoroPhase == PomodoroPhase.focus) {
        final double total = config.pomodoroFocusMinutes * 60.0;
        final double space = total - pomodoroPhaseSeconds;
        final double used = remaining < space ? remaining : space;
        pomodoroPhaseSeconds += used;
        effectiveSeconds += used;
        remaining -= used;
        if (pomodoroPhaseSeconds >= total - 1e-6) {
          final int completed = pomodoroCycle + 1;
          pomodoroCycle = completed;
          final int cycles = config.pomodoroCycles <= 0
              ? 4
              : config.pomodoroCycles;
          pomodoroPhase = completed % cycles == 0
              ? PomodoroPhase.longBreak
              : PomodoroPhase.shortBreak;
          pomodoroPhaseSeconds = 0;
        }
      } else {
        final double total = pomodoroPhase == PomodoroPhase.longBreak
            ? config.pomodoroLongBreakMinutes * 60.0
            : config.pomodoroBreakMinutes * 60.0;
        final double space = total - pomodoroPhaseSeconds;
        final double used = remaining < space ? remaining : space;
        pomodoroPhaseSeconds += used;
        remaining -= used;
        if (pomodoroPhaseSeconds >= total - 1e-6) {
          pomodoroPhase = PomodoroPhase.focus;
          pomodoroPhaseSeconds = 0;
        }
      }
    }
  }

  void pause(DateTime wallNow) {
    tick(wallNow);
    isPaused = true;
  }

  void resume(DateTime wallNow) {
    isPaused = false;
    _lastWall = wallNow;
  }

  /// countdown 达目标且尚未选择继续（用于提示/铃音）。
  bool get targetPromptPending => targetReached && !overtimeAccepted;

  void acceptOvertime() {
    overtimeAccepted = true;
  }

  void onLeave(DateTime wallNow) {
    _awaySince = wallNow;
  }

  /// 回前台：≤ 宽限计入；> 宽限不补、暂停并记分心；无宽限/关闭同步则不做判定。
  AwayOutcome onReturn({
    required DateTime wallNow,
    required int graceSeconds,
    required bool focusModeSync,
  }) {
    final DateTime? since = _awaySince;
    if (since == null) return AwayOutcome.none;
    _awaySince = null;
    final int awaySeconds = math.max(
      0,
      (wallNow.difference(since).inMilliseconds / 1000).round(),
    );
    _lastWall = wallNow;

    if (graceSeconds <= 0 || !focusModeSync) {
      return AwayOutcome(
        awaySeconds: awaySeconds,
        counted: false,
        triggeredPause: false,
      );
    }

    if (awaySeconds > graceSeconds) {
      isPaused = true;
      distractCount += 1;
      distractSeconds += awaySeconds;
      return AwayOutcome(
        awaySeconds: awaySeconds,
        counted: false,
        triggeredPause: true,
      );
    }

    effectiveSeconds += awaySeconds * speedMultiplier;
    _checkTargetReached();
    return AwayOutcome(
      awaySeconds: awaySeconds,
      counted: true,
      triggeredPause: false,
    );
  }

  /// 里程碑实时播报：idx>lastAnnounced，当前已越过且 base 尚未越过。
  int? milestoneToAnnounce({
    required Route route,
    required double baseWalkedMeters,
    required double currentWalkedMeters,
  }) {
    for (int idx = 1; idx < route.milestones.length; idx += 1) {
      final double threshold = route.milestones[idx].thresholdMeters;
      if (idx > lastAnnouncedMilestoneIndex &&
          currentWalkedMeters >= threshold &&
          baseWalkedMeters < threshold) {
        lastAnnouncedMilestoneIndex = idx;
        return idx;
      }
    }
    return null;
  }

  /// 恢复会话时不重播已越过里程碑（附录 C.2）。
  void suppressAnnouncementsThrough({
    required Route route,
    required double walkedMeters,
  }) {
    for (int idx = 1; idx < route.milestones.length; idx += 1) {
      if (walkedMeters >= route.milestones[idx].thresholdMeters) {
        lastAnnouncedMilestoneIndex = idx;
      }
    }
  }

  /// 每 5 秒保存一次快照（以 `floor(effective/5)` 触发）。
  bool shouldSaveSnapshot() {
    if (effectiveSeconds <= 0) return false;
    final int bucket = (effectiveSeconds / 5).floor();
    if (bucket <= _lastSnapshotBucket) return false;
    _lastSnapshotBucket = bucket;
    return true;
  }

  ActiveFocusSnapshot buildSnapshot({
    required String routeId,
    required DateTime now,
    List<PendingMoment> pendingMoments = const <PendingMoment>[],
  }) => ActiveFocusSnapshot(
    routeId: routeId,
    config: config,
    sessionStartedAtIso: startedAt.toUtc().toIso8601String(),
    effectiveSeconds: effectiveSeconds,
    pauseSeconds: pauseSeconds,
    distractSeconds: distractSeconds,
    distractCount: distractCount,
    savedAtMs: now.millisecondsSinceEpoch,
    pendingMoments: pendingMoments,
    baseEffectiveSeconds: baseEffectiveSeconds,
    baseMetersEarned: baseMetersEarned,
    pomodoroPhase: pomodoroPhase.name,
    pomodoroPhaseSeconds: pomodoroPhaseSeconds,
    pomodoroCycle: pomodoroCycle,
    isPaused: isPaused,
    overtimeAccepted: overtimeAccepted,
  );

  void _checkTargetReached() {
    final double? target = targetSeconds;
    if (target != null && !targetReached && effectiveSeconds >= target) {
      targetReached = true;
    }
  }
}
