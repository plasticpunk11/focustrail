import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/layout.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/widgets/app_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/roam_session_spec.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/roam_route_resolver.dart';
import '../../../domain/services/roam_session_restorer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import 'widgets/home_achievements_row.dart';
import 'widgets/home_brand_bar.dart';
import 'widgets/home_catalog_data.dart';
import 'widgets/home_discover_sections.dart';
import 'widgets/home_journey_entry.dart';
import 'widgets/home_primary_cta.dart';
import 'widgets/home_quote_achieve.dart';
import 'widgets/home_snapshot_entry.dart';
import 'widgets/home_state_views.dart';
import 'widgets/home_today_bar.dart';

/// 旅程 Tab（A 版：编辑精选画册）。
///
/// 自上而下：品牌栏（结伴徒步入口 + 设置）→ 今日专注一行条 →
/// （未结算恢复卡）→（进行中旅程条）→ 首屏唯一主 CTA → 时令策展横滑 →
/// 编辑精选错落拼贴 → 按心境挑选横滑 → 世界路线大卡横滑 → 编辑手记 →
/// 成就三格。加载 / 错误 / 空态在首屏直接给出骨架、重试或去探索入口。
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  /// 编辑句子共 12 条，文案在 ARB（`homeQuote1..12`）；这里只洗牌下标，
  /// 避免把译文拷成 `late final` 常量后切语言不刷新。
  late final List<int> _quoteOrder;
  static const int _quoteCount = 12;
  final ValueNotifier<int> _quoteIndex = ValueNotifier<int>(0);
  Timer? _quoteTimer;

  @override
  void initState() {
    super.initState();
    // 每次冷启动重新洗牌：路线卡编辑文案与底部手记都取自同一批句子。
    _quoteOrder = List<int>.generate(_quoteCount, (int i) => i)
      ..shuffle(math.Random());
    _quoteTimer = Timer.periodic(const Duration(milliseconds: 3600), (Timer _) {
      if (!mounted || MotionTokens.reducedMotionOf(context)) return;
      _quoteIndex.value = (_quoteIndex.value + 1) % _quoteOrder.length;
    });
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    _quoteIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<TrailCatalog> catalogAsync = ref.watch(catalogProvider);
    final AsyncValue<List<Trek>> treksAsync = ref.watch(treksProvider);
    final Object? error = !catalogAsync.hasValue
        ? catalogAsync.error
        : (!treksAsync.hasValue ? treksAsync.error : null);
    final bool loading =
        error == null && (!catalogAsync.hasValue || !treksAsync.hasValue);
    final TrailCatalog? catalog = catalogAsync.valueOrNull;
    final List<Trek> treks = treksAsync.valueOrNull ?? const <Trek>[];
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final int todayMinutes = ref.watch(todayMinutesProvider);
    final _HomeViewData data = _HomeViewData.from(
      catalog: catalog,
      treks: treks,
      appState: appState,
      settings: settings,
    );
    final Route? partyRoute = loading || error != null ? null : data.partyRoute;
    final List<String> quotes = homeEditorialQuotes(l10n);
    final ActiveFocusSnapshot? snapshot = appState?.activeFocusSnapshot;
    // 漫游快照走 RoamRouteResolver + RoamSessionRestorer 重建合成路线；
    // 普通路线仍查 catalog.routeById。
    final RoamRouteRef? roamRef = snapshot == null
        ? null
        : RoamRouteResolver.parse(snapshot.routeId);
    final roamPlace = roamRef == null
        ? null
        : ref.watch(roamPlaceByIdProvider(roamRef.placeId));
    final roamGraph = roamRef == null
        ? null
        : ref.watch(roamGraphProvider(roamRef.placeId));
    final RoamSessionSpec? roamSnapshotSpec =
        snapshot != null && roamPlace != null
        ? const RoamSessionRestorer().restore(
            place: roamPlace,
            graph: roamGraph,
            snapshot: snapshot,
          )
        : null;
    final Route? snapshotRoute = snapshot == null
        ? null
        : roamRef != null
        ? roamSnapshotSpec?.route
        : catalog?.routeById(snapshot.routeId);

    void openDetail(String routeId) => ref
        .read(overlayControllerProvider.notifier)
        .open(RouteDetailOverlay(routeId: routeId));
    void openExplore() => context.go(AppTab.explore.path);

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: AppPage(
          padding: const EdgeInsets.fromLTRB(0, AppSpacing.s2, 0, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              HomeBrandBar(
                tokens: tokens,
                openSettingsLabel: l10n.homeOpenSettings,
                onOpenSettings: () => ref
                    .read(overlayControllerProvider.notifier)
                    .open(const SettingsOverlay()),
                partyLabel: partyRoute == null ? null : l10n.homePartySemantics,
                onOpenParty: partyRoute == null
                    ? null
                    : () => ref
                          .read(overlayControllerProvider.notifier)
                          .open(PartyCreateOverlay(routeId: partyRoute.id)),
              ),
              const SizedBox(height: AppSpacing.s3),
              if (loading)
                HomeLoadingSkeleton(label: l10n.commonLoading)
              else if (error != null)
                HomeErrorState(
                  onRetry: () {
                    ref.invalidate(catalogProvider);
                    ref.invalidate(treksProvider);
                  },
                )
              else if (catalog == null || catalog.routes.isEmpty) ...<Widget>[
                _gutter(
                  HomeTodayBar(
                    tokens: tokens,
                    todayMinutes: todayMinutes,
                    dailyGoal: data.dailyGoal,
                    streakDays: data.streakDays,
                    onOpenSchedule: () => context.go(AppTab.schedule.path),
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                HomeEmptyState(onExplore: openExplore),
                const SizedBox(height: AppSpacing.s6),
                _gutter(
                  ValueListenableBuilder<int>(
                    valueListenable: _quoteIndex,
                    builder: (BuildContext context, int index, Widget? child) =>
                        HomeQuoteBlock(quote: quotes[index], index: index),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),
                HomeAchievementsRow(
                  totalWalkedKm: data.totalWalkedKm,
                  finishedCount: data.finishedCount,
                  routeCount: data.routeCount,
                ),
              ] else ...<Widget>[
                _gutter(
                  HomeTodayBar(
                    tokens: tokens,
                    todayMinutes: todayMinutes,
                    dailyGoal: data.dailyGoal,
                    streakDays: data.streakDays,
                    onOpenSchedule: () => context.go(AppTab.schedule.path),
                  ),
                ),
                if (snapshot != null && snapshotRoute != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s3),
                  HomeSnapshotEntry(
                    snapshot: snapshot,
                    route: snapshotRoute,
                    onDiscard: () {
                      unawaited(ref.read(focusStoreProvider).clearSnapshot());
                    },
                    onResume: () {
                      final OverlayController overlay = ref.read(
                        overlayControllerProvider.notifier,
                      );
                      if (roamSnapshotSpec != null) {
                        overlay.open(
                          RoamSessionOverlay(spec: roamSnapshotSpec),
                        );
                        return;
                      }
                      overlay.open(
                        FocusSessionOverlay(
                          routeId: snapshot.routeId,
                          config: snapshot.config,
                          restoredSnapshot: snapshot,
                        ),
                      );
                    },
                  ),
                ],
                if (data.activeTrek != null &&
                    data.activeRoute != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s3),
                  HomeJourneyEntry(
                    activeTrek: data.activeTrek!,
                    activeRoute: data.activeRoute!,
                    nextMilestone: data.nextMilestone,
                    progressPct: data.progressPct,
                    onOpenActive: () => openDetail(data.activeRoute!.id),
                  ),
                ],
                if (snapshot == null) ...<Widget>[
                  const SizedBox(height: AppSpacing.s3),
                  HomePrimaryCta(
                    hasActiveJourney: data.activeRoute != null,
                    onPressed: () {
                      if (data.activeRoute != null) {
                        ref
                            .read(overlayControllerProvider.notifier)
                            .open(
                              DepartureConfigOverlay(
                                routeId: data.activeRoute!.id,
                              ),
                            );
                        return;
                      }
                      openExplore();
                    },
                  ),
                ],
                HomeDiscoverSections(
                  catalog: catalog,
                  quotes: quotes,
                  quoteOrder: _quoteOrder,
                  onOpenDetail: openDetail,
                  onOpenExplore: openExplore,
                ),
                const SizedBox(height: AppSpacing.s2),
                _gutter(
                  ValueListenableBuilder<int>(
                    valueListenable: _quoteIndex,
                    builder: (BuildContext context, int index, Widget? child) =>
                        HomeQuoteBlock(quote: quotes[index], index: index),
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),
                HomeAchievementsRow(
                  totalWalkedKm: data.totalWalkedKm,
                  finishedCount: data.finishedCount,
                  routeCount: data.routeCount,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _gutter(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
    child: child,
  );
}

class _HomeViewData {
  const _HomeViewData({
    required this.activeTrek,
    required this.activeRoute,
    required this.partyRoute,
    required this.dailyGoal,
    required this.nextMilestone,
    required this.progressPct,
    required this.streakDays,
    required this.totalWalkedKm,
    required this.finishedCount,
    required this.routeCount,
  });

  factory _HomeViewData.from({
    required TrailCatalog? catalog,
    required List<Trek> treks,
    required AppStateData? appState,
    required UserSettings settings,
  }) {
    final Trek? activeTrek = _findActiveTrek(treks);
    final Route? activeRoute = activeTrek == null
        ? null
        : catalog?.routeById(activeTrek.routeId);
    // 旅程页「结伴徒步」入口：先发起再选路线，默认带入进行中路线；
    // 没有进行中路线时回退到默认精选（武功山），保证入口始终可发起。
    final Route? partyRoute =
        activeRoute ??
        catalog?.routeById('wugongshan-classic') ??
        (catalog == null || catalog.routes.isEmpty
            ? null
            : catalog.routes.first);
    final int dailyGoal = settings.dailyGoalMinutes <= 0
        ? 60
        : settings.dailyGoalMinutes;
    final Milestone? nextMilestone = activeRoute == null || activeTrek == null
        ? null
        : _findNextMilestone(activeRoute, activeTrek.walkedMeters);
    final double progressPct = activeRoute == null || activeTrek == null
        ? 0
        : (activeTrek.walkedMeters / activeRoute.totalMeters * 100)
              .clamp(0.0, 100.0)
              .toDouble();
    return _HomeViewData(
      activeTrek: activeTrek,
      activeRoute: activeRoute,
      partyRoute: partyRoute,
      dailyGoal: dailyGoal,
      nextMilestone: nextMilestone,
      progressPct: progressPct,
      streakDays: appState?.streakDays ?? 0,
      totalWalkedKm:
          treks.fold<double>(0, (double s, Trek t) => s + t.walkedMeters) /
          1000,
      finishedCount: treks
          .where(
            (Trek t) =>
                t.status == TrekStatus.finished &&
                !RoamRouteResolver.isRoamRouteId(t.routeId),
          )
          .length,
      routeCount: catalog?.routes.length ?? 0,
    );
  }

  final Trek? activeTrek;
  final Route? activeRoute;
  final Route? partyRoute;
  final int dailyGoal;
  final Milestone? nextMilestone;
  final double progressPct;
  final int streakDays;
  final double totalWalkedKm;
  final int finishedCount;
  final int routeCount;

  static Trek? _findActiveTrek(List<Trek> treks) {
    for (final Trek trek in treks) {
      if (trek.status == TrekStatus.active) return trek;
    }
    return null;
  }

  static Milestone? _findNextMilestone(Route route, double walkedMeters) {
    final double walkedKm = walkedMeters / 1000;
    for (final Milestone milestone in route.milestones) {
      if (milestone.km > walkedKm + 0.01) return milestone;
    }
    return null;
  }
}
