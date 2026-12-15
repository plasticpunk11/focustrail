import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/app_progress.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/inverted_image.dart';
import '../../../data/providers.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/route_access.dart';
import '../../../domain/services/track_geometry.dart';
import '../../../domain/services/trek_progress_engine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/trail_map.dart';
import '../../../shared/painting/elevation_profile_painter.dart';
import 'route_cover_credit.dart';

/// 路线详情（全屏覆盖层）。
///
/// 首屏为干净风景照片 + 纸面标题块；其下依次为双单位指标行、机制说明、
/// 个人进度（进行中/已完成）、轨迹地图与海拔剖面（已解锁）、沿途里程碑
/// 与行前提示。重设计规格见 docs/route-detail-redesign.md。
///
/// P6 迁移说明：原 Material `SliverAppBar` 改为 CustomScrollView + 自绘
/// 固定标题栏（收起淡入），返回按钮改 `AppIconButton` 语义等价实现，
/// 标准控件统一走 core 薄封装；头图、渐变与地图保持自定义视觉。
class RouteDetailSheet extends ConsumerStatefulWidget {
  const RouteDetailSheet({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<RouteDetailSheet> createState() => _RouteDetailSheetState();
}

class _RouteDetailSheetState extends ConsumerState<RouteDetailSheet>
    with SingleTickerProviderStateMixin {
  MapFocusTarget? _focusTarget;
  String? _limitNotice;
  int _focusNonce = 0;
  bool _starting = false;
  bool _collapsed = false;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _mapCardKey = GlobalKey();
  late final AnimationController _entrance;
  late final Animation<double> _photoScale;
  late final Animation<double> _titleReveal;

  /// 顶部固定标题栏高度（对齐原 kToolbarHeight）。
  static const double _barHeight = 56;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _photoScale = Tween<double>(
      begin: 1.05,
      end: 1,
    ).animate(CurvedAnimation(parent: _entrance, curve: Curves.easeOut));
    // 标题块：照片起始 200ms 后，520ms fade-up（规格 §5.1）。
    _titleReveal = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(200 / 1100, 720 / 1100, curve: Curves.easeOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _entrance.value = 1;
      } else {
        _entrance.forward();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _entrance.dispose();
    super.dispose();
  }

  static double _heroHeightFor(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double topInset = MediaQuery.paddingOf(context).top;
    return (screenHeight * 0.48 - topInset).clamp(260.0, 460.0).toDouble();
  }

  void _handleScroll() {
    if (!mounted) return;
    final double topInset = MediaQuery.paddingOf(context).top;
    final double heroHeight = _heroHeightFor(context) + topInset;
    final bool collapsed =
        _scrollController.hasClients &&
        _scrollController.offset > heroHeight - _barHeight - 40;
    if (collapsed != _collapsed) {
      setState(() => _collapsed = collapsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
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
      key: const Key('route-detail-back'),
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
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: SizedBox.expand(
              child: Stack(
                children: <Widget>[
                  Center(
                    child: catalog == null
                        ? const AppSpinner(size: 22)
                        : Text(
                            l10n.exploreRouteNotFound(widget.routeId),
                            style: AppTextStyles.sans(
                              size: 12,
                              color: tokens.inkMuted,
                            ),
                          ),
                  ),
                  Positioned(top: topInset + 8, left: 12, child: backButton),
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
    // totalMeters 为 0 时 NaN.clamp 仍是 NaN，会渲染成 "NaN%"（A3-explore-02）。
    final double progressPct = route.totalMeters <= 0
        ? 0
        : (walkedMeters / route.totalMeters * 100).clamp(0.0, 100.0);
    final RouteCoverCredit? credit = routeCoverCredits[route.id];
    final double maxEle = route.coordinates.isEmpty
        ? 0
        : route.coordinates.map((LatLngPoint p) => p.ele).reduce(math.max);
    final double expandedHeight = heroHeight + topInset;

    return ColoredBox(
      color: tokens.bgCanvas,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _collapsed
            ? (tokens.isDark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark)
            : SystemUiOverlayStyle.light,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: CustomScrollView(
                    key: const Key('route-detail-scroll'),
                    controller: _scrollController,
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: expandedHeight,
                          child: _CoverPhoto(
                            route: route,
                            topInset: topInset,
                            scale: _photoScale,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _TitleBlock(
                                route: route,
                                tokens: tokens,
                                reveal: _titleReveal,
                              ),
                              const SizedBox(height: 20),
                              _MetricsRow(
                                route: route,
                                tokens: tokens,
                                maxEle: maxEle,
                              ),
                              const SizedBox(height: 12),
                              const _PaceExplainer(),
                              if (existingTrek != null) ...<Widget>[
                                const SizedBox(height: 20),
                                if (isCompleted)
                                  _AchievementCard(
                                    trek: existingTrek,
                                    tokens: tokens,
                                  )
                                else
                                  _ProgressCard(
                                    route: route,
                                    trek: existingTrek,
                                    walkedMeters: walkedMeters,
                                    progressPct: progressPct,
                                    tokens: tokens,
                                  ),
                              ],
                              const SizedBox(height: 28),
                              _SectionHeader(
                                title: l10n.exploreTrailPreview,
                                tokens: tokens,
                              ),
                              const SizedBox(height: 10),
                              _MapCard(
                                key: _mapCardKey,
                                route: route,
                                catalog: catalog,
                                settings: settings,
                                walkedMeters: walkedMeters,
                                unlocked: unlocked,
                                isTop: isTop,
                                focusTarget: _focusTarget,
                                onUnlock: () => ref
                                    .read(overlayControllerProvider.notifier)
                                    .open(const StoreOverlay()),
                              ),
                              if (unlocked) ...<Widget>[
                                const SizedBox(height: 8),
                                _ProfileStrip(
                                  route: route,
                                  walkedMeters: walkedMeters,
                                  maxEle: maxEle,
                                  tokens: tokens,
                                ),
                              ],
                              const SizedBox(height: 28),
                              _SectionHeader(
                                title: l10n.exploreMilestonesCount(
                                  route.milestones.length,
                                ),
                                tokens: tokens,
                              ),
                              const SizedBox(height: 10),
                              _MilestoneTimeline(
                                route: route,
                                walkedMeters: walkedMeters,
                                tokens: tokens,
                                onTap: (Milestone milestone) async {
                                  final TrackPosition position =
                                      getPositionAtMeters(
                                        buildCumulativeTrack(
                                          route.coordinates,
                                          route.distanceKm,
                                        ),
                                        milestone.km * 1000,
                                      );
                                  // P0：先把地图滚入视口再定位，否则用户看不到
                                  // 定位结果（地图在里程碑上方，常已滚出屏幕）。
                                  final BuildContext? mapContext =
                                      _mapCardKey.currentContext;
                                  if (mapContext != null) {
                                    await Scrollable.ensureVisible(
                                      mapContext,
                                      duration: const Duration(
                                        milliseconds: 240,
                                      ),
                                      curve: Curves.easeOut,
                                      alignment: 0.12,
                                    );
                                  }
                                  if (!mounted) return;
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
                              const SizedBox(height: 28),
                              _Disclaimer(
                                route: route,
                                tokens: tokens,
                                maxEle: maxEle,
                              ),
                              if (credit != null) ...<Widget>[
                                const SizedBox(height: 18),
                                const AppSeparator(),
                                const SizedBox(height: 10),
                                Text(
                                  l10n.exploreCoverCredit(
                                    credit.displaySummary,
                                  ),
                                  style: AppTextStyles.sans(
                                    size: 11.5,
                                    height: 1.4,
                                    color: tokens.inkMuted,
                                  ),
                                ),
                              ],
                              SizedBox(height: 96 + bottomInset),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // 收起后的固定标题栏（替代 SliverAppBar pinned）。
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: IgnorePointer(
                    ignoring: !_collapsed,
                    child: AnimatedOpacity(
                      opacity: _collapsed ? 1 : 0,
                      duration: const Duration(milliseconds: 160),
                      child: Container(
                        height: topInset + _barHeight,
                        padding: EdgeInsets.only(top: topInset),
                        decoration: BoxDecoration(
                          color: tokens.bgCanvas,
                          border: Border(
                            bottom: BorderSide(color: tokens.hairline),
                          ),
                        ),
                        alignment: Alignment.center,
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
                    ),
                  ),
                ),
                Positioned(top: topInset + 8, left: 12, child: backButton),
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
    try {
      if (isCompleted) {
        await store.restartCompletedRoute(route.id);
        if (!mounted) return;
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
        _limitNotice = result.pausedLimitReached
            ? AppLocalizations.of(context).explorePauseLimitNotice
            : null;
      });
      if (!result.ok) return;
      ref
          .read(overlayControllerProvider.notifier)
          .open(DepartureConfigOverlay(routeId: route.id));
    } on Object {
      // 写库失败不能把按钮永久卡在 Busy（A3-explore-01）。
      if (!mounted) return;
      showAppToast(
        context,
        message: AppLocalizations.of(context).commonSaveFailed,
        destructive: true,
      );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }
}

/// 返回按钮：圆形玻璃底（未收起时），焦点可达、Enter/Space 触发。
class _RoundBackButton extends StatelessWidget {
  const _RoundBackButton({
    super.key,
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
      label: AppLocalizations.of(context).commonBack,
      child: Focus(
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: collapsed
                  ? const Color(0x00000000)
                  : tokens.bgCanvas.withValues(alpha: 0.8),
              border: collapsed ? null : Border.all(color: tokens.hairline),
            ),
            child: Icon(
              LucideIcons.chevronLeft,
              size: 17,
              color: tokens.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Hero 照片：干净无字，仅顶部 scrim 保护状态栏与返回键。
/// 入场 scale 1.05→1（一次性，仅 transform；规格 §5.1）。
class _CoverPhoto extends StatelessWidget {
  const _CoverPhoto({
    required this.route,
    required this.topInset,
    required this.scale,
  });

  final Route route;
  final double topInset;
  final Animation<double> scale;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedBuilder(
        animation: scale,
        builder: (BuildContext context, Widget? child) {
          return Transform.scale(scale: scale.value, child: child);
        },
        child: Stack(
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
              height: topInset + 96,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      const Color(0xFF000000).withValues(alpha: 0.35),
                      const Color(0x00000000),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 纸面标题块：breadcrumb / 路线名 / 英文名 / intro / 最佳季节。
/// 入场 opacity 0→1 + translateY 12→0（一次性；规格 §5.1）。
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.route,
    required this.tokens,
    required this.reveal,
  });

  final Route route;
  final DesignTokens tokens;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: reveal,
      builder: (BuildContext context, Widget? child) {
        return Opacity(
          opacity: reveal.value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - reveal.value)),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${route.region} · ${route.themes.join(' · ')}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            route.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.editorial(
              size: 28,
              weight: FontWeight.w600,
              height: 1.15,
              letterSpacing: -0.2,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            route.englishName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(
              size: 12,
              letterSpacing: 0.2,
              color: tokens.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            route.intro,
            style: AppTextStyles.sans(
              size: 14,
              height: 1.7,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  LucideIcons.calendar,
                  size: 12,
                  color: tokens.inkMuted,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.exploreBestSeason(route.bestSeason),
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.5,
                    color: tokens.inkMuted,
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

/// 机制说明：全页唯一一次完整表述核心机制（one fact, one wording）。
class _PaceExplainer extends StatelessWidget {
  const _PaceExplainer();

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(LucideIcons.timer, size: 14, color: tokens.inkSecondary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.explorePaceMain(kMetersPerFocusMinute),
                style: AppTextStyles.sans(
                  size: 12.5,
                  weight: FontWeight.w500,
                  height: 1.4,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.explorePaceSub,
                style: AppTextStyles.sans(
                  size: 12,
                  height: 1.4,
                  color: tokens.inkSecondary,
                ),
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
    required this.tokens,
    required this.maxEle,
  });

  final Route route;
  final DesignTokens tokens;
  final double maxEle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double focusSeconds = route.totalMeters / kMetersPerFocusMinute * 60;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _MetricCell(
              value: '${_formatKm(route.distanceKm)} km',
              label: l10n.exploreFocusCost(formatDurationCompact(focusSeconds)),
              tokens: tokens,
            ),
          ),
          _MetricDivider(tokens: tokens),
          Expanded(
            child: _MetricCell(
              value: '${route.elevationGainM} m',
              label: l10n.exploreGainAndMax(maxEle.round()),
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
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: AppTextStyles.mono(
              size: 22,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          style: AppTextStyles.sans(
            size: 12,
            height: 1.35,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          label: l10n.exploreDifficultySemantics(difficulty),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 5; i += 1)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.3),
                  child: _SolidStar(
                    size: 12,
                    color: i < difficulty
                        ? tokens.ctaBg
                        : tokens.inkMuted.withValues(alpha: 0.2),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.exploreDifficultyValue(_difficultyLabel(l10n, difficulty)),
          maxLines: 2,
          textAlign: TextAlign.center,
          style: AppTextStyles.sans(
            size: 12,
            height: 1.35,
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
  const _SectionHeader({required this.title, required this.tokens});

  final String title;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: tokens.ctaBg,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextStyles.sans(
            size: 15,
            weight: FontWeight.w600,
            letterSpacing: 0.2,
            color: tokens.inkPrimary,
          ),
        ),
      ],
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard({
    super.key,
    required this.route,
    required this.catalog,
    required this.settings,
    required this.walkedMeters,
    required this.unlocked,
    required this.isTop,
    required this.focusTarget,
    required this.onUnlock,
  });

  final Route route;
  final TrailCatalog catalog;
  final UserSettings settings;
  final double walkedMeters;
  final bool unlocked;
  final bool isTop;
  final MapFocusTarget? focusTarget;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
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
              theme: settings.theme,
              route: route,
              landmarks: catalog.landmarks,
              shortPlaceLabels: catalog.routeShortPlaceLabels,
              walkedMeters: walkedMeters,
              focusTarget: focusTarget,
              controlsInsets: const EdgeInsets.only(top: 10, right: 10),
              active: isTop,
            ),
            if (!unlocked)
              Positioned(
                left: 10,
                right: 56,
                top: 10,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF000000).withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        LucideIcons.lock,
                        size: 14,
                        color: Color(0xFFFFFFFF),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).exploreLockedMapHint,
                          maxLines: 2,
                          style: AppTextStyles.sans(
                            size: 12,
                            height: 1.35,
                            color: const Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // P0：≥44px 命中区的 chip 按钮（原 11px 裸文本链接）。
                      // 行为不变：打开 StoreOverlay。
                      AppPressable(
                        onTap: onUnlock,
                        semanticsLabel: AppLocalizations.of(
                          context,
                        ).exploreGoUnlock,
                        pressedScale: 0.96,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context).exploreGoUnlock,
                            style: AppTextStyles.sans(
                              size: 12,
                              weight: FontWeight.w600,
                              color: const Color(0xFFFFFFFF),
                            ),
                          ),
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

/// 紧凑海拔剖面条（仅已解锁显示；规格 §3.2D）。
///
/// 复用 [ElevationProfileGeometry] 与现有 painter：已走段 ctaBg 填充 10%，
/// 未走段 inkMuted 40% 虚线；进行中显示「你在这里」旗标标签。
class _ProfileStrip extends StatelessWidget {
  const _ProfileStrip({
    required this.route,
    required this.walkedMeters,
    required this.maxEle,
    required this.tokens,
  });

  final Route route;
  final double walkedMeters;
  final double maxEle;
  final DesignTokens tokens;

  static const double _chartHeight = 70;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ElevationProfileGeometry geometry = ElevationProfileGeometry.compute(
      route: route,
      walkedMeters: walkedMeters,
      height: _chartHeight,
    );
    final bool showHere = walkedMeters > 0 && walkedMeters < route.totalMeters;
    return Semantics(
      label: l10n.exploreProfileSemantics(
        formatDistance(walkedMeters),
        formatDistance(route.totalMeters),
        maxEle.round(),
      ),
      container: true,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${maxEle.round()} m',
              style: AppTextStyles.mono(size: 11.5, color: tokens.inkMuted),
            ),
            const SizedBox(height: 2),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                // painter 按 viewBox 320×70 等比缩放，标签坐标同比例换算。
                final double scale = constraints.maxWidth / 320;
                final double hereX = geometry.walkedX * scale;
                final double flagTopY = (geometry.walkedPoint.dy - 13) * scale;
                return SizedBox(
                  height: _chartHeight * scale,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: ElevationProfilePainter(
                            geometry: geometry,
                            lineColor: tokens.ctaBg,
                            surfaceColor: tokens.bgSurface,
                            height: _chartHeight,
                            unwalkedColor: tokens.inkMuted,
                            unwalkedAlpha: 0.4,
                            fillTopAlpha: 0.10,
                          ),
                        ),
                      ),
                      if (showHere)
                        Positioned(
                          left: (hereX - 30).clamp(
                            0.0,
                            math.max(0.0, constraints.maxWidth - 60),
                          ),
                          top: math.max(0.0, flagTopY - 16),
                          child: SizedBox(
                            width: 60,
                            child: Text(
                              l10n.exploreYouAreHere,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.sans(
                                size: 11.5,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 2),
            Row(
              children: <Widget>[
                Text(
                  '0 km',
                  style: AppTextStyles.mono(size: 11.5, color: tokens.inkMuted),
                ),
                const Spacer(),
                Text(
                  '${_formatKm(route.distanceKm)} km',
                  style: AppTextStyles.mono(size: 11.5, color: tokens.inkMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 已完成态成就卡（规格 §3.2F）：完走日期 + 累计专注大数字。
/// 「查看徒步手账」入口属 P2，暂不加入。
class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.trek, required this.tokens});

  final Trek trek;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? finishedAt = trek.finishedAt == null
        ? null
        : DateTime.tryParse(trek.finishedAt!);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.circleCheck, size: 16, color: tokens.ctaBg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  finishedAt != null
                      ? l10n.exploreFinishedOn(finishedAt)
                      : l10n.exploreFinished,
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                formatDurationCompact(trek.focusSecondsTotal),
                style: AppTextStyles.mono(
                  size: 20,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  l10n.exploreFocusTotalLabel,
                  style: AppTextStyles.sans(
                    size: 12,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  formatDistance(trek.walkedMeters),
                  style: AppTextStyles.mono(size: 12, color: tokens.inkMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 进行中进度卡（规格 §3.2F）：前置到地图之前，新增下一站专注倒计时主行。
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    Milestone? next;
    for (final Milestone milestone in route.milestones) {
      if (walkedMeters < milestone.km * 1000 - 1) {
        next = milestone;
        break;
      }
    }
    final String? nextLine = next == null
        ? null
        : l10n.exploreNextStopFocus(
            next.name,
            formatDurationCompact(
              (next.km * 1000 - walkedMeters) / kMetersPerFocusMinute * 60,
            ),
          );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.exploreYourJourney,
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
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
          AppProgress(
            value: progressPct / 100,
            height: 4,
            semanticsLabel: l10n.exploreHikeProgressSemantics(
              progressPct.toStringAsFixed(1),
            ),
          ),
          if (nextLine != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              nextLine,
              style: AppTextStyles.sans(
                size: 14,
                weight: FontWeight.w500,
                color: tokens.inkPrimary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                l10n.exploreRemainingDistance(
                  formatDistance(route.totalMeters - walkedMeters),
                ),
                style: AppTextStyles.mono(size: 12, color: tokens.inkSecondary),
              ),
              const Spacer(),
              Text(
                l10n.exploreTotalDistance(route.distanceKm.toStringAsFixed(2)),
                style: AppTextStyles.mono(size: 12, color: tokens.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.exploreSessionStats(
              formatDurationCompact(trek.focusSecondsTotal),
              trek.distractionCount,
              trek.abandonCount,
            ),
            style: AppTextStyles.mono(size: 12, color: tokens.inkSecondary),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 海拔前缀由轨迹插值统一计算，note 文案不再内嵌海拔（四语数据已清理）。
    final CumulativeTrack track = buildCumulativeTrack(
      route.coordinates,
      route.distanceKm,
    );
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
        borderRadius: BorderRadius.circular(16),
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
                  noteText:
                      '${getPositionAtMeters(track, route.milestones[i].km * 1000).ele.round()} m'
                      ' · ${route.milestones[i].note}',
                  reached: walkedMeters >= route.milestones[i].km * 1000 - 1,
                  isNext: i == nextIndex,
                  focusRemaining: i == nextIndex && walkedMeters > 0
                      ? l10n.exploreFocusRemaining(
                          formatDurationCompact(
                            (route.milestones[i].km * 1000 - walkedMeters) /
                                kMetersPerFocusMinute *
                                60,
                          ),
                        )
                      : null,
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
    required this.noteText,
    required this.reached,
    required this.isNext,
    required this.tokens,
    required this.onTap,
    this.focusRemaining,
  });

  final Milestone milestone;
  final String noteText;
  final bool reached;
  final bool isNext;
  final DesignTokens tokens;
  final VoidCallback onTap;

  /// 进行中状态下「下一站」的专注倒计时副文案（规格 §3.2E）。
  final String? focusRemaining;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String distanceLabel = milestone.km <= 0
        ? l10n.exploreMilestoneStart
        : '${milestone.km.toStringAsFixed(1)} km';
    final String? badge = isNext
        ? (milestone.isFinish
              ? l10n.exploreMilestoneFinish
              : l10n.exploreMilestoneNext)
        : (milestone.isFinish ? l10n.exploreMilestoneFinish : null);
    return AppPressable(
      onTap: onTap,
      semanticsLabel: l10n.exploreMilestoneSemantics(
        milestone.name,
        distanceLabel,
      ),
      excludeChildSemantics: true,
      pressedScale: 1,
      pressedColor: tokens.bgElevated.withValues(alpha: 0.6),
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
                          ? const Color(0x00000000)
                          : (isNext ? tokens.ctaBg : tokens.hairline),
                      width: isNext ? 1.6 : 1,
                    ),
                  ),
                  child: Icon(
                    reached ? LucideIcons.check : _milestoneIcon(milestone),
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
                          maxLines: 2,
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
                          size: 12,
                          color: tokens.inkMuted,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // P0：行内「可定位」affordance，替代「点节点定位」黑话。
                      Icon(
                        LucideIcons.mapPin,
                        size: 12,
                        color: tokens.inkMuted,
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
                              size: 11.5,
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
                          noteText,
                          style: AppTextStyles.sans(
                            size: 12.5,
                            height: 1.55,
                            color: tokens.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (focusRemaining != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      focusRemaining!,
                      style: AppTextStyles.mono(
                        size: 11.5,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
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
  const _Disclaimer({
    required this.route,
    required this.tokens,
    required this.maxEle,
  });

  final Route route;
  final DesignTokens tokens;
  final double maxEle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 数据驱动的高海拔风险行（规格 §3.2G）：最高 ele ≥ 5000 才追加。
    final String notice = maxEle >= 5000
        ? '${route.disclaimer}\n'
              '${l10n.exploreAltitudeRisk(maxEle.round())}'
        : route.disclaimer;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bgElevated.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(LucideIcons.info, size: 14, color: tokens.inkMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.explorePreTripNotice(notice),
              style: AppTextStyles.sans(
                size: 12,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label = !unlocked
        ? (route.priceType == RoutePriceType.pro
              ? l10n.exploreUnlockPro
              : l10n.exploreUnlockPrice('${route.priceYuan}'))
        : isCompleted
        ? l10n.exploreHikeAgain
        : walkedMeters > 0
        ? l10n.exploreResumeFromCheckpoint(formatDistance(walkedMeters))
        : l10n.exploreStartFromHere;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        24,
        16,
        safeBottom < 20 ? 20 : safeBottom,
      ),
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
                        size: 11.5,
                        height: 1.4,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  // ≥44px 命中区（原裸文本链接），行为不变：打开 StoreOverlay。
                  AppPressable(
                    onTap: onUpgrade,
                    semanticsLabel: l10n.exploreUpgradePro,
                    pressedScale: 0.96,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      child: Text(
                        l10n.exploreUpgradePro,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          weight: FontWeight.w500,
                          color: tokens.inkPrimary,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          AppButton(
            key: const Key('route-detail-start'),
            label: label,
            variant: AppButtonVariant.primary,
            expand: true,
            isBusy: starting,
            icon: !unlocked ? const Icon(LucideIcons.lock, size: 15) : null,
            onPressed: starting ? null : onStart,
          ),
        ],
      ),
    );
  }
}

String _formatKm(double km) {
  final String fixed = km.toStringAsFixed(1);
  return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
}

String _difficultyLabel(AppLocalizations l10n, int difficulty) {
  final List<String> labels = <String>[
    l10n.difficultyEasy1,
    l10n.difficultyEasy2,
    l10n.difficultyModerate,
    l10n.difficultyHard,
    l10n.difficultyExtreme,
  ];
  final int index = (difficulty - 1).clamp(0, labels.length - 1).toInt();
  return labels[index];
}

IconData _milestoneIcon(Milestone milestone) {
  if (milestone.isFinish) return LucideIcons.flag;
  switch (milestone.icon) {
    case MilestoneIcon.start:
      return LucideIcons.flag;
    case MilestoneIcon.village:
      return LucideIcons.house;
    case MilestoneIcon.camp:
      return LucideIcons.tent;
    case MilestoneIcon.pass:
      return LucideIcons.mountain;
    case MilestoneIcon.peak:
      return LucideIcons.mountainSnow;
  }
}

/// P0：实心难度星。原线框星仅改颜色，5/5 满难度看起来像「未评分」。
class _SolidStar extends StatelessWidget {
  const _SolidStar({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _StarPainter(color));
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double outer = size.width / 2;
    final double inner = outer * 0.42;
    final Path path = Path();
    for (int i = 0; i < 10; i += 1) {
      final double radius = i.isEven ? outer : inner;
      final double angle = -math.pi / 2 + i * math.pi / 5;
      final double x = cx + radius * math.cos(angle);
      final double y = cy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.color != color;
}
