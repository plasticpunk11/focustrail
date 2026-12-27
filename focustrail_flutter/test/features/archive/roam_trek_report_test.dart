import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';
import '../../support/roam_fixtures.dart';

RoamCatalog _roamCatalog() => RoamCatalog(
  places: <RoamPlace>[testRoamPlace()],
  graphs: <String, RoamGraph>{'test': testRoamGraph()},
);

RoamSession _session({String? routeSnapshotJson}) => RoamSession(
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
  ],
  routeSnapshotJson: routeSnapshotJson,
);

String _snapshotJson() => jsonEncode(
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
);

Future<AppHarness> _pumpWithRoamTrek(
  WidgetTester tester, {
  required RoamSession session,
}) async {
  final AppHarness harness = await pumpSeededApp(
    tester,
    overrides: <Override>[
      roamCatalogProvider.overrideWith((Ref ref) async => _roamCatalog()),
    ],
  );
  await harness.db
      .into(harness.db.treks)
      .insert(
        TreksCompanion.insert(
          id: 'trek-roam-1',
          routeId: session.routeId,
          status: TrekStatus.finished.wire,
          walkedMeters: session.distanceM,
          focusSecondsTotal: session.effectiveSeconds,
          distractionCount: 0,
          abandonCount: 0,
          startedAt: session.startedAt,
          updatedAt: session.endedAt,
          finishedAt: Value<String>(session.endedAt),
        ),
      );
  await harness.container.read(focusStoreProvider).saveRoamSession(session);
  harness.container
      .read(overlayControllerProvider.notifier)
      .open(const TrekReportOverlay(trekId: 'trek-roam-1'));
  await tester.pumpAndSettle();
  return harness;
}

void main() {
  setUpAll(configureTestSqlite);

  testWidgets('归档报告通过 roam_sessions 快照解析 roam 路线', (WidgetTester tester) async {
    await _pumpWithRoamTrek(
      tester,
      session: _session(routeSnapshotJson: _snapshotJson()),
    );

    expect(find.text('测试'), findsWidgets);
    final TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.route?.id, 'roam:test:seed-a');
    expect(map.route?.coordinates, hasLength(2));
    expect(map.walkedMeters, closeTo(1200, 1e-6));
  });

  testWidgets('快照缺失时按 seed 与紧凑图重建 roam 路线', (WidgetTester tester) async {
    await _pumpWithRoamTrek(tester, session: _session());

    final TrailMap map = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(map.route?.id, 'roam:test:seed-a');
    expect(map.route?.coordinates.length, greaterThanOrEqualTo(2));
  });
}
