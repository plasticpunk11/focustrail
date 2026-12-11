import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/app/app_shell.dart';
import 'package:focustrail_flutter/app/router.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/core/widgets/fullscreen_page.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/data/providers_io.dart'
    show databaseProvider;
import 'package:focustrail_flutter/data/store/web_memory_cozy_room_store.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_room_canvas.dart';
import 'package:go_router/go_router.dart';

import '../helpers/catalog_fixture.dart';

AppStateData _seenAppState() =>
    AppStateData.initial().copyWith(hasSeenOnboarding: true);

Widget _buildApp() {
  final TrailCatalog catalog = loadCatalogFromDisk();
  final AppDatabase db = AppDatabase.memory();
  addTearDown(db.close);
  return ProviderScope(
    overrides: <Override>[
      databaseProvider.overrideWithValue(db),
      cozyRoomStoreProvider.overrideWithValue(
        WebMemoryCozyRoomStore(clock: () => DateTime(2026, 11, 28, 10)),
      ),
      catalogProvider.overrideWith((ref) async => catalog),
      appStateProvider.overrideWith(
        (ref) => Stream<AppStateData>.value(_seenAppState()),
      ),
      settingsProvider.overrideWith(
        (ref) => Stream<UserSettings>.value(
          UserSettings.defaults().copyWith(
            animationQuality: AnimationQuality.low,
          ),
        ),
      ),
    ],
    child: const FocusTrailApp(),
  );
}

Future<void> _pumpMenuFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _openBaseMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('cozyroom-hud-menu')));
  await _pumpMenuFrames(tester);
}

Future<void> _chooseBaseMenu(WidgetTester tester, String key) async {
  await _openBaseMenu(tester);
  final Finder action = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(action);
  await _pumpMenuFrames(tester);
  await tester.tap(action);
  await _pumpMenuFrames(tester);
}

