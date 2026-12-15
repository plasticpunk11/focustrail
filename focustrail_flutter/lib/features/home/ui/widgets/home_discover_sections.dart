import 'package:flutter/widgets.dart' hide Route;

import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_catalog_data.dart';
import 'home_route_cards.dart';
import 'home_section_rail.dart';

/// 首页发现区：时令策展、编辑精选、按心境挑选、世界路线。
class HomeDiscoverSections extends StatelessWidget {
  const HomeDiscoverSections({
    super.key,
    required this.catalog,
    required this.quotes,
    required this.quoteOrder,
    required this.onOpenDetail,
  });

  final TrailCatalog? catalog;
  final List<String> quotes;
  final List<int> quoteOrder;
  final ValueChanged<String> onOpenDetail;

  String _quoteFor(int seed) => quotes[quoteOrder[seed % quoteOrder.length]];

  Route? _routeOf(String id) => catalog?.routeById(id);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<HomePick> editorial = <HomePick>[
      for (int i = 0; i < homeEditorialPickIds.length; i++)
        if (_routeOf(homeEditorialPickIds[i]) != null)
          HomePick(_routeOf(homeEditorialPickIds[i])!, _quoteFor(i)),
    ];
    final List<HomePick> shelf = <HomePick>[
      for (int i = 0; i < homeWorldShelfIds.length; i++)
        if (_routeOf(homeWorldShelfIds[i]) != null)
          HomePick(_routeOf(homeWorldShelfIds[i])!, _quoteFor(i + 3)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HomeSectionHead(
          eyebrow: 'SEASONAL',
          title: l10n.homeSeasonal,
          more: l10n.homeSwipeMore,
        ),
        HomeRail(
          children: <Widget>[
            for (final HomeSeasonPick pick in homeSeasonalPicks(l10n))
              if (_routeOf(pick.routeId) != null)
                HomeSeasonCard(
                  pick: pick,
                  route: _routeOf(pick.routeId)!,
                  onTap: () => onOpenDetail(pick.routeId),
                ),
          ],
        ),
        HomeSectionHead(
          eyebrow: 'EDITOR’S PICKS',
          title: l10n.homeEditorsPicks,
          more: l10n.homeAllMore,
        ),
        if (editorial.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: HomeEditorialCollage(picks: editorial),
          ),
        if (editorial.isEmpty) const SizedBox(height: 8),
        HomeSectionHead(
          eyebrow: 'COLLECTIONS',
          title: l10n.homeByMood,
          more: l10n.homeSwipeMore,
        ),
        HomeRail(
          children: <Widget>[
            for (final HomeMood mood in homeMoods(l10n))
              if (_routeOf(mood.routeId) != null)
                HomeMoodCard(
                  title: mood.title,
                  route: _routeOf(mood.routeId)!,
                  onTap: () => onOpenDetail(mood.routeId),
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
                onTap: () => onOpenDetail(pick.route.id),
              ),
          ],
        ),
      ],
    );
  }
}
