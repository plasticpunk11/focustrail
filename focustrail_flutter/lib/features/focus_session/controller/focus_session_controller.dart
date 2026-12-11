import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode, kProfileMode;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/services/notification_providers.dart';
import '../../../core/services/screen_awake.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/pending_moment.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/terrain_profile.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/focus_timer_engine.dart';
import '../../../domain/services/narrative_engine.dart';
import '../../../domain/services/soundscape_director.dart';
import '../../../domain/services/terrain_profile_builder.dart';
import '../../../domain/services/track_geometry.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../audio/ambient_audio_service.dart';

/// 一次专注会话的不可变入参（Route + 目录 + 配置 + 可选快照）。
class FocusSessionArgs {
  const FocusSessionArgs({
    required this.route,
    required this.catalog,
    required this.config,
    this.restoredSnapshot,
    this.isParty = false,
  });

  final Route route;
  final TrailCatalog catalog;
  final DepartureConfig config;
  final ActiveFocusSnapshot? restoredSnapshot;

  /// 结伴模式：本场里程从 0 起，不叠加历史 `Trek.walkedMeters`（可重走已完成路线）。
  final bool isParty;

  int? get restoredSnapshotSavedAtMs => restoredSnapshot?.savedAtMs;

  @override
  bool operator ==(Object other) =>
      other is FocusSessionArgs &&
      other.route.id == route.id &&
      other.config == config &&
      other.restoredSnapshotSavedAtMs == restoredSnapshotSavedAtMs &&
      other.isParty == isParty;

