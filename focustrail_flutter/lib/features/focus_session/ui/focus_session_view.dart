import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/narrative_engine.dart';
import '../../../domain/services/track_geometry.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/focus_terrain_webview.dart';
import '../../../shared/map/map_runtime.dart';
import '../../../shared/map/trail_layers.dart';
import '../../../shared/map/trail_map.dart';
import '../../../shared/party/party_controller.dart';
import '../controller/focus_session_controller.dart';
import 'widgets/focus_session_banners.dart';
import 'widgets/focus_session_dialogs.dart';
import 'widgets/focus_session_hud.dart';
import 'widgets/focus_session_mixer.dart';
import 'widgets/focus_session_party.dart';
import 'widgets/focus_session_sheet.dart';
import 'widgets/focus_session_top_strip.dart';

/// 专注会话（全屏页，对齐 `FocusSessionView.tsx`）。
///
/// P7 迁移说明：按钮/图标按钮/滑块/加载态走 core 薄封装，图标统一
/// Lucide；专注 HUD、地图、顶部进度条、结束确认与放弃抽屉的视觉保持
/// 自定义实现，业务状态机零改动。
///
/// 各区块已拆到 `ui/widgets/`（TopStatusStrip / SensoryStrip / Sheet /
/// MixerPopover / Banners / EndConfirmDialog / MoreMenu / PartyStrips）。
/// Phase 3 地图位置为占位视图；Phase 5 接入 maplibre 专注模式。
class FocusSessionView extends ConsumerStatefulWidget {
  const FocusSessionView({
    super.key,
    required this.routeId,
    required this.config,
    this.restoredSnapshot,
    this.isParty = false,
  });

  final String routeId;
  final DepartureConfig config;
  final ActiveFocusSnapshot? restoredSnapshot;

  /// 结伴徒步模式：地图显示队友头像、底部加队伍条，本场里程从 0 起。
  final bool isParty;

  @override
  ConsumerState<FocusSessionView> createState() => _FocusSessionViewState();
}

class _FocusSessionViewState extends ConsumerState<FocusSessionView> {
  bool _showMixer = false;
  bool _showEndConfirm = false;
  bool _showMoreMenu = false;
  double _abandonSlide = 0;

  /// WebView 真 3D 初始化失败后回退到原生伪 3D（保证「一定有山体」）。
  /// Web 上同样启用：W-3 后 iframe 复用 focus_map.html，与真机同源；
  /// 加载失败仍由 onUnavailable 回退到 TrailMap。
  bool _webviewUnavailable = false;

