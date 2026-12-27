import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/services/roam_route_extender.dart';
import 'package:focustrail_flutter/domain/services/roam_walk_generator.dart';

import '../support/roam_fixtures.dart';

void main() {
  final RoamGraph graph = testRoamGraph();
  final RoamRoute base = const RoamWalkGenerator().generate(
    place: testRoamPlace(),
    graph: graph,
    seed: 'extend-seed',
    targetM: 300,
  );

  test('走超延伸：从当前节点继续、保留前缀、不自动折返', () {
    final RoamRoute? extended = const RoamRouteExtender().extend(
      place: testRoamPlace(),
      graph: graph,
      route: base,
      additionalMeters: 400,
    );
    expect(extended, isNotNull);
    expect(extended!.id, base.id);
    expect(extended.distanceM, greaterThan(base.distanceM));
    expect(extended.edgeIds.length, greaterThan(base.edgeIds.length));
    expect(extended.edgeIds.sublist(0, base.edgeIds.length), base.edgeIds);
    expect(extended.nodeIds.sublist(0, base.nodeIds.length), base.nodeIds);
    expect(
      extended.coordinates.sublist(0, base.coordinates.length),
      base.coordinates,
    );
    expect(extended.targetM, base.targetM + 400);

    // 末尾节点有其它可选边时，延伸段第一条边不能是立即回头。
    final String lastNode = base.nodeIds.last;
    final int degree = graph.edges
        .where(
          (RoamEdge e) => e.fromNodeId == lastNode || e.toNodeId == lastNode,
        )
        .length;
    if (degree > 1) {
      expect(extended.edgeIds[base.edgeIds.length], isNot(base.edgeIds.last));
    }

    // 重新规划 encounter：保留旧 POI，且 atM 落在新里程内。
    final Set<String> oldPois = base.encounters
        .map((RoamEncounterSeed e) => e.poiId)
        .toSet();
    final Set<String> newPois = extended.encounters
        .map((RoamEncounterSeed e) => e.poiId)
        .toSet();
    expect(newPois.containsAll(oldPois), isTrue);
    for (final RoamEncounterSeed seed in extended.encounters) {
      expect(seed.atM, lessThanOrEqualTo(extended.distanceM + 1e-6));
    }
  });

  test('延伸确定性：同输入重复延伸结果一致', () {
    final RoamRoute? a = const RoamRouteExtender().extend(
      place: testRoamPlace(),
      graph: graph,
      route: base,
      additionalMeters: 250,
    );
    final RoamRoute? b = const RoamRouteExtender().extend(
      place: testRoamPlace(),
      graph: graph,
      route: base,
      additionalMeters: 250,
    );
    expect(a, b);
  });

  test('延伸边界：非正里程 / 空节点 / 节点不在图中返回 null', () {
    const RoamRouteExtender extender = RoamRouteExtender();
    expect(
      extender.extend(
        place: testRoamPlace(),
        graph: graph,
        route: base,
        additionalMeters: 0,
      ),
      isNull,
    );
    final RoamRoute emptyNodes = base.copyWith(nodeIds: const <String>[]);
    expect(
      extender.extend(
        place: testRoamPlace(),
        graph: graph,
        route: emptyNodes,
        additionalMeters: 100,
      ),
      isNull,
    );
    final RoamRoute missingNode = base.copyWith(
      nodeIds: <String>[...base.nodeIds.take(base.nodeIds.length - 1), 'n999'],
    );
    expect(
      extender.extend(
        place: testRoamPlace(),
        graph: graph,
        route: missingNode,
        additionalMeters: 100,
      ),
      isNull,
    );
  });
}
