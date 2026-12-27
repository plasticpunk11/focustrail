import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/router.dart';
import 'package:focustrail_flutter/core/navigation/app_tab.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers_io.dart';
import 'package:focustrail_flutter/data/roam_journal_request.dart';
import 'package:focustrail_flutter/domain/models/journal_models.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_journal.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/services/roam_journal_copy.dart';
import 'package:focustrail_flutter/features/journal/controller/journal_studio_controller.dart';
import 'package:focustrail_flutter/features/journal/ui/studio/journal_studio_page.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/l10n/roam_journal_copy_l10n.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/journal_memory_store.dart';
import '../../helpers/sqlite_native.dart';
import '../../support/roam_fixtures.dart';
import 'journal_test_harness.dart';

RoamSession _roamSession({String placeId = 'test'}) => RoamSession(
  id: 'roam-sess-1',
  routeId: 'roam:$placeId:seed-a',
  placeId: placeId,
  seed: 'seed-a',
  graphVersion: kRoamGraphVersion,
  algorithmVersion: kRoamAlgorithmVersion,
  startedAt: '2026-12-27T02:00:00.000Z',
  endedAt: '2026-12-27T02:15:00.000Z',
  distanceM: 1200,
  effectiveSeconds: 900,
  durationMinutes: 15,
  timerMode: 'countdown',
  encounters: <RoamEncounter>[
    RoamEncounter(
      poiId: 'p0',
      name: '咖啡店',
      category: RoamPoiCategory.cafe,
      atM: 200,
      atSeconds: 120,
      triggeredAt: DateTime.utc(2026, 12, 27, 2, 2),
    ),
  ],
);

void main() {
  setUpAll(configureTestSqlite);

  group('roamJournalCopy', () {
    for (final Locale locale in const <Locale>[
      Locale('zh'),
      Locale('en'),
      Locale('ja'),
      Locale('zh', 'Hant'),
    ]) {
      test('${locale.toLanguageTag()} 模板与类别齐全', () {
        final AppLocalizations l10n = lookupAppLocalizations(locale);
        final RoamJournalCopy copy = roamJournalCopy(l10n);
        expect(copy.titleTemplate, contains('{place}'));
        expect(copy.openingTemplate, contains('{place}'));
        expect(copy.openingTemplate, contains('{timeOfDay}'));
        expect(copy.closingTemplates, hasLength(4));
        expect(copy.noEncounterLine, isNotEmpty);
        expect(copy.timeOfDayLabels.keys, hasLength(4));
        expect(copy.categoryLabels.keys, hasLength(12));
        for (final RoamPoiCategory category in RoamPoiCategory.values) {
          expect(
            copy.templatesFor(category),
            hasLength(3),
            reason: '${locale.toLanguageTag()} ${category.wire}',
          );
          for (final String template in copy.templatesFor(category)) {
            expect(template, contains('{name}'));
          }
        }
        expect(copy.routeDistanceLabel('1.2'), contains('1.2'));
        expect(copy.totalDistanceLabel('1.2', 3), contains('3'));
        expect(copy.ticketTitleTemplate, contains('{region}'));
      });
    }
  });

  group('JournalStudioController.startWithRoam', () {
    test('生成漫游手账 TripData 并写入 roam 快照', () async {
      final MemoryJournalStore store = MemoryJournalStore();
      final RoamCatalog roamCatalog = RoamCatalog(
        places: <RoamPlace>[testRoamPlace()],
        graphs: <String, RoamGraph>{'test': testRoamGraph()},
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          ...journalProviderOverrides(store),
          roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
        ],
      );
      addTearDown(container.dispose);

      final JournalStudioController controller = container.read(
        journalStudioControllerProvider.notifier,
      );
      await controller.startWithRoam(_roamSession());

      final state = controller.currentState;
      expect(state, isNotNull);
      final trip = state!.editor.trip;
      expect(trip.id, 'roam:test:seed-a');
      expect(trip.title, contains('测试'));
      expect(trip.editorialProse, contains('咖啡店'));
      expect(trip.roam, isA<RoamJournalSnapshot>());
      expect(trip.roam!.placeId, 'test');
      expect(trip.roam!.encounters, hasLength(1));
      expect(state.editor.elements, isNotEmpty);

      await controller.flushDraft();
      expect(await store.getDraft(), isNotNull);
    });

    test('未知地点不改变状态', () async {
      final MemoryJournalStore store = MemoryJournalStore();
      final RoamCatalog roamCatalog = RoamCatalog(
        places: <RoamPlace>[testRoamPlace()],
        graphs: <String, RoamGraph>{'test': testRoamGraph()},
      );
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          ...journalProviderOverrides(store),
          roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
        ],
      );
      addTearDown(container.dispose);

      final JournalStudioController controller = container.read(
        journalStudioControllerProvider.notifier,
      );
      await controller.startWithRoam(_roamSession(placeId: 'missing'));
      expect(controller.currentState, isNull);
    });
  });

  testWidgets('旅记页监听漫游手账请求并打开创作台', (WidgetTester tester) async {
    final RoamCatalog roamCatalog = RoamCatalog(
      places: <RoamPlace>[testRoamPlace()],
      graphs: <String, RoamGraph>{'test': testRoamGraph()},
    );
    final AppHarness harness = await pumpSeededApp(
      tester,
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
      ],
    );
    harness.container.read(routerProvider).go(AppTab.journal.path);
    await tester.pumpAndSettle();

    harness.container.read(roamJournalRequestProvider.notifier).state =
        _roamSession();
    await tester.pumpAndSettle();

    expect(find.byType(JournalStudioPage), findsOneWidget);
    final JournalStudioController controller = harness.container.read(
      journalStudioControllerProvider.notifier,
    );
    expect(controller.currentState?.editor.trip.roam, isNotNull);
  });

  test('保存漫游手账后回写 roam_sessions.journalPageId', () async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final RoamCatalog roamCatalog = RoamCatalog(
      places: <RoamPlace>[testRoamPlace()],
      graphs: <String, RoamGraph>{'test': testRoamGraph()},
    );
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((Ref ref) async => journalTestCatalog()),
        roamCatalogProvider.overrideWith((Ref ref) async => roamCatalog),
      ],
    );
    addTearDown(container.dispose);

    final RoamSession session = _roamSession();
    await container.read(focusStoreProvider).saveRoamSession(session);
    final JournalStudioController controller = container.read(
      journalStudioControllerProvider.notifier,
    );
    await controller.startWithRoam(session);
    final SavedJournalPage? saved = await controller.save();
    expect(saved, isNotNull);

    final List<RoamSession> sessions = await container
        .read(focusStoreProvider)
        .watchRoamSessions()
        .first;
    expect(sessions, hasLength(1));
    expect(sessions.single.journalPageId, saved!.id);
  });
}
