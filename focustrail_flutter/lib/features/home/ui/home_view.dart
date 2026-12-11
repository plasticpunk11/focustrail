import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/clock.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/inverted_image.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/focus_session.dart';
import '../../../domain/models/milestone.dart';
import '../../../domain/models/plan_item.dart';
import '../../../domain/models/curated_routes.dart';
import '../../../domain/models/plan_occurrence.dart';
import '../../../domain/models/plan_occurrence_override.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../controller/home_actions.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/plan_occurrence_expander.dart';
import '../../../l10n/generated/app_localizations.dart';

/// 旅程 Tab（A 版：编辑精选画册）。
///
/// 自上而下：品牌栏 → 轻量进度条 →（未结算恢复卡）→ 当前旅程条 →
/// 时令策展横滑 → 编辑精选错落拼贴 → 按心境挑选横滑 → 世界路线大卡横滑 →
/// 编辑手记（多句轮换）→ 成就三格。
///
/// 仅本文件改动，配色/字体全部走 [DesignTokens] 与 [AppTextStyles]，
/// 与全站主题一致；路线点击统一打开 [RouteDetailOverlay]。
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  String _quoteFor(AppLocalizations l10n, int seed) =>
      _editorialQuotePool[seed % _editorialQuotePool.length](l10n);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);
    final TrailCatalog? catalog = catalogState.valueOrNull;
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final int todayMinutes = ref.watch(todayMinutesProvider);
    final DateTime homeNow = ref.watch(clockProvider)();
    final List<PlanOccurrence> homeOccurrences = _expandToday(homeNow);

    final Trek? activeTrek = _activeTrek(treks);
    final Route? activeRoute = activeTrek == null
        ? null
        : catalog?.routeById(activeTrek.routeId);
    // 旅程页「结伴徒步」入口：先发起再选路线，默认带入进行中路线；
    // 没有进行中路线时回退到默认精选（武功山），保证入口始终可发起。
    final Route? partyRoute =
        activeRoute ??
        catalog?.routeById(CuratedRouteIds.partyFallback) ??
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

    final List<_Pick> editorial = <_Pick>[
      for (int i = 0; i < CuratedRouteIds.editorialPicks.length; i++)
        if (routeOf(CuratedRouteIds.editorialPicks[i]) != null)
          _Pick(
            routeOf(CuratedRouteIds.editorialPicks[i])!,
            _quoteFor(l10n, i),
          ),
    ];
    final List<_Pick> shelf = <_Pick>[
      for (int i = 0; i < CuratedRouteIds.worldShelf.length; i++)
        if (routeOf(CuratedRouteIds.worldShelf[i]) != null)
          _Pick(
            routeOf(CuratedRouteIds.worldShelf[i])!,
            _quoteFor(l10n, i + 3),
          ),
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
                    // 品牌字在大文本缩放下 FittedBox 收缩，避免行溢出。
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'FocusTrail.',
                          style: AppTextStyles.editorial(
                            size: 20,
                            weight: FontWeight.w600,
                            letterSpacing: -0.3,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
                _TodayCard(
                  tokens: tokens,
                  todayMinutes: todayMinutes,
                  dailyGoal: dailyGoal,
                  streakDays: streakDays,
                  occurrences: homeOccurrences,
                  now: homeNow,
                  onOpenSchedule: () => context.go(AppTab.schedule.path),
                ),
              ),
              if (snapshot != null && snapshotRoute != null) ...<Widget>[
                const SizedBox(height: 12),
                _gutter(
                  _SnapshotCard(
                    snapshot: snapshot,
                    route: snapshotRoute,
                    onDiscard: () {
                      unawaited(
                        ref.read(homeActionsProvider).discardSnapshot(),
                      );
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
              // 快照的 routeId 已不在目录里（路线下线）：恢复卡会静默消失，
              // 孤儿快照从此没有任何清理入口（A3-home-02）。
              if (snapshot != null &&
                  catalog != null &&
                  snapshotRoute == null) ...<Widget>[
                const SizedBox(height: 12),
                _gutter(
                  _OrphanSnapshotCard(
                    routeId: snapshot.routeId,
                    onDiscard: () {
                      unawaited(
                        ref.read(homeActionsProvider).discardSnapshot(),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _gutter(
                activeTrek != null && activeRoute != null
                    ? _CurrentStrip(
                        trek: activeTrek,
                        route: activeRoute,
                        nextMilestone: nextMilestone,
                        progressPct: progressPct,
                        onTap: () => openDetail(activeRoute.id),
                      )
                    : _StartStrip(onTap: () => context.go(AppTab.explore.path)),
              ),
              if (partyRoute != null) ...<Widget>[
                const SizedBox(height: 12),
                _gutter(
                  _PartyBanner(
                    onTap: () => ref
                        .read(overlayControllerProvider.notifier)
                        .open(PartyCreateOverlay(routeId: partyRoute.id)),
                  ),
                ),
              ],

              _SectionHead(
                eyebrow: 'SEASONAL',
                title: l10n.homeSeasonal,
                more: l10n.homeSwipeMore,
              ),
              _Rail(
                children: <Widget>[
                  for (final _SeasonPick pick in _seasonalPicks(l10n))
                    if (routeOf(pick.routeId) != null)
                      _SeasonCard(
                        pick: pick,
                        route: routeOf(pick.routeId)!,
                        onTap: () => openDetail(pick.routeId),
                      ),
                ],
              ),

              _SectionHead(
                eyebrow: 'EDITOR’S PICKS',
                title: l10n.homeEditorsPicks,
                more: l10n.homeAllMore,
              ),
              if (editorial.isNotEmpty)
                _gutter(_EditorialCollage(picks: editorial)),
              if (editorial.isEmpty) const SizedBox(height: 8),

              _SectionHead(
                eyebrow: 'COLLECTIONS',
                title: l10n.homeByMood,
                more: l10n.homeSwipeMore,
              ),
              _Rail(
                children: <Widget>[
                  for (final _Mood mood in _moods(l10n))
                    if (routeOf(mood.routeId) != null)
                      _MoodCard(
                        title: mood.title,
                        route: routeOf(mood.routeId)!,
                        onTap: () => openDetail(mood.routeId),
                      ),
                ],
              ),

              _SectionHead(
                eyebrow: 'WORLD ROUTES',
                title: l10n.homeWorldRoutes,
                more: l10n.homeSwipeMore,
              ),
              _Rail(
                children: <Widget>[
                  for (final _Pick pick in shelf)
                    _WorldCard(
                      pick: pick,
                      onTap: () => openDetail(pick.route.id),
                    ),
                ],
              ),

              const SizedBox(height: 8),
              _gutter(const _QuoteBlock()),

              const SizedBox(height: 22),
              _gutter(
                Row(
                  children: <Widget>[
                    _AchieveCell(
                      value: totalWalkedKm.toStringAsFixed(1),
                      unit: 'km',
                      label: l10n.homeTotalMileage,
                    ),
                    const SizedBox(width: 10),
                    _AchieveCell(
                      value: '$finishedCount',
                      unit: l10n.homeJourneyCountUnit,
                      label: l10n.homeFinishedJourneys,
                    ),
                    const SizedBox(width: 10),
                    _AchieveCell(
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

  /// 今日（[now] 所在日）的日程实例，含单次覆盖与完成态。
  List<PlanOccurrence> _expandToday(DateTime now) {
    final List<PlanItem> items =
        ref.watch(planItemsProvider).valueOrNull ?? const <PlanItem>[];
    final List<PlanOccurrenceOverride> overrides =
        ref.watch(planOccurrenceOverridesProvider).valueOrNull ??
        const <PlanOccurrenceOverride>[];
    final List<FocusSession> sessions =
        ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
    return const PlanOccurrenceExpander().expand(
      items: items,
      overrides: overrides,
      start: now,
      end: now.add(const Duration(days: 1)),
      sessions: sessions,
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

// ---------------------------------------------------------------------------
// 编辑策划数据（仅旅程页使用）
// ---------------------------------------------------------------------------

class _SeasonPick {
  const _SeasonPick({
    required this.kicker,
    required this.title,
    required this.desc,
    required this.routeId,
  });
  final String kicker;
  final String title;
  final String desc;
  final String routeId;
}

class _Mood {
  const _Mood(this.title, this.routeId);
  final String title;
  final String routeId;
}

class _Pick {
  const _Pick(this.route, this.quote);
  final Route route;
  final String quote;
}

List<_SeasonPick> _seasonalPicks(AppLocalizations l10n) => <_SeasonPick>[
  _SeasonPick(
    kicker: l10n.homeSeason1Kicker,
    title: l10n.homeSeason1Title,
    desc: l10n.homeSeason1Desc,
    routeId: CuratedRouteIds.seasonal[0],
  ),
  _SeasonPick(
    kicker: l10n.homeSeason2Kicker,
    title: l10n.homeSeason2Title,
    desc: l10n.homeSeason2Desc,
    routeId: CuratedRouteIds.seasonal[1],
  ),
  _SeasonPick(
    kicker: l10n.homeSeason3Kicker,
    title: l10n.homeSeason3Title,
    desc: l10n.homeSeason3Desc,
    routeId: CuratedRouteIds.seasonal[2],
  ),
  _SeasonPick(
    kicker: l10n.homeSeason4Kicker,
    title: l10n.homeSeason4Title,
    desc: l10n.homeSeason4Desc,
    routeId: CuratedRouteIds.seasonal[3],
  ),
];

List<_Mood> _moods(AppLocalizations l10n) => <_Mood>[
  _Mood(l10n.homeMoodCloudSea, CuratedRouteIds.moods[0]),
  _Mood(l10n.homeMoodPilgrimage, CuratedRouteIds.moods[1]),
  _Mood(l10n.homeMoodSnowline, CuratedRouteIds.moods[2]),
  _Mood(l10n.homeMoodDayHike, CuratedRouteIds.moods[3]),
];

/// 路线卡编辑文案与底部手记共用的句子池（书籍 / 名言 / 诗句）。
/// 每次冷启动随机轮换，为各卡分配不同句子。
final List<String Function(AppLocalizations)> _editorialQuotePool =
    <String Function(AppLocalizations)>[
      (AppLocalizations l10n) => l10n.homeQuote1,
      (AppLocalizations l10n) => l10n.homeQuote2,
      (AppLocalizations l10n) => l10n.homeQuote3,
      (AppLocalizations l10n) => l10n.homeQuote4,
      (AppLocalizations l10n) => l10n.homeQuote5,
      (AppLocalizations l10n) => l10n.homeQuote6,
      (AppLocalizations l10n) => l10n.homeQuote7,
      (AppLocalizations l10n) => l10n.homeQuote8,
      (AppLocalizations l10n) => l10n.homeQuote9,
      (AppLocalizations l10n) => l10n.homeQuote10,
      (AppLocalizations l10n) => l10n.homeQuote11,
      (AppLocalizations l10n) => l10n.homeQuote12,
    ];

// ---------------------------------------------------------------------------
// 组件
// ---------------------------------------------------------------------------

BoxDecoration _cardDecoration(DesignTokens tokens, {double radius = 22}) {
  return BoxDecoration(
    color: tokens.bgSurface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: tokens.hairline),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, tokens.isDark ? 0.32 : 0.06),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ],
  );
}

Widget _diffBadge(DesignTokens tokens, AppLocalizations l10n, int difficulty) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0x66000000),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      l10n.homeDifficultyShort(difficulty),
      style: AppTextStyles.sans(
        size: 10,
        weight: FontWeight.w600,
        color: const Color(0xFFFFFFFF),
      ),
    ),
  );
}

Widget _tagChip(DesignTokens tokens, String text, {bool onImage = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: onImage ? const Color(0x33FFFFFF) : tokens.bgElevated,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: AppTextStyles.sans(
        size: 10.5,
        weight: FontWeight.w600,
        color: onImage ? const Color(0xFFFFFFFF) : tokens.inkSecondary,
      ),
    ),
  );
}

Widget _miniBar(DesignTokens tokens, double value) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(999),
    child: SizedBox(
      height: 4,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: ColoredBox(color: tokens.bgElevated)),
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0).toDouble(),
              heightFactor: 1,
              child: ColoredBox(color: tokens.inkPrimary),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.tokens,
    required this.todayMinutes,
    required this.dailyGoal,
    required this.streakDays,
    required this.occurrences,
    required this.now,
    required this.onOpenSchedule,
  });

  final DesignTokens tokens;
  final int todayMinutes;
  final int dailyGoal;
  final int streakDays;
  final List<PlanOccurrence> occurrences;
  final DateTime now;
  final VoidCallback onOpenSchedule;

  String _hint(AppLocalizations l10n) {
    final int left = dailyGoal - todayMinutes > 0
        ? dailyGoal - todayMinutes
        : 0;
    if (left <= 0) return l10n.homeGoalDone;
    final int h = now.hour;
    if (h >= 23) return l10n.homeGoalLeftLate(left);
    if (h < 11) return l10n.homeGoalLeftMorning(left);
    if (h < 18) return l10n.homeGoalLeftAfternoon(left);
    return l10n.homeGoalLeftEvening(left);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PlanOccurrence> todays = occurrences;
    final int doneCount = todays
        .where((PlanOccurrence o) => o.isCompleted)
        .length;
    final double ratio = dailyGoal <= 0
        ? 0
        : (todayMinutes / dailyGoal).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onOpenSchedule,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: _cardDecoration(tokens, radius: 18),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  l10n.homeTodayFocus,
                  style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
                ),
                const Spacer(),
                Text(
                  l10n.homeStreakDays(streakDays),
                  style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '$todayMinutes',
                  style: AppTextStyles.mono(
                    size: 26,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 3),
                  child: Text(
                    l10n.homeGoalMinutes(dailyGoal),
                    style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 5,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: ColoredBox(color: tokens.bgElevated),
                    ),
                    FractionallySizedBox(
                      widthFactor: ratio,
                      heightFactor: 1,
                      child: ColoredBox(color: tokens.inkPrimary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _hint(l10n),
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
            const SizedBox(height: 10),
            Container(height: 1, color: tokens.hairline),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.homeScheduleSummary(todays.length, doneCount),
                    style: AppTextStyles.sans(
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ),
                Text(
                  l10n.homeViewSchedule,
                  style: AppTextStyles.sans(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentStrip extends StatelessWidget {
  const _CurrentStrip({
    required this.trek,
    required this.route,
    required this.nextMilestone,
    required this.progressPct,
    required this.onTap,
  });

  final Trek trek;
  final Route route;
  final Milestone? nextMilestone;
  final double progressPct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: _cardDecoration(tokens, radius: 16),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: SizedBox(
                width: 46,
                height: 46,
                child: InvertedImage(
                  assetPath: route.coverImage,
                  cacheWidth: 160,
                  invertInDark: false,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.homeCurrentTrek(route.region),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    route.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _miniBar(tokens, progressPct / 100),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${progressPct.toStringAsFixed(1)}%',
              style: AppTextStyles.mono(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartStrip extends StatelessWidget {
  const _StartStrip({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: _cardDecoration(tokens, radius: 16),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tokens.hairline),
              ),
              child: Icon(
                LucideIcons.compass,
                size: 20,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.homeStartJourney,
                    style: AppTextStyles.editorial(
                      size: 15,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeStartJourneySubtitle,
                    style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.arrowUpRight, size: 18, color: tokens.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// 旅程页「结伴徒步」入口卡（视觉对齐 design-demo `.party-banner`）。
///
/// 先发起再选路线：默认带入进行中路线（无则回退默认精选武功山），
/// 点击进入创建房间抽屉，在抽屉里确认路线、目标与人数。
class _PartyBanner extends StatelessWidget {
  const _PartyBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: l10n.homePartySemantics,
      child: GestureDetector(
        key: const Key('home-party-banner'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: _cardDecoration(tokens, radius: 20),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x2E000000),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  LucideIcons.usersRound,
                  size: 23,
                  color: tokens.ctaInk,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'PARTY TREK',
                      style: AppTextStyles.mono(
                        size: 9.5,
                        letterSpacing: 1.6,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.homePartyTitle,
                      style: AppTextStyles.sans(
                        size: 14.5,
                        weight: FontWeight.w700,
                        letterSpacing: -0.1,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.homePartySubtitle,
                      style: AppTextStyles.sans(
                        size: 11.5,
                        height: 1.35,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.homePartyCreate,
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 14,
                    color: tokens.inkSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.eyebrow, required this.title, this.more});

  final String eyebrow;
  final String title;
  final String? more;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  eyebrow,
                  style: AppTextStyles.sans(
                    size: 10,
                    weight: FontWeight.w600,
                    letterSpacing: 1.6,
                    color: tokens.inkMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: AppTextStyles.editorial(
                    size: 19,
                    weight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: tokens.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (more != null)
            Text(
              more!,
              style: AppTextStyles.mono(size: 10, color: tokens.inkMuted),
            ),
        ],
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox(height: 8);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 12),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({
    required this.pick,
    required this.route,
    required this.onTap,
  });

  final _SeasonPick pick;
  final Route route;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 300,
          height: 200,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              InvertedImage(
                assetPath: route.coverImage,
                cacheWidth: 720,
                invertInDark: false,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0x00000000),
                      Color(0x22000000),
                      Color(0xCC000000),
                    ],
                    stops: <double>[0.35, 0.62, 1],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 15,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      pick.kicker,
                      style: AppTextStyles.mono(
                        size: 10,
                        letterSpacing: 1.2,
                        color: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      pick.title,
                      style: AppTextStyles.editorial(
                        size: 19,
                        weight: FontWeight.w600,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      pick.desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 11,
                        color: const Color(0xFFFFFFFF).withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: <Widget>[
                        for (final String theme in route.themes.take(2))
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: _tagChip(tokens, theme, onImage: true),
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
}

class _EditorialCollage extends StatelessWidget {
  const _EditorialCollage({required this.picks});
  final List<_Pick> picks;

  @override
  Widget build(BuildContext context) {
    if (picks.length < 3) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: 236,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: _BigPick(pick: picks[0])),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              children: <Widget>[
                Expanded(child: _SmallPick(pick: picks[1])),
                const SizedBox(height: 11),
                Expanded(child: _SmallPick(pick: picks[2])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BigPick extends StatelessWidget {
  const _BigPick({required this.pick});
  final _Pick pick;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final Route route = pick.route;
    return GestureDetector(
      onTap: () => _open(context),
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            InvertedImage(
              assetPath: route.coverImage,
              cacheWidth: 560,
              invertInDark: false,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x00000000),
                    Color(0x1A000000),
                    Color(0xCC000000),
                  ],
                  stops: <double>[0.4, 0.62, 1],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: _diffBadge(
                tokens,
                AppLocalizations.of(context),
                route.difficulty,
              ),
            ),
            Positioned(
              left: 13,
              right: 13,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    route.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 16,
                      weight: FontWeight.w600,
                      height: 1.2,
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pick.quote,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 11,
                      italic: true,
                      height: 1.35,
                      color: const Color(0xFFFFFFFF).withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    // 由外层通过 OverlayController 打开；这里用 ProviderScope 读取。
    _openDetail(context, pick.route.id);
  }
}

class _SmallPick extends StatelessWidget {
  const _SmallPick({required this.pick});
  final _Pick pick;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final Route route = pick.route;
    return GestureDetector(
      onTap: () => _openDetail(context, route.id),
      behavior: HitTestBehavior.opaque,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            InvertedImage(
              assetPath: route.coverImage,
              cacheWidth: 480,
              invertInDark: false,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0x00000000), Color(0xCC000000)],
                  stops: <double>[0.35, 1],
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: _diffBadge(
                tokens,
                AppLocalizations.of(context),
                route.difficulty,
              ),
            ),
            Positioned(
              left: 11,
              right: 11,
              bottom: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9,
                      color: const Color(0xFFFFFFFF).withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    route.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 13.5,
                      weight: FontWeight.w600,
                      height: 1.2,
                      color: const Color(0xFFFFFFFF),
                    ),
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

class _MoodCard extends StatelessWidget {
  const _MoodCard({
    required this.title,
    required this.route,
    required this.onTap,
  });

  final String title;
  final Route route;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 152,
        decoration: _cardDecoration(tokens, radius: 16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              height: 92,
              child: InvertedImage(
                assetPath: route.coverImage,
                cacheWidth: 380,
                invertInDark: false,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 14,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeRouteMeta(
                      route.distanceKm.toStringAsFixed(1),
                      route.difficulty,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(size: 10, color: tokens.inkMuted),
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

class _WorldCard extends StatelessWidget {
  const _WorldCard({required this.pick, required this.onTap});
  final _Pick pick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final Route route = pick.route;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 214,
        decoration: _cardDecoration(tokens, radius: 20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 132,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  InvertedImage(
                    assetPath: route.coverImage,
                    cacheWidth: 520,
                    invertInDark: false,
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _diffBadge(
                      tokens,
                      AppLocalizations.of(context),
                      route.difficulty,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    route.region,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: tokens.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    route.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 15,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    pick.quote,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 11,
                      italic: true,
                      height: 1.4,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: <Widget>[
                      for (final String theme in route.themes.take(2))
                        _tagChip(tokens, theme),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${route.bestSeason} · ${route.distanceKm.toStringAsFixed(1)} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: tokens.inkMuted,
                    ),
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

/// 编辑手记轮换。
///
/// 自持 Timer 与索引：HomeView 在 `IndexedStack` 里常驻不销毁，若由页面
/// 每 3.6s `setState` 驱动，会整页重建并顺带重算今日日程展开（A3-home-01）。
class _QuoteBlock extends StatefulWidget {
  const _QuoteBlock();

  @override
  State<_QuoteBlock> createState() => _QuoteBlockState();
}

class _QuoteBlockState extends State<_QuoteBlock> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 3600), (Timer _) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _editorialQuotePool.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final String quote = _editorialQuotePool[_index](l10n);
    return Container(
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: tokens.inkPrimary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            transitionBuilder: (Widget child, Animation<double> anim) =>
                FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.08),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
            child: Text(
              '「$quote」',
              key: ValueKey<int>(_index),
              style: AppTextStyles.editorial(
                size: 22,
                weight: FontWeight.w600,
                height: 1.3,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.homeEditorsNote,
            style: AppTextStyles.mono(
              size: 10,
              letterSpacing: 1.6,
              color: tokens.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _AchieveCell extends StatelessWidget {
  const _AchieveCell({
    required this.value,
    required this.unit,
    required this.label,
  });

  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Expanded(
      child: Container(
        decoration: _cardDecoration(tokens, radius: 15),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
        child: Column(
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    value,
                    style: AppTextStyles.mono(
                      size: 18,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 1),
                    child: Text(
                      unit,
                      style: AppTextStyles.sans(
                        size: 10,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTextStyles.sans(size: 9.5, color: tokens.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// 统一的路线详情打开入口（供各静态卡片调用）。
void _openDetail(BuildContext context, String routeId) {
  final ProviderContainer container = ProviderScope.containerOf(context);
  container
      .read(overlayControllerProvider.notifier)
      .open(RouteDetailOverlay(routeId: routeId));
}

// ---------------------------------------------------------------------------
// 未结算专注恢复卡（保留原逻辑）
// ---------------------------------------------------------------------------

class _OrphanSnapshotCard extends StatelessWidget {
  const _OrphanSnapshotCard({required this.routeId, required this.onDiscard});

  final String routeId;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Container(
      decoration: _cardDecoration(tokens, radius: 16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homeOrphanSnapshotTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.homeOrphanSnapshotBody(routeId),
                  style: AppTextStyles.sans(
                    size: 11,
                    height: 1.5,
                    color: tokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AppButton(
            label: l10n.homeOrphanSnapshotDiscard,
            variant: AppButtonVariant.outline,
            height: 34,
            onPressed: onDiscard,
          ),
        ],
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
  });

  final ActiveFocusSnapshot snapshot;
  final Route route;
  final VoidCallback onDiscard;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final int minutes = math
        .max(1, (snapshot.effectiveSeconds / 60).round())
        .toInt();
    return Container(
      decoration: _cardDecoration(tokens, radius: 16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homePendingFocusDetected(route.name),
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
                  l10n.homePendingFocusMinutes(minutes),
                  style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AppButton(
            label: l10n.homeDiscard,
            variant: AppButtonVariant.ghost,
            height: 32,
            semanticsLabel: l10n.homeDiscardPendingSemantics,
            onPressed: () => _confirmDiscard(context, minutes),
          ),
          AppButton(
            label: l10n.homeResumeTimer,
            height: 32,
            onPressed: onResume,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDiscard(BuildContext context, int minutes) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.homeDiscardPendingTitle,
      message: l10n.homeDiscardPendingMessage(minutes),
      confirmLabel: l10n.homeDiscard,
      destructive: true,
    );
    if (confirmed) onDiscard();
  }
}
