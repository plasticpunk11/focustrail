import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_session_spec.dart';
import 'package:focustrail_flutter/domain/services/roam_session_planner.dart';
import 'package:focustrail_flutter/domain/services/roam_session_restorer.dart';

import '../support/roam_fixtures.dart';

DepartureConfig _config() => const DepartureConfig(
  durationMinutes: 15,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: AmbientMixLevels(),
  focusModeSync: false,
  demoSpeedMultiplier: 60,
);

ActiveFocusSnapshot _snapshotFor(
  RoamSessionSpec spec, {
  String? routeSnapshotJson,
  bool includeRouteSnapshot = true,
}) => ActiveFocusSnapshot(
  routeId: spec.routeId,
  config: spec.config,
  sessionStartedAtIso: '2026-12-27T10:00:00.000Z',
  effectiveSeconds: 120,
  pauseSeconds: 0,
  distractSeconds: 0,
  distractCount: 0,
  savedAtMs: 1000,
  placeId: spec.placeId,
  seed: spec.seed,
  graphVersion: spec.graphVersion,
  algorithmVersion: spec.algorithmVersion,
  roamWalkedMeters: 200,
  currentNodeId: spec.roamRoute.nodeIds.last,
  visitedEdgeIds: spec.roamRoute.edgeIds,
  encounters: const [],
  routeSnapshotJson: includeRouteSnapshot
      ? (routeSnapshotJson ?? spec.routeSnapshotJson)
      : null,
);

void main() {
  final RoamSessionSpec spec = const RoamSessionPlanner().plan(
    place: testRoamPlace(),
    graph: testRoamGraph(),
    config: _config(),
    seed: 'restore-seed',
  );

  test('恢复：优先使用快照里存下的路线坐标与 encounter', () {
    final ActiveFocusSnapshot snapshot = _snapshotFor(spec);
    final RoamSessionSpec? restored = const RoamSessionRestorer().restore(
      place: testRoamPlace(),
      graph: testRoamGraph(),
      snapshot: snapshot,
    );
    expect(restored, isNotNull);
    expect(restored!.routeId, spec.routeId);
    expect(restored.placeId, spec.placeId);
    expect(restored.seed, spec.seed);
    expect(restored.roamRoute.coordinates, spec.roamRoute.coordinates);
    expect(restored.roamRoute.encounters, spec.roamRoute.encounters);
    expect(restored.route.id, spec.route.id);
    expect(restored.route.coordinates, spec.route.coordinates);
    expect(restored.targetMeters, spec.targetMeters);
    expect(restored.config, spec.config);
  });

  test('恢复：图版本变化时用存下的路线坐标兜底', () {
    final RoamGraph changed = RoamGraph(
      placeId: testRoamGraph().placeId,
      graphVersion: 'roam-graph-v999',
      nodes: testRoamGraph().nodes,
      edges: testRoamGraph().edges,
      pois: testRoamGraph().pois,
      startNodeIds: testRoamGraph().startNodeIds,
    );
    final RoamSessionSpec? restored = const RoamSessionRestorer().restore(
      place: testRoamPlace(),
      graph: changed,
      snapshot: _snapshotFor(spec),
    );
    expect(restored, isNotNull);
    expect(restored!.roamRoute.coordinates, spec.roamRoute.coordinates);
    expect(restored.roamRoute.graphVersion, spec.graphVersion);
  });

  test('恢复：无路线快照时按 seed 与当前图确定性重建', () {
    final RoamSessionSpec? restored = const RoamSessionRestorer().restore(
      place: testRoamPlace(),
      graph: testRoamGraph(),
      snapshot: _snapshotFor(spec, includeRouteSnapshot: false),
    );
    expect(restored, isNotNull);
    expect(restored!.roamRoute.coordinates, spec.roamRoute.coordinates);
    expect(restored.roamRoute.encounters, spec.roamRoute.encounters);
  });

  test('恢复：无路线快照且无图 / 快照损坏时返回 null 或回退重建', () {
    final ActiveFocusSnapshot noRoute = _snapshotFor(
      spec,
      includeRouteSnapshot: false,
    );
    expect(
      const RoamSessionRestorer().restore(
        place: testRoamPlace(),
        graph: null,
        snapshot: noRoute,
      ),
      isNull,
    );

    final ActiveFocusSnapshot broken = _snapshotFor(
      spec,
      routeSnapshotJson: 'not-json',
    );
    expect(
      const RoamSessionRestorer().restore(
        place: testRoamPlace(),
        graph: null,
        snapshot: broken,
      ),
      isNull,
    );
    final RoamSessionSpec? rebuilt = const RoamSessionRestorer().restore(
      place: testRoamPlace(),
      graph: testRoamGraph(),
      snapshot: broken,
    );
    expect(rebuilt, isNotNull);
    expect(rebuilt!.roamRoute.coordinates, spec.roamRoute.coordinates);
  });

  test('恢复：非漫游 routeId / 地点不匹配返回 null', () {
    final ActiveFocusSnapshot nonRoam = ActiveFocusSnapshot(
      routeId: 'wugongshan-classic',
      config: _config(),
      sessionStartedAtIso: '2026-12-27T10:00:00.000Z',
      effectiveSeconds: 60,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      savedAtMs: 1000,
    );
    expect(
      const RoamSessionRestorer().restore(
        place: testRoamPlace(),
        graph: testRoamGraph(),
        snapshot: nonRoam,
      ),
      isNull,
    );

    final ActiveFocusSnapshot otherPlace = _snapshotFor(
      spec,
    ).copyWith(routeId: 'roam:other:seed');
    expect(
      const RoamSessionRestorer().restore(
        place: testRoamPlace(),
        graph: testRoamGraph(),
        snapshot: otherPlace,
      ),
      isNull,
    );
  });

  test('快照 JSON 往返保留漫游字段', () {
    final ActiveFocusSnapshot snapshot = _snapshotFor(
      spec,
    ).copyWith(encounters: const []);
    final Map<String, dynamic> json = snapshot.toJson();
    final ActiveFocusSnapshot decoded = ActiveFocusSnapshot.fromJson(
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
    );
    expect(decoded, snapshot);
    expect(decoded.isRoam, isTrue);
    expect(decoded.placeId, 'test');
    expect(decoded.seed, 'restore-seed');
    expect(decoded.routeSnapshotJson, isNotNull);
    expect(decoded.visitedEdgeIds, spec.roamRoute.edgeIds);
  });
}
