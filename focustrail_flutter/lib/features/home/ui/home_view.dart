import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/clock.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/plan_item.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'widgets/home_catalog_data.dart';
import 'widgets/home_quote_achieve.dart';
import 'widgets/home_route_cards.dart';
import 'widgets/home_section_rail.dart';
import 'widgets/home_snapshot_card.dart';
import 'widgets/home_strips.dart';
import 'widgets/home_today_card.dart';

/// 旅程 Tab（A 版：编辑精选画册）。
///
/// 自上而下：品牌栏 → 轻量进度条 →（未结算恢复卡）→ 当前旅程条 →
/// 时令策展横滑 → 编辑精选错落拼贴 → 按心境挑选横滑 → 世界路线大卡横滑 →
/// 编辑手记（多句轮换）→ 成就三格。
///
/// 各区块已拆到 `ui/widgets/`（HomeTodayCard / CurrentStrip / PartyBanner /
/// RouteCards / QuoteBlock / SnapshotCard 等）；配色/字体全部走
/// [DesignTokens] 与 [AppTextStyles]，与全站主题一致；
/// 路线点击统一打开 [RouteDetailOverlay]。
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
  int _quoteIndex = 0;
  Timer? _quoteTimer;

  @override
  void initState() {
    super.initState();
    // 每次冷启动重新洗牌：路线卡编辑文案与底部手记都取自同一批句子。
    _quoteOrder = List<int>.generate(_quoteCount, (int i) => i)
      ..shuffle(math.Random());
    _quoteTimer = Timer.periodic(const Duration(milliseconds: 3600), (Timer _) {
      if (!mounted) return;
      setState(() => _quoteIndex = (_quoteIndex + 1) % _quoteOrder.length);
    });
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    super.dispose();
  }

  String _quoteFor(int seed, List<String> quotes) =>
      quotes[_quoteOrder[seed % _quoteOrder.length]];

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> quotes = homeEditorialQuotes(l10n);
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);
    final TrailCatalog? catalog = catalogState.valueOrNull;
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final int todayMinutes = ref.watch(todayMinutesProvider);
    final List<PlanItem> homePlanBlocks =
        ref.watch(planItemsProvider).valueOrNull ?? const <PlanItem>[];
    final DateTime homeNow = ref.watch(clockProvider)();

    final Trek? activeTrek = _activeTrek(treks);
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

    final int streakDays = appState?.streakDays ?? 0;
    final double totalWalkedKm =
        treks.fold<double>(0, (double s, Trek t) => s + t.walkedMeters) / 1000;
    final int finishedCount = treks
        .where((Trek t) => t.status == TrekStatus.finished)
        .length;
    final int routeCount = catalog?.routes.length ?? 0;

    Route? routeOf(String id) => catalog?.routeById(id);

    final List<HomePick> editorial = <HomePick>[
      for (int i = 0; i < homeEditorialPickIds.length; i++)
        if (routeOf(homeEditorialPickIds[i]) != null)
          HomePick(routeOf(homeEditorialPickIds[i])!, _quoteFor(i, quotes)),
    ];
    final List<HomePick> shelf = <HomePick>[
      for (int i = 0; i < homeWorldShelfIds.length; i++)
        if (routeOf(homeWorldShelfIds[i]) != null)
          HomePick(routeOf(homeWorldShelfIds[i])!, _quoteFor(i + 3, quotes)),
    ];

    void openDetail(String routeId) => ref
        .read(overlayControllerProvider.notifier)
        .open(RouteDetailOverlay(routeId: routeId));

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: AppPage(
          padding: const EdgeInsets.fromLTRB(0, 16, 0, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _gutter(
                Row(
                  children: <Widget>[
                    // 大字号下品牌字随可用宽度等比缩小，避免 Row 横向溢出。
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'FocusTrail.',
                          maxLines: 1,
                          style: AppTextStyles.editorial(
                            size: 20,
                            weight: FontWeight.w600,
                            letterSpacing: -0.3,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                    AppIconButton(
                      key: const Key('home-settings-entry'),
                      icon: LucideIcons.settings,
                      label: l10n.homeOpenSettings,
                      size: 18,
                      variant: AppIconButtonVariant.outline,
                      onPressed: () => ref
                          .read(overlayControllerProvider.notifier)
                          .open(const SettingsOverlay()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _gutter(
                HomeTodayCard(
                  tokens: tokens,
                  todayMinutes: todayMinutes,
                  dailyGoal: dailyGoal,
                  streakDays: streakDays,
                  blocks: homePlanBlocks,
                  now: homeNow,
                  onOpenSchedule: () => context.go(AppTab.schedule.path),
                ),
              ),
              if (snapshot != null && snapshotRoute != null) ...<Widget>[
                const SizedBox(height: 12),
                _gutter(
                  HomeSnapshotCard(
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
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _gutter(
                activeTrek != null && activeRoute != null
                    ? HomeCurrentStrip(
                        trek: activeTrek,
                        route: activeRoute,
                        nextMilestone: nextMilestone,
                        progressPct: progressPct,
                        onTap: () => openDetail(activeRoute.id),
                      )
                    : HomeStartStrip(
                        onTap: () => context.go(AppTab.explore.path),
                      ),
              ),
              if (partyRoute != null) ...<Widget>[
                const SizedBox(height: 12),
                _gutter(
                  HomePartyBanner(
                    onTap: () => ref
                        .read(overlayControllerProvider.notifier)
                        .open(PartyCreateOverlay(routeId: partyRoute.id)),
                  ),
                ),
              ],

              HomeSectionHead(
                eyebrow: 'SEASONAL',
                title: l10n.homeSeasonal,
                more: l10n.homeSwipeMore,
              ),
              HomeRail(
                children: <Widget>[
                  for (final HomeSeasonPick pick in homeSeasonalPicks(l10n))
                    if (routeOf(pick.routeId) != null)
                      HomeSeasonCard(
                        pick: pick,
                        route: routeOf(pick.routeId)!,
                        onTap: () => openDetail(pick.routeId),
                      ),
                ],
              ),

              HomeSectionHead(
                eyebrow: 'EDITOR’S PICKS',
                title: l10n.homeEditorsPicks,
                more: l10n.homeAllMore,
              ),
              if (editorial.isNotEmpty)
                _gutter(HomeEditorialCollage(picks: editorial)),
              if (editorial.isEmpty) const SizedBox(height: 8),

              HomeSectionHead(
                eyebrow: 'COLLECTIONS',
                title: l10n.homeByMood,
                more: l10n.homeSwipeMore,
              ),
              HomeRail(
                children: <Widget>[
                  for (final HomeMood mood in homeMoods(l10n))
                    if (routeOf(mood.routeId) != null)
                      HomeMoodCard(
                        title: mood.title,
                        route: routeOf(mood.routeId)!,
                        onTap: () => openDetail(mood.routeId),
                      ),
                ],
              ),

              HomeSectionHead(
                eyebrow: 'WORLD ROUTES',
                title: l10n.homeWorldRoutes,
                more: l10n.homeSwipeMore,
              ),
              HomeRail(
                children: <Widget>[
                  for (final HomePick pick in shelf)
                    HomeWorldCard(
                      pick: pick,
                      onTap: () => openDetail(pick.route.id),
                    ),
                ],
              ),

              const SizedBox(height: 8),
              _gutter(
                HomeQuoteBlock(quote: quotes[_quoteIndex], index: _quoteIndex),
              ),

              const SizedBox(height: 22),
              _gutter(
                Row(
                  children: <Widget>[
                    HomeAchieveCell(
                      value: totalWalkedKm.toStringAsFixed(1),
                      unit: 'km',
                      label: l10n.homeTotalMileage,
                    ),
                    const SizedBox(width: 10),
                    HomeAchieveCell(
                      value: '$finishedCount',
                      unit: l10n.homeJourneyCountUnit,
                      label: l10n.homeFinishedJourneys,
                    ),
                    const SizedBox(width: 10),
                    HomeAchieveCell(
                      value: '$routeCount',
                      unit: l10n.homeRouteCountUnit,
                      label: l10n.homeExplorableRoutes,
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

  Widget _gutter(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: child,
  );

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
