import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/app/app_shell.dart';
import 'package:focustrail_flutter/app/router.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/data/providers_io.dart'
    show databaseProvider;
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/archive/ui/widgets/archive_header.dart';
import 'package:focustrail_flutter/features/journal/ui/diary/diary_detail_view.dart';
import 'package:focustrail_flutter/features/journal/ui/journal_page.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';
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
    expect(find.byType(ArchiveHeader), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ArchiveHeader),
        matching: find.text('足迹'),
      ),
      findsNothing,
    );

    await _tapTab(tester, 'journal');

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

  testWidgets('日记内页覆盖底部 Tab，关闭后回到旅记', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    await _tapTab(tester, 'journal');

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(AppShell)),
    );
    container
        .read(overlayControllerProvider.notifier)
        .open(const DiaryDetailOverlay(diaryId: 'diary-missing'));
    await tester.pumpAndSettle();

    expect(find.byType(DiaryDetailView), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('nav-tab-explore')).hitTestable(),
      findsNothing,
      reason: '日记内页应挡住底部 Tab 的触摸区域',
    );

    container.read(overlayControllerProvider.notifier).closeTop();
    await tester.pumpAndSettle();
    expect(find.byType(DiaryDetailView), findsNothing);
    expect(find.byType(JournalPage), findsOneWidget);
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
        .open(const SettingsOverlay());
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);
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
    expect(find.text('设置'), findsNothing);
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

  testWidgets('结算完成跳转旅记手账路由', (WidgetTester tester) async {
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

              newlyGeneratedJournals: const [],
              newlyCapturedPhotos: const [],
              justFinished: true,
              overflowMeters: 0,
            ),
          ),
        );
    await tester.pumpAndSettle();
    await tester.tap(find.text('打开旅记看看这趟旅程'));
    await tester.pumpAndSettle();

    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    expect(
      container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/journal',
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

  testWidgets('覆盖层打开时底层 Tab 与底栏 inert（不可点 / 不可聚焦 / 无读屏）', (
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
    container
        .read(overlayControllerProvider.notifier)
        .open(const SettingsOverlay());
    await tester.pumpAndSettle();

    final Iterable<ExcludeFocus> focusExclusions = tester
        .widgetList<ExcludeFocus>(
          find.ancestor(
            of: find.byType(BottomNav),
            matching: find.byType(ExcludeFocus),
          ),
        );
    expect(focusExclusions.any((ExcludeFocus e) => e.excluding), isTrue);
    final Iterable<ExcludeSemantics> semanticsExclusions = tester
        .widgetList<ExcludeSemantics>(
          find.ancestor(
            of: find.byType(BottomNav),
            matching: find.byType(ExcludeSemantics),
          ),
        );
    expect(
      semanticsExclusions.any((ExcludeSemantics e) => e.excluding),
      isTrue,
    );
    final Iterable<IgnorePointer> ignorePointers = tester
        .widgetList<IgnorePointer>(
          find.ancestor(
            of: find.byType(BottomNav),
            matching: find.byType(IgnorePointer),
          ),
        );
    expect(ignorePointers.any((IgnorePointer p) => p.ignoring), isTrue);

    container.read(overlayControllerProvider.notifier).closeTop();
    await tester.pumpAndSettle();
    final Iterable<ExcludeFocus> restoredFocus = tester
        .widgetList<ExcludeFocus>(
          find.ancestor(
            of: find.byType(BottomNav),
            matching: find.byType(ExcludeFocus),
          ),
        );
    expect(restoredFocus.any((ExcludeFocus e) => e.excluding), isFalse);
    await _unmountApp(tester);
  });
}
