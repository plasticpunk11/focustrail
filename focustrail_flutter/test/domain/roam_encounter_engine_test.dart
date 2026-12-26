import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/roam_encounter_engine.dart';

import '../support/roam_fixtures.dart';

RoamEncounterSeed _seed(
  String id,
  double atM, {
  RoamPoiCategory category = RoamPoiCategory.cafe,
}) => RoamEncounterSeed(
  poiId: id,
  name: id,
  category: category,
  atM: atM,
  lat: 0,
  lng: 0,
  offsetM: 0,
  shortLineKey: category.shortLineKey,
);

void main() {
  group('RoamEncounterPlanner', () {
    test('按路线边序列吸附 POI，保持 85m 间距与类别多样', () {
      final RoamGraph graph = testRoamGraph();
      final RoamRoute route = const RoamRoute(
        id: 'roam:test:plan',
        placeId: 'test',
        seed: 'plan',
        targetM: 500,
        coordinates: <LatLngPoint>[
          LatLngPoint(lat: 0, lng: 0, ele: 0),
          LatLngPoint(lat: 0, lng: 0.001, ele: 0),
          LatLngPoint(lat: 0.001, lng: 0.001, ele: 0),
          LatLngPoint(lat: 0.001, lng: 0, ele: 0),
          LatLngPoint(lat: 0, lng: 0, ele: 0),
        ],
        distanceM: 444.8,
        edgeIds: <String>['e0', 'e1', 'e2', 'e3'],
        nodeIds: <String>['n0', 'n1', 'n2', 'n3', 'n0'],
        encounters: <RoamEncounterSeed>[],
      );
      final List<RoamEncounterSeed> seeds = const RoamEncounterPlanner().plan(
        graph: graph,
        route: route,
      );
      expect(seeds.map((RoamEncounterSeed s) => s.poiId).toList(), <String>[
        'p0',
        'p1',
        'p2',
        'p3',
      ]);
      expect(seeds.map((RoamEncounterSeed s) => s.category).toSet().length, 4);
      for (int i = 1; i < seeds.length; i += 1) {
        expect(seeds[i].atM - seeds[i - 1].atM, greaterThanOrEqualTo(85));
      }
      for (final RoamEncounterSeed seed in seeds) {
        expect(seed.offsetM, lessThanOrEqualTo(35));
        expect(seed.shortLineKey, seed.category.shortLineKey);
      }
    });

    test('反向走边时 atM 仍沿路线递增', () {
      final RoamGraph graph = testRoamGraph();
      final RoamRoute route = const RoamRoute(
        id: 'roam:test:reverse',
        placeId: 'test',
        seed: 'reverse',
        targetM: 200,
        coordinates: <LatLngPoint>[
          LatLngPoint(lat: 0, lng: 0.001, ele: 0),
          LatLngPoint(lat: 0, lng: 0, ele: 0),
        ],
        distanceM: 111.2,
        edgeIds: <String>['e0'],
        nodeIds: <String>['n1', 'n0'],
        encounters: <RoamEncounterSeed>[],
      );
      final List<RoamEncounterSeed> seeds = const RoamEncounterPlanner().plan(
        graph: graph,
        route: route,
      );
      expect(seeds.length, 1);
      expect(seeds.single.poiId, 'p0');
      expect(seeds.single.atM, closeTo(55.6, 0.5));
    });

    test('没有 POI 的路线返回空列表', () {
      final RoamGraph graph = testRoamGraph();
      final RoamRoute route = const RoamRoute(
        id: 'roam:test:empty',
        placeId: 'test',
        seed: 'empty',
        targetM: 100,
        coordinates: <LatLngPoint>[
          LatLngPoint(lat: 0, lng: 0, ele: 0),
          LatLngPoint(lat: 0, lng: 0.001, ele: 0),
        ],
        distanceM: 111.2,
        edgeIds: <String>['e0'],
        nodeIds: <String>['n0', 'n1'],
        encounters: <RoamEncounterSeed>[],
      );
      final RoamGraph noPoi = RoamGraph(
        placeId: graph.placeId,
        graphVersion: graph.graphVersion,
        nodes: graph.nodes,
        edges: graph.edges
            .map(
              (RoamEdge e) => RoamEdge(
                id: e.id,
                fromNodeId: e.fromNodeId,
                toNodeId: e.toNodeId,
                geometry: e.geometry,
                lengthM: e.lengthM,
                roadClass: e.roadClass,
                streetName: e.streetName,
                poiIds: const <String>[],
                scenicWeight: e.scenicWeight,
                isDeadEnd: e.isDeadEnd,
                isBridge: e.isBridge,
              ),
            )
            .toList(growable: false),
        pois: const <RoamPoi>[],
        startNodeIds: graph.startNodeIds,
      );
      expect(
        const RoamEncounterPlanner().plan(graph: noPoi, route: route),
        isEmpty,
      );
    });
  });

  group('RoamEncounterEngine', () {
    test('按里程触发、80m 冷却、去重与恢复', () {
      const RoamEncounterEngine engine = RoamEncounterEngine();
      final List<RoamEncounterSeed> seeds = <RoamEncounterSeed>[
        _seed('a', 50),
        _seed('b', 140),
        _seed('c', 240),
        _seed('d', 340),
      ];
      final Set<String> triggered = <String>{};
      final DateTime now = DateTime.utc(2026, 12, 27, 8);
      expect(
        engine.evaluate(
          seeds: seeds,
          walkedMeters: 40,
          effectiveSeconds: 24,
          triggeredPoiIds: triggered,
          now: now,
        ),
        isEmpty,
      );
      final List<RoamEncounter> first = engine.evaluate(
        seeds: seeds,
        walkedMeters: 100,
        effectiveSeconds: 60,
        triggeredPoiIds: triggered,
        now: now,
      );
      expect(first.map((RoamEncounter e) => e.poiId).toList(), <String>['a']);
      expect(first.single.atSeconds, closeTo(30, 1e-9));
      expect(first.single.triggeredAt, now);

      // b 在 140m，但还没走到。
      final List<RoamEncounter> second = engine.evaluate(
        seeds: seeds,
        walkedMeters: 120,
        effectiveSeconds: 72,
        triggeredPoiIds: triggered,
        lastTriggeredAtMeters: 50,
        lastTriggeredAtSeconds: 30,
        now: now,
      );
      expect(second, isEmpty);

      final List<RoamEncounter> third = engine.evaluate(
        seeds: seeds,
        walkedMeters: 240,
        effectiveSeconds: 144,
        triggeredPoiIds: triggered,
        lastTriggeredAtMeters: 50,
        lastTriggeredAtSeconds: 30,
        now: now,
      );
      expect(third.map((RoamEncounter e) => e.poiId).toList(), <String>[
        'b',
        'c',
      ]);
      expect(triggered, <String>{'a', 'b', 'c'});

      final List<RoamEncounter> repeat = engine.evaluate(
        seeds: seeds,
        walkedMeters: 240,
        effectiveSeconds: 144,
        triggeredPoiIds: triggered,
        lastTriggeredAtMeters: 240,
        lastTriggeredAtSeconds: 144,
        now: now,
      );
      expect(repeat, isEmpty);

      expect(engine.restoreTriggered(seeds: seeds, walkedMeters: 240), <String>{
        'a',
        'b',
        'c',
      });
    });

    test('45s 冷却独立生效（高步速场景）', () {
      const RoamEncounterEngine engine = RoamEncounterEngine(
        minGapMeters: 0,
        minGapSeconds: 45,
        metersPerMinute: 200,
      );
      final List<RoamEncounterSeed> seeds = <RoamEncounterSeed>[
        _seed('a', 100),
        _seed('b', 180),
        _seed('c', 260),
      ];
      final Set<String> triggered = <String>{};
      final List<RoamEncounter> result = engine.evaluate(
        seeds: seeds,
        walkedMeters: 300,
        effectiveSeconds: 90,
        triggeredPoiIds: triggered,
        now: DateTime.utc(2026),
      );
      // a=30s, b=54s（差 24s，冷却），c=78s（距 a 48s，可触发）。
      expect(result.map((RoamEncounter e) => e.poiId).toList(), <String>[
        'a',
        'c',
      ]);
    });

    test('effectiveSeconds 未到 atSeconds 时不触发', () {
      const RoamEncounterEngine engine = RoamEncounterEngine();
      final Set<String> triggered = <String>{};
      final List<RoamEncounter> result = engine.evaluate(
        seeds: <RoamEncounterSeed>[_seed('a', 100)],
        walkedMeters: 100,
        effectiveSeconds: 10,
        triggeredPoiIds: triggered,
        now: DateTime.utc(2026),
      );
      expect(result, isEmpty);
      expect(triggered, isEmpty);
    });
  });
}
