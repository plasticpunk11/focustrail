import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/geo.dart';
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
  (channel: AmbientSoundChannel.wind, label: '山风', icon: Icons.air),
  (channel: AmbientSoundChannel.stream, label: '溪流', icon: Icons.waves),
  (
    channel: AmbientSoundChannel.campfire,
    label: '营火',
    icon: Icons.local_fire_department,
  ),
  (channel: AmbientSoundChannel.rain, label: '细雨', icon: Icons.grain),
];

/// 专注会话（全屏页，对齐 `FocusSessionView.tsx`）。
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
        child: const Center(child: CircularProgressIndicator()),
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
    final double sessionMeters =
        state.effectiveSeconds / 60 * widget.config.convertRate.metersPerMinute;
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
    };

    final int momentCount = state.pendingMoments.length;
    final List<String> momentSummary = <String>[
      if (momentCount > 0) '已记 $momentCount 段随笔 · 拍下 $momentCount 张照片',
    ];

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              _TopStatusStrip(
                title: nextMilestone == null
                    ? '${route.name} · 冲刺终点'
                    : '${route.name} · 下一站 ${nextMilestone.name}',
                speedMultiplier: state.speedMultiplier,
                hasSound: state.hasAnySound && !state.soundMuted,
                muted: state.soundMuted,
                onToggleSpeed: () => controller.setSpeedMultiplier(
                  state.speedMultiplier == 1 ? 60 : 1,
                ),
                onOpenMixer: () => setState(() => _showMixer = !_showMixer),
                onOpenMore: () => setState(() => _showMoreMenu = true),
                tokens: tokens,
              ),
              SizedBox(
                height: math.min(
                  520.0,
                  math.max(260.0, MediaQuery.sizeOf(context).height * 0.58),
                ),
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
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: _SensoryStrip(
                        elevationM: position.ele,
                        weather: weather.isEmpty
                            ? narrative.weatherForAltitude(position.ele)
                            : weather,
                        tokens: tokens,
                      ),
                    ),
                    if (state.isPaused)
                      const Positioned.fill(child: _PauseMask()),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: SizedBox(
                        height: 4,
                        child: ColoredBox(
                          color: tokens.bgElevated,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progressPct / 100,
                              child: const ColoredBox(color: Color(0xFF0EA5E9)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Column(
                    children: <Widget>[
                      _TimerBlock(
                        tagName: state.tagName,
                        mode: widget.config.timerMode,
                        durationMinutes: widget.config.durationMinutes,
                        isOvertime: isOvertime,
                        displaySeconds: displaySeconds,
                        sessionMeters: sessionMeters,
                        progressPct: progressPct,
                        whisper: state.momentWhisper,
                        momentSummary: momentSummary,
                        tokens: tokens,
                      ),
                      const Spacer(),
                      _PrimaryActions(
                        paused: state.isPaused,
                        onTogglePause: () => controller.togglePause(),
                        onEnd: () => setState(() => _showEndConfirm = true),
                        tokens: tokens,
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
                      icon: Icons.warning_amber_rounded,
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
              bottom: 96,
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
                child: Center(child: CircularProgressIndicator()),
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

class _TopStatusStrip extends StatelessWidget {
  const _TopStatusStrip({
    required this.title,
    required this.speedMultiplier,
    required this.hasSound,
    required this.muted,
    required this.onToggleSpeed,
    required this.onOpenMixer,
    required this.onOpenMore,
    required this.tokens,
  });

  final String title;
  final int speedMultiplier;
  final bool hasSound;
  final bool muted;
  final VoidCallback onToggleSpeed;
  final VoidCallback onOpenMixer;
  final VoidCallback onOpenMore;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: tokens.bgCanvas,
          border: Border(bottom: BorderSide(color: tokens.hairline)),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
            GestureDetector(
              onTap: onToggleSpeed,
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: speedMultiplier == 60
                      ? tokens.ctaBg
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: speedMultiplier == 60
                        ? Colors.transparent
                        : tokens.hairline,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.bolt,
                      size: 12,
                      color: speedMultiplier == 60
                          ? tokens.ctaInk
                          : tokens.inkMuted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '$speedMultiplier×',
                      style: AppTextStyles.mono(
                        size: 11,
                        color: speedMultiplier == 60
                            ? tokens.ctaInk
                            : tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              onPressed: onOpenMixer,
              icon: Icon(
                muted || !hasSound
                    ? Icons.volume_off_outlined
                    : Icons.volume_up_outlined,
                size: 18,
              ),
              color: hasSound && !muted ? tokens.inkPrimary : tokens.inkMuted,
              visualDensity: VisualDensity.compact,
              tooltip: '环境音混音',
            ),
            IconButton(
              onPressed: onOpenMore,
              icon: const Icon(Icons.more_horiz, size: 18),
              color: tokens.inkMuted,
              visualDensity: VisualDensity.compact,
              tooltip: '更多选项',
            ),
          ],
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: tokens.bgSurface.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.hairline),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.explore_outlined, size: 14, color: tokens.inkMuted),
            const SizedBox(width: 6),
            Text(
              '海拔 ${elevationM.round()}m',
              style: AppTextStyles.mono(size: 11, color: tokens.inkPrimary),
            ),
            Text(
              ' · ',
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
            Text(
              weather,
              style: AppTextStyles.sans(size: 11, color: tokens.inkSecondary),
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
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '已暂停行进',
              style: AppTextStyles.editorial(
                size: 20,
                weight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '旅者正在原地休整，点击继续按钮恢复',
              style: AppTextStyles.sans(
                size: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerBlock extends StatelessWidget {
  const _TimerBlock({
    required this.tagName,
    required this.mode,
    required this.durationMinutes,
    required this.isOvertime,
    required this.displaySeconds,
    required this.sessionMeters,
    required this.progressPct,
    required this.whisper,
    required this.momentSummary,
    required this.tokens,
  });

  final String tagName;
  final TimerMode mode;
  final int durationMinutes;
  final bool isOvertime;
  final double displaySeconds;
  final double sessionMeters;
  final double progressPct;
  final String? whisper;
  final List<String> momentSummary;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final String modeCopy = switch (mode) {
      TimerMode.countdown => isOvertime ? '心流加班中' : '目标 $durationMinutes 分钟',
      TimerMode.countup => '自由正计时',
    };
    final String timerText = formatTimerMmSs(displaySeconds);
    final String whisperText =
        whisper ??
        (momentSummary.isNotEmpty
            ? '${momentSummary.join(' · ')}（结束后可查看）'
            : '保持专注前行，沿途经历将在结束后为你整理呈现');

    return Column(
      children: <Widget>[
        Text(
          '$tagName · $modeCopy',
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            isOvertime ? '+$timerText' : timerText,
            maxLines: 1,
            style: AppTextStyles.mono(
              size: 50,
              weight: FontWeight.w600,
              height: 1,
              letterSpacing: -1,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '本次已走 +${formatDistance(sessionMeters)} · '
          '总进度 ${progressPct.toStringAsFixed(1)}%',
          style: AppTextStyles.mono(size: 12, color: tokens.inkSecondary),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 20,
          child: Text(
            whisperText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(
              size: 11,
              color: whisper != null ? tokens.inkPrimary : tokens.inkMuted,
            ),
          ),
        ),
      ],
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
            child: OutlinedButton.icon(
              onPressed: onTogglePause,
              style: OutlinedButton.styleFrom(
                backgroundColor: tokens.bgSurface,
                foregroundColor: tokens.inkPrimary,
                minimumSize: const Size(double.infinity, 48),
                side: BorderSide(color: tokens.hairline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: Icon(paused ? Icons.play_arrow : Icons.pause, size: 15),
              label: Text(
                paused ? '继续行进' : '暂停',
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: onEnd,
              style: FilledButton.styleFrom(
                backgroundColor: tokens.ctaBg,
                foregroundColor: tokens.ctaInk,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.stop, size: 14),
              label: Text(
                '结束专注',
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.ctaInk,
                ),
              ),
            ),
          ),
        ],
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
            color: Colors.black.withValues(alpha: 0.25),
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
              TextButton(
                onPressed: onToggleMute,
                style: TextButton.styleFrom(
                  foregroundColor: tokens.inkMuted,
                  minimumSize: const Size(44, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  muted ? '取消静音' : '全部静音',
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ),
              TextButton(
                onPressed: onDone,
                style: TextButton.styleFrom(
                  foregroundColor: tokens.inkPrimary,
                  minimumSize: const Size(44, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  '完成',
                  style: AppTextStyles.sans(
                    size: 11,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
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
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: tokens.inkPrimary,
              inactiveTrackColor: tokens.bgElevated,
              thumbColor: tokens.inkPrimary,
              trackHeight: 3,
            ),
            child: Slider(
              value: level.clamp(0.0, 1.0).toDouble(),
              min: 0,
              max: 1,
              divisions: 20,
              onChanged: onChanged,
            ),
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
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.tokens,
  });

  final IconData icon;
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
          Icon(icon, size: 16, color: tokens.inkPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.sans(size: 12, color: tokens.inkPrimary),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 28),
              padding: EdgeInsets.zero,
              foregroundColor: tokens.inkPrimary,
            ),
            child: Text(
              actionLabel,
              style: AppTextStyles.sans(size: 11, color: tokens.inkPrimary),
            ),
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
          Icon(Icons.visibility_outlined, size: 16, color: tokens.ctaInk),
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
                child: OutlinedButton(
                  onPressed: onContinue,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(36),
                    side: BorderSide(color: tokens.hairline),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '继续心流前行',
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: onSettle,
                  style: FilledButton.styleFrom(
                    backgroundColor: tokens.ctaBg,
                    foregroundColor: tokens.ctaInk,
                    minimumSize: const Size.fromHeight(36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '扎营并结算',
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: tokens.ctaInk,
                    ),
                  ),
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
        style: AppTextStyles.sans(size: 12, color: Colors.white),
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
          color: Colors.black.withValues(alpha: 0.65),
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
                      '结束并结算本次专注？',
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
                          child: OutlinedButton(
                            onPressed: onCancel,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              side: BorderSide(color: tokens.hairline),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              '继续专注',
                              style: AppTextStyles.sans(
                                size: 12,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: onConfirm,
                            style: FilledButton.styleFrom(
                              backgroundColor: tokens.ctaBg,
                              foregroundColor: tokens.ctaInk,
                              minimumSize: const Size.fromHeight(44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              '确认结算',
                              style: AppTextStyles.sans(
                                size: 12,
                                weight: FontWeight.w600,
                                color: tokens.ctaInk,
                              ),
                            ),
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
          color: Colors.black.withValues(alpha: 0.65),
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
                      '中途放弃本次旅程',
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
                          '向右滑动到底以确认放弃',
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
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: tokens.inkPrimary,
                        inactiveTrackColor: tokens.bgElevated,
                        thumbColor: tokens.inkPrimary,
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: slide,
                        min: 0,
                        max: 100,
                        onChanged: onSlide,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: onClose,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        side: BorderSide(color: tokens.hairline),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        '返回专注',
                        style: AppTextStyles.sans(
                          size: 12,
                          weight: FontWeight.w600,
                          color: tokens.inkPrimary,
                        ),
                      ),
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
