import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../data/providers.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/focus_store.dart';
import '../../../domain/services/track_geometry.dart';
import '../../../domain/services/trek_progress_engine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/trail_map.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/overlay/overlay_presentation.dart';
import 'widgets/route_detail_back_button.dart';
import 'widgets/route_detail_bottom_layer.dart';
import 'widgets/route_detail_collapsed_bar.dart';
import 'widgets/route_detail_data.dart';
import 'widgets/route_detail_scroll_content.dart';
import 'widgets/route_detail_scroll_view.dart';
import 'widgets/route_detail_unavailable.dart';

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
    // 编辑式入场压进容器推入的 320ms 窗口（页面转场规范 §5.2）：
    // 照片 1.05→1 走 0–320ms，标题揭示 80–240ms；不再有独立 1100ms 入场。
    _entrance = AnimationController(
      vsync: this,
      duration: MotionTokens.pagePush,
    );
    _photoScale = Tween<double>(begin: 1.05, end: 1).animate(
      CurvedAnimation(parent: _entrance, curve: MotionTokens.easeOutStrong),
    );
    _titleReveal = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(
        80 / 320,
        240 / 320,
        curve: MotionTokens.easeOutStrong,
      ),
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
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final Set<String> unlockedIds =
        ref.watch(unlockedRouteIdsProvider).valueOrNull ?? const <String>{};
    // 读呈现态：退场第一帧起业务栈顶已变，但视觉上仍在场，资源门禁不能
    // 随业务值提前翻转。
    final bool isTop = OverlayFrameScope.isTopOf(context);
    final double topInset = MediaQuery.paddingOf(context).top;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double heroHeight = _heroHeightFor(context);
    final Widget backButton = RouteDetailBackButton(
      key: const Key('route-detail-back'),
      tokens: tokens,
      collapsed: _collapsed,
      onTap: _close,
    );
    final Route? route = catalog?.routeById(widget.routeId);
    if (catalog == null || route == null) {
      return RouteDetailUnavailable(
        tokens: tokens,
        topInset: topInset,
        routeId: widget.routeId,
        catalogLoading: catalog == null,
        backButton: backButton,
      );
    }

    final RouteDetailData data = RouteDetailData.from(
      route: route,
      treks: treks,
      appState: appState,
      unlockedIds: unlockedIds,
      topInset: topInset,
      heroHeight: heroHeight,
    );

    return ColoredBox(
      color: tokens.surfaceCanvas,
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
                  child: RouteDetailScrollView(
                    controller: _scrollController,
                    expandedHeight: data.expandedHeight,
                    topInset: topInset,
                    route: route,
                    photoScale: _photoScale,
                    content: RouteDetailScrollContent(
                      route: route,
                      catalog: catalog,
                      settings: settings,
                      tokens: tokens,
                      titleReveal: _titleReveal,
                      data: data,
                      isTop: isTop,
                      focusTarget: _focusTarget,
                      mapCardKey: _mapCardKey,
                      bottomInset: bottomInset,
                      onUnlock: _openStore,
                      onMilestoneTap: (Milestone milestone) =>
                          _focusMilestone(route, milestone),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: RouteDetailCollapsedBar(
                    tokens: tokens,
                    topInset: topInset,
                    barHeight: _barHeight,
                    collapsed: _collapsed,
                    routeName: route.name,
                  ),
                ),
                Positioned(top: topInset + 8, left: 12, child: backButton),
                RouteDetailBottomLayer(
                  tokens: tokens,
                  route: route,
                  data: data,
                  limitNotice: _limitNotice,
                  starting: _starting,
                  onStart: () => _handleStart(
                    route: route,
                    unlocked: data.unlocked,
                    isCompleted: data.isCompleted,
                    isPro: appState?.isPro ?? false,
                  ),
                  onUpgrade: _openStore,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openStore() {
    ref.read(overlayControllerProvider.notifier).open(const StoreOverlay());
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<RouteDetailOverlay>();
  }

  Future<void> _focusMilestone(Route route, Milestone milestone) async {
    final TrackPosition position = getPositionAtMeters(
      buildCumulativeTrack(route.coordinates, route.distanceKm),
      milestone.km * 1000,
    );
    // P0：先把地图滚入视口再定位，否则用户看不到定位结果
    // （地图在里程碑上方，常已滚出屏幕）。
    final BuildContext? mapContext = _mapCardKey.currentContext;
    if (mapContext != null) {
      await Scrollable.ensureVisible(
        mapContext,
        duration: MotionTokens.adaptive(context, MotionTokens.viewIn),
        curve: MotionTokens.easeOutStrong,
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
