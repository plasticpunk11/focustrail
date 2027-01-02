import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/layout.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_catalog_data.dart';
import 'home_route_cards.dart';
import 'home_section_rail.dart';
import 'home_state_views.dart';

/// 首页发现区：时令策展、编辑精选、按心境挑选、世界路线。
class HomeDiscoverSections extends StatelessWidget {
  const HomeDiscoverSections({
    super.key,
    required this.catalog,
    required this.quotes,
    required this.quoteOrder,
    required this.onOpenDetail,
    required this.onOpenExplore,
  });

  final TrailCatalog catalog;
  final List<String> quotes;
  final List<int> quoteOrder;
  final ValueChanged<String> onOpenDetail;
  final VoidCallback onOpenExplore;

  String _quoteFor(int seed) => quotes[quoteOrder[seed % quoteOrder.length]];

  Route? _routeOf(String id) => catalog.routeById(id);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<HomeSeasonPick> seasonal = <HomeSeasonPick>[
      for (final HomeSeasonPick pick in homeSeasonalPicks(l10n))
        if (_routeOf(pick.routeId) != null) pick,
    ];
    final List<HomePick> editorial = <HomePick>[
      for (int i = 0; i < homeEditorialPickIds.length; i++)
        if (_routeOf(homeEditorialPickIds[i]) != null)
          HomePick(_routeOf(homeEditorialPickIds[i])!, _quoteFor(i)),
    ];
    final List<HomeMood> moods = <HomeMood>[
      for (final HomeMood mood in homeMoods(l10n))
        if (_routeOf(mood.routeId) != null) mood,
    ];
    final List<HomePick> shelf = <HomePick>[
      for (int i = 0; i < homeWorldShelfIds.length; i++)
        if (_routeOf(homeWorldShelfIds[i]) != null)
          HomePick(_routeOf(homeWorldShelfIds[i])!, _quoteFor(i + 3)),
    ];
    if (seasonal.isEmpty &&
        editorial.isEmpty &&
        moods.isEmpty &&
        shelf.isEmpty) {
      return HomeEmptyState(onExplore: onOpenExplore);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (seasonal.isNotEmpty) ...<Widget>[
          HomeSectionHead(
            title: l10n.homeSeasonal,
            more: l10n.homeAllMore,
            onMore: onOpenExplore,
          ),
          HomeRail(
            children: <Widget>[
              for (final HomeSeasonPick pick in seasonal)
                HomeSeasonCard(
                  pick: pick,
                  route: _routeOf(pick.routeId)!,
                  onTap: () => onOpenDetail(pick.routeId),
                ),
            ],
          ),
        ],
        if (editorial.isNotEmpty) ...<Widget>[
          HomeSectionHead(
            title: l10n.homeEditorsPicks,
            more: l10n.homeAllMore,
            onMore: onOpenExplore,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: HomeEditorialCollage(picks: editorial),
          ),
        ],
        if (moods.isNotEmpty) ...<Widget>[
          HomeSectionHead(
            title: l10n.homeByMood,
            more: l10n.homeAllMore,
            onMore: onOpenExplore,
          ),
          HomeRail(
            children: <Widget>[
              for (final HomeMood mood in moods)
                HomeMoodCard(
                  title: mood.title,
                  route: _routeOf(mood.routeId)!,
                  onTap: () => onOpenDetail(mood.routeId),
                ),
            ],
          ),
        ],
        if (shelf.isNotEmpty) ...<Widget>[
          HomeSectionHead(
            title: l10n.homeWorldRoutes,
            more: l10n.homeAllMore,
            onMore: onOpenExplore,
          ),
          HomeRail(
            children: <Widget>[
              for (final HomePick pick in shelf)
                HomeWorldCard(
                  pick: pick,
                  onTap: () => onOpenDetail(pick.route.id),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
