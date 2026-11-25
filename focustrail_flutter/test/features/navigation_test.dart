import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/app/app_shell.dart';
import 'package:focustrail_flutter/app/overlay_controller.dart';
import 'package:focustrail_flutter/app/providers.dart';
import 'package:focustrail_flutter/app/router.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:go_router/go_router.dart';

import '../helpers/catalog_fixture.dart';

AppStateData _seenAppState() =>
    AppStateData.initial().copyWith(hasSeenOnboarding: true);

Widget _buildApp() {
  final TrailCatalog catalog = loadCatalogFromDisk();
  return ProviderScope(
    overrides: <Override>[
      catalogProvider.overrideWith((ref) async => catalog),
      appStateProvider.overrideWith(
        (ref) => Stream<AppStateData>.value(_seenAppState()),
      ),
    ],
    child: const FocusTrailApp(),
  );
}

Future<void> _tapTab(
  WidgetTester tester,
  String label, {
  bool settle = true,
}) async {
  await tester.tap(
    find.descendant(
      of: find.byType(BottomNav),
      matching: find.byKey(ValueKey<String>('nav-tab-$label')),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // 基地页有持续的 idle 动效（Ticker），不能使用 pumpAndSettle。
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  testWidgets('4 Tab 切换、正文标题随之变化', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('把专注时长换算成里程'), findsOneWidget);

    await _tapTab(tester, '探索');
    expect(find.byKey(const Key('explore-search-capsule')), findsOneWidget);

    await _tapTab(tester, '足迹');
    expect(find.textContaining('足迹与统计'), findsOneWidget);

    await _tapTab(tester, '基地', settle: false);
    expect(find.text('山行者的基地'), findsOneWidget);
    expect(find.text('标签'), findsOneWidget);
    expect(find.text('书桌·日记'), findsOneWidget);

    // 统一悬浮毛玻璃导航：所有页面均含 BackdropFilter。
    expect(
      find.descendant(
        of: find.byType(BottomNav),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    await _tapTab(tester, '探索');
    expect(
      find.descendant(
        of: find.byType(BottomNav),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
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

    expect(find.text('奇遇明信片册 (0/29)'), findsOneWidget);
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

    await tester.tap(find.byKey(const Key('fullscreen-back')));
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      initialUri,
    );
  });

  testWidgets('底部导航选中态几何与语义随路由更新', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      final Offset homeIndicator = tester.getCenter(
        find.byKey(const ValueKey<String>('nav-indicator-旅程')),
      );
      final Offset homeIcon = tester.getCenter(
        find.byKey(const ValueKey<String>('nav-icon-旅程')),
      );
      expect(homeIndicator.dx, closeTo(homeIcon.dx, 0.5));
      expect(homeIndicator.dy, closeTo(homeIcon.dy, 0.5));
      expect(
        tester.getRect(find.byKey(const ValueKey<String>('nav-label-旅程'))).left,
        greaterThanOrEqualTo(
          tester
              .getRect(find.byKey(const ValueKey<String>('nav-indicator-旅程')))
              .right,
        ),
      );
      expect(
        tester
            .getSemantics(find.byKey(const ValueKey<String>('nav-tab-旅程')))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );

      await _tapTab(tester, '探索');
      expect(
        tester
            .getSemantics(find.byKey(const ValueKey<String>('nav-tab-探索')))
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      expect(
        tester
            .getSemantics(find.byKey(const ValueKey<String>('nav-tab-旅程')))
            .flagsCollection
            .isSelected,
        Tristate.isFalse,
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('平板宽度下应用画框不超过 430dp', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(AppShell)).width, 430);
    expect(tester.getSize(find.byType(BottomNav)).width, 430);
  });
}
