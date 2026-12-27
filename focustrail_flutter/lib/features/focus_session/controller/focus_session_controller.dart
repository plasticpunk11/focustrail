import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../core/services/screen_awake.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/journey_whisper.dart';
import '../../../domain/models/roam_encounter.dart';
import '../../../domain/models/roam_graph.dart';
import '../../../domain/models/roam_session.dart';
import '../../../domain/models/roam_session_spec.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/terrain_profile.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/focus_timer_engine.dart';
import '../../../domain/services/roam_encounter_engine.dart';
import '../../../domain/services/roam_route_extender.dart';
import '../../../domain/services/roam_route_resolver.dart';
import '../../../domain/services/soundscape_director.dart';
import '../../../domain/services/terrain_profile_builder.dart';
import '../../../domain/support/roam_policy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n/roam_encounter_copy.dart';
import '../../../shared/notifications/notification_providers.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../audio/ambient_audio_service.dart';

part 'focus_session_state.dart';

/// 一次专注会话的不可变入参（Route + 目录 + 配置 + 可选快照）。
class FocusSessionController
    extends AutoDisposeFamilyNotifier<FocusSessionState, FocusSessionArgs> {
  late FocusTimerEngine _engine;
  late FocusStore _store;
  late final AmbientAudioService _audio;
  late double _baseWalkedMeters;
  late Route _route;

  RoamSessionSpec? _roamSpec;
  RoamGraph? _roamGraph;
  RoamRoute? _roamRoute;
  final List<RoamEncounter> _encounters = <RoamEncounter>[];
  final List<JourneyWhisper> _journeyWhispers = <JourneyWhisper>[];
  final Set<String> _triggeredPoiIds = <String>{};
  double? _lastEncounterAtM;
  double? _lastEncounterAtS;
  double _roamWalkedOffset = 0;
  bool _extending = false;
  bool _extensionUnavailable = false;

  static const RoamEncounterEngine _roamEncounterEngine = RoamEncounterEngine();
  static const RoamRouteExtender _roamExtender = RoamRouteExtender();

  Timer? _ticker;
  Timer? _toastTimer;
  AppLifecycleListener? _lifecycle;

  String? _awayNotice;
  String? _toastTitle;
  String? _toastSubtitle;
  String? _errorMessage;
  AmbientMixLevels _ambientMix = const AmbientMixLevels();
  String? _tagNameCache;
  bool _soundMuted = false;

  final SoundscapeDirector _soundscapeDirector = SoundscapeDirector();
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

  /// Toast / 结算错误等文案按当前 catalog 语言解析，避免在引擎层写死中文。
  AppLocalizations get _l10n => lookupAppLocalizations(
    ref.read(catalogLocaleProvider) ?? const Locale('zh'),
  );

  bool get _screenAlwaysOn =>
      ref.read(settingsProvider).valueOrNull?.screenAlwaysOn ?? true;

  @override
  FocusSessionState build(FocusSessionArgs args) {
    _clock = ref.read(clockProvider);
    final ActiveFocusSnapshot? restored = args.restoredSnapshot;
    final DateTime now = _now;
    _route = args.route;
    _roamSpec = args.roamSpec;
    _roamGraph = args.roamGraph;
    _roamRoute = args.roamSpec?.roamRoute;
    _encounters.clear();
    _journeyWhispers.clear();
    _triggeredPoiIds.clear();
    _lastEncounterAtM = null;
    _lastEncounterAtS = null;
    _roamWalkedOffset = 0;
    _extending = false;
    _extensionUnavailable = false;

    _engine = restored == null
        ? FocusTimerEngine(config: args.config, startedAt: now, wallNow: now)
        : FocusTimerEngine.restore(restored, wallNow: now);
    _store = ref.read(focusStoreProvider);
    _audio = ref.read(ambientAudioProvider);
    _graceSeconds = ref.read(settingsProvider).valueOrNull?.graceSeconds ?? 0;
    _autoSoundscape = true;
    _ambientMix = args.config.ambientMix;
    // §3.8 代入感走感官通道：用户未选音源时默认平稳雨声（频谱均匀，
    // 大脑归为背景），而非自动导演随里程切换风/溪/鸟制造变化打断专注。
    if (!_ambientMix.hasAnyChannel) {
      _ambientMix = const AmbientMixLevels(rain: 0.35);
      _autoSoundscape = false;
    }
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
    final List<Trek> treks =
        ref.read(treksProvider).valueOrNull ?? const <Trek>[];
    // 漫游：新会话从 0 起；恢复同一 active 会话由快照里的引擎基准与
    // `roamWalkedMeters` 承载，不叠加历史 `Trek.walkedMeters`。
    _baseWalkedMeters = args.isParty || args.isRoam
        ? 0
        : (_findBaseTrek(treks, args.route.id)?.walkedMeters ?? 0);

    if (restored != null) {
      if (args.isRoam) {
        _encounters.addAll(restored.encounters);
        for (final RoamEncounter encounter in _encounters) {
          _triggeredPoiIds.add(encounter.poiId);
          if (_lastEncounterAtM == null || encounter.atM > _lastEncounterAtM!) {
            _lastEncounterAtM = encounter.atM;
          }
          if (_lastEncounterAtS == null ||
              encounter.atSeconds > _lastEncounterAtS!) {
            _lastEncounterAtS = encounter.atSeconds;
          }
        }
        final double? savedWalked = restored.roamWalkedMeters;
        if (savedWalked != null) {
          _roamWalkedOffset = savedWalked - _engine.sessionMeters();
        }
      }
      // 恢复会话不重播已越过的里程碑。
      _engine.suppressAnnouncementsThrough(
        route: _route,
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
      _toastTimer?.cancel();
      _lifecycle?.dispose();
      unawaited(ScreenAwake.disable());
      _audio.stop();
      if (!_finished && _engine.effectiveSeconds > 0) {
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
    if (arg.isRoam) {
      // 漫游无终点：不 clamp 到 route.totalMeters。
      return _engine.sessionMeters() + _roamWalkedOffset;
    }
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
    if (_finished || _settling || (_awayActive && _monitorEnabled)) return;
    final DateTime now = _now;
    _engine.tick(now);

    if (_engine.shouldSaveSnapshot()) {
      _persistSnapshot();
    }

    final double currentWalked = _currentWalkedMeters();

    if (arg.isRoam) {
      _maybeExtendRoamRoute(currentWalked);
      _maybeHandleRoamEncounters(currentWalked, now);
      _maybeHandleTarget(_route, currentWalked);
    } else {
      _maybeAnnounceMilestone(_route, currentWalked);
      _maybeHandleTarget(_route, currentWalked);
    }

    if (_finished) return;
    if (!arg.isRoam) _maybeUpdateSoundscape(now, currentWalked);
    state = _snapshot();
  }

  void _maybeExtendRoamRoute(double currentWalked) {
    if (_extending || _extensionUnavailable || _finished || _settling) return;
    final RoamSessionSpec? spec = _roamSpec;
    final RoamGraph? graph = _roamGraph;
    final RoamRoute? route = _roamRoute;
    if (spec == null || graph == null || route == null) return;
    if (currentWalked < route.distanceM - 5) return;
    _extending = true;
    try {
      final RoamRoute? extended = _roamExtender.extend(
        place: spec.place,
        graph: graph,
        route: route,
        additionalMeters: math.max(800.0, spec.targetMeters),
      );
      if (extended == null) {
        _extensionUnavailable = true;
        return;
      }
      _roamRoute = extended;
      _route = RoamRouteResolver.buildRoute(place: spec.place, route: extended);
    } finally {
      _extending = false;
    }
  }

  void _maybeHandleRoamEncounters(double currentWalked, DateTime now) {
    final RoamRoute? route = _roamRoute;
    if (route == null || route.encounters.isEmpty) return;
    final List<RoamEncounter> triggered = _roamEncounterEngine.evaluate(
      seeds: route.encounters,
      walkedMeters: currentWalked,
      effectiveSeconds: _engine.effectiveSeconds,
      triggeredPoiIds: _triggeredPoiIds,
      lastTriggeredAtMeters: _lastEncounterAtM,
      lastTriggeredAtSeconds: _lastEncounterAtS,
      now: now,
    );
    if (triggered.isEmpty) return;
    for (final RoamEncounter encounter in triggered) {
      _encounters.add(encounter);
      if (_lastEncounterAtM == null || encounter.atM > _lastEncounterAtM!) {
        _lastEncounterAtM = encounter.atM;
      }
      if (_lastEncounterAtS == null ||
          encounter.atSeconds > _lastEncounterAtS!) {
        _lastEncounterAtS = encounter.atSeconds;
      }
    }
    final RoamEncounter latest = triggered.last;
    final String line = roamEncounterLine(_l10n, latest.category);
    _toastTitle = _l10n.encounterToastTitle(latest.name);
    _toastSubtitle = _l10n.encounterToastSubtitle(line);
    unawaited(HapticFeedback.lightImpact());
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 3500), () {
      _toastTitle = null;
      _toastSubtitle = null;
      if (!_finished) state = _snapshot();
    });
  }

  void _maybeUpdateSoundscape(DateTime now, double walkedMeters) {
    if (arg.isRoam) return;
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

  void _maybeAnnounceMilestone(Route route, double currentWalked) {
    if (arg.isRoam) return;
    final int? index = _engine.milestoneToAnnounce(
      route: route,
      baseWalkedMeters: _baseWalkedMeters,
      currentWalkedMeters: currentWalked,
    );
    if (index == null) return;

    final String name = route.milestones[index].name;
    _toastTitle = _l10n.focusSessionMilestoneReached(name);
    _toastSubtitle = route.milestones[index].note;

    _audio.playMilestoneChime();
    // §3.8 触觉通道：抵达里程碑一次短震动（事件驱动，不持续打扰）。
    unawaited(HapticFeedback.mediumImpact());
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 4500), () {
      _toastTitle = null;
      _toastSubtitle = null;
      if (!_finished) state = _snapshot();
    });
  }

  void _maybeHandleTarget(Route route, double currentWalked) {
    if (arg.isRoam) {
      // 漫游无终点：不因走完预生成路线自动结算；倒计时到点提示可继续/结束，
      // 正计时 90 分钟上限到点结束，番茄照旧。
      if (_engine.config.timerMode == TimerMode.countdown &&
          _engine.targetReached) {
        if (_targetNotified) return;
        _targetNotified = true;
        _audio.playCompletionChime();
        unawaited(
          ref
              .read(notificationServiceProvider)
              .showTargetReached(
                title: route.name,
                body: _l10n.notificationFocusTargetBody(
                  _engine.config.durationMinutes,
                ),
              ),
        );
        return;
      }
      if (_engine.config.timerMode == TimerMode.countup &&
          roamCountupCapReached(_engine.effectiveSeconds)) {
        unawaited(finish(abandoned: false));
      }
      return;
    }

    if (currentWalked >= route.totalMeters) {
      unawaited(finish(abandoned: false));
      return;
    }

    if (_engine.config.timerMode == TimerMode.countdown &&
        _engine.targetReached) {
      if (_targetNotified) return;
      _targetNotified = true;
      _audio.playCompletionChime();
      unawaited(
        ref
            .read(notificationServiceProvider)
            .showTargetReached(
              title: route.name,
              body: lookupAppLocalizations(
                ref.read(catalogLocaleProvider) ?? const Locale('zh'),
              ).notificationFocusTargetBody(_engine.config.durationMinutes),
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

  void setSpeedMultiplier(int speed) {
    if (_finished || _settling) return;
    if (speed != 1 && speed != 60) return;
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
    if (_awayActive || !_monitorEnabled) return;
    _engine.tick(_now);
    _awayActive = true;
    _engine.onLeave(_now);
    _persistSnapshot();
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
    // 超过宽限回到前台时暂停并提示离开了多久；宽限内正常补计则清掉旧提示。
    _awayNotice = outcome.triggeredPause
        ? lookupAppLocalizations(
            ref.read(catalogLocaleProvider) ?? const Locale('zh'),
          ).focusSessionAwayNotice(outcome.awaySeconds)
        : null;
    state = _snapshot();
  }

  void _persistSnapshot() {
    if (_engine.effectiveSeconds <= 0) return;
    ActiveFocusSnapshot snapshot = _engine.buildSnapshot(
      routeId: _route.id,
      now: _now,
    );
    if (arg.isRoam) {
      final RoamSessionSpec? spec = _roamSpec;
      final RoamRoute? roamRoute = _roamRoute;
      if (spec == null || roamRoute == null) return;
      snapshot = snapshot.copyWith(
        placeId: spec.placeId,
        seed: spec.seed,
        graphVersion: roamRoute.graphVersion ?? spec.graphVersion,
        algorithmVersion: roamRoute.algorithmVersion ?? spec.algorithmVersion,
        roamWalkedMeters: _currentWalkedMeters(),
        currentNodeId: roamRoute.nodeIds.isEmpty
            ? null
            : roamRoute.nodeIds.last,
        visitedEdgeIds: roamRoute.edgeIds,
        encounters: List<RoamEncounter>.unmodifiable(_encounters),
        routeSnapshotJson: jsonEncode(roamRoute.toJson()),
      );
    }
    unawaited(
      _store.saveSnapshot(snapshot).catchError((
        Object error,
        StackTrace stack,
      ) {
        debugPrint('[focus] saveSnapshot failed: $error');
      }),
    );
  }

  /// 记录本次专注出现的路途感受（结算「这一路」/ 明信片消费）。
  void setJourneyWhispers(List<JourneyWhisper> whispers) {
    _journeyWhispers
      ..clear()
      ..addAll(whispers);
  }

  Future<void> finish({required bool abandoned}) async {
    if (_finished || _settling) return;
    _settling = true;
    state = _snapshot();
    _ticker?.cancel();
    _toastTimer?.cancel();
    _audio.stop();
    unawaited(ScreenAwake.disable());

    try {
      final RoamSessionSpec? roamSpec = _roamSpec;
      final RoamRoute? roamRoute = _roamRoute;
      final result = await _store.settle(
        SettlementRequest(
          route: _route,
          config: _engine.config,
          effectiveSeconds: _engine.effectiveSeconds,
          sessionMeters: _engine.sessionMeters(),
          pauseSeconds: _engine.pauseSeconds,
          distractSeconds: _engine.distractSeconds,
          distractCount: _engine.distractCount,
          startedAtIso: _engine.startedAt.toUtc().toIso8601String(),
          abandoned: abandoned,
          roam: arg.isRoam && roamSpec != null && roamRoute != null
              ? RoamSettlementInfo(
                  placeId: roamSpec.placeId,
                  seed: roamSpec.seed,
                  graphVersion: roamRoute.graphVersion ?? roamSpec.graphVersion,
                  algorithmVersion:
                      roamRoute.algorithmVersion ?? roamSpec.algorithmVersion,
                  encounters: List<RoamEncounter>.unmodifiable(_encounters),
                  routeSnapshotJson: jsonEncode(roamRoute.toJson()),
                  walkedMeters: _currentWalkedMeters(),
                )
              : null,
          journeyWhispers: List<JourneyWhisper>.unmodifiable(_journeyWhispers),
        ),
        now: _now,
      );
      _finished = true;
      state = _snapshot(finished: true);

      final OverlayController overlay = ref.read(
        overlayControllerProvider.notifier,
      );
      if (arg.isRoam) {
        overlay.closeIfContains<RoamSessionOverlay>();
        final RoamSession? roamSession = result.roamSession;
        if (roamSession != null && roamSpec != null) {
          overlay.open(
            RoamSettleOverlay(session: roamSession, placeId: roamSpec.placeId),
          );
        }
      } else {
        overlay.closeIfContains<FocusSessionOverlay>();
        overlay.open(
          arg.isParty
              ? PartySettleOverlay(result: result)
              : SettlementOverlay(result: result),
        );
      }
    } on Object catch (error) {
      _settling = false;
      _finished = false;
      _errorMessage = _l10n.focusSessionSettleFailed('$error');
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
      encounterToastTitle: _toastTitle,
      encounterToastSubtitle: _toastSubtitle,
      settling: settling ?? _settling,
      finished: finished ?? _finished,
      errorMessage: errorMessage ?? _errorMessage,
      roamRoute: _roamRoute,
      roamEncounters: List<RoamEncounter>.unmodifiable(_encounters),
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
