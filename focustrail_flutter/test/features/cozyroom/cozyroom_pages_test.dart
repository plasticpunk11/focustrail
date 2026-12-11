import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/app/derived_providers.dart';
import 'package:focustrail_flutter/app/overlay_host.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/data/store/web_memory_cozy_room_store.dart';
import 'package:focustrail_flutter/domain/models/achievement.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/cozy_furniture.dart';
import 'package:focustrail_flutter/domain/models/encounter.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trip_photo.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_room_canvas.dart';
import 'package:focustrail_flutter/features/cozyroom/ui/cozy_room_base_view.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/catalog_fixture.dart';

class _CozyHarness {
  const _CozyHarness(this.container, this.store);

  final ProviderContainer container;
  final WebMemoryCozyRoomStore store;
}

Future<_CozyHarness> _pumpCozyApp(
  WidgetTester tester, {
  bool withHost = true,
  bool dark = false,
  Size size = const Size(390, 844),
  double textScale = 1,
  VoidCallback? onOpenArchive,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final DateTime now = DateTime(2026, 11, 28, 10);
  final WebMemoryCozyRoomStore store = WebMemoryCozyRoomStore(clock: () => now);
  final TrailCatalog catalog = loadCatalogFromDisk();
  final Route route = catalog.routes.first;
  final List<JournalEntry> trailEntries = <JournalEntry>[
    JournalEntry(
      id: '1',
      routeId: route.id,
      title: '山脊上的风',
      content: '走到山脊时，风把云雾吹开了一条缝。',
      mood: '沉静心流',
      weather: '晴朗微风',
      createdAt: DateTime(2026, 11, 28, 9).toIso8601String(),
    ),
  ];
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      cozyRoomStoreProvider.overrideWithValue(store),
      clockProvider.overrideWithValue(() => now),
      catalogProvider.overrideWith((ref) async => catalog),
      journalEntriesProvider.overrideWith(
        (ref) => Stream<List<JournalEntry>>.value(trailEntries),
      ),
      tripPhotosProvider.overrideWith(
        (ref) => Stream<List<TripPhoto>>.value(const <TripPhoto>[]),
      ),
      unlockedEncountersProvider.overrideWith(
        (ref) =>
            Stream<List<UnlockedEncounter>>.value(const <UnlockedEncounter>[]),
      ),
      achievementProgressProvider.overrideWithValue(
        const <AchievementProgress>[],
      ),
      souvenirIdsProvider.overrideWith(
        (ref) => Stream<Set<String>>.value(<String>{route.souvenir.id}),
      ),
      settingsProvider.overrideWith(
        (ref) => Stream<UserSettings>.value(
          UserSettings.defaults().copyWith(
            animationQuality: AnimationQuality.low,
          ),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ShadApp(
               localizationsDelegates: AppLocalizations.localizationsDelegates,
               supportedLocales: const <Locale>[Locale('zh'), Locale('en'), Locale('ja')],
        theme: dark ? AppShadTheme.dark : AppShadTheme.light,
        home: DesignTokensScope(
          tokens: dark ? DesignTokens.dark : DesignTokens.light,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CozyRoomBaseView(
                  reduceMotion: true,
                  onOpenArchive: onOpenArchive,
                ),
                if (withHost) const Positioned.fill(child: OverlayHost()),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await container.read(cozyProfileProvider.future);
    await container.read(cozyFurnitureProvider.future);
    await container.read(cozyUnlockedCollectibleIdsProvider.future);
    await container.read(cozyDiaryEntriesProvider.future);
  });
  await tester.pumpAndSettle();
  return _CozyHarness(container, store);
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('cozyroom-hud-menu')));
  await tester.pumpAndSettle();
}

Future<void> _chooseMenu(WidgetTester tester, String key) async {
  await _openMenu(tester);
  final Finder action = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  await tester.tap(action);
  await tester.pumpAndSettle();
}

Future<void> _closeAll(WidgetTester tester, ProviderContainer container) async {
  container.read(overlayControllerProvider.notifier).closeAll();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('衣柜分类换装实时写入 Profile', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(tester);
    await _chooseMenu(tester, 'cozyroom-menu-wardrobe');

    expect(
      find.byKey(const ValueKey<String>('wardrobe-character-preview')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('outfit-option-beanie_coral')),
    );
    await tester.pumpAndSettle();

    final profile = harness.container.read(cozyProfileProvider).requireValue;
    expect(profile.hatId, 'beanie_coral');
    expect(profile.hairId, 'bob_brown');

    await tester.tap(find.byKey(const Key('fullscreen-back')));
    await tester.pumpAndSettle();
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);
    final CozyRoomSceneView scene = tester.widget<CozyRoomSceneView>(
      find.byType(CozyRoomSceneView),
    );
    expect(scene.controller!.profile.hatId, 'beanie_coral');
  });

  testWidgets('收集品详情解锁后扣款并更新目录', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(tester, dark: true);
    await _chooseMenu(tester, 'cozyroom-menu-collectibles');

    await tester.tap(
      find.byKey(const ValueKey<String>('collectible-card-c_camera')),
    );
    await tester.pumpAndSettle();
    expect(find.text('复古胶片机'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey<String>('collectible-unlock')));
    await tester.pumpAndSettle();

    final profile = harness.container.read(cozyProfileProvider).requireValue;
    final Set<String> unlocked = harness.container
        .read(cozyUnlockedCollectibleIdsProvider)
        .requireValue;
    expect(profile.coins, 2100);
    expect(unlocked, contains('c_camera'));
    expect(
      find.byKey(const ValueKey<String>('collectible-card-c_camera')),
      findsOneWidget,
    );
  });

  testWidgets('生活日记支持新建、心情筛选、编辑和删除', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(tester);
    await _chooseMenu(tester, 'cozyroom-menu-diary');
    await tester.tap(find.byKey(const ValueKey<String>('diary-source-cozy')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('add-diary')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('diary-title-input')),
      '测试生活日记',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('diary-content-input')),
      '今天把小屋收拾得很温暖。',
    );
    final Finder save = find.byKey(const ValueKey<String>('diary-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('diary-editor')), findsNothing);
    expect(find.text('测试生活日记'), findsOneWidget);

    final Finder inspiration = find.byKey(
      const ValueKey<String>('diary-filter-灵感'),
    );
    await tester.ensureVisible(inspiration);
    await tester.tap(inspiration);
    await tester.pumpAndSettle();
    expect(find.text('这一栏还没有日记'), findsOneWidget);
    final Finder all = find.byKey(const ValueKey<String>('diary-filter-全部'));
    await tester.ensureVisible(all);
    await tester.tap(all);
    await tester.pumpAndSettle();

    await tester.tap(find.text('测试生活日记'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('diary-content-input')),
      '更新后的正文。',
    );
    final Finder update = find.byKey(const ValueKey<String>('diary-save'));
    await tester.ensureVisible(update);
    await tester.pumpAndSettle();
    await tester.tap(update);
    await tester.pumpAndSettle();
    expect(find.text('更新后的正文。'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('diary-delete-cozy-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(find.text('测试生活日记'), findsNothing);
    expect(
      harness.container.read(cozyDiaryEntriesProvider).requireValue,
      hasLength(2),
    );
  });

  testWidgets('基地首屏不再用金币、宝箱和每日补给驱动主循环', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(tester);

    expect(
      find.byKey(const ValueKey<String>('cozyroom-hud-chest')),
      findsNothing,
    );
    expect(find.textContaining('今日生活补给'), findsNothing);
    expect(find.textContaining('金币'), findsNothing);
    expect(
      harness.container.read(cozyProfileProvider).requireValue.coins,
      2400,
    );

    await _openMenu(tester);
    expect(
      find.byKey(const ValueKey<String>('cozyroom-menu-daily')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('cozyroom-menu-store')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('cozyroom-menu-settings')),
      findsNothing,
    );
  });

  testWidgets('最近山行日记直接定位到只读详情', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(tester);
    final Finder recent = find.byKey(
      const ValueKey<String>('base-recent-journal-1'),
    );
    await tester.ensureVisible(recent);
    await tester.pumpAndSettle();
    await tester.tap(recent);
    await tester.pumpAndSettle();

    expect(
      harness.container.read(overlayControllerProvider).top,
      isA<CozyDiaryOverlay>(),
    );
    expect(
      find.byKey(const ValueKey<String>('trail-diary-detail')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('trail-diary-detail')),
        matching: find.text('山脊上的风'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('diary-save')), findsNothing);
  });

  for (final ({Size size, double scale}) variant
      in <({Size size, double scale})>[
        (size: const Size(320, 640), scale: 2),
        (size: const Size(390, 844), scale: 1),
      ]) {
    testWidgets(
      '基地首屏与展开面板在 ${variant.size.width.toInt()}dp / ${variant.scale} 文字下无溢出',
      (WidgetTester tester) async {
        await _pumpCozyApp(
          tester,
          size: variant.size,
          textScale: variant.scale,
        );

        expect(tester.takeException(), isNull);
        expect(
          tester
              .getSize(find.byKey(const ValueKey<String>('base-panel-handle')))
              .height,
          greaterThanOrEqualTo(44),
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('base-panel-handle')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(
          find.byKey(const ValueKey<String>('base-panel-handle')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('家具点击延迟 240ms 后打开对应 Overlay', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(tester);
    final CozyRoomSceneView scene = tester.widget<CozyRoomSceneView>(
      find.byType(CozyRoomSceneView),
    );
    final CozyFurnitureItem wardrobe = harness.container
        .read(cozyFurnitureProvider)
        .requireValue
        .first;

    scene.onFurnitureActivated!(wardrobe);
    await tester.pump(const Duration(milliseconds: 239));
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(
      harness.container.read(overlayControllerProvider).top,
      isA<CozyWardrobeOverlay>(),
    );
  });

  testWidgets('三个子页面在 320dp 与 200% 文字下无溢出', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(
      tester,
      size: const Size(320, 640),
      textScale: 2,
    );
    const List<AppOverlay> pages = <AppOverlay>[
      CozyWardrobeOverlay(),
      CozyCollectiblesOverlay(),
      CozyDiaryOverlay(),
    ];
    for (final AppOverlay page in pages) {
      harness.container.read(overlayControllerProvider.notifier).open(page);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await _closeAll(tester, harness.container);
    }
  });

  for (final Size size in <Size>[const Size(390, 844), const Size(430, 932)]) {
    for (final bool dark in <bool>[false, true]) {
      testWidgets(
        '合并子页面在 ${size.width.toInt()}dp ${dark ? '暗色' : '亮色'} 主题无溢出',
        (WidgetTester tester) async {
          final _CozyHarness harness = await _pumpCozyApp(
            tester,
            size: size,
            dark: dark,
          );
          const List<AppOverlay> pages = <AppOverlay>[
            CozyCollectiblesOverlay(),
            CozyDiaryOverlay(),
          ];
          for (final AppOverlay page in pages) {
            harness.container
                .read(overlayControllerProvider.notifier)
                .open(page);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await _closeAll(tester, harness.container);
          }
        },
      );
    }
  }

  testWidgets('山行日记只读合并展示且不提供删除入口', (WidgetTester tester) async {
    await _pumpCozyApp(tester);
    await _chooseMenu(tester, 'cozyroom-menu-diary');

    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('trail-diary-card-1')),
        matching: find.text('山脊上的风'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('diary-delete-cozy-1')),
      findsOneWidget,
      reason: '同 ID 的生活日记仍保留自己的删除入口',
    );
    expect(
      find.byKey(const ValueKey<String>('trail-diary-delete-1')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey<String>('diary-source-trail')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('diary-filter-灵感')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('diary-route-all')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('trail-diary-card-1')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('trail-diary-detail')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('trail-diary-detail')),
        matching: find.text('山脊上的风'),
      ),
      findsOneWidget,
    );
    expect(find.text('山行日记为只读展示，请在山行日记原页面管理。'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('diary-save')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('trail-diary-delete-1')),
      findsNothing,
    );
  });

  testWidgets('山行纪念只读合并展示且不提供金币解锁', (WidgetTester tester) async {
    final _CozyHarness harness = await _pumpCozyApp(tester);
    await _chooseMenu(tester, 'cozyroom-menu-collectibles');

    expect(find.text('收藏进度'), findsOneWidget);
    final int routeTotal = harness.container
        .read(catalogProvider)
        .requireValue
        .routes
        .length;
    expect(find.textContaining('卧室 3/8 · 山行 1/$routeTotal'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('collectible-card-c_camera')),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'souvenir-card-',
            ),
      ),
      findsNWidgets(routeTotal),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('collectible-source-trail')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('collectible-card-c_camera')),
      findsNothing,
    );
    expect(find.text('金币不足（300）'), findsNothing);

    final Finder souvenir = find.byWidgetPredicate(
      (Widget widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('souvenir-card-'),
    );
    await tester.tap(souvenir.first);
    await tester.pumpAndSettle();
    expect(find.text('只读查看'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('collectible-unlock')),
      findsNothing,
    );
    expect(
      harness.container.read(cozyProfileProvider).requireValue.coins,
      2400,
    );
  });

  testWidgets('快捷菜单覆盖全部 FocusTrail 旧能力与足迹跳转', (WidgetTester tester) async {
    bool archiveOpened = false;
    final _CozyHarness harness = await _pumpCozyApp(
      tester,
      withHost: false,
      onOpenArchive: () => archiveOpened = true,
    );

    final Map<String, Matcher> expectations = <String, Matcher>{
      'cozyroom-menu-journal': isA<BaseModalOverlay>(),
      'cozyroom-menu-photo': isA<BaseModalOverlay>(),
      'cozyroom-menu-souvenir': isA<BookOverlay>(),
      'cozyroom-menu-encounter': isA<BookOverlay>(),
      'cozyroom-menu-achievement': isA<BookOverlay>(),
      'cozyroom-menu-handbook': isA<BaseModalOverlay>(),
    };
    for (final MapEntry<String, Matcher> entry in expectations.entries) {
      await _chooseMenu(tester, entry.key);
      expect(
        harness.container.read(overlayControllerProvider).top,
        entry.value,
      );
      await _closeAll(tester, harness.container);
    }

    await _chooseMenu(tester, 'cozyroom-menu-archive');
    expect(archiveOpened, isTrue);
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);

    await _openMenu(tester);
    final Finder labels = find.byKey(
      const ValueKey<String>('cozyroom-labels-switch'),
    );
    await tester.ensureVisible(labels);
    await tester.pumpAndSettle();
    await tester.tap(labels);
    await tester.pumpAndSettle();
    Navigator.of(
      tester.element(
        find.byKey(const ValueKey<String>('cozyroom-labels-switch')),
      ),
    ).pop();
    await tester.pumpAndSettle();
    final CozyRoomSceneView scene = tester.widget<CozyRoomSceneView>(
      find.byType(CozyRoomSceneView),
    );
    expect(scene.showFurnitureLabels, isTrue);
  });
}