  @override
  int get hashCode =>
      Object.hash(route.id, config, restoredSnapshotSavedAtMs, isParty);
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
    required this.pendingMoments,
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
    this.momentWhisper,
    this.encounterToastTitle,
    this.encounterToastSubtitle,
    this.settling = false,
    this.finished = false,
    this.errorMessage,
  });

  final double effectiveSeconds;
  final double sessionMeters;
  final double pauseSeconds;
  final double distractSeconds;
  final int distractCount;
  final bool isPaused;
  final bool targetReached;
  final bool overtimeAccepted;
  final List<PendingMoment> pendingMoments;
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
  final String? momentWhisper;
  final String? encounterToastTitle;
  final String? encounterToastSubtitle;
  final bool settling;
  final bool finished;
  final String? errorMessage;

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
class FocusSessionController
    extends AutoDisposeFamilyNotifier<FocusSessionState, FocusSessionArgs> {
  late FocusTimerEngine _engine;
  late CumulativeTrack _track;
  late FocusStore _store;
  late final AmbientAudioService _audio;
  late double _baseWalkedMeters;

  Timer? _ticker;
  Timer? _whisperTimer;
  Timer? _toastTimer;
  AppLifecycleListener? _lifecycle;

  String? _awayNotice;
  String? _momentWhisper;
  String? _toastTitle;
  String? _toastSubtitle;
  String? _errorMessage;
  List<PendingMoment> _pendingMoments = const <PendingMoment>[];
  AmbientMixLevels _ambientMix = const AmbientMixLevels();
  String? _tagNameCache;
  bool _soundMuted = false;

  final SoundscapeDirector _soundscapeDirector = SoundscapeDirector();
  late final NarrativeEngine _narrative;
  List<TerrainSegment> _terrainProfile = const <TerrainSegment>[];
  bool _autoSoundscape = true;

  bool _awayActive = false;
  bool _targetNotified = false;
  bool _finished = false;
  bool _settling = false;
  int _graceSeconds = 0;

  bool get _monitorEnabled => _engine.config.focusModeSync && _graceSeconds > 0;

  late final DateTime Function() _clock;

  DateTime get _now => _clock();

  bool get _screenAlwaysOn =>
      ref.read(settingsProvider).valueOrNull?.screenAlwaysOn ?? true;

  /// 控制器不持 BuildContext：按目录语言查 ARB（与 plan_reminder_coordinator 同法）。
  AppLocalizations get _l10n {
    final Locale locale = ref.read(catalogLocaleProvider) ?? const Locale('zh');
    return lookupAppLocalizations(locale);
  }

  @override
  FocusSessionState build(FocusSessionArgs args) {
    _clock = ref.read(clockProvider);
    final ActiveFocusSnapshot? restored = args.restoredSnapshot;
    final DateTime now = _now;

    _engine = restored == null
        ? FocusTimerEngine(config: args.config, startedAt: now, wallNow: now)
        : FocusTimerEngine.restore(restored, wallNow: now);
    _store = ref.read(focusStoreProvider);
    _audio = ref.read(ambientAudioProvider);
    _graceSeconds = ref.read(settingsProvider).valueOrNull?.graceSeconds ?? 0;
    // 冷启动可从首页恢复卡直达会话：settings 流可能尚未 emit，此时
    // graceSeconds 会静默落 0、整场分心监测失效（A3-focus-06）。
    ref.listen(settingsProvider, (_, AsyncValue<UserSettings> next) {
      _graceSeconds = next.valueOrNull?.graceSeconds ?? _graceSeconds;
    });
    _narrative = NarrativeEngine(catalog: args.catalog);
    _pendingMoments = restored?.pendingMoments ?? const <PendingMoment>[];
    _ambientMix = args.config.ambientMix;
    _terrainProfile = const TerrainProfileBuilder().build(args.route);
    // 配置页试听 → 会话沿用同一 App 级音频服务；页面切换后仍持续播放。
    _audio.setMix(_soundMuted ? const AmbientMixLevels() : _ambientMix);
    final List<FocusTag> liveTags =
        ref.read(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    for (final FocusTag tag in liveTags) {
      if (tag.id == args.config.tagId) {
        _tagNameCache = tag.name;
        break;
      }
    }
    _track = buildCumulativeTrack(
      args.route.coordinates,
      args.route.distanceKm,
    );

    final List<Trek> treks =
        ref.read(treksProvider).valueOrNull ?? const <Trek>[];
    _baseWalkedMeters = args.isParty
        ? 0
        : (_findBaseTrek(treks, args.route.id)?.walkedMeters ?? 0);

    if (restored != null) {
      // 恢复会话不重播已越过的里程碑。
      _engine.suppressAnnouncementsThrough(
        route: args.route,
        walkedMeters: _currentWalkedMeters(),
      );
      _targetNotified = _engine.targetReached;
    }

    _startTicker();
    _lifecycle = AppLifecycleListener(
      onHide: _onAway,
      onPause: _onAway,
      onShow: _onReturn,
      onResume: _onReturn,
    );

    if (_screenAlwaysOn) {
      unawaited(ScreenAwake.enable());
    }

    ref.onDispose(() {
      _ticker?.cancel();
      _whisperTimer?.cancel();
      _toastTimer?.cancel();
      _lifecycle?.dispose();
      unawaited(ScreenAwake.disable());
      _audio.stop();
      // 结算进行中不再写快照：settle 已清掉快照后若再写回，首页会出现
      // 已结算会话的「未结算恢复卡」，可二次结算（A3-focus-07）。
      if (!_finished && !_settling && _engine.effectiveSeconds > 0) {
        _persistSnapshot();
      }
    });

    return _snapshot();
  }

  Trek? _findBaseTrek(List<Trek> treks, String routeId) {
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

  double _currentWalkedMeters() {
    final double total = arg.route.totalMeters;
    final double raw = _baseWalkedMeters + _engine.sessionMeters();
    return raw < total ? raw : total;
  }

  void _startTicker() {
    _ticker?.cancel();
    final Duration interval = Duration(
      milliseconds: _engine.speedMultiplier == 60 ? 250 : 500,
    );
    _ticker = Timer.periodic(interval, (Timer _) => _tick());
  }

  void _tick() {
    // 后台期间由 `onReturn` 统一结算：≤宽限补计、>宽限暂停+记分心。
    if (_finished || _settling || _awayActive) return;
    final DateTime now = _now;
    _engine.tick(now);

    if (_engine.shouldSaveSnapshot()) {
      _persistSnapshot();
    }

    final Route route = arg.route;
    final double currentWalked = _currentWalkedMeters();
    final TrackPosition position = getPositionAtMeters(_track, currentWalked);

    _maybePickMoment(route, currentWalked, position, now);
    _maybeAnnounceMilestone(route, currentWalked);
    _maybeHandleTarget(route, currentWalked);

    if (_finished) return;
    _maybeUpdateSoundscape(now, currentWalked);
    state = _snapshot();
  }

  void _maybeUpdateSoundscape(DateTime now, double walkedMeters) {
    if (!_autoSoundscape || _soundMuted || _terrainProfile.isEmpty) return;
    final AmbientMixLevels? target = _soundscapeDirector.evaluate(
      profile: _terrainProfile,
      meters: walkedMeters,
      isBreak: _engine.isPomodoroBreak,
      now: now,
    );
    if (target == null) return;
    _ambientMix = target;
    _audio.setMix(target);
  }

  void _maybePickMoment(
    Route route,
    double currentWalked,
    TrackPosition position,
    DateTime now,
  ) {
    if (_engine.isPaused) return;
    final PendingMoment? moment = _narrative.pickPendingMomentIfDue(
      route: route,
      effectiveSeconds: _engine.effectiveSeconds,
      currentWalkedMeters: currentWalked,
      currentElevationM: position.ele,
      existingMoments: _pendingMoments,
      now: now,
    );
    if (moment == null) return;

    _pendingMoments = <PendingMoment>[..._pendingMoments, moment];
    _momentWhisper = moment.briefHint;
    _whisperTimer?.cancel();
    _whisperTimer = Timer(const Duration(milliseconds: 4500), () {
      _momentWhisper = null;
      if (!_finished) state = _snapshot();
    });
  }

  void _maybeAnnounceMilestone(Route route, double currentWalked) {
    final int? index = _engine.milestoneToAnnounce(
      route: route,
      baseWalkedMeters: _baseWalkedMeters,
      currentWalkedMeters: currentWalked,
    );
    if (index == null) return;

    final TrailEncounter? encounter = arg.catalog.encounterForMilestone(
      route.id,
      index,
    );
    final AppLocalizations l10n = _l10n;
    final String name = route.milestones[index].name;
    _toastTitle = encounter == null
        ? l10n.focusSessionMilestoneReached(name)
        : l10n.focusSessionEncounterUnlocked(encounter.title);
    _toastSubtitle = encounter == null
        ? route.milestones[index].note
        : l10n.focusSessionEncounterSubtitle(name);

    _audio.playMilestoneChime();
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 4500), () {
      _toastTitle = null;
      _toastSubtitle = null;
      if (!_finished) state = _snapshot();
    });
  }

  void _maybeHandleTarget(Route route, double currentWalked) {
    if (currentWalked >= route.totalMeters) {
      unawaited(finish(abandoned: false));
      return;
    }

    if (_engine.config.timerMode == TimerMode.countdown &&
        _engine.targetReached) {
      if (_targetNotified) return;
      _targetNotified = true;
      _audio.playCompletionChime();
      final AppLocalizations l10n = _l10n;
      unawaited(
        ref
            .read(notificationServiceProvider)
            .showTargetReached(
              title: l10n.notificationFocusTargetTitle,
              body: l10n.notificationFocusTargetBody(
                _engine.config.durationMinutes,
              ),
            ),
      );
      return;
    }

    if (_engine.countupLimitReached) {
      unawaited(finish(abandoned: false));
    }
  }

  void togglePause({bool dismissNotice = true}) {
    if (_finished || _settling) return;
    final DateTime now = _now;
    if (dismissNotice) _awayNotice = null;
    if (_engine.isPaused) {
      _engine.resume(now);
    } else {
      _engine.pause(now);
    }
    state = _snapshot();
  }

  /// 60× 仅用于演示/走查：生产包若允许，演示会话会全额计入统计、成就与
  /// 连续天数（无 isDemo 标记，A3-focus-10）。release 下直接忽略。
  static const bool _demoSpeedEnabled = kDebugMode || kProfileMode;

  void setSpeedMultiplier(int speed) {
    if (_finished || _settling) return;
    if (speed != 1 && speed != 60) return;
    if (speed == 60 && !_demoSpeedEnabled) return;
    if (_engine.speedMultiplier == speed) return;
    _engine.tick(_now);
    _engine.speedMultiplier = speed;
    _startTicker();
    state = _snapshot();
  }

  void setAmbientMix(AmbientMixLevels mix) {
    _ambientMix = mix;
    _autoSoundscape = false;
    _audio.setMix(_soundMuted ? const AmbientMixLevels() : mix);
    state = _snapshot();
  }

  void toggleMute() {
    _soundMuted = !_soundMuted;
    _audio.setMix(_soundMuted ? const AmbientMixLevels() : _ambientMix);
    state = _snapshot();
  }

  void acceptOvertime() {
    _engine.acceptOvertime();
    state = _snapshot();
  }

  void dismissAwayNotice() {
    _awayNotice = null;
    state = _snapshot();
  }

  void dismissEncounterToast() {
    _toastTitle = null;
    _toastSubtitle = null;
    state = _snapshot();
  }

  void _onAway() {
    if (_finished || _settling) return;
    if (_engine.isPaused) {
      _engine.tick(_now);
      return;
    }
    if (_awayActive) return;
    _engine.tick(_now);
    _awayActive = true;
    // 离场时长一律交给引擎判定（≤宽限计入、>宽限不补计）；`focusModeSync`
    // 只决定是否落快照/记分心，不能 gating 计时——否则关闭分心监测时后台
    // 离场时长会被全额计入专注（A3-focus-01）。
    _engine.onLeave(_now);
    if (_monitorEnabled) _persistSnapshot();
  }

  void _onReturn() {
    if (_finished || _settling || !_awayActive) return;
    _awayActive = false;
    // 回到前台时恢复可能被系统打断的循环声部（来电、耳机拔出等）。
    _audio.resume();
    final AwayOutcome outcome = _engine.onReturn(
      wallNow: _now,
      graceSeconds: _graceSeconds,
      focusModeSync: _engine.config.focusModeSync,
    );
    if (outcome.triggeredPause) {
      // 引擎只给秒数，文案由控制器按当前语言生成。
      _awayNotice = _l10n.focusSessionAwayNotice(outcome.awaySeconds);
    }
    state = _snapshot();
  }

  void _persistSnapshot() {
    if (_engine.effectiveSeconds <= 0) return;
    final ActiveFocusSnapshot snapshot = _engine.buildSnapshot(
      routeId: arg.route.id,
      now: _now,
      pendingMoments: _pendingMoments,
    );
    unawaited(_store.saveSnapshot(snapshot).catchError((Object _) {}));
  }

  Future<void> finish({required bool abandoned}) async {
    if (_finished || _settling) return;
    _settling = true;
    state = _snapshot();
    _ticker?.cancel();
    _whisperTimer?.cancel();
    _toastTimer?.cancel();
    _audio.stop();
    unawaited(ScreenAwake.disable());

    try {
      final result = await _store.settle(
        SettlementRequest(
          route: arg.route,
          config: _engine.config,
          effectiveSeconds: _engine.effectiveSeconds,
          sessionMeters: _engine.sessionMeters(),
          pauseSeconds: _engine.pauseSeconds,
          distractSeconds: _engine.distractSeconds,
          distractCount: _engine.distractCount,
          startedAtIso: _engine.startedAt.toUtc().toIso8601String(),
          abandoned: abandoned,
          pendingMoments: _pendingMoments,
        ),
        now: _now,
      );
      _finished = true;
      state = _snapshot(finished: true);

      final OverlayController overlay = ref.read(
        overlayControllerProvider.notifier,
      );
      overlay.closeIfContains<FocusSessionOverlay>();
      overlay.open(
        arg.isParty
            ? PartySettleOverlay(result: result)
            : SettlementOverlay(result: result),
      );
    } on Object catch (error) {
      _settling = false;
      _finished = false;
      _errorMessage = _l10n.focusSessionSettleFailed('$error');
      // finish 开头已停音频/关常亮：失败恢复后必须还原，否则屏幕常亮与
      // 手动混音永久失效（A3-focus-05）。
      _audio.resume();
      if (_screenAlwaysOn) {
        unawaited(ScreenAwake.enable());
      }
      // 错误 banner 自动清除：失败可重试，不能永久占位。
      _toastTimer?.cancel();
      _toastTimer = Timer(const Duration(seconds: 6), () {
        if (!_finished && _errorMessage != null) {
          _errorMessage = null;
          state = _snapshot();
        }
      });
      _startTicker();
      state = _snapshot();
    }
  }

  FocusSessionState _snapshot({
    bool? settling,
    bool? finished,
    String? errorMessage,
  }) {
    return FocusSessionState(
      effectiveSeconds: _engine.effectiveSeconds,
      sessionMeters: _engine.sessionMeters(),
      pauseSeconds: _engine.pauseSeconds,
      distractSeconds: _engine.distractSeconds,
      distractCount: _engine.distractCount,
      isPaused: _engine.isPaused,
      targetReached: _engine.targetReached,
      overtimeAccepted: _engine.overtimeAccepted,
      pendingMoments: List<PendingMoment>.unmodifiable(_pendingMoments),
      speedMultiplier: _engine.speedMultiplier,
      ambientMix: _ambientMix,
      soundMuted: _soundMuted,
      tagName: _tagName(),
      pomodoroActive: _engine.isPomodoro,
      pomodoroBreak: _engine.isPomodoroBreak,
      pomodoroPhaseLabel: _engine.isPomodoro
          ? (_engine.pomodoroPhase == PomodoroPhase.longBreak
                ? _l10n.focusSessionPhaseLongBreak
                : _engine.pomodoroPhase == PomodoroPhase.shortBreak
                ? _l10n.focusSessionPhaseShortBreak
                : _l10n.focusSessionPhaseFocus)
          : '',
      pomodoroRemainingSeconds: _engine.isPomodoro
          ? _engine.pomodoroPhaseRemainingSeconds
          : 0,
      pomodoroRound: _engine.pomodoroRound,
      pomodoroCycles: _engine.config.pomodoroCycles,
      awayNotice: _awayNotice,
      momentWhisper: _momentWhisper,
      encounterToastTitle: _toastTitle,
      encounterToastSubtitle: _toastSubtitle,
      settling: settling ?? _settling,
      finished: finished ?? _finished,
      errorMessage: errorMessage ?? _errorMessage,
    );
  }

  String _tagName() {
    final String? cached = _tagNameCache;
    if (cached != null) return cached;
    final String tagId = _engine.config.tagId;
    for (final FocusTag tag in arg.catalog.focusTags) {
      if (tag.id == tagId) return tag.name;
    }
    return _l10n.focusSessionDefaultTag;
  }
}
