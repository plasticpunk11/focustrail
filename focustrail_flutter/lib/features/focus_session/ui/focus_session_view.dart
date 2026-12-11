import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_slider.dart';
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
import '../../../shared/party/party_avatar.dart';
import '../../../shared/party/party_controller.dart';
import '../controller/focus_session_controller.dart';

const List<({AmbientSoundChannel channel, IconData icon})> _soundChannels =
    <({AmbientSoundChannel channel, IconData icon})>[
      (channel: AmbientSoundChannel.wind, icon: LucideIcons.wind),
      (channel: AmbientSoundChannel.stream, icon: LucideIcons.waves),
      (channel: AmbientSoundChannel.campfire, icon: LucideIcons.flame),
      (channel: AmbientSoundChannel.rain, icon: LucideIcons.cloudDrizzle),
      (channel: AmbientSoundChannel.birds, icon: LucideIcons.bird),
      (channel: AmbientSoundChannel.footsteps, icon: LucideIcons.footprints),
      (channel: AmbientSoundChannel.leaves, icon: LucideIcons.leaf),
      (channel: AmbientSoundChannel.snowwind, icon: LucideIcons.snowflake),
      (channel: AmbientSoundChannel.crickets, icon: LucideIcons.bug),
    ];

/// 环境音通道的本地化名称（通道本身与语言无关）。
String _soundLabel(AppLocalizations l10n, AmbientSoundChannel channel) =>
    switch (channel) {
      AmbientSoundChannel.wind => l10n.focusSessionSoundWind,
      AmbientSoundChannel.stream => l10n.focusSessionSoundStream,
      AmbientSoundChannel.campfire => l10n.focusSessionSoundCampfire,
      AmbientSoundChannel.rain => l10n.focusSessionSoundRain,
      AmbientSoundChannel.birds => l10n.focusSessionSoundBirds,
      AmbientSoundChannel.footsteps => l10n.focusSessionSoundFootsteps,
      AmbientSoundChannel.leaves => l10n.focusSessionSoundLeaves,
      AmbientSoundChannel.snowwind => l10n.focusSessionSoundSnowWind,
      AmbientSoundChannel.crickets => l10n.focusSessionSoundCrickets,
    };

