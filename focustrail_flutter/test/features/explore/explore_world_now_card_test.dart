import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/world_now.dart';
import 'package:focustrail_flutter/domain/services/world_now_engine.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/explore_world_now_card.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/catalog_fixture.dart';

Widget _wrap(Widget child) => ShadApp(
  locale: const Locale('zh'),
  theme: AppShadTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (BuildContext context, Widget? inner) => DesignTokensScope(
    tokens: DesignTokens.light,
    child: inner ?? const SizedBox.shrink(),
  ),
  home: child,
);

void main() {
  final TrailCatalog catalog = loadFullCatalogFromDisk();

  testWidgets('渲染当前世界地点并展开 3–5 条列表', (WidgetTester tester) async {
    final DateTime now = DateTime.utc(2026, 1, 15, 18);
    final WorldNowEngine engine = WorldNowEngine(catalog: catalog);
    final List<WorldMoment> moments = engine.exploreMoments(now);
    final WorldMoment current =
        moments[engine.rotationIndex(now, moments.length)];
    await tester.pumpWidget(
      _wrap(ExploreWorldNowCard(catalog: catalog, clock: () => now)),
    );
    await tester.pump();
    expect(find.text('远方此刻'), findsOneWidget);
    expect(find.textContaining(current.place.shortLabel), findsWidgets);
    expect(find.textContaining(current.event!.title), findsWidgets);

    await tester.tap(find.byKey(const Key('explore-world-now-toggle')));
    await tester.pump();
    expect(find.textContaining('时令 ·'), findsWidgets);
    expect(find.textContaining(moments.last.place.shortLabel), findsWidgets);
  });

  testWidgets('空目录隐藏卡片', (WidgetTester tester) async {
    final TrailCatalog empty = TrailCatalog(
      routes: catalog.routes,
      focusTags: catalog.focusTags,
      narratives: catalog.narratives,
      landmarks: catalog.landmarks,
      regionPresets: catalog.regionPresets,
      routeShortPlaceLabels: catalog.routeShortPlaceLabels,
      dayparts: catalog.dayparts,
      genericSegments: catalog.genericSegments,
      worldNow: WorldNowCatalog.empty,
    );
    await tester.pumpWidget(
      _wrap(
        ExploreWorldNowCard(
          catalog: empty,
          clock: () => DateTime.utc(2026, 1, 15, 18),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('远方此刻'), findsNothing);
  });

  testWidgets('约 7 秒轮换一条；展开后暂停轮换', (WidgetTester tester) async {
    DateTime now = DateTime.utc(2026, 1, 15, 18);
    await tester.pumpWidget(
      _wrap(ExploreWorldNowCard(catalog: catalog, clock: () => now)),
    );
    await tester.pump();
    final WorldNowEngine engine = WorldNowEngine(catalog: catalog);
    final List<WorldMoment> moments = engine.exploreMoments(now);
    final WorldMoment first =
        moments[engine.rotationIndex(now, moments.length)];
    expect(find.textContaining(first.place.shortLabel), findsWidgets);

    now = now.add(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 7));
    final WorldMoment second =
        moments[engine.rotationIndex(now, moments.length)];
    expect(second.place.id, isNot(first.place.id));
    expect(find.textContaining(second.place.shortLabel), findsWidgets);

    await tester.tap(find.byKey(const Key('explore-world-now-toggle')));
    await tester.pump();
    now = now.add(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 7));
    expect(find.textContaining('时令 ·'), findsWidgets);
  });
}
