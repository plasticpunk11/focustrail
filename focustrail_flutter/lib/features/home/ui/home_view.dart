import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/navigation_tab.dart';
import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/inverted_image.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';

/// 旅程 Tab（Phase 3：快照恢复 + 当前旅程 + 今日目标环 + 出发入口）。
class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);
    final TrailCatalog? catalog = catalogState.valueOrNull;
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final int todayMinutes = ref.watch(todayMinutesProvider);

    final Trek? activeTrek = _activeTrek(treks);
    final Route? activeRoute = activeTrek == null
        ? null
        : catalog?.routeById(activeTrek.routeId);
    final int dailyGoal = settings.dailyGoalMinutes <= 0
        ? 60
        : settings.dailyGoalMinutes;
    final double ringProgress = math
        .min(1, todayMinutes / dailyGoal)
        .toDouble();
    final Milestone? nextMilestone = activeRoute == null || activeTrek == null
        ? null
        : _nextMilestone(activeRoute, activeTrek.walkedMeters);
    final double progressPct = activeRoute == null || activeTrek == null
        ? 0
        : (activeTrek.walkedMeters / activeRoute.totalMeters * 100)
              .clamp(0.0, 100.0)
              .toDouble();

    final ActiveFocusSnapshot? snapshot = appState?.activeFocusSnapshot;
    final Route? snapshotRoute = snapshot == null
        ? null
        : catalog?.routeById(snapshot.routeId);

    final List<Route> starterRoutes = catalog == null
        ? const <Route>[]
        : catalog.routes
              .where((Route r) => r.priceType == RoutePriceType.free)
              .take(3)
              .toList(growable: false);

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'FocusTrail.',
                  style: AppTextStyles.editorial(
                    size: 20,
                    weight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: tokens.inkPrimary,
                  ),
                ),
                const Spacer(),
                _CircleIconButton(
                  icon: Icons.settings_outlined,
                  onTap: () => ref
                      .read(overlayControllerProvider.notifier)
                      .open(const SettingsOverlay()),
                  tokens: tokens,
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              '少一点喧嚣，\n多一步山野。',
              style: AppTextStyles.editorial(
                size: 28,
                weight: FontWeight.w600,
                height: 1.22,
                letterSpacing: -0.4,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${_todayLabel(DateTime.now())} · 把专注时长换算成里程',
              style: AppTextStyles.sans(
                size: 12,
                letterSpacing: 0.3,
                color: tokens.inkMuted,
              ),
            ),
            if (snapshot != null && snapshotRoute != null) ...<Widget>[
              const SizedBox(height: 18),
              _SnapshotCard(
                snapshot: snapshot,
                route: snapshotRoute,
                onDiscard: () {
                  unawaited(ref.read(focusStoreProvider).clearSnapshot());
                },
                onResume: () {
                  ref
                      .read(overlayControllerProvider.notifier)
                      .open(
                        FocusSessionOverlay(
                          routeId: snapshot.routeId,
                          config: snapshot.config,
                          restoredSnapshot: snapshot,
                        ),
                      );
                },
                tokens: tokens,
              ),
            ],
            const SizedBox(height: 18),
            if (activeTrek != null && activeRoute != null)
              _ActiveJourneyCard(
                trek: activeTrek,
                route: activeRoute,
                nextMilestone: nextMilestone,
                progressPct: progressPct,
                onTap: () => ref
                    .read(overlayControllerProvider.notifier)
                    .open(RouteDetailOverlay(routeId: activeRoute.id)),
                tokens: tokens,
              )
            else
              _StarterCard(
                routes: starterRoutes,
                onSelect: (Route route) => ref
                    .read(overlayControllerProvider.notifier)
                    .open(DepartureConfigOverlay(routeId: route.id)),
                tokens: tokens,
              ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: FilledButton(
                    onPressed: () {
                      if (activeRoute != null) {
                        ref
                            .read(overlayControllerProvider.notifier)
                            .open(
                              DepartureConfigOverlay(routeId: activeRoute.id),
                            );
                      } else {
                        context.go(AppTab.explore.path);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: tokens.ctaBg,
                      foregroundColor: tokens.ctaInk,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          activeRoute != null ? '继续徒步' : '挑选路线',
                          style: AppTextStyles.sans(
                            size: 14,
                            weight: FontWeight.w600,
                            color: tokens.ctaInk,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.arrow_outward,
                          size: 16,
                          color: tokens.ctaInk,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: () => context.go(AppTab.explore.path),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: tokens.bgSurface,
                      foregroundColor: tokens.inkPrimary,
                      side: BorderSide(color: tokens.hairline),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      '换一条路线',
                      style: AppTextStyles.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _TodayFocusCard(
              todayMinutes: todayMinutes,
              dailyGoal: dailyGoal,
              streakDays: appState?.streakDays ?? 0,
              convertRate: settings.convertRate.metersPerMinute,
              ringProgress: ringProgress,
              tokens: tokens,
            ),
          ],
        ),
      ),
    );
  }

  Trek? _activeTrek(List<Trek> treks) {
    for (final Trek trek in treks) {
      if (trek.status == TrekStatus.active) return trek;
    }
    return null;
  }

  Milestone? _nextMilestone(Route route, double walkedMeters) {
    final double walkedKm = walkedMeters / 1000;
    for (final Milestone milestone in route.milestones) {
      if (milestone.km > walkedKm + 0.01) return milestone;
    }
    return null;
  }
}

