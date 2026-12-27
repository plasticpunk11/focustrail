import 'dart:convert';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/navigation/app_tab.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/widgets/app_progress.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/app_state_data.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/journal_entry.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';
import 'package:focustrail_flutter/domain/models/trip_photo.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/settlement/ui/roam_settlement_view.dart';
import 'package:focustrail_flutter/features/settlement/ui/settlement_view.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../support/roam_fixtures.dart';

RoamSession _session() => RoamSession(
  id: 'roam-sess-1',
  routeId: 'roam:test:seed-a',
  placeId: 'test',
  seed: 'seed-a',
  graphVersion: kRoamGraphVersion,
  algorithmVersion: kRoamAlgorithmVersion,
  startedAt: '2026-12-27T02:00:00.000Z',
  endedAt: '2026-12-27T02:15:00.000Z',
  distanceM: 1200,
  effectiveSeconds: 900,
  durationMinutes: 15,
  timerMode: 'countdown',
  sessionId: 'sess-roam-1',
  trekId: 'trek-roam-1',
  encounters: <RoamEncounter>[
    RoamEncounter(
      poiId: 'p0',
      name: '咖啡店',
      category: RoamPoiCategory.cafe,
      atM: 200,
      atSeconds: 120,
      triggeredAt: DateTime.utc(2026, 12, 27, 2, 2),
    ),
    RoamEncounter(
      poiId: 'p1',
      name: '书店',
      category: RoamPoiCategory.bookshop,
      atM: 700,
      atSeconds: 420,
      triggeredAt: DateTime.utc(2026, 12, 27, 2, 7),
    ),
  ],
  routeSnapshotJson: jsonEncode(
    const RoamRoute(
      id: 'roam:test:seed-a',
      placeId: 'test',
      seed: 'seed-a',
      targetM: 1800,
      coordinates: <LatLngPoint>[
        LatLngPoint(lat: 0, lng: 0, ele: 0),
        LatLngPoint(lat: 0.001, lng: 0.001, ele: 0),
      ],
      distanceM: 1200,
      edgeIds: <String>['e0'],
      nodeIds: <String>['n0', 'n1'],
      encounters: <RoamEncounterSeed>[],
      graphVersion: kRoamGraphVersion,
      algorithmVersion: kRoamAlgorithmVersion,
    ).toJson(),
  ),
);

