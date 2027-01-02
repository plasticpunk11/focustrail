@Tags(<String>['manual'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/explore/controller/explore_controller.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../helpers/app_harness.dart';
import '../support/roam_fixtures.dart';

Future<void> _loadAppFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Allo', <String>['assets/fonts/AlloVariable.ttf']);
  await load('NotoSansSC', <String>['assets/fonts/NotoSansSC-Subset.ttf']);
  await load('NotoSansTC', <String>['assets/fonts/NotoSansTC-Subset.ttf']);
  await load('NotoSansJP', <String>['assets/fonts/NotoSansJP-Subset.ttf']);
  await load('NotoSerifSC', <String>['assets/journal/fonts/NotoSerifSC.ttf']);
  await load('PlayfairDisplay', <String>[
    'assets/fonts/PlayfairDisplay-Variable.ttf',
  ]);
  await load('JetBrainsMono', <String>[
    'assets/fonts/JetBrainsMono-Variable.ttf',
  ]);
}

RoamCatalog _realRoamCatalog() {
  final List<RoamPlace> places = loadRoamPlacesFromDisk();
  return RoamCatalog(
    places: places,
    graphs: <String, RoamGraph>{
      for (final RoamPlace place in places)
        place.id: loadRoamGraphFromDisk(place),
    },
  );
}

Future<void> _settle(WidgetTester tester, [int frames = 6]) async {
  for (int i = 0; i < frames; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _finish(WidgetTester tester, AppHarness harness) async {
  harness.container.read(overlayControllerProvider.notifier).closeAll();
  await _settle(tester, 2);
  await tester.pumpWidget(const SizedBox.shrink());
  harness.container.dispose();
  await tester.pump(const Duration(milliseconds: 10));
}

List<Override> _darkOverrides() => <Override>[
  settingsProvider.overrideWith(
    (ref) => Stream<UserSettings>.value(
      UserSettings.defaults().copyWith(
        theme: AppThemeMode.dark,
        locale: AppLocalePref.zh,
      ),
    ),
  ),
];

Future<AppHarness> _pumpApp(
  WidgetTester tester, {
  bool dark = false,
  AppLocalePref locale = AppLocalePref.zh,
}) async {
  return pumpSeededApp(
    tester,
    size: const Size(390, 844),
    now: DateTime(2026, 12, 8, 10, 30),
    locale: locale,
    overrides: <Override>[
      if (dark) ..._darkOverrides(),
      roamCatalogProvider.overrideWith((Ref ref) async => _realRoamCatalog()),
    ],
  );
}

Future<void> _precacheExplorePhotos(
  WidgetTester tester,
  AppHarness harness,
) async {
  final BuildContext context = tester.element(find.byType(FocusTrailApp));
  final Map<String, int> assets = <String, int>{};
  for (final Route route in harness.catalog.routes) {
    assets['${route.coverImage}|160'] = 160;
  }
  final String detailCover = harness.catalog
      .requireRoute('wugongshan-classic')
      .coverImage;
  assets['$detailCover|1080'] = 1080;
  await tester.runAsync(() async {
    for (final MapEntry<String, int> entry in assets.entries) {
      final List<String> parts = entry.key.split('|');
      await precacheImage(
        ResizeImage(AssetImage(parts[0]), width: entry.value),
        context,
      );
    }
  });
  await tester.pump();
}

Future<void> _openExplore(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
  for (int i = 0; i < 20; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byKey(const Key('explore-search-capsule')).evaluate().isNotEmpty) {
      break;
    }
  }
  await _settle(tester, 4);
}

Future<void> _openSearch(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('explore-search-capsule')));
  await _settle(tester, 5);
}

Future<void> _openDetail(WidgetTester tester, AppHarness harness) async {
  harness.container
      .read(overlayControllerProvider.notifier)
      .open(const RouteDetailOverlay(routeId: 'wugongshan-classic'));
  for (int i = 0; i < 20; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byKey(const Key('route-detail-start')).evaluate().isNotEmpty) {
      break;
    }
  }
  await _settle(tester, 4);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(FocusTrailApp),
    matchesGoldenFile(
      '../../../docs/review/assets/ui-ux-explore-2027-01/$name.png',
    ),
  );
}

void main() {
  setUpAll(_loadAppFonts);

  for (final bool dark in <bool>[false, true]) {
    final String mode = dark ? 'dark' : 'light';

    testWidgets('manual · B9 explore $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await _pumpApp(tester, dark: dark);
      await _precacheExplorePhotos(tester, harness);
      await _openExplore(tester);
      await _shot(tester, 'explore_$mode');
      await _openSearch(tester);
      await _shot(tester, 'explore_search_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 180)));

    testWidgets('manual · B9 detail $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await _pumpApp(tester, dark: dark);
      await _precacheExplorePhotos(tester, harness);
      await _openDetail(tester, harness);
      await _shot(tester, 'explore_detail_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 180)));
  }

  testWidgets('manual · B9 explore states (filter / empty / roam / bubble)', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await _pumpApp(tester);
    await _precacheExplorePhotos(tester, harness);
    await _openExplore(tester);

    harness.container
        .read(exploreControllerProvider.notifier)
        .selectRouteOnly(harness.catalog.requireRoute('wugongshan-classic'));
    await _settle(tester, 4);
    await _shot(tester, 'explore_bubble_light');

    await _openSearch(tester);
    await tester.tap(find.byKey(const Key('explore-filter-button')));
    await _settle(tester, 5);
    await _shot(tester, 'explore_filter_light');
    await tester.tap(find.byType(AppButton).last);
    await _settle(tester, 4);

    await tester.enterText(find.byKey(const Key('explore-search')), 'zzzzzz');
    await _settle(tester, 3);
    await _shot(tester, 'explore_empty_light');
    await tester.tap(find.byKey(const Key('explore-search-clear')));
    await _settle(tester, 3);

    final Finder roamCard = find.byKey(const Key('roam-place-card-paris'));
    await tester.ensureVisible(roamCard);
    await tester.pumpAndSettle();
    await tester.tap(roamCard);
    await _settle(tester, 5);
    await _shot(tester, 'explore_roam_light');

    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 180)));

  for (final MapEntry<String, AppLocalePref> locale in <String, AppLocalePref>{
    'en': AppLocalePref.en,
    'ja': AppLocalePref.ja,
  }.entries) {
    testWidgets('manual · B9 explore ${locale.key} 200%', (
      WidgetTester tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final AppHarness harness = await _pumpApp(tester, locale: locale.value);
      await _precacheExplorePhotos(tester, harness);
      if (locale.key == 'en') {
        await _openExplore(tester);
        await _openSearch(tester);
        await _shot(tester, 'explore_search_en_200');
      } else {
        await _openDetail(tester, harness);
        await _shot(tester, 'explore_detail_ja_200');
      }
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 180)));
  }
}