  bool get _useWebView => mapRuntimeSupported && !_webviewUnavailable;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);

    if (catalogState.isLoading) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 22)),
      );
    }

    final TrailCatalog? catalog = catalogState.valueOrNull;
    final Route? route = catalog?.routeById(widget.routeId);
    if (catalog == null || route == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: Center(
          child: Text(
            l10n.focusSessionRouteMissing,
            style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
          ),
        ),
      );
    }

    final FocusSessionArgs args = FocusSessionArgs(
      route: route,
      catalog: catalog,
      config: widget.config,
      restoredSnapshot: widget.restoredSnapshot,
      isParty: widget.isParty,
    );
    final FocusSessionState state = ref.watch(
      focusSessionControllerProvider(args),
    );
    final FocusSessionController controller = ref.read(
      focusSessionControllerProvider(args).notifier,
    );

    // 结伴模式：队友与队伍汇总数据来自独立 PartyController，不碰单人计时状态机。
    final PartyState? party = widget.isParty
        ? ref.watch(partyControllerProvider)
        : null;

    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final Trek? baseTrek = _baseTrek(treks, route.id);
    final double baseWalkedMeters = widget.isParty
        ? 0
        : (baseTrek?.walkedMeters ?? 0);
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
    final Milestone? nextMilestone = _nextMilestone(route, currentWalkedMeters);

    final int targetSeconds = widget.config.durationMinutes * 60;
    final bool isOvertime =
        widget.config.timerMode == TimerMode.countdown &&
        state.effectiveSeconds > targetSeconds;
    final double displaySeconds = switch (widget.config.timerMode) {
      TimerMode.countdown =>
        state.overtimeAccepted || state.effectiveSeconds > targetSeconds
            ? state.effectiveSeconds - targetSeconds
            : math.max(0.0, targetSeconds - state.effectiveSeconds),
      TimerMode.countup => state.effectiveSeconds,
      TimerMode.pomodoro => state.pomodoroRemainingSeconds,
    };

    final String modeCopy = switch (widget.config.timerMode) {
      TimerMode.countdown =>
        isOvertime
            ? l10n.focusSessionOvertime
            : l10n.focusSessionTargetMode(widget.config.durationMinutes),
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
    final double remainingMeters = math.max(
      0.0,
      totalRouteMeters - currentWalkedMeters,
    );
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    // 组队模式：队友头像与队伍条。
    final List<TrailTeammate> partyTeammates = _buildPartyTeammates(
      party: party,
      selfRunMeters: currentWalkedMeters,
      selfPaused: state.isPaused,
    );
    final Widget? partyPanel = widget.isParty && party != null
        ? _buildPartyPanel(party)
        : null;

    // 把本机【本场】里程同步进 PartyController（队伍总里程 / 目标进度随之推进）。
    if (widget.isParty) {
      ref.listen<double>(
        focusSessionControllerProvider(
          args,
        ).select((FocusSessionState s) => s.sessionMeters),
        (double? previous, double next) {
          if (ref.read(partyControllerProvider) == null) return;
          ref.read(partyControllerProvider.notifier).updateSelfMeters(next);
        },
      );
    }

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: _useWebView
                ? FocusTerrainWebView(
                    route: route,
                    walkedMeters: currentWalkedMeters,
                    paused: state.isPaused || state.settling,
                    theme: settings.theme,
                    quality: settings.animationQuality,
                    landmarks: catalog.landmarks,
                    teammates: partyTeammates,
                    onUnavailable: (String reason) {
                      debugPrint(
                        '[focus] WebView 真 3D 不可用，回退原生伪 3D: $reason', // i18n-ignore: 调试日志
                      );
                      if (mounted) {
                        setState(() => _webviewUnavailable = true);
                      }
                    },
                    onTap: () => controller.togglePause(),
                  )
                : TrailMap(
                    mode: TrailMapMode.focus,
                    theme: settings.theme,
                    route: route,
                    landmarks: catalog.landmarks,
                    walkedMeters: currentWalkedMeters,
                    animationQuality: settings.animationQuality,
                    cameraFollowPaused: state.isPaused || state.settling,
                    teammates: partyTeammates,
                  ),
          ),
          if (state.isPaused)
            const Positioned.fill(child: FocusSessionPauseMask()),
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: <Widget>[
                  FocusSessionTopStatusStrip(
                    title: nextMilestone == null
                        ? l10n.focusSessionSprintFinish
                        : l10n.focusSessionNextStop(nextMilestone.name),
                    sublabel: route.name,
                    speedMultiplier: state.speedMultiplier,
                    muted: state.soundMuted || !state.hasAnySound,
                    onToggleSpeed: () => controller.setSpeedMultiplier(
                      state.speedMultiplier == 1 ? 60 : 1,
                    ),
                    onOpenMixer: () => setState(() => _showMixer = !_showMixer),
                    onOpenMore: () => setState(() => _showMoreMenu = true),
                    tokens: tokens,
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FocusSessionSensoryStrip(
                        elevationM: position.ele,
                        weather: weather.isEmpty
                            ? narrative.weatherForAltitude(position.ele)
                            : weather,
                        tokens: tokens,
                      ),
                    ),
                  ),
                  FocusSessionSheet(
                    taskLine: widget.isParty
                        ? l10n.focusSessionPartyTag(state.tagName)
                        : '${state.tagName} · $modeCopy',
                    timerText: timerText,
                    whisper: null,
                    progressPct: progressPct,
                    sessionMeters: sessionMeters,
                    remainingMeters: remainingMeters,
                    paused: state.isPaused,
                    onTogglePause: () => controller.togglePause(),
                    onEnd: () => setState(() => _showEndConfirm = true),
                    bottomInset: bottomInset,
                    tokens: tokens,
                    partyPanel: partyPanel,
                  ),
                ],
              ),
            ),
          ),
          if (_showMixer)
            Positioned(
              top: 56,
              left: 16,
              right: 16,
              child: FocusSessionMixerPopover(
                mix: state.ambientMix,
                muted: state.soundMuted,
                onToggleMute: controller.toggleMute,
                onChanged: controller.setAmbientMix,
                onDone: () => setState(() => _showMixer = false),
                tokens: tokens,
              ),
            ),
          if (state.awayNotice != null ||
              state.encounterToastTitle != null ||
              state.targetPromptVisible)
            Positioned(
              top: 56,
              left: 16,
              right: 16,
              child: Column(
                children: <Widget>[
                  if (state.awayNotice != null)
                    FocusSessionNoticeBanner(
                      title: state.awayNotice!,
                      actionLabel: l10n.commonGotIt,
                      onAction: controller.dismissAwayNotice,
                      tokens: tokens,
                    ),
                  if (state.encounterToastTitle != null)
                    FocusSessionEncounterToast(
                      title: state.encounterToastTitle!,
                      subtitle: state.encounterToastSubtitle ?? '',
                      tokens: tokens,
                    ),
                  if (state.targetPromptVisible)
                    FocusSessionTargetPrompt(
                      minutes: widget.config.durationMinutes,
                      onContinue: controller.acceptOvertime,
                      onSettle: () {
                        unawaited(controller.finish(abandoned: false));
                      },
                      tokens: tokens,
                    ),
                ],
              ),
            ),
          if (state.errorMessage != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 340,
              child: FocusSessionErrorBanner(
                message: state.errorMessage!,
                tokens: tokens,
              ),
            ),
          if (_showEndConfirm)
            FocusSessionEndConfirmDialog(
              tagName: state.tagName,
              effectiveSeconds: state.effectiveSeconds,
              sessionMeters: sessionMeters,
              onCancel: () => setState(() => _showEndConfirm = false),
              onConfirm: () {
                setState(() => _showEndConfirm = false);
                if (widget.isParty && party != null) {
                  final PartyController partyController = ref.read(
                    partyControllerProvider.notifier,
                  );
                  partyController.updateSelfMeters(state.sessionMeters);
                  partyController.finish();
                }
                unawaited(controller.finish(abandoned: false));
              },
              tokens: tokens,
            ),
          if (_showMoreMenu)
            FocusSessionMoreMenu(
              slide: _abandonSlide,
              onSlide: (double value) {
                setState(() => _abandonSlide = value);
                if (value >= 96) {
                  setState(() => _showMoreMenu = false);
                  unawaited(controller.finish(abandoned: true));
                }
              },
              onClose: () => setState(() {
                _showMoreMenu = false;
                _abandonSlide = 0;
              }),
              tokens: tokens,
            ),
          if (state.settling)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x99000000),
                child: Center(child: AppSpinner(size: 22)),
              ),
            ),
        ],
      ),
    );
  }

  List<TrailTeammate> _buildPartyTeammates({
    required PartyState? party,
    required double selfRunMeters,
    required bool selfPaused,
  }) {
    if (party == null) return const <TrailTeammate>[];
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<String, PartyMember> byId = <String, PartyMember>{
      for (final PartyMember member in party.members) member.memberId: member,
    };
    final PartyMember? self = party.selfMember;
    return <TrailTeammate>[
      if (self != null)
        TrailTeammate(
          memberId: self.memberId,
          nickname: l10n.focusSessionSelf,
          avatarId: self.avatarId,
          runWalkedMeters: selfRunMeters,
          status: selfPaused ? TeammateStatus.resting : TeammateStatus.focusing,
          isSelf: true,
        ),
      for (final TeammateSnapshot teammate in party.teammates)
        TrailTeammate(
          memberId: teammate.memberId,
          nickname:
              byId[teammate.memberId]?.nickname ??
              l10n.focusSessionTeammateFallback,
          avatarId: byId[teammate.memberId]?.avatarId ?? 'soft',
          runWalkedMeters: teammate.runWalkedMeters,
          status: teammate.status,
        ),
    ];
  }

  Widget _buildPartyPanel(PartyState party) {
    final DesignTokens tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FocusSessionPartyTeamStrip(party: party, tokens: tokens),
        if (party.room.goal != null) ...<Widget>[
          const SizedBox(height: 12),
          FocusSessionPartyGoalStrip(party: party, tokens: tokens),
        ],
      ],
    );
  }

  Trek? _baseTrek(List<Trek> treks, String routeId) {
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

  Milestone? _nextMilestone(Route route, double walkedMeters) {
    for (final Milestone milestone in route.milestones) {
      if (milestone.km * 1000 > walkedMeters + 1) return milestone;
    }
    return null;
  }
}
