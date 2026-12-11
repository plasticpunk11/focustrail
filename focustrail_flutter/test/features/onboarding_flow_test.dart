import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/repositories/app_state_repository.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/features/onboarding/ui/onboarding_flow.dart';

import '../helpers/catalog_fixture.dart';
import '../helpers/sqlite_native.dart';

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
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('Onboarding 3 页走完：写 hasSeenOnboarding 并落 demo seed', (
    WidgetTester tester,
  ) async {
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

    await _pumpUntil(
      tester,
      () => find.text('让每一次专注\n都走在真实的路上').evaluate().isNotEmpty,
    );
    expect(find.byType(OnboardingFlow), findsOneWidget);

    await tester.tap(find.text('继续'));
    await tester.pumpAndSettle();
    expect(find.text('温和的断点保留\n不设焦虑惩罚'), findsOneWidget);

    await tester.tap(find.text('继续'));
    await tester.pumpAndSettle();
    expect(find.text('无需注册与定位\n把山野收进你的基地'), findsOneWidget);

    await tester.tap(find.text('踏上旅程'));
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
    expect(await db.select(db.journalEntries).get(), hasLength(3));
    expect(await db.select(db.tripPhotos).get(), hasLength(4));
  });

  test('目录资产结构可供 seed 使用', () {
    final TrailCatalog catalog = loadCatalogFromDisk();
    expect(catalog.routes, isNotEmpty);
    expect(catalog.focusTags, hasLength(5));
  });
}
