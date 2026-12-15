import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_spinner.dart';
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
import 'route_cover_credit.dart';
import 'widgets/route_detail_back_button.dart';
import 'widgets/route_detail_bottom_cta.dart';
import 'widgets/route_detail_cover.dart';
import 'widgets/route_detail_disclaimer.dart';
import 'widgets/route_detail_map_card.dart';
import 'widgets/route_detail_metrics.dart';
import 'widgets/route_detail_milestones.dart';
import 'widgets/route_detail_profile_strip.dart';
import 'widgets/route_detail_progress_cards.dart';
import 'widgets/route_detail_title.dart';

/// 路线详情（全屏覆盖层）。
///
/// 首屏为干净风景照片 + 纸面标题块；其下依次为双单位指标行、机制说明、
/// 个人进度（进行中/已完成）、轨迹地图与海拔剖面（已解锁）、沿途里程碑
/// 与行前提示。重设计规格见 docs/route-detail-redesign.md。
///
/// P6 迁移说明：原 Material `SliverAppBar` 改为 CustomScrollView + 自绘
/// 固定标题栏（收起淡入），返回按钮改 `AppIconButton` 语义等价实现，
/// 标准控件统一走 core 薄封装；头图、渐变与地图保持自定义视觉。
/// 各区块已拆到 `ui/widgets/`（RouteDetailCoverPhoto / TitleBlock /
/// MetricsRow / MapCard / ProfileStrip / MilestoneTimeline 等）。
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
    final Widget backButton = RouteDetailBackButton(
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
                          child: RouteDetailCoverPhoto(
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
                              RouteDetailTitleBlock(
                                route: route,
                                tokens: tokens,
                                reveal: _titleReveal,
                              ),
                              const SizedBox(height: 20),
                              RouteDetailMetricsRow(
                                route: route,
                                tokens: tokens,
                                maxEle: maxEle,
                              ),
                              const SizedBox(height: 12),
                              const RouteDetailPaceExplainer(),
                              if (existingTrek != null) ...<Widget>[
                                const SizedBox(height: 20),
                                if (isCompleted)
                                  RouteDetailAchievementCard(
                                    trek: existingTrek,
                                    tokens: tokens,
                                  )
                                else
                                  RouteDetailProgressCard(
                                    route: route,
                                    trek: existingTrek,
                                    walkedMeters: walkedMeters,
                                    progressPct: progressPct,
                                    tokens: tokens,
                                  ),
                              ],
                              const SizedBox(height: 28),
                              RouteDetailSectionHeader(
                                title: l10n.exploreTrailPreview,
                                tokens: tokens,
                              ),
                              const SizedBox(height: 10),
                              RouteDetailMapCard(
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
                                RouteDetailProfileStrip(
                                  route: route,
                                  walkedMeters: walkedMeters,
                                  maxEle: maxEle,
                                  tokens: tokens,
                                ),
                              ],
                              const SizedBox(height: 28),
                              RouteDetailSectionHeader(
                                title: l10n.exploreMilestonesCount(
                                  route.milestones.length,
                                ),
                                tokens: tokens,
                              ),
                              const SizedBox(height: 10),
                              RouteDetailMilestoneTimeline(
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
                              RouteDetailDisclaimer(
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
                  child: RouteDetailBottomCta(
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
