import 'package:flutter/material.dart' hide Route;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/inverted_image.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/trek_progress_engine.dart';
import '../../../shared/map/trail_map.dart';
import '../../../shared/route_access.dart';
import 'route_cover_credit.dart';

/// 路线详情（全屏覆盖层）。
///
/// 首屏以当地风景大图为主视觉，叠加标题与三项核心指标；下滑后展示
/// 真实轨迹预览、个人进度与沿途里程碑。海拔剖面在此页不再展示。
class RouteDetailSheet extends ConsumerStatefulWidget {
  const RouteDetailSheet({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<RouteDetailSheet> createState() => _RouteDetailSheetState();
}

class _RouteDetailSheetState extends ConsumerState<RouteDetailSheet> {
  MapFocusTarget? _focusTarget;
  String? _limitNotice;
  int _focusNonce = 0;
  bool _starting = false;
  bool _collapsed = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  static double _heroHeightFor(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double topInset = MediaQuery.paddingOf(context).top;
    return (screenHeight * 0.60 - topInset)
        .clamp(360.0, 560.0)
        .toDouble();
  }

  void _handleScroll() {
    if (!mounted) return;
    final double topInset = MediaQuery.paddingOf(context).top;
    final double heroHeight = _heroHeightFor(context) + topInset;
    final bool collapsed =
        _scrollController.hasClients &&
        _scrollController.offset > heroHeight - kToolbarHeight - 40;
    if (collapsed != _collapsed) {
      setState(() => _collapsed = collapsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final Set<String> unlockedIds =
        ref.watch(unlockedRouteIdsProvider).valueOrNull ?? const <String>{};
    final bool isTop = ref.watch(
      overlayControllerProvider.select(
        (AppOverlayState value) => value.top is RouteDetailOverlay,
      ),
    );

    void close() {
      ref
          .read(overlayControllerProvider.notifier)
          .closeIfContains<RouteDetailOverlay>();
    }

    final double topInset = MediaQuery.paddingOf(context).top;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double heroHeight = _heroHeightFor(context);
    final Widget backButton = _RoundBackButton(
      tokens: tokens,
      collapsed: _collapsed,
      onTap: close,
    );

    final Route? route = catalog?.routeById(widget.routeId);
    if (catalog == null || route == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SizedBox.expand(
              child: Stack(
                children: <Widget>[
                  Center(
                    child: catalog == null
                        ? const CircularProgressIndicator(strokeWidth: 2)
                        : Text(
                            '未找到路线 ${widget.routeId}',
                            style: AppTextStyles.sans(
                              size: 12,
                              color: tokens.inkMuted,
                            ),
                          ),
                  ),
                  Positioned(
                    top: topInset + 8,
                    left: 12,
                    child: backButton,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final bool unlocked = RouteAccess.isUnlocked(
      route: route,
      isPro: appState?.isPro ?? false,
      unlockedRouteIds: unlockedIds,
    );
    final Trek? existingTrek = RouteAccess.existingTrek(treks, route.id);
    final bool isCompleted = existingTrek?.status == TrekStatus.finished;
    final double walkedMeters = existingTrek?.walkedMeters ?? 0;
    final double progressPct = (walkedMeters / route.totalMeters * 100).clamp(
      0.0,
      100.0,
    );
    final RouteCoverCredit? credit = routeCoverCredits[route.id];
    final double expandedHeight = heroHeight + topInset;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: CustomScrollView(
                  key: const Key('route-detail-scroll'),
                  controller: _scrollController,
                  slivers: <Widget>[
                    SliverAppBar(
                      pinned: true,
                      expandedHeight: expandedHeight,
                      backgroundColor: tokens.bgCanvas,
                      surfaceTintColor: Colors.transparent,
                      elevation: 0,
                      scrolledUnderElevation: 0,
                      automaticallyImplyLeading: false,
                      centerTitle: true,
                      titleSpacing: 0,
                      systemOverlayStyle: _collapsed
                          ? (Theme.of(context).brightness == Brightness.dark
                                ? SystemUiOverlayStyle.light
                                : SystemUiOverlayStyle.dark)
                          : SystemUiOverlayStyle.light,
                      leadingWidth: 64,
                      leading: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: backButton,
                        ),
                      ),
                      title: AnimatedOpacity(
                        opacity: _collapsed ? 1 : 0,
                        duration: const Duration(milliseconds: 160),
                        child: Text(
                          route.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 14,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                        collapseMode: CollapseMode.parallax,
                        background: _CoverHeader(
                          route: route,
                          tokens: tokens,
                          topInset: topInset,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _MetricsRow(
                              route: route,
                              settings: settings,
                              tokens: tokens,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 8, left: 2),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 11,
                                    color: tokens.inkMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '按当前 ${settings.convertRate.metersPerMinute} '
                                      '米/分钟换算 · 可在设置中调整',
                                      style: AppTextStyles.sans(
                                        size: 10,
                                        height: 1.4,
                                        color: tokens.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              route.intro,
                              style: AppTextStyles.sans(
                                size: 13,
                                height: 1.75,
                                color: tokens.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '最佳季节：${route.bestSeason}',
                              style: AppTextStyles.sans(
                                size: 12,
                                height: 1.5,
                                color: tokens.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 26),
                            _SectionHeader(
                              title: '真实轨迹预览',
                              trailing: '点节点定位',
                              tokens: tokens,
                            ),
                            const SizedBox(height: 10),
                            _MapCard(
                              route: route,
                              catalog: catalog,
                              settings: settings,
                              walkedMeters: walkedMeters,
                              unlocked: unlocked,
                              isTop: isTop,
                              focusTarget: _focusTarget,
                              onChangeMapStyle: (MapStyle style) {
                                ref
                                    .read(focusStoreProvider)
                                    .updateSettings(
                                      (UserSettings current) =>
                                          current.copyWith(mapStyle: style),
                                    );
                              },
                              onUnlock: () => ref
                                  .read(overlayControllerProvider.notifier)
                                  .open(const StoreOverlay()),
                            ),
                            if (existingTrek != null) ...<Widget>[
                              const SizedBox(height: 16),
                              _ProgressCard(
                                route: route,
                                trek: existingTrek,
                                walkedMeters: walkedMeters,
                                progressPct: progressPct,
                                tokens: tokens,
                              ),
                            ],
                            const SizedBox(height: 26),
                            _SectionHeader(
                              title:
                                  '沿途里程碑 (${route.milestones.length})',
                              trailing: '点节点定位',
                              tokens: tokens,
                            ),
                            const SizedBox(height: 10),
                            _MilestoneTimeline(
                              route: route,
                              walkedMeters: walkedMeters,
                              tokens: tokens,
                              onTap: (Milestone milestone) {
                                final TrackPosition position =
                                    getPositionAtMeters(
                                      buildCumulativeTrack(
                                        route.coordinates,
                                        route.distanceKm,
                                      ),
                                      milestone.km * 1000,
                                    );
                                setState(() {
                                  _focusNonce += 1;
                                  _focusTarget = MapFocusTarget(
                                    lat: position.lat,
                                    lng: position.lng,
                                    zoom: 13,
                                    nonce: _focusNonce,
                                  );
                                });
                              },
                            ),
                            const SizedBox(height: 24),
                            _Disclaimer(route: route, tokens: tokens),
                            if (credit != null) ...<Widget>[
                              const SizedBox(height: 18),
                              Divider(height: 1, color: tokens.hairline),
                              const SizedBox(height: 10),
                              Text(
                                '封面照片：${credit.summary}',
                                style: AppTextStyles.sans(
                                  size: 9,
                                  height: 1.4,
                                  color: tokens.inkMuted,
                                ),
                              ),
                            ],
                            SizedBox(height: 168 + bottomInset),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _BottomCta(
                  tokens: tokens,
                  unlocked: unlocked,
                  isCompleted: isCompleted,
                  walkedMeters: walkedMeters,
                  route: route,
                  limitNotice: _limitNotice,
                  starting: _starting,
                  onStart: () => _handleStart(
                    route: route,
                    unlocked: unlocked,
                    isCompleted: isCompleted,
                    isPro: appState?.isPro ?? false,
                  ),
                  onUpgrade: () => ref
                      .read(overlayControllerProvider.notifier)
                      .open(const StoreOverlay()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleStart({
    required Route route,
    required bool unlocked,
    required bool isCompleted,
    required bool isPro,
  }) async {
    if (_starting) return;
    if (!unlocked) {
      ref.read(overlayControllerProvider.notifier).open(const StoreOverlay());
      return;
    }
    setState(() {
      _starting = true;
      _limitNotice = null;
    });
    final FocusStore store = ref.read(focusStoreProvider);
    if (isCompleted) {
      await store.restartCompletedRoute(route.id);
      if (!mounted) return;
      setState(() => _starting = false);
      ref
          .read(overlayControllerProvider.notifier)
          .open(DepartureConfigOverlay(routeId: route.id));
      return;
    }
    final TrekSelectionResult result = await store.selectOrResumeRoute(
      route.id,
      isPro: isPro,
    );
    if (!mounted) return;
    setState(() {
      _starting = false;
      _limitNotice = result.reason;
    });
    if (!result.ok) return;
    ref
        .read(overlayControllerProvider.notifier)
        .open(DepartureConfigOverlay(routeId: route.id));
  }
}

class _RoundBackButton extends StatelessWidget {
  const _RoundBackButton({
    required this.tokens,
    required this.collapsed,
    required this.onTap,
  });

  final DesignTokens tokens;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '返回',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: collapsed
              ? Colors.transparent
              : tokens.bgCanvas.withValues(alpha: 0.8),
          border: collapsed ? null : Border.all(color: tokens.hairline),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 17,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverHeader extends StatelessWidget {
  const _CoverHeader({
    required this.route,
    required this.tokens,
    required this.topInset,
  });

  final Route route;
  final DesignTokens tokens;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<Shadow>? photoShadows = isDark
        ? const <Shadow>[
            Shadow(color: Color(0x66000000), blurRadius: 8),
          ]
        : null;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        InvertedImage(
          assetPath: route.coverImage,
          cacheWidth: 1080,
          invertInDark: false,
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topInset + 112,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: 0.42),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 260,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                stops: const <double>[0, 0.5, 1],
                colors: <Color>[
                  tokens.bgCanvas,
                  tokens.bgCanvas.withValues(alpha: 0.9),
                  tokens.bgCanvas.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${route.region} · ${route.themes.join(' · ')}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 11,
                  color: tokens.inkSecondary,
                ).copyWith(shadows: photoShadows),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  route.name,
                  maxLines: 1,
                  style: AppTextStyles.editorial(
                    size: 28,
                    weight: FontWeight.w600,
                    height: 1.15,
                    letterSpacing: -0.2,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                route.englishName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 11.5,
                  letterSpacing: 0.2,
                  color: tokens.inkMuted,
                ).copyWith(shadows: photoShadows),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({
    required this.route,
    required this.settings,
    required this.tokens,
  });

  final Route route;
  final UserSettings settings;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final double focusSeconds =
        route.totalMeters /
        settings.convertRate.metersPerMinute *
        60;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _MetricCell(
              value: formatDurationCompact(focusSeconds),
              label: '预计专注耗时',
              tokens: tokens,
            ),
          ),
          _MetricDivider(tokens: tokens),
          Expanded(
            child: _MetricCell(
              value: '${_formatKm(route.distanceKm)} km',
              label: '真实长度',
              tokens: tokens,
            ),
          ),
          _MetricDivider(tokens: tokens),
          Expanded(
            child: _DifficultyMetric(
              difficulty: route.difficulty,
              tokens: tokens,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.value,
    required this.label,
    required this.tokens,
  });

  final String value;
  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          style: AppTextStyles.mono(
            size: 16,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          style: AppTextStyles.sans(
            size: 11,
            color: tokens.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _DifficultyMetric extends StatelessWidget {
  const _DifficultyMetric({required this.difficulty, required this.tokens});

  final int difficulty;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          label: '难度 $difficulty / 5',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 5; i += 1)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.3),
                  child: Icon(
                    i < difficulty
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 12,
                    color: i < difficulty
                        ? tokens.inkPrimary
                        : tokens.inkMuted.withValues(alpha: 0.35),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '难度 · ${_difficultyLabel(difficulty)}',
          maxLines: 1,
          style: AppTextStyles.sans(
            size: 11,
            color: tokens.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: tokens.hairline);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.trailing,
    required this.tokens,
  });

  final String title;
  final String trailing;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 3,
          height: 13,
          decoration: BoxDecoration(
            color: tokens.ctaBg,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextStyles.sans(
            size: 13.5,
            weight: FontWeight.w600,
            letterSpacing: 0.2,
            color: tokens.inkPrimary,
          ),
        ),
        const Spacer(),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.place_outlined,
              size: 11,
              color: tokens.inkMuted,
            ),
            const SizedBox(width: 4),
            Text(
              trailing,
              style: AppTextStyles.sans(
                size: 10.5,
                color: tokens.inkSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard({
    required this.route,
    required this.catalog,
    required this.settings,
    required this.walkedMeters,
    required this.unlocked,
    required this.isTop,
    required this.focusTarget,
    required this.onChangeMapStyle,
    required this.onUnlock,
  });

  final Route route;
  final TrailCatalog catalog;
  final UserSettings settings;
  final double walkedMeters;
  final bool unlocked;
  final bool isTop;
  final MapFocusTarget? focusTarget;
  final ValueChanged<MapStyle> onChangeMapStyle;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 224,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            TrailMap(
              mode: TrailMapMode.preview,
              mapStyle: settings.mapStyle,
              theme: settings.theme,
              route: route,
              landmarks: catalog.landmarks,
              shortPlaceLabels: catalog.routeShortPlaceLabels,
              walkedMeters: walkedMeters,
              focusTarget: focusTarget,
              onChangeMapStyle: onChangeMapStyle,
              controlsInsets: const EdgeInsets.only(top: 10, right: 10),
              active: isTop,
            ),
            if (!unlocked)
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.lock_outline,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '未解锁路线仅展示起点预览',
                          style: AppTextStyles.sans(
                            size: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onUnlock,
                        child: Text(
                          '去解锁',
                          style: AppTextStyles.sans(
                            size: 11,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ).copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.route,
    required this.trek,
    required this.walkedMeters,
    required this.progressPct,
    required this.tokens,
  });

  final Route route;
  final Trek trek;
  final double walkedMeters;
  final double progressPct;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '我的进度',
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w500,
                  color: tokens.inkPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${formatDistance(walkedMeters)} '
                '(${progressPct.toStringAsFixed(1)}%)',
                style: AppTextStyles.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progressPct / 100,
              minHeight: 4,
              backgroundColor: tokens.bgElevated,
              valueColor: AlwaysStoppedAnimation<Color>(tokens.ctaBg),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                '剩余 ${formatDistance(route.totalMeters - walkedMeters)}',
                style: AppTextStyles.mono(
                  size: 10.5,
                  color: tokens.inkSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '总长 ${route.distanceKm.toStringAsFixed(2)} km',
                style: AppTextStyles.mono(
                  size: 10.5,
                  color: tokens.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '累计专注 ${formatDurationCompact(trek.focusSecondsTotal)} · '
            '分心 ${trek.distractionCount} 次 · 放弃 ${trek.abandonCount} 次',
            style: AppTextStyles.mono(
              size: 10.5,
              color: tokens.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MilestoneTimeline extends StatelessWidget {
  const _MilestoneTimeline({
    required this.route,
    required this.walkedMeters,
    required this.tokens,
    required this.onTap,
  });

  final Route route;
  final double walkedMeters;
  final DesignTokens tokens;
  final ValueChanged<Milestone> onTap;

  @override
  Widget build(BuildContext context) {
    int nextIndex = -1;
    for (int i = 0; i < route.milestones.length; i += 1) {
      if (walkedMeters < route.milestones[i].km * 1000 - 1) {
        nextIndex = i;
        break;
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 27,
            top: 30,
            bottom: 30,
            child: Container(width: 1, color: tokens.hairline),
          ),
          Column(
            children: <Widget>[
              for (int i = 0; i < route.milestones.length; i += 1)
                _MilestoneRow(
                  milestone: route.milestones[i],
                  reached: walkedMeters >= route.milestones[i].km * 1000 - 1,
                  isNext: i == nextIndex,
                  tokens: tokens,
                  onTap: () => onTap(route.milestones[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.milestone,
    required this.reached,
    required this.isNext,
    required this.tokens,
    required this.onTap,
  });

  final Milestone milestone;
  final bool reached;
  final bool isNext;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String distanceLabel = milestone.km <= 0
        ? '起点'
        : '${milestone.km.toStringAsFixed(1)} km';
    final String? badge = isNext
        ? (milestone.isFinish ? '终点' : '下一站')
        : (milestone.isFinish ? '终点' : null);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 26,
              child: Center(
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reached
                        ? tokens.ctaBg
                        : (isNext
                              ? tokens.ctaBg.withValues(alpha: 0.12)
                              : tokens.bgSurface),
                    border: Border.all(
                      color: reached
                          ? Colors.transparent
                          : (isNext ? tokens.ctaBg : tokens.hairline),
                      width: isNext ? 1.6 : 1,
                    ),
                  ),
                  child: Icon(
                    reached
                        ? Icons.check_rounded
                        : _milestoneIcon(milestone),
                    size: reached ? 12 : 11,
                    color: reached
                        ? tokens.ctaInk
                        : (isNext ? tokens.inkPrimary : tokens.inkMuted),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          milestone.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 14,
                            weight: FontWeight.w500,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                      Text(
                        distanceLabel,
                        style: AppTextStyles.mono(
                          size: 10.5,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (badge != null) ...<Widget>[
                        Container(
                          margin: const EdgeInsets.only(top: 1),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isNext && !reached
                                ? tokens.ctaBg
                                : tokens.bgElevated.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge,
                            style: AppTextStyles.sans(
                              size: 9,
                              weight: FontWeight.w600,
                              color: isNext && !reached
                                  ? tokens.ctaInk
                                  : tokens.inkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          milestone.note,
                          style: AppTextStyles.sans(
                            size: 11.5,
                            height: 1.55,
                            color: tokens.inkSecondary,
                          ),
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
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer({required this.route, required this.tokens});

  final Route route;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bgElevated.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: tokens.inkMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '行前提示：${route.disclaimer}',
              style: AppTextStyles.sans(
                size: 10.5,
                height: 1.6,
                color: tokens.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomCta extends StatelessWidget {
  const _BottomCta({
    required this.tokens,
    required this.unlocked,
    required this.isCompleted,
    required this.walkedMeters,
    required this.route,
    required this.limitNotice,
    required this.starting,
    required this.onStart,
    required this.onUpgrade,
  });

  final DesignTokens tokens;
  final bool unlocked;
  final bool isCompleted;
  final double walkedMeters;
  final Route route;
  final String? limitNotice;
  final bool starting;
  final VoidCallback onStart;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final String label = !unlocked
        ? (route.priceType == RoutePriceType.pro
              ? 'Pro 会员免费解锁'
              : '解锁此路线 ¥${route.priceYuan}')
        : isCompleted
        ? '再次徒步（重走此路）'
        : walkedMeters > 0
        ? '从断点继续出发'
        : '从这里出发';
    final double safeBottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 24, 16, safeBottom < 20 ? 20 : safeBottom),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            tokens.bgCanvas.withValues(alpha: 0),
            tokens.bgCanvas,
            tokens.bgCanvas,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (limitNotice != null) ...<Widget>[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.hairline),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      limitNotice!,
                      style: AppTextStyles.sans(
                        size: 11,
                        height: 1.4,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onUpgrade,
                    child: Text(
                      '升级 Pro',
                      style: AppTextStyles.sans(
                        size: 11,
                        weight: FontWeight.w500,
                        color: tokens.inkPrimary,
                      ).copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              key: const Key('route-detail-start'),
              onPressed: starting ? null : onStart,
              style: FilledButton.styleFrom(
                backgroundColor: tokens.ctaBg,
                foregroundColor: tokens.ctaInk,
                disabledBackgroundColor: tokens.ctaBg.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (!unlocked) ...<Widget>[
                    Icon(Icons.lock_outline, size: 15, color: tokens.ctaInk),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: AppTextStyles.sans(
                      size: 14,
                      weight: FontWeight.w600,
                      color: tokens.ctaInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatKm(double km) {
  final String fixed = km.toStringAsFixed(1);
  return fixed.endsWith('.0')
      ? fixed.substring(0, fixed.length - 2)
      : fixed;
}

String _difficultyLabel(int difficulty) {
  const List<String> labels = <String>['轻松', '入门', '适中', '挑战', '极限'];
  final int index = (difficulty - 1).clamp(0, labels.length - 1).toInt();
  return labels[index];
}

IconData _milestoneIcon(Milestone milestone) {
  if (milestone.isFinish) return Icons.flag_rounded;
  switch (milestone.icon) {
    case MilestoneIcon.start:
      return Icons.flag_outlined;
    case MilestoneIcon.village:
      return Icons.home_outlined;
    case MilestoneIcon.camp:
      return Icons.night_shelter_outlined;
    case MilestoneIcon.pass:
      return Icons.landscape_outlined;
    case MilestoneIcon.peak:
      return Icons.terrain;
  }
}