/// 专注会话（全屏页，对齐 `FocusSessionView.tsx`）。
///
/// P7 迁移说明：按钮/图标按钮/滑块/加载态走 core 薄封装，图标统一
/// Lucide；专注 HUD、地图、顶部进度条、结束确认与放弃抽屉的视觉保持
/// 自定义实现，业务状态机零改动。
///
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
  bool _webviewUnavailable = false;

  /// 路线几何累积表与叙事引擎只在会话内构建一次：此前每次 500ms tick 的
  /// 整页 rebuild 都会对全部路线坐标做 O(n) haversine 重算（A3-focus-03）。
  CumulativeTrack? _cachedTrack;
  NarrativeEngine? _cachedNarrative;

  bool get _useWebView =>
      !kIsWeb && mapRuntimeSupported && !_webviewUnavailable;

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
    final CumulativeTrack track = _cachedTrack ??= buildCumulativeTrack(
      route.coordinates,
      route.distanceKm,
    );
    final TrackPosition position = getPositionAtMeters(
      track,
      currentWalkedMeters,
    );
    final NarrativeEngine narrative = _cachedNarrative ??= NarrativeEngine(
      catalog: catalog,
    );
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

    final int momentCount = state.pendingMoments.length;
    final List<String> momentSummary = <String>[
      if (momentCount > 0) l10n.focusSessionMomentSummary(momentCount),
    ];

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
    final String? whisperLine =
        state.momentWhisper ??
        (momentSummary.isNotEmpty
            ? l10n.focusSessionMomentAfterSession(momentSummary.join(' · '))
            : null);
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
                      // i18n-ignore
                      debugPrint('[focus] WebView 真 3D 不可用，回退原生伪 3D: $reason');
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
          if (state.isPaused) const Positioned.fill(child: _PauseMask()),
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: <Widget>[
                  _TopStatusStrip(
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
                      child: _SensoryStrip(
                        elevationM: position.ele,
                        weather: weather.isEmpty
                            ? narrative.weatherForAltitude(position.ele)
                            : weather,
                        tokens: tokens,
                      ),
                    ),
                  ),
                  _FocusSheet(
                    taskLine: widget.isParty
                        ? l10n.focusSessionPartyTag(state.tagName)
                        : '${state.tagName} · $modeCopy',
                    timerText: timerText,
                    whisper: whisperLine,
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
              child: _MixerPopover(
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
                    _NoticeBanner(
                      title: state.awayNotice!,
                      actionLabel: l10n.commonGotIt,
                      onAction: controller.dismissAwayNotice,
                      tokens: tokens,
                    ),
                  if (state.encounterToastTitle != null)
                    _EncounterToast(
                      title: state.encounterToastTitle!,
                      subtitle: state.encounterToastSubtitle ?? '',
                      tokens: tokens,
                    ),
                  if (state.targetPromptVisible)
                    _TargetPrompt(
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
              child: _ErrorBanner(message: state.errorMessage!, tokens: tokens),
            ),
          if (_showEndConfirm)
            _EndConfirmDialog(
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
            _MoreMenu(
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
    final Map<String, PartyMember> byId = <String, PartyMember>{
      for (final PartyMember member in party.members) member.memberId: member,
    };
    final PartyMember? self = party.selfMember;
    final AppLocalizations l10n = AppLocalizations.of(context);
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
        _PartyTeamStrip(party: party, tokens: tokens),
        if (party.room.goal != null) ...<Widget>[
          const SizedBox(height: 12),
          _PartyGoalStrip(party: party, tokens: tokens),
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

/// A 版顶部浮标：磨砂"线路卡"（下一站 + 路线名）+ 倍速胶囊 + 更多菜单。
class _TopStatusStrip extends StatelessWidget {
  const _TopStatusStrip({
    required this.title,
    required this.sublabel,
    required this.speedMultiplier,
    required this.muted,
    required this.onToggleSpeed,
    required this.onOpenMixer,
    required this.onOpenMore,
    required this.tokens,
  });

  final String title;
  final String sublabel;
  final int speedMultiplier;
  final bool muted;
  final VoidCallback onToggleSpeed;
  final VoidCallback onOpenMixer;
  final VoidCallback onOpenMore;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.bgSurface.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: tokens.bgSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: tokens.inkPrimary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          LucideIcons.mapPin,
                          size: 16,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              sublabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.mono(
                                size: 9.5,
                                letterSpacing: 0.6,
                                color: tokens.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sans(
                                size: 12.5,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          AppIconButton(
            key: const Key('focus-mixer-toggle'),
            icon: muted ? LucideIcons.volumeX : LucideIcons.volume2,
            size: 18,
            label: AppLocalizations.of(context).focusSessionMixer,
            onPressed: onOpenMixer,
          ),
          const SizedBox(width: 2),
          _SpeedPill(
            multiplier: speedMultiplier,
            onTap: onToggleSpeed,
            tokens: tokens,
          ),
          const SizedBox(width: 2),
          AppIconButton(
            key: const Key('focus-more-toggle'),
            icon: LucideIcons.moreHorizontal,
            size: 18,
            label: AppLocalizations.of(context).focusSessionMoreOptions,
            onPressed: onOpenMore,
          ),
        ],
      ),
    );
  }
}

/// Demo 倍速切换胶囊：紧凑自定义视觉，键盘 Enter/Space 与语义可达。
class _SpeedPill extends StatelessWidget {
  const _SpeedPill({
    required this.multiplier,
    required this.onTap,
    required this.tokens,
  });

  final int multiplier;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bool active = multiplier == 60;
    return Semantics(
      button: true,
      label: AppLocalizations.of(
        context,
      ).focusSessionSpeedSemantics(multiplier),
      child: GestureDetector(
        key: const Key('focus-speed-pill'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: active
                ? tokens.ctaBg
                : tokens.bgSurface.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? const Color(0x00000000)
                  : tokens.bgSurface.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                LucideIcons.zap,
                size: 13,
                color: active ? tokens.ctaInk : tokens.inkPrimary,
              ),
              const SizedBox(width: 4),
              Text(
                '$multiplier×',
                style: AppTextStyles.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: active ? tokens.ctaInk : tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SensoryStrip extends StatelessWidget {
  const _SensoryStrip({
    required this.elevationM,
    required this.weather,
    required this.tokens,
  });

  final double elevationM;
  final String weather;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: tokens.bgSurface.withValues(alpha: 0.82),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tokens.bgSurface.withValues(alpha: 0.7)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(LucideIcons.mountain, size: 15, color: tokens.inkSecondary),
            const SizedBox(width: 7),
            Text(
              AppLocalizations.of(
                context,
              ).commonElevationMeters(elevationM.round()),
              style: AppTextStyles.mono(size: 11.5, color: tokens.inkPrimary),
            ),
            Text(
              ' · ',
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
            Text(
              weather,
              style: AppTextStyles.sans(size: 11.5, color: tokens.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _PauseMask extends StatelessWidget {
  const _PauseMask();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: const Color(0xFF000000).withValues(alpha: 0.55),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.focusSessionPausedTitle,
              style: AppTextStyles.editorial(
                size: 20,
                weight: FontWeight.w600,
                color: const Color(0xFFFFFFFF),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.focusSessionPausedHint,
              style: AppTextStyles.sans(
                size: 12,
                color: const Color(0xFFFFFFFF).withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryActions extends StatelessWidget {
  const _PrimaryActions({
    required this.paused,
    required this.onTogglePause,
    required this.onEnd,
    required this.tokens,
  });

  final bool paused;
  final VoidCallback onTogglePause;
  final VoidCallback onEnd;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ColoredBox(
                color: tokens.bgElevated,
                child: AppButton(
                  key: const Key('focus-toggle-pause'),
                  label: paused
                      ? l10n.focusSessionResume
                      : l10n.focusSessionPause,
                  variant: AppButtonVariant.ghost,
                  labelColor: tokens.inkPrimary,
                  icon: Icon(
                    paused ? LucideIcons.play : LucideIcons.pause,
                    size: 15,
                    color: tokens.inkPrimary,
                  ),
                  expand: true,
                  onPressed: onTogglePause,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              key: const Key('focus-end'),
              label: AppLocalizations.of(context).focusSessionEnd,
              labelColor: tokens.ctaInk,
              icon: Icon(LucideIcons.square, size: 14, color: tokens.ctaInk),
              expand: true,
              onPressed: onEnd,
            ),
          ),
        ],
      ),
    );
  }
}

/// A 版底部磨砂浮层卡：任务行 + 大计时 + 行走进度 + 本次已走 + 暂停/结束。
class _FocusSheet extends StatelessWidget {
  const _FocusSheet({
    required this.taskLine,
    required this.timerText,
    required this.whisper,
    required this.progressPct,
    required this.sessionMeters,
    required this.remainingMeters,
    required this.paused,
    required this.onTogglePause,
    required this.onEnd,
    required this.bottomInset,
    required this.tokens,
    this.partyPanel,
  });

  final String taskLine;
  final String timerText;
  final String? whisper;
  final double progressPct;
  final double sessionMeters;
  final double remainingMeters;
  final bool paused;
  final VoidCallback onTogglePause;
  final VoidCallback onEnd;
  final double bottomInset;
  final DesignTokens tokens;

  /// 结伴模式下插入的队伍信息条 + 目标进度（单人模式为 null）。
  final Widget? partyPanel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double factor = (progressPct / 100).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: Container(
          padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + bottomInset),
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.86),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border(
              top: BorderSide(color: tokens.bgSurface.withValues(alpha: 0.8)),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.1),
                blurRadius: 36,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.inkPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                taskLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 12.5,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  timerText,
                  maxLines: 1,
                  style: AppTextStyles.mono(
                    size: 60,
                    weight: FontWeight.w600,
                    height: 0.95,
                    letterSpacing: -2.5,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              if (whisper != null && whisper!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  whisper!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                height: 8,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tokens.inkPrimary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: factor,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: tokens.inkPrimary,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.focusSessionProgressStats(
                  '+${formatDistance(sessionMeters)}',
                  progressPct.toStringAsFixed(0),
                  formatDistance(remainingMeters),
                ),
                textAlign: TextAlign.center,
                style: AppTextStyles.mono(
                  size: 11.5,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(height: 16),
              if (partyPanel != null) ...<Widget>[
                partyPanel!,
                const SizedBox(height: 14),
              ],
              _PrimaryActions(
                paused: paused,
                onTogglePause: onTogglePause,
                onEnd: onEnd,
                tokens: tokens,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MixerPopover extends StatelessWidget {
  const _MixerPopover({
    required this.mix,
    required this.muted,
    required this.onToggleMute,
    required this.onChanged,
    required this.onDone,
    required this.tokens,
  });

  final AmbientMixLevels mix;
  final bool muted;
  final VoidCallback onToggleMute;
  final ValueChanged<AmbientMixLevels> onChanged;
  final VoidCallback onDone;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.focusSessionMixerTitle,
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              AppButton(
                key: const Key('mixer-toggle-mute'),
                label: muted
                    ? l10n.focusSessionUnmute
                    : l10n.focusSessionMuteAll,
                variant: AppButtonVariant.ghost,
                height: 32,
                onPressed: onToggleMute,
              ),
              AppButton(
                key: const Key('mixer-done'),
                label: l10n.commonDone,
                variant: AppButtonVariant.ghost,
                height: 32,
                onPressed: onDone,
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final ({AmbientSoundChannel channel, IconData icon}) c
              in _soundChannels)
            _MixRow(
              label: _soundLabel(l10n, c.channel),
              icon: c.icon,
              level: mix.levelFor(c.channel),
              onChanged: (double value) =>
                  onChanged(mix.withChannel(c.channel, value)),
              tokens: tokens,
            ),
        ],
      ),
    );
  }
}

class _MixRow extends StatelessWidget {
  const _MixRow({
    required this.label,
    required this.icon,
    required this.level,
    required this.onChanged,
    required this.tokens,
  });

  final String label;
  final IconData icon;
  final double level;
  final ValueChanged<double> onChanged;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Icon(icon, size: 14, color: tokens.inkMuted),
        const SizedBox(width: 6),
        SizedBox(
          width: 32,
          child: Text(
            label,
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
        ),
        Expanded(
          child: AppSlider(
            value: level.clamp(0.0, 1.0).toDouble(),
            min: 0,
            max: 1,
            divisions: 20,
            semanticsLabel: l10n.focusSessionVolumeSemantics(label),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 34,
          child: Text(
            '${(level * 100).round()}%',
            textAlign: TextAlign.right,
            style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
          ),
        ),
      ],
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.tokens,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Icon(LucideIcons.triangleAlert, size: 16, color: tokens.inkPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.sans(size: 12, color: tokens.inkPrimary),
            ),
          ),
          AppButton(
            label: actionLabel,
            variant: AppButtonVariant.ghost,
            height: 32,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}

class _EncounterToast extends StatelessWidget {
  const _EncounterToast({
    required this.title,
    required this.subtitle,
    required this.tokens,
  });

  final String title;
  final String subtitle;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: tokens.ctaBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(LucideIcons.eye, size: 16, color: tokens.ctaInk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.ctaInk,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 11,
                    color: tokens.ctaInk.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetPrompt extends StatelessWidget {
  const _TargetPrompt({
    required this.minutes,
    required this.onContinue,
    required this.onSettle,
    required this.tokens,
  });

  final int minutes;
  final VoidCallback onContinue;
  final VoidCallback onSettle;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bgSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.inkPrimary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.focusSessionTargetReached(minutes),
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.focusSessionTargetPrompt,
            style: AppTextStyles.sans(
              size: 11,
              height: 1.5,
              color: tokens.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: l10n.focusSessionContinueOvertime,
                  variant: AppButtonVariant.outline,
                  height: 36,
                  expand: true,
                  onPressed: onContinue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  key: const Key('focus-settle'),
                  label: l10n.focusSessionCampAndSettle,
                  height: 36,
                  expand: true,
                  onPressed: onSettle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.tokens});

  final String message;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF3A1414),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: AppTextStyles.sans(size: 12, color: const Color(0xFFFFFFFF)),
      ),
    );
  }
}

class _EndConfirmDialog extends StatelessWidget {
  const _EndConfirmDialog({
    required this.tagName,
    required this.effectiveSeconds,
    required this.sessionMeters,
    required this.onCancel,
    required this.onConfirm,
    required this.tokens,
  });

  final String tagName;
  final double effectiveSeconds;
  final double sessionMeters;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int minutes = math.max(1, (effectiveSeconds / 60).round()).toInt();
    return Positioned.fill(
      child: GestureDetector(
        onTap: onCancel,
        child: ColoredBox(
          color: const Color(0xFF000000).withValues(alpha: 0.65),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.focusSessionEndTitle,
                      style: AppTextStyles.editorial(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.focusSessionEndMessage(
                        tagName,
                        minutes,
                        formatTimerMmSs(effectiveSeconds),
                        formatDistance(sessionMeters),
                      ),
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.6,
                        color: tokens.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            label: l10n.focusSessionContinueFocus,
                            variant: AppButtonVariant.outline,
                            height: 44,
                            expand: true,
                            onPressed: onCancel,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            key: const Key('focus-settle-confirm'),
                            label: l10n.focusSessionConfirmCamp,
                            height: 44,
                            expand: true,
                            onPressed: onConfirm,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({
    required this.slide,
    required this.onSlide,
    required this.onClose,
    required this.tokens,
  });

  final double slide;
  final ValueChanged<double> onSlide;
  final VoidCallback onClose;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: ColoredBox(
          color: const Color(0xFF000000).withValues(alpha: 0.65),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(top: BorderSide(color: tokens.hairline)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: tokens.hairline,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.focusSessionAbandonTitle,
                      style: AppTextStyles.editorial(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.focusSessionAbandonMessage,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.6,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Text(
                          l10n.focusSessionSlideToCamp,
                          style: AppTextStyles.sans(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${slide.round()}%',
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    AppSlider(
                      key: const Key('abandon-slide'),
                      value: slide,
                      min: 0,
                      max: 100,
                      semanticsLabel: l10n.focusSessionCampProgressSemantics,
                      onChanged: onSlide,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: l10n.focusSessionBackToFocus,
                      variant: AppButtonVariant.outline,
                      height: 44,
                      expand: true,
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 结伴专注底部「队伍信息条」：重叠小头像 + 在线人数 / 队伍总里程 / 目标还差。
class _PartyTeamStrip extends StatelessWidget {
  const _PartyTeamStrip({required this.party, required this.tokens});

  final PartyState party;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PartyMember> members = party.members;
    final int online = party.onlineTeammates.length;
    final String km = (party.teamTotalMeters / 1000).toStringAsFixed(1);
    final String goalTail = _goalRemainingText(party, l10n);
    final Widget avatars = SizedBox(
      height: 28,
      width: members.isEmpty ? 0 : 28 + (members.length - 1) * 20.0,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int i = 0; i < members.length; i++)
            Positioned(
              left: i * 20.0,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  color: tokens.bgSurface,
                  shape: BoxShape.circle,
                ),
                child: PartyAvatar(avatarId: members[i].avatarId, size: 25),
              ),
            ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          avatars,
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.focusSessionPartyOnline(online),
                  style: AppTextStyles.sans(
                    size: 11,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  l10n.focusSessionPartyWalked(km, goalTail),
                  style: AppTextStyles.sans(
                    size: 11,
                    color: tokens.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _goalRemainingText(PartyState party, AppLocalizations l10n) {
    final PartyGoal? goal = party.room.goal;
    if (goal == null) return '';
    final double progress = party.goalProgress ?? 0;
    if (goal.kind == PartyGoalKind.duration) {
      final int remaining = (goal.targetMinutes * (1 - progress)).round();
      return l10n.focusSessionPartyGoalRemainingMinutes(remaining);
    }
    final String remaining = (goal.targetKm * (1 - progress)).toStringAsFixed(
      1,
    );
    return l10n.focusSessionPartyGoalRemainingKm(remaining);
  }
}

/// 结伴专注「队伍目标进度条」：细进度条 + 两端文案。
class _PartyGoalStrip extends StatelessWidget {
  const _PartyGoalStrip({required this.party, required this.tokens});

  final PartyState party;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PartyGoal? goal = party.room.goal;
    final double factor = (party.goalProgress ?? 0).clamp(0.0, 1.0);
    String goalLabel = '';
    String doneLabel = '';
    if (goal != null) {
      if (goal.kind == PartyGoalKind.duration) {
        goalLabel = l10n.focusSessionPartyGoalMinutes(goal.targetMinutes);
        doneLabel = l10n.focusSessionPartyGoalDoneMinutes(
          (goal.targetMinutes * factor).round(),
        );
      } else {
        goalLabel = l10n.focusSessionPartyGoalKm(_km(goal.targetKm));
        doneLabel = l10n.focusSessionPartyGoalDoneKm(
          _km(goal.targetKm * factor),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: 8,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: factor,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.inkPrimary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Text(
              goalLabel,
              style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
            ),
            const Spacer(),
            Text(
              doneLabel,
              style: AppTextStyles.mono(size: 10.5, color: tokens.inkSecondary),
            ),
          ],
        ),
      ],
    );
  }

  static String _km(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}