String _todayLabel(DateTime date) {
  const List<String> weekdays = <String>[
    '周一',
    '周二',
    '周三',
    '周四',
    '周五',
    '周六',
    '周日',
  ];
  return '${date.month}月${date.day}日 ${weekdays[date.weekday - 1]}';
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    required this.tokens,
  });

  final IconData icon;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.bgSurface,
      shape: const CircleBorder(side: BorderSide.none),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: tokens.hairline),
          ),
          child: Icon(icon, size: 18, color: tokens.inkPrimary),
        ),
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({
    required this.snapshot,
    required this.route,
    required this.onDiscard,
    required this.onResume,
    required this.tokens,
  });

  final ActiveFocusSnapshot snapshot;
  final Route route;
  final VoidCallback onDiscard;
  final VoidCallback onResume;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final int minutes = math
        .max(1, (snapshot.effectiveSeconds / 60).round())
        .toInt();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.inkPrimary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '检测到未结算专注：${route.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '已记录 $minutes 分钟',
                  style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: onDiscard,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 32),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: tokens.inkMuted,
            ),
            child: Text(
              '丢弃',
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
          ),
          FilledButton(
            onPressed: onResume,
            style: FilledButton.styleFrom(
              backgroundColor: tokens.ctaBg,
              foregroundColor: tokens.ctaInk,
              minimumSize: const Size(88, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              '恢复计时',
              style: AppTextStyles.sans(
                size: 11,
                weight: FontWeight.w600,
                color: tokens.ctaInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveJourneyCard extends StatelessWidget {
  const _ActiveJourneyCard({
    required this.trek,
    required this.route,
    required this.nextMilestone,
    required this.progressPct,
    required this.onTap,
    required this.tokens,
  });

  final Trek trek;
  final Route route;
  final Milestone? nextMilestone;
  final double progressPct;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.bgSurface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            children: <Widget>[
              SizedBox(
                height: 176,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    InvertedImage(
                      assetPath: route.coverImage,
                      cacheWidth: 860,
                      invertInDark: false,
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Color(0x00000000),
                            Color(0x66000000),
                            Color(0xCC000000),
                          ],
                          stops: <double>[0, 0.55, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: <Widget>[
                          Text(
                            '正在行进',
                            style: AppTextStyles.sans(
                              size: 11,
                              weight: FontWeight.w600,
                              letterSpacing: 0.4,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            route.region,
                            style: AppTextStyles.mono(
                              size: 11,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                route.name,
                                style: AppTextStyles.editorial(
                                  size: 20,
                                  weight: FontWeight.w600,
                                  color: tokens.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                nextMilestone == null
                                    ? '即将抵达终点'
                                    : '距「${nextMilestone!.name}」还差 '
                                          '${formatDistance(_positive(nextMilestone!.km * 1000 - trek.walkedMeters))}',
                                style: AppTextStyles.sans(
                                  size: 12,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${progressPct.toStringAsFixed(1)}%',
                          style: AppTextStyles.mono(
                            size: 18,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progressPct / 100,
                        minHeight: 6,
                        backgroundColor: tokens.bgElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          tokens.inkPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        Text(
                          '已走 ${(trek.walkedMeters / 1000).toStringAsFixed(2)} km',
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '全程 ${route.distanceKm.toStringAsFixed(1)} km',
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _positive(double value) => value < 0 ? 0 : value;
}

class _StarterCard extends StatelessWidget {
  const _StarterCard({
    required this.routes,
    required this.onSelect,
    required this.tokens,
  });

  final List<Route> routes;
  final ValueChanged<Route> onSelect;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Icon(
                  Icons.explore_outlined,
                  size: 20,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '开始一段旅程',
                    style: AppTextStyles.editorial(
                      size: 18,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  Text(
                    '挑选一条入门路线，马上出发',
                    style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final Route route in routes)
            InkWell(
              onTap: () => onSelect(route),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: tokens.hairline)),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            route.name,
                            style: AppTextStyles.sans(
                              size: 14,
                              weight: FontWeight.w600,
                              color: tokens.inkPrimary,
                            ),
                          ),
                          Text(
                            '${route.region} · ${route.distanceKm.toStringAsFixed(1)} km',
                            style: AppTextStyles.sans(
                              size: 11,
                              color: tokens.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_outward, size: 16, color: tokens.inkMuted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TodayFocusCard extends StatelessWidget {
  const _TodayFocusCard({
    required this.todayMinutes,
    required this.dailyGoal,
    required this.streakDays,
    required this.convertRate,
    required this.ringProgress,
    required this.tokens,
  });

  final int todayMinutes;
  final int dailyGoal;
  final int streakDays;
  final int convertRate;
  final double ringProgress;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'TODAY’S FOCUS',
                  style: AppTextStyles.sans(
                    size: 11,
                    letterSpacing: 1.4,
                    color: tokens.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '$todayMinutes',
                      style: AppTextStyles.mono(
                        size: 24,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 2),
                      child: Text(
                        '/ $dailyGoal 分钟',
                        style: AppTextStyles.sans(
                          size: 12,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Icon(Icons.auto_awesome, size: 14, color: tokens.inkMuted),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '1 分钟 = $convertRate 米行进',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 12,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 88,
            height: 88,
            child: CustomPaint(
              painter: _FocusRingPainter(
                progress: ringProgress,
                trackColor: tokens.bgElevated,
                progressColor: tokens.inkPrimary,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '$streakDays',
                      style: AppTextStyles.mono(
                        size: 16,
                        weight: FontWeight.w600,
                        height: 1,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '连续天',
                      style: AppTextStyles.sans(
                        size: 10,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 5;
    final Rect rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final Paint track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final Paint active = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0).toDouble(),
      false,
      active,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
