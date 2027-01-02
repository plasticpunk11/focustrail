@Tags(<String>['manual'])
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/landmark.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/home/ui/home_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../helpers/app_harness.dart';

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

Future<void> _precacheHomePhotos(
  WidgetTester tester,
  AppHarness harness,
) async {
  final BuildContext context = tester.element(find.byType(HomeView));
  final Map<String, int> assets = <String, int>{};
  void add(String routeId, int width) {
    final Route? route = harness.catalog.routeById(routeId);
    if (route == null) return;
    assets['${route.coverImage}|$width'] = width;
  }

  add('wugongshan-classic', 180);
  for (final String id in <String>[
    'everest-ebc',
    'xiangshan-loop',
    'wugongshan-classic',
    'fuji-yoshida',
  ]) {
    add(id, 720);
  }
  for (final String id in <String>[
    'tour-du-mont-blanc',
    'fuji-yoshida',
    'kailash-kora',
    'yubeng-trek',
    'everest-ebc',
    'camino-frances',
  ]) {
    add(id, 520);
  }
  for (final String id in <String>[
    'wugongshan-classic',
    'camino-frances',
    'everest-ebc',
    'xiangshan-loop',
  ]) {
    add(id, 380);
  }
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

Future<void> _shot(WidgetTester tester, Finder target, String name) async {
  await expectLater(
    target,
    matchesGoldenFile(
      '../../../docs/review/assets/ui-ux-home-2027-01/$name.png',
    ),
  );
}

TrailCatalog _emptyCatalog() => TrailCatalog(
  routes: const <Route>[],
  focusTags: const <FocusTag>[],
  narratives: const <String, List<NarrativeSegment>>{},
  landmarks: const <TrailLandmark>[],
  regionPresets: const <MapRegionPreset>[],
  routeShortPlaceLabels: const <String, String>{},
);

void main() {
  setUpAll(_loadAppFonts);

  for (final bool dark in <bool>[false, true]) {
    final String mode = dark ? 'dark' : 'light';

    testWidgets('manual · B7 home $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await pumpSeededApp(
        tester,
        size: const Size(390, 1000),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: AppLocalePref.zh,
        overrides: dark ? _darkOverrides() : const <Override>[],
      );
      await _settle(tester, 3);
      await _precacheHomePhotos(tester, harness);
      await _settle(tester, 2);
      await _shot(tester, find.byType(HomeView), 'home_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));
  }

  for (final MapEntry<String, AppLocalePref> locale in <String, AppLocalePref>{
    'en': AppLocalePref.en,
    'ja': AppLocalePref.ja,
  }.entries) {
    testWidgets('manual · B7 home ${locale.key} 200%', (
      WidgetTester tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final AppHarness harness = await pumpSeededApp(
        tester,
        size: const Size(390, 1000),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: locale.value,
      );
      await _settle(tester, 3);
      await _precacheHomePhotos(tester, harness);
      await _settle(tester, 2);
      await _shot(tester, find.byType(HomeView), 'home_${locale.key}_200');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));
  }

  testWidgets('manual · B7 home loading', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final Completer<TrailCatalog> completer = Completer<TrailCatalog>();
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
      overrides: <Override>[
        catalogProvider.overrideWith((ref) => completer.future),
      ],
    );
    await _settle(tester, 2);
    await _shot(tester, find.byType(HomeView), 'home_loading');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · B7 home error', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
      overrides: <Override>[
        catalogProvider.overrideWith((ref) async {
          throw StateError('catalog offline');
        }),
      ],
    );
    await _settle(tester, 2);
    await _shot(tester, find.byType(HomeView), 'home_error');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · B7 home empty', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
      overrides: <Override>[
        catalogProvider.overrideWith((ref) async => _emptyCatalog()),
      ],
    );
    await _settle(tester, 2);
    await _shot(tester, find.byType(HomeView), 'home_empty');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));
}