Future<void> _unmountApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1));
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(ValueKey<String>('nav-tab-$label')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('4 Tab 切换、正文标题随之变化', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.text('FocusTrail.'), findsOneWidget);

    await _tapTab(tester, 'explore');
    expect(find.byKey(const Key('explore-search-capsule')), findsOneWidget);

    await _tapTab(tester, 'archive');
    expect(find.textContaining('专注分析'), findsOneWidget);

    await _tapTab(tester, 'cabin');
    expect(
      find.byKey(const ValueKey<String>('cozyroom-hud-menu')),
      findsOneWidget,
    );
    expect(find.byType(CozyRoomSceneView), findsOneWidget);

    // 统一悬浮毛玻璃导航：所有页面均含 BackdropFilter。
    expect(
      find.descendant(
        of: find.byType(BottomNav),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    await _tapTab(tester, 'explore');
    expect(
      find.descendant(
        of: find.byType(BottomNav),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    await _unmountApp(tester);
  });

  testWidgets('覆盖层由 OverlayController 驱动，打开/关闭不改路由栈', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    final GoRouter router = container.read(routerProvider);
    final String initialUri = router.routerDelegate.currentConfiguration.uri
        .toString();

    container
        .read(overlayControllerProvider.notifier)
        .open(const BookOverlay(kind: BookKind.encounter));
    await tester.pumpAndSettle();

    final int encounterTotal = container
        .read(catalogProvider)
        .requireValue
        .encounters
        .length;
    expect(find.text('奇遇明信片册 (0/$encounterTotal)'), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      initialUri,
      reason: '覆盖层不应产生新的路由层级',
    );

    final Finder popScopeFinder = find.byWidgetPredicate(
      (Widget widget) => widget is PopScope && !widget.canPop,
    );
    expect(popScopeFinder, findsOneWidget);
    final PopScope<Object?> scope =
        tester.widget<Widget>(popScopeFinder) as PopScope<Object?>;
    expect(scope.canPop, isFalse, reason: '有覆盖层时拦截系统返回键');
    scope.onPopInvokedWithResult?.call(false, null);
    await tester.pumpAndSettle();

    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    expect(find.text('奇遇明信片册 (0/29)'), findsNothing);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      initialUri,
    );

    // 再打开一个覆盖层，用头部返回按钮关闭。
    container
        .read(overlayControllerProvider.notifier)
        .open(const SettingsOverlay());
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-back')));
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      initialUri,
    );
    await _unmountApp(tester);
  });

  testWidgets('基地菜单保留陈列与卧室能力，足迹入口关闭 Sheet 后跳转', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    await _tapTab(tester, 'cabin');

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    final OverlayController overlay = container.read(
      overlayControllerProvider.notifier,
    );
    final Map<String, Matcher> entries = <String, Matcher>{
      'cozyroom-menu-wardrobe': isA<CozyWardrobeOverlay>(),
      'cozyroom-menu-collectibles': isA<CozyCollectiblesOverlay>(),
      'cozyroom-menu-diary': isA<CozyDiaryOverlay>(),
      'cozyroom-menu-journal': isA<BaseModalOverlay>(),
      'cozyroom-menu-photo': isA<BaseModalOverlay>(),
      'cozyroom-menu-souvenir': isA<BookOverlay>(),
      'cozyroom-menu-encounter': isA<BookOverlay>(),
      'cozyroom-menu-achievement': isA<BookOverlay>(),
      'cozyroom-menu-handbook': isA<BaseModalOverlay>(),
    };
    for (final MapEntry<String, Matcher> entry in entries.entries) {
      await _chooseBaseMenu(tester, entry.key);
      expect(container.read(overlayControllerProvider).top, entry.value);
      expect(find.byType(FullscreenPage), findsOneWidget);
      overlay.closeAll();
      await _pumpMenuFrames(tester);
      expect(
        find.byKey(const ValueKey<String>('cozyroom-hud-menu')),
        findsOneWidget,
      );
    }

    await _chooseBaseMenu(tester, 'cozyroom-menu-archive');
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    expect(find.textContaining('专注分析'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('cozyroom-hud-menu')),
      findsNothing,
    );
    await _unmountApp(tester);
  });

  testWidgets('非活跃基地分支由 TickerMode 暂停场景动画', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    await _tapTab(tester, 'cabin');

    final Finder scene = find.byType(CozyRoomSceneView, skipOffstage: false);
    expect(scene, findsOneWidget);
    expect(TickerMode.valuesOf(tester.element(scene)).enabled, isTrue);

    await _tapTab(tester, 'explore');
    expect(scene, findsOneWidget);
    expect(TickerMode.valuesOf(tester.element(scene)).enabled, isFalse);

    await _tapTab(tester, 'cabin');
    expect(TickerMode.valuesOf(tester.element(scene)).enabled, isTrue);
    await _unmountApp(tester);
  });

  testWidgets('结算返回基地进入正式 CozyRoom 路由', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    final TrailCatalog catalog = await container.read(catalogProvider.future);
    final FocusSession session = FocusSession(
      id: 'navigation-settlement',
      trekId: 'navigation-trek',
      routeId: catalog.routes.first.id,
      startedAt: '2026-11-28T09:00:00',
      endedAt: '2026-11-28T09:30:00',
      effectiveSeconds: 1500,
      metersEarned: 300,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      convertRate: ConvertRate.rate200,
    );
    container
        .read(overlayControllerProvider.notifier)
        .open(
          SettlementOverlay(
            result: SettlementResult(
              session: session,
              route: catalog.routes.first,
              prevWalkedMeters: 0,
              newWalkedMeters: 300,
              newlyHitMilestones: const [],
              newlyUnlockedEncounters: const [],
              newlyGeneratedJournals: const [],
              newlyCapturedPhotos: const [],
              justFinished: true,
              overflowMeters: 0,
            ),
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('去「基地」陈列纪念品'));
    await tester.pumpAndSettle();

    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    expect(
      container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/cabin',
    );
    expect(
      find.byKey(const ValueKey<String>('cozyroom-hud-menu')),
      findsOneWidget,
    );
    await _unmountApp(tester);
  });

  testWidgets('平板宽度下应用画框不超过 430dp', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(AppShell)).width, 430);
    expect(tester.getSize(find.byType(BottomNav)).width, 430);
    await _unmountApp(tester);
  });
}