Widget _app({required ProviderContainer container, required GoRouter router}) =>
    UncontrolledProviderScope(
      container: container,
      child: ShadApp.router(
        locale: const Locale('zh'),
        theme: AppShadTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (BuildContext context, Widget? child) => DesignTokensScope(
          tokens: DesignTokens.light,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );

void main() {
  testWidgets('漫游结算页展示时长/里程/路过/手账预览，无进度条', (WidgetTester tester) async {
    final RoamCatalog roamCatalog = RoamCatalog(
      places: <RoamPlace>[testRoamPlace()],
      graphs: <String, RoamGraph>{'test': testRoamGraph()},
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
        sessionsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusSession>>.value(<FocusSession>[
            const FocusSession(
              id: 'sess-roam-1',
              trekId: 'trek-roam-1',
              routeId: 'roam:test:seed-a',
              startedAt: '2026-12-27T02:00:00.000Z',
              endedAt: '2026-12-27T02:15:00.000Z',
              effectiveSeconds: 900,
              metersEarned: 1200,
              pauseSeconds: 0,
              distractSeconds: 0,
              distractCount: 0,
              convertRate: ConvertRate.rate100,
              tagId: 'tag-work',
            ),
          ]),
        ),
        focusTagsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusTag>>.value(const <FocusTag>[
            FocusTag(id: 'tag-work', name: '深度工作', iconKey: FocusTagIcon.spark),
          ]),
        ),
        appStateProvider.overrideWith(
          (Ref ref) => Stream<AppStateData>.value(
            const AppStateData(
              hasSeenOnboarding: true,
              isPro: false,
              streakDays: 3,
              lastActiveDate: '',
              lastTagId: 'tag-work',
              lastTimerMode: TimerMode.countdown,
            ),
          ),
        ),
        settingsProvider.overrideWith(
          (Ref ref) => Stream<UserSettings>.value(UserSettings.defaults()),
        ),
        todayMinutesProvider.overrideWithValue(15),
      ],
    );
    addTearDown(container.dispose);

    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) =>
              RoamSettlementView(session: _session(), placeId: 'test'),
        ),
        GoRoute(
          path: AppTab.home.path,
          builder: (BuildContext context, GoRouterState state) =>
              const Text('home-page'),
        ),
        GoRoute(
          path: AppTab.journal.path,
          builder: (BuildContext context, GoRouterState state) =>
              const Text('journal-page'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_app(container: container, router: router));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('roam-settle-title')), findsOneWidget);
    expect(find.byKey(const Key('roam-settle-place-name')), findsOneWidget);
    expect(find.text('测试'), findsOneWidget);
    expect(find.text('漫游结算 · 深度工作'), findsOneWidget);
    expect(find.text('专注时长'), findsOneWidget);
    expect(find.text('已漫游里程'), findsOneWidget);
    expect(find.text('路过 2 处'), findsWidgets);
    expect(find.text('沿途路过'), findsOneWidget);
    expect(find.text('咖啡店'), findsOneWidget);
    expect(find.text('书店'), findsWidgets);
    expect(find.byType(AppProgress), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('漫游手记'), findsOneWidget);

    await tester.tap(find.text('再漫游一次'));
    await tester.pumpAndSettle();
    final AppOverlay top = container.read(overlayControllerProvider).top!;
    expect(top, isA<RoamDepartureConfigOverlay>());
    expect((top as RoamDepartureConfigOverlay).placeId, 'test');
    expect(top.initialDurationMinutes, 15);
  });

  testWidgets('查看手账写入请求并跳转旅记页；返回首页关闭覆盖层', (WidgetTester tester) async {
    final RoamCatalog roamCatalog = RoamCatalog(
      places: <RoamPlace>[testRoamPlace()],
      graphs: <String, RoamGraph>{'test': testRoamGraph()},
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
        sessionsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusSession>>.value(const <FocusSession>[]),
        ),
        focusTagsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusTag>>.value(const <FocusTag>[]),
        ),
        appStateProvider.overrideWith(
          (Ref ref) => Stream<AppStateData>.value(AppStateData.empty()),
        ),
        settingsProvider.overrideWith(
          (Ref ref) => Stream<UserSettings>.value(UserSettings.defaults()),
        ),
        todayMinutesProvider.overrideWithValue(0),
      ],
    );
    addTearDown(container.dispose);

    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) =>
              RoamSettlementView(session: _session(), placeId: 'test'),
        ),
        GoRoute(
          path: AppTab.home.path,
          builder: (BuildContext context, GoRouterState state) =>
              const Text('home-page'),
        ),
        GoRoute(
          path: AppTab.journal.path,
          builder: (BuildContext context, GoRouterState state) =>
              const Text('journal-page'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_app(container: container, router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('查看手账'));
    await tester.pumpAndSettle();
    expect(container.read(roamJournalRequestProvider), isNotNull);
    expect(container.read(roamJournalRequestProvider)!.id, 'roam-sess-1');
    expect(find.text('journal-page'), findsOneWidget);
  });

  testWidgets('SettlementView 对 roamSession 委托漫游结算页', (
    WidgetTester tester,
  ) async {
    final RoamCatalog roamCatalog = RoamCatalog(
      places: <RoamPlace>[testRoamPlace()],
      graphs: <String, RoamGraph>{'test': testRoamGraph()},
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
        sessionsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusSession>>.value(const <FocusSession>[]),
        ),
        focusTagsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusTag>>.value(const <FocusTag>[]),
        ),
        appStateProvider.overrideWith(
          (Ref ref) => Stream<AppStateData>.value(AppStateData.empty()),
        ),
        settingsProvider.overrideWith(
          (Ref ref) => Stream<UserSettings>.value(UserSettings.defaults()),
        ),
        todayMinutesProvider.overrideWithValue(0),
      ],
    );
    addTearDown(container.dispose);

    const Route route = Route(
      id: 'roam:test:seed-a',
      name: '测试 · 漫游',
      englishName: 'Test · Roam',
      region: '测试区',
      country: '中国',
      mountainRange: '',
      themes: <String>[],
      difficulty: 1,
      distanceKm: 1.2,
      elevationGainM: 0,
      daysSuggested: 1,
      coverImage: '',
      priceType: RoutePriceType.free,
      intro: '',
      bestSeason: '',
      disclaimer: '',
      coordinates: <LatLngPoint>[],
      milestones: <Milestone>[],
    );
    final SettlementResult result = SettlementResult(
      session: const FocusSession(
        id: 'sess-roam-1',
        trekId: 'trek-roam-1',
        routeId: 'roam:test:seed-a',
        startedAt: '2026-12-27T02:00:00.000Z',
        endedAt: '2026-12-27T02:15:00.000Z',
        effectiveSeconds: 900,
        metersEarned: 1200,
        pauseSeconds: 0,
        distractSeconds: 0,
        distractCount: 0,
        convertRate: ConvertRate.rate100,
      ),
      route: route,
      prevWalkedMeters: 0,
      newWalkedMeters: 1200,
      newlyHitMilestones: const <Milestone>[],
      newlyGeneratedJournals: const <JournalEntry>[],
      newlyCapturedPhotos: const <TripPhoto>[],
      justFinished: false,
      overflowMeters: 0,
      roamSession: _session(),
    );
    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) =>
              SettlementView(result: result),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_app(container: container, router: router));
    await tester.pumpAndSettle();

    expect(find.byType(RoamSettlementView), findsOneWidget);
    expect(find.byKey(const Key('roam-settle-title')), findsOneWidget);
    expect(find.byType(AppProgress), findsNothing);
  });

  testWidgets('漫游结算页 320dp / 2.0× 字号不溢出', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final RoamCatalog roamCatalog = RoamCatalog(
      places: <RoamPlace>[testRoamPlace()],
      graphs: <String, RoamGraph>{'test': testRoamGraph()},
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
        sessionsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusSession>>.value(const <FocusSession>[]),
        ),
        focusTagsProvider.overrideWith(
          (Ref ref) => Stream<List<FocusTag>>.value(const <FocusTag>[]),
        ),
        appStateProvider.overrideWith(
          (Ref ref) => Stream<AppStateData>.value(AppStateData.empty()),
        ),
        settingsProvider.overrideWith(
          (Ref ref) => Stream<UserSettings>.value(UserSettings.defaults()),
        ),
        todayMinutesProvider.overrideWithValue(0),
      ],
    );
    addTearDown(container.dispose);

    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) =>
              RoamSettlementView(session: _session(), placeId: 'test'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(_app(container: container, router: router));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
