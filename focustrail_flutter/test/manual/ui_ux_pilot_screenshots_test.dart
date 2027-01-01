@Tags(<String>['manual'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/features/home/ui/home_view.dart';
import 'package:focustrail_flutter/features/settings/ui/settings_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../helpers/app_harness.dart';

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
    'camino-sarria',
  ]) {
    add(id, 520);
  }
  for (final String id in <String>[
    'wugongshan-classic',
    'camino-sarria',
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
      '../../../docs/review/assets/ui-ux-pilot-2027-01/$name.png',
    ),
  );
}

void main() {
  setUpAll(_loadAppFonts);

  for (final bool dark in <bool>[false, true]) {
    final String mode = dark ? 'dark' : 'light';

    testWidgets('manual · home $mode', (WidgetTester tester) async {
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

    testWidgets('manual · settings $mode', (WidgetTester tester) async {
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
      harness.container
          .read(overlayControllerProvider.notifier)
          .open(const SettingsOverlay());
      await _settle(tester, 8);
      await _shot(tester, find.byType(SettingsView), 'settings_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));

    testWidgets('manual · focus $mode', (WidgetTester tester) async {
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
      await _shot(tester, find.byType(FocusSessionView), 'focus_$mode');
      if (!dark) {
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
      }
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));
  }

  testWidgets('manual · en 200% home', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.en,
    );
    await _settle(tester, 3);
    await _precacheHomePhotos(tester, harness);
    await _settle(tester, 2);
    await _shot(tester, find.byType(HomeView), 'home_en_200');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · ja 200% settings', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.ja,
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const SettingsOverlay());
    await _settle(tester, 8);
    await _shot(tester, find.byType(SettingsView), 'settings_ja_200');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · zh_Hant 200% focus', (WidgetTester tester) async {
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
    await _shot(tester, find.byType(FocusSessionView), 'focus_zh_Hant_200');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));
}
