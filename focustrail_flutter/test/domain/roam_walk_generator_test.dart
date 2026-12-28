import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/roam_walk_generator.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';

import '../support/roam_fixtures.dart';

void main() {
  const RoamWalkGenerator generator = RoamWalkGenerator();

  group('RoamWalkGenerator 合成图', () {
    test('同 seed 可复现，不同 seed 产生不同路线', () {
      final RoamPlace place = testRoamPlace();
      final RoamGraph graph = testRoamGraph();
      final RoamRoute a = generator.generate(
        place: place,
        graph: graph,
        seed: 'seed-a',
        targetM: 500,
      );
      final RoamRoute b = generator.generate(
        place: place,
        graph: graph,
        seed: 'seed-a',
        targetM: 500,
      );
      expect(a, b);
      expect(a.id, 'roam:test:seed-a');
      expect(a.graphVersion, kRoamGraphVersion);
      expect(a.algorithmVersion, kRoamAlgorithmVersion);
      expect(a.distanceM, greaterThanOrEqualTo(500));
      expect(a.nodeIds.length, a.edgeIds.length + 1);
      expect(a.coordinates.length, greaterThanOrEqualTo(2));
      expect(a.encounters, isNotEmpty);
      expect(
        a.encounters.map((RoamEncounterSeed e) => e.atM).toList(),
        orderedEquals(
          a.encounters.map((RoamEncounterSeed e) => e.atM).toList()..sort(),
        ),
      );

      final Set<String> signatures = <String>{};
      for (final String seed in <String>[
        'seed-a',
        'seed-b',
        'seed-c',
        'seed-d',
      ]) {
        final RoamRoute route = generator.generate(
          place: place,
          graph: graph,
          seed: seed,
          targetM: 500,
        );
        signatures.add(route.edgeIds.join(','));
      }
      expect(signatures.length, greaterThan(1));
    });

    test('不立即回头（死路除外），且不超出目标过多', () {
      final RoamPlace place = testRoamPlace();
      final RoamGraph graph = testRoamGraph();
      final Map<String, RoamEdge> edgeById = graph.edgeById;
      for (final String seed in <String>['a', 'b', 'c', 'd', 'e']) {
        final RoamRoute route = generator.generate(
          place: place,
          graph: graph,
          seed: seed,
          targetM: 700,
        );
        for (int i = 1; i < route.edgeIds.length; i += 1) {
          if (route.edgeIds[i] == route.edgeIds[i - 1]) {
            expect(edgeById[route.edgeIds[i]]!.isDeadEnd, isTrue);
          }
        }
        expect(route.distanceM, greaterThanOrEqualTo(700));
        expect(route.distanceM, lessThan(700 + 112));
      }
    });

    test('从当前节点延伸并保留已走边集合', () {
      final RoamPlace place = testRoamPlace();
      final RoamGraph graph = testRoamGraph();
      final RoamRoute extended = generator.generate(
        place: place,
        graph: graph,
        seed: 'extend',
        targetM: 250,
        currentNodeId: 'n2',
        visitedEdgeIds: const <String>{'e0', 'e1'},
      );
      expect(extended.nodeIds.first, 'n2');
      expect(extended.edgeIds, isNotEmpty);
      expect(extended.distanceM, greaterThanOrEqualTo(250));
      expect(extended.id, 'roam:test:extend');
    });

    test('非法参数抛出 ArgumentError', () {
      final RoamPlace place = testRoamPlace();
      final RoamGraph graph = testRoamGraph();
      expect(
        () => generator.generate(
          place: place,
          graph: graph,
          seed: 'x',
          targetM: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => generator.generate(
          place: place,
          graph: graph,
          seed: 'x',
          targetM: 100,
          startNodeId: 'missing',
        ),
        throwsArgumentError,
      );
      expect(
        () => generator.generate(
          place: place,
          graph: graph,
          seed: 'x',
          targetM: 100,
          currentNodeId: 'missing',
        ),
        throwsArgumentError,
      );
    });
  });

  group('RoamWalkGenerator 真实资产', () {
    final List<RoamPlace> places = loadRoamPlacesFromDisk();

    test('5/45/90 分钟目标里程、边界、连续性与确定性', () {
      for (final RoamPlace place in places) {
        final RoamGraph graph = loadRoamGraphFromDisk(place);
        final Map<String, RoamEdge> edgeById = graph.edgeById;
        for (final int minutes in <int>[5, 45, 90]) {
          final double targetM = minutes * 100.0;
          final String seed = 'test-${place.id}-$minutes';
          final RoamRoute route = generator.generate(
            place: place,
            graph: graph,
            seed: seed,
            targetM: targetM,
          );
          expect(route.id, 'roam:${place.id}:$seed');
          expect(route.placeId, place.id);
          expect(route.seed, seed);
          expect(route.targetM, targetM);
          expect(route.distanceM, greaterThanOrEqualTo(targetM));
          expect(route.nodeIds.length, route.edgeIds.length + 1);
          expect(route.nodeIds.first, isIn(place.startAnchorNodeIds));
          expect(route.coordinates.length, greaterThanOrEqualTo(2));
          expect(route.graphVersion, graph.graphVersion);
          expect(route.algorithmVersion, kRoamAlgorithmVersion);

          for (final LatLngPoint point in route.coordinates) {
            expect(place.contains(point.lat, point.lng), isTrue);
            expect(point.ele, 0);
          }
          for (int i = 1; i < route.coordinates.length; i += 1) {
            final double spacing = haversineMeters(
              route.coordinates[i - 1],
              route.coordinates[i],
            );
            expect(spacing, lessThanOrEqualTo(80.5));
          }
          for (int i = 1; i < route.edgeIds.length; i += 1) {
            if (route.edgeIds[i] == route.edgeIds[i - 1]) {
              expect(edgeById[route.edgeIds[i]]!.isDeadEnd, isTrue);
            }
          }
          for (int i = 1; i < route.encounters.length; i += 1) {
            expect(
              route.encounters[i].atM - route.encounters[i - 1].atM,
              greaterThanOrEqualTo(85),
            );
          }
          for (final RoamEncounterSeed encounter in route.encounters) {
            expect(encounter.atM, lessThanOrEqualTo(route.distanceM + 1e-6));
            expect(encounter.offsetM, lessThanOrEqualTo(50.5));
            expect(encounter.shortLineKey, encounter.category.shortLineKey);
          }

          final RoamRoute again = generator.generate(
            place: place,
            graph: graph,
            seed: seed,
            targetM: targetM,
          );
          expect(again, route);
        }
      }
    });

    test('不同 seed 在真实图上产生不同路线', () {
      final RoamPlace place = places.first;
      final RoamGraph graph = loadRoamGraphFromDisk(place);
      final RoamRoute a = generator.generate(
        place: place,
        graph: graph,
        seed: 'alpha',
        targetM: 4500,
      );
      final RoamRoute b = generator.generate(
        place: place,
        graph: graph,
        seed: 'beta',
        targetM: 4500,
      );
      expect(a.edgeIds, isNot(equals(b.edgeIds)));
    });
  });
}
