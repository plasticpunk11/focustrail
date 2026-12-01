import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/geo.dart';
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
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/narrative_engine.dart';
import '../../../shared/map/trail_map.dart';
import '../controller/focus_session_controller.dart';

const List<({AmbientSoundChannel channel, String label, IconData icon})>
_soundChannels = <({AmbientSoundChannel channel, String label, IconData icon})>[
  (channel: AmbientSoundChannel.wind, label: '山风', icon: LucideIcons.wind),
  (channel: AmbientSoundChannel.stream, label: '溪流', icon: LucideIcons.waves),
  (channel: AmbientSoundChannel.campfire, label: '营火', icon: LucideIcons.flame),
  (
    channel: AmbientSoundChannel.rain,
    label: '细雨',
    icon: LucideIcons.cloudDrizzle,
  ),
  (channel: AmbientSoundChannel.birds, label: '鸟鸣', icon: LucideIcons.bird),
  (
    channel: AmbientSoundChannel.footsteps,
    label: '脚步',
    icon: LucideIcons.footprints,
  ),
  (channel: AmbientSoundChannel.leaves, label: '林叶', icon: LucideIcons.leaf),
  (
    channel: AmbientSoundChannel.snowwind,
    label: '风雪',
    icon: LucideIcons.snowflake,
  ),
  (channel: AmbientSoundChannel.crickets, label: '夜虫', icon: LucideIcons.bug),
];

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
  });

  final String routeId;
  final DepartureConfig config;
  final ActiveFocusSnapshot? restoredSnapshot;

  @override
  ConsumerState<FocusSessionView> createState() => _FocusSessionViewState();
}

class _FocusSessionViewState extends ConsumerState<FocusSessionView> {
  bool _showMixer = false;
  bool _showEndConfirm = false;
  bool _showMoreMenu = false;
  double _abandonSlide = 0;

  @override
  Widget build(BuildContext context) {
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
            '路线不存在或已下架',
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
    );
    final FocusSessionState state = ref.watch(
      focusSessionControllerProvider(args),
    );
    final FocusSessionController controller = ref.read(
      focusSessionControllerProvider(args).notifier,
    );

    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final Trek? baseTrek = _baseTrek(treks, route.id);
    final double baseWalkedMeters = baseTrek?.walkedMeters ?? 0;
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

    final int momentCount = state.pendingMoments.length;
    final List<String> momentSummary = <String>[
      if (momentCount > 0) '已记 $momentCount 段随笔 · 拍下 $momentCount 张照片',
    ];

    final String modeCopy = switch (widget.config.timerMode) {
      TimerMode.countdown =>
        isOvertime ? '心流加班中' : '目标 ${widget.config.durationMinutes} 分钟',
      TimerMode.countup => '自由正计时',
      TimerMode.pomodoro =>
        '第 ${state.pomodoroRound}/${state.pomodoroCycles} 轮 · '
            '${state.pomodoroBreak ? state.pomodoroPhaseLabel : '行军'}',
    };
    final String timerText = isOvertime
        ? '+${formatTimerMmSs(displaySeconds)}'
        : formatTimerMmSs(displaySeconds);
    final String? whisperLine =
        state.momentWhisper ??
        (momentSummary.isNotEmpty
            ? '${momentSummary.join(' · ')}（结束后可查看）'
            : null);
    final double remainingMeters = math.max(
      0.0,
      totalRouteMeters - currentWalkedMeters,
    );
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: TrailMap(
              mode: TrailMapMode.focus,
              mapStyle: settings.mapStyle,
              theme: settings.theme,
              route: route,
              landmarks: catalog.landmarks,
              walkedMeters: currentWalkedMeters,
              animationQuality: settings.animationQuality,
              cameraFollowPaused: state.isPaused || state.settling,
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
                        ? '冲刺终点'
                        : '下一站 ${nextMilestone.name}',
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
                    taskLine: '${state.tagName} · $modeCopy',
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
                      actionLabel: '知道了',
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
            label: '环境音混音',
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
            label: '更多选项',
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
      label: 'Demo 倍速 $multiplier×，点击切换',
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
              '海拔 ${elevationM.round()}m',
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
    return ColoredBox(
      color: const Color(0xFF000000).withValues(alpha: 0.55),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '已暂停行进',
              style: AppTextStyles.editorial(
                size: 20,
                weight: FontWeight.w600,
                color: const Color(0xFFFFFFFF),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '旅者正在原地休整，点击继续按钮恢复',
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
                  label: paused ? '继续行进' : '暂停',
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
              label: '结束专注',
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

  @override
  Widget build(BuildContext context) {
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
                '已走 +${formatDistance(sessionMeters)} · '
                '已行 ${progressPct.toStringAsFixed(0)}% · '
                '剩余 ${formatDistance(remainingMeters)}',
                textAlign: TextAlign.center,
                style: AppTextStyles.mono(
                  size: 11.5,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(height: 16),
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
                '环境音混音台',
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              AppButton(
                key: const Key('mixer-toggle-mute'),
                label: muted ? '取消静音' : '全部静音',
                variant: AppButtonVariant.ghost,
                height: 32,
                onPressed: onToggleMute,
              ),
              AppButton(
                key: const Key('mixer-done'),
                label: '完成',
                variant: AppButtonVariant.ghost,
                height: 32,
                onPressed: onDone,
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (final ({
                AmbientSoundChannel channel,
                String label,
                IconData icon,
              })
              c
              in _soundChannels)
            _MixRow(
              label: c.label,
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
            semanticsLabel: '$label 音量，百分比',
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
            '已达成 $minutes 分钟目标！',
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '旅者仍在山路上等待你的决定：现在扎营结算，或继续心流加班积累更多里程。',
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
                  label: '继续心流前行',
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
                  label: '扎营并结算',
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
                      '本次先扎营休息？',
                      style: AppTextStyles.editorial(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '本次「$tagName」有效专注 $minutes 分钟（累计 '
                      '${formatTimerMmSs(effectiveSeconds)}），将为你结算 '
                      '${formatDistance(sessionMeters)} 行程并保存断点。',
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
                            label: '继续专注',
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
                            label: '确认扎营',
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
                      '提前扎营，保存本次进度',
                      style: AppTextStyles.editorial(
                        size: 18,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '不必苛责自己：已走里程会完整保留在断点处，随时可以回来继续。',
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
                          '向右滑动确认扎营',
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
                      semanticsLabel: '扎营确认进度，百分比',
                      onChanged: onSlide,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: '返回专注',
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
