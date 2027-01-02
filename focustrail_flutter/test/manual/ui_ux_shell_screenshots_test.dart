@Tags(<String>['manual'])
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/feedback/toast.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/core/overlay/app_confirm.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/explore_filter_sheet.dart';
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
    'camino-sarria',
  ]) {
    add(id, 520);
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

Future<void> _shot(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(AppToastHost),
    matchesGoldenFile(
      '../../../docs/review/assets/ui-ux-shell-2027-01/$name.png',
    ),
  );
}

Future<AppHarness> _pumpShell(
  WidgetTester tester, {
  bool dark = false,
  AppLocalePref locale = AppLocalePref.zh,
  List<Override> extra = const <Override>[],
}) async {
  final AppHarness harness = await pumpSeededApp(
    tester,
    size: const Size(390, 844),
    now: DateTime(2026, 12, 8, 10, 30),
    locale: locale,
    overrides: <Override>[if (dark) ..._darkOverrides(), ...extra],
  );
  await _settle(tester, 3);
  await _precacheHomePhotos(tester, harness);
  await _settle(tester, 2);
  return harness;
}

void main() {
  setUpAll(_loadAppFonts);

  for (final bool dark in <bool>[false, true]) {
    final String mode = dark ? 'dark' : 'light';

    testWidgets('manual · shell nav $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await _pumpShell(tester, dark: dark);
      await _shot(tester, 'nav_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));

    testWidgets('manual · shell sheet $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await _pumpShell(tester, dark: dark);
      final BuildContext context = tester.element(find.byType(HomeView));
      unawaited(ExploreFilterSheet.show(context));
      await _settle(tester, 8);
      await _shot(tester, 'sheet_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));

    testWidgets('manual · shell confirm $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await _pumpShell(tester, dark: dark);
      final BuildContext context = tester.element(find.byType(HomeView));
      final Future<bool> result = showAppConfirm(
        context: context,
        title: '清空全部数据',
        message: '本机上的旅程、日记与设置将被删除，无法恢复。',
        confirmLabel: '清空',
        destructive: true,
      );
      await _settle(tester, 8);
      await _shot(tester, 'confirm_$mode');
      await tester.tap(find.text('取消'));
      await _settle(tester, 4);
      expect(await result, isFalse);
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));

    testWidgets('manual · shell toast $mode', (WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final AppHarness harness = await _pumpShell(tester, dark: dark);
      final BuildContext context = tester.element(find.byType(HomeView));
      showAppToast(context, title: '提示', message: '已保存到旅记');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _shot(tester, 'toast_$mode');
      await _finish(tester, harness);
    }, timeout: const Timeout(Duration(seconds: 120)));
  }

  testWidgets('manual · shell nav en 200%', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final AppHarness harness = await _pumpShell(
      tester,
      locale: AppLocalePref.en,
    );
    await _shot(tester, 'nav_en_200');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));

  testWidgets('manual · shell nav reduce transparency', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final AppHarness harness = await _pumpShell(
      tester,
      extra: <Override>[reduceTransparencyProvider.overrideWithValue(true)],
    );
    await _shot(tester, 'nav_reduce_transparency');
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 120)));
}
