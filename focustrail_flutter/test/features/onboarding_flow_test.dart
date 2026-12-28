import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/features/onboarding/ui/onboarding_flow.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/catalog_fixture.dart';
import '../helpers/sqlite_native.dart';

/// 引导页有常驻的「呼吸」循环动画，`pumpAndSettle` 永远不会停；
/// 这里按固定步长推进，直到条件成立。
Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待条件超时');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// 以 390×844 启动整个 App（未看过引导）。
Future<AppDatabase> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final AppDatabase db = AppDatabase.memory();
  addTearDown(db.close);
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      databaseProvider.overrideWithValue(db),
      catalogProvider.overrideWith((ref) async => loadCatalogFromDisk()),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const FocusTrailApp(),
    ),
  );
  return db;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('Onboarding 7 屏走完：写 hasSeenOnboarding 并落 demo seed', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = await _pumpApp(tester);

    await _pumpUntil(tester, () => find.text('少一点喧嚣，').evaluate().isNotEmpty);
    expect(find.byType(OnboardingFlow), findsOneWidget);

    await tester.tap(find.text('翻开第一页'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('先选一条'), findsOneWidget);

    await tester.tap(find.text('继续'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('一分钟，'), findsOneWidget);

    await tester.tap(find.text('继续'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('离开一下'), findsOneWidget);

    await tester.tap(find.text('继续'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('走过的路'), findsOneWidget);

    await tester.tap(find.text('继续'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('只记路程'), findsOneWidget);

    await tester.tap(find.text('继续'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('第一段旅程'), findsOneWidget);

    await tester.tap(find.text('开始第一段旅程'));
    await _pumpUntil(
      tester,
      () => find.byType(OnboardingFlow).evaluate().isEmpty,
    );

    expect(find.byType(OnboardingFlow), findsNothing);
    expect(find.byKey(const Key('home-settings-entry')), findsOneWidget);

    final AppStateData state = await AppStateRepository(db).get();
    expect(state.hasSeenOnboarding, isTrue);
    expect(await db.select(db.focusSessions).get(), hasLength(16));
    expect(await db.select(db.treks).get(), hasLength(4));
  });

  testWidgets('Onboarding 跳过：任意屏都能直接完成', (WidgetTester tester) async {
    final AppDatabase db = await _pumpApp(tester);

    await _pumpUntil(tester, () => find.text('少一点喧嚣，').evaluate().isNotEmpty);
    await tester.tap(find.text('翻开第一页'));
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('跳过'));
    await _pumpUntil(
      tester,
      () => find.byType(OnboardingFlow).evaluate().isEmpty,
    );

    final AppStateData state = await AppStateRepository(db).get();
    expect(state.hasSeenOnboarding, isTrue);
  });

  testWidgets('Onboarding 返回：回到上一屏，封面再返回停在封面', (WidgetTester tester) async {
    await _pumpApp(tester);

    await _pumpUntil(tester, () => find.text('少一点喧嚣，').evaluate().isNotEmpty);
    await tester.tap(find.text('翻开第一页'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('先选一条'), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is KubaiLineIcon && w.name == 'chevron-left',
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('少一点喧嚣，'), findsOneWidget);
  });

  test('目录资产结构可供 seed 使用', () {
    final TrailCatalog catalog = loadCatalogFromDisk();
    expect(catalog.routes, isNotEmpty);
    expect(catalog.focusTags, hasLength(5));
  });
}
