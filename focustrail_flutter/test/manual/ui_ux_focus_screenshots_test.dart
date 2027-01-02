@Tags(<String>['manual'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../helpers/app_harness.dart';
import '../support/roam_fixtures.dart';

const DepartureConfig _focusConfig = DepartureConfig(
  durationMinutes: 25,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: 60,
);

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

Future<void> _pumpFocus(WidgetTester tester, AppHarness harness) async {
  harness.container
      .read(overlayControllerProvider.notifier)
      .open(
        const FocusSessionOverlay(
          routeId: 'wugongshan-classic',
          config: _focusConfig,
        ),
      );
  for (int i = 0; i < 20; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(FocusSessionView).evaluate().isNotEmpty) break;
  }
  await _settle(tester, 6);
}

Future<void> _shot(WidgetTester tester, Finder target, String name) async {
  await expectLater(
    target,
    matchesGoldenFile(
      '../../../docs/review/assets/ui-ux-focus-2027-01/$name.png',
    ),
  );
}

void main() {
  setUpAll(_loadAppFonts);

  for (final bool dark in <bool>[false, true]) {
    final String mode = dark ? 'dark' : 'light';

    testWidgets('manual · B8 focus $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await pumpSeededApp(
        tester,
        size: const Size(390, 844),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: AppLocalePref.zh,
        overrides: dark ? _darkOverrides() : const <Override>[],
      );
      await _pumpFocus(tester, harness);
      await _shot(tester, find.byType(FocusSessionView), 'focus_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));

    testWidgets('manual · B8 departure $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await pumpSeededApp(
        tester,
        size: const Size(390, 844),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: AppLocalePref.zh,
        overrides: dark ? _darkOverrides() : const <Override>[],
      );
      harness.container
          .read(overlayControllerProvider.notifier)
          .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
      await tester.pumpAndSettle();
      await _shot(tester, find.byType(FocusTrailApp), 'departure_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));
  }

  testWidgets('manual · B8 focus states (paused / mixer / end / more)', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
    );
    await _pumpFocus(tester, harness);

    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _shot(tester, find.byType(FocusSessionView), 'focus_paused');
    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const Key('focus-mixer-toggle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _shot(tester, find.byType(FocusSessionView), 'focus_mixer');
    await tester.tap(find.byKey(const Key('mixer-done')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const Key('focus-end')));
    await tester.pump();
    await _shot(tester, find.byType(FocusSessionView), 'focus_end_confirm');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    await tester.tap(find.byKey(const Key('focus-more-toggle')));
    await tester.pump();
    await _shot(tester, find.byType(FocusSessionView), 'focus_more');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · B8 focus solid fallback', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
      overrides: <Override>[reduceTransparencyProvider.overrideWithValue(true)],
    );
    await _pumpFocus(tester, harness);
    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _shot(tester, find.byType(FocusSessionView), 'focus_solid_light');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · B8 departure tags + developer expanded', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('departure-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('departure-toggle-dev')));
    await tester.pumpAndSettle();
    await _shot(tester, find.byType(FocusTrailApp), 'departure_tags_light');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · B8 roam departure', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => _realRoamCatalog()),
      ],
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(
          const RoamDepartureConfigOverlay(
            placeId: 'paris',
            initialDurationMinutes: 30,
            initialTimerMode: TimerMode.countdown,
            initialPomoPeriod: 25,
          ),
        );
    await tester.pumpAndSettle();
    await _shot(tester, find.byType(FocusTrailApp), 'roam_departure_light');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  for (final MapEntry<String, AppLocalePref> locale in <String, AppLocalePref>{
    'en': AppLocalePref.en,
    'ja': AppLocalePref.ja,
  }.entries) {
    testWidgets('manual · B8 departure ${locale.key} 200%', (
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
        size: const Size(390, 844),
        now: DateTime(2026, 12, 8, 10, 30),
        locale: locale.value,
      );
      harness.container
          .read(overlayControllerProvider.notifier)
          .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
      await tester.pumpAndSettle();
      if (locale.key == 'ja') {
        await tester.tap(find.byKey(const Key('departure-next')));
        await tester.pumpAndSettle();
      }
      await _shot(
        tester,
        find.byType(FocusTrailApp),
        'departure_${locale.key}_200',
      );
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));
  }

  testWidgets('manual · B8 focus zh_Hant 200%', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zhHant,
    );
    await _pumpFocus(tester, harness);
    await _shot(tester, find.byType(FocusSessionView), 'focus_zh_Hant_200');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));
}
