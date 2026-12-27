import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/roam_encounter_engine.dart';
import 'package:focustrail_flutter/domain/services/roam_random.dart';
import 'package:focustrail_flutter/domain/services/roam_route_resolver.dart';
import 'package:focustrail_flutter/domain/services/roam_walk_generator.dart';

import '../support/roam_fixtures.dart';

Map<String, dynamic> _roundTrip(Map<String, dynamic> value) =>
    (jsonDecode(jsonEncode(value)) as Map).cast<String, dynamic>();

void main() {
  group('漫游模型值语义与 JSON 分支', () {
    test('RoamNode 相等性与 hashCode', () {
      const RoamNode a = RoamNode(id: 'n0', lat: 1, lng: 2);
      const RoamNode b = RoamNode(id: 'n0', lat: 1, lng: 2);
      const RoamNode c = RoamNode(id: 'n1', lat: 1, lng: 2);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
      expect(a == 'n0', isFalse);
    });

    test('RoamPoi 缺省字段、toJson 与相等性', () {
      final RoamPoi minimal = RoamPoi.fromJson(<String, dynamic>{
        'id': 'p0',
        'name': '咖啡店',
        'cat': 'cafe',
        'lat': 0.0,
        'lng': 0.0005,
      });
      expect(minimal.nameEn, isNull);
      expect(minimal.shortLineKey, 'roamShortCafe');
      expect(minimal.toJson().containsKey('nameEn'), isFalse);

      final RoamPoi named = RoamPoi.fromJson(<String, dynamic>{
        'id': 'p1',
        'name': '书店',
        'nameEn': 'Bookshop',
        'cat': 'bookshop',
        'lat': 0.0005,
        'lng': 0.001,
        'line': 'roamShortCustom',
      });
      expect(named.nameEn, 'Bookshop');
      expect(named.shortLineKey, 'roamShortCustom');
      expect(named.toJson()['nameEn'], 'Bookshop');

      final RoamPoi sameName = RoamPoi.fromJson(<String, dynamic>{
        'id': 'p2',
        'name': 'Cafe',
        'nameEn': 'Cafe',
        'cat': 'cafe',
        'lat': 0.0,
        'lng': 0.0,
      });
      expect(sameName.toJson().containsKey('nameEn'), isFalse);

      final RoamPoi roundTrip = RoamPoi.fromJson(_roundTrip(minimal.toJson()));
      expect(roundTrip, minimal);
      expect(roundTrip.hashCode, minimal.hashCode);
      expect(minimal, isNot(named));
    });

    test('RoamEdge 缺省字段、方向几何与相等性', () {
      final String geom = encodeRoamPolylineForTest(const <LatLngPoint>[
        LatLngPoint(lat: 0, lng: 0, ele: 0),
        LatLngPoint(lat: 0, lng: 0.001, ele: 0),
      ]);
      final Map<String, dynamic> edgeJson = <String, dynamic>{
        'id': 'e0',
        'from': 0,
        'to': 1,
        'geom': geom,
        'len': 111.2,
        'road': 'footway',
        'scenic': 1.0,
      };
      final RoamEdge minimal = RoamEdge.fromJson(edgeJson);
      expect(minimal.fromNodeId, 'n0');
      expect(minimal.toNodeId, 'n1');
      expect(minimal.streetName, isNull);
      expect(minimal.poiIds, isEmpty);
      expect(minimal.isDeadEnd, isFalse);
      expect(minimal.isBridge, isFalse);
      expect(minimal.geometry, hasLength(2));

      final RoamEdge full = RoamEdge.fromJson(<String, dynamic>{
        ...edgeJson,
        'name': '测试路',
        'pois': <String>['p0'],
        'dead': true,
        'bridge': true,
      });
      expect(full.streetName, '测试路');
      expect(full.poiIds, <String>['p0']);
      expect(full.isDeadEnd, isTrue);
      expect(full.isBridge, isTrue);
      expect(full.otherNodeId('n0'), 'n1');
      expect(full.otherNodeId('n1'), 'n0');
      expect(full.geometryFrom('n0').first.lng, 0);
      expect(full.geometryFrom('n1').first.lng, 0.001);

      final RoamEdge roundTrip = RoamEdge.fromJson(_roundTrip(edgeJson));
      expect(roundTrip, minimal);
      expect(roundTrip.hashCode, minimal.hashCode);
      expect(minimal, isNot(full));
    });

    test('RoamGraph 缺省字段、相等性与 polyline 截断', () {
      final String geom = encodeRoamPolylineForTest(const <LatLngPoint>[
        LatLngPoint(lat: 0, lng: 0, ele: 0),
        LatLngPoint(lat: 0, lng: 0.001, ele: 0),
      ]);
      final Map<String, dynamic> graphJson = <String, dynamic>{
        'placeId': 'test',
        'graphVersion': kRoamGraphVersion,
        'nodes': <List<double>>[
          <double>[0, 0],
          <double>[0, 0.001],
        ],
        'edges': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'e0',
            'from': 0,
            'to': 1,
            'geom': geom,
            'len': 111.2,
            'road': 'footway',
            'scenic': 1.0,
          },
        ],
      };
      final RoamGraph minimal = RoamGraph.fromJson(graphJson);
      expect(minimal.nodes.map((RoamNode n) => n.id), <String>['n0', 'n1']);
      expect(minimal.pois, isEmpty);
      expect(minimal.startNodeIds, isEmpty);

      final RoamGraph withExtras = RoamGraph.fromJson(<String, dynamic>{
        ...graphJson,
        'pois': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'p0',
            'name': '咖啡店',
            'cat': 'cafe',
            'lat': 0.0,
            'lng': 0.0005,
          },
        ],
        'startNodeIds': <int>[0, 1],
      });
      expect(withExtras.pois, hasLength(1));
      expect(withExtras.startNodeIds, <String>['n0', 'n1']);

      final RoamGraph graph = testRoamGraph();
      expect(graph, testRoamGraph());
      expect(graph.hashCode, testRoamGraph().hashCode);
      expect(graph, isNot(minimal));

      expect(() => decodeRoamPolyline('_'), throwsA(isA<FormatException>()));
      expect(
        () => RoamGraph.fromJson(<String, dynamic>{
          ...graphJson,
          'nodes': <List<double>>[
            <double>[0],
          ],
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('RoamStartAnchor nodeId 解析与序列化分支', () {
      final RoamStartAnchor intNode = RoamStartAnchor.fromJson(
        <String, dynamic>{
          'id': 'a0',
          'name': '起点 0',
          'lat': 0.0,
          'lng': 0.0,
          'nodeId': 3,
        },
      );
      expect(intNode.nodeId, 'n3');
      expect(intNode.toJson()['nodeId'], 3);

      final RoamStartAnchor prefixed = RoamStartAnchor.fromJson(
        <String, dynamic>{
          'id': 'a1',
          'name': '起点 1',
          'lat': 0.0,
          'lng': 0.0,
          'nodeId': 'n4',
        },
      );
      expect(prefixed.nodeId, 'n4');

      final RoamStartAnchor bare = RoamStartAnchor.fromJson(<String, dynamic>{
        'id': 'a2',
        'name': '起点 2',
        'lat': 0.0,
        'lng': 0.0,
        'nodeId': '5',
      });
      expect(bare.nodeId, 'n5');
      expect(bare.toJson()['nodeId'], 5);

      final RoamStartAnchor noNode = RoamStartAnchor.fromJson(<String, dynamic>{
        'id': 'a3',
        'name': '起点 3',
        'lat': 0.0,
        'lng': 0.0,
      });
      expect(noNode.nodeId, isNull);
      expect(noNode.toJson().containsKey('nodeId'), isFalse);

      final RoamStartAnchor nonNumeric = RoamStartAnchor.fromJson(
        <String, dynamic>{
          'id': 'a4',
          'name': '起点 4',
          'lat': 0.0,
          'lng': 0.0,
          'nodeId': 'abc',
        },
      );
      expect(nonNumeric.nodeId, 'nabc');
      expect(nonNumeric.toJson()['nodeId'], 'nabc');

      final RoamStartAnchor roundTrip = RoamStartAnchor.fromJson(
        _roundTrip(intNode.toJson()),
      );
      expect(roundTrip, intNode);
      expect(roundTrip.hashCode, intNode.hashCode);
      expect(intNode, isNot(noNode));
    });

    test('RoamPlace curatedRoutes、缺省字段与相等性', () {
      final Map<String, dynamic> placeJson = _roundTrip(
        testRoamPlace().toJson(),
      );
      final RoamPlace minimal = RoamPlace.fromJson(
        _roundTrip(placeJson)
          ..remove('curatedRoutes')
          ..remove('graphVersion')
          ..remove('countryCode'),
      );
      expect(minimal.curatedRoutes, isEmpty);
      expect(minimal.graphVersion, isNull);
      expect(minimal.countryCode, isNull);
      expect(minimal.toJson().containsKey('graphVersion'), isFalse);
      expect(minimal.toJson().containsKey('countryCode'), isFalse);

      final RoamPlace curated = RoamPlace.fromJson(<String, dynamic>{
        ...placeJson,
        'curatedRoutes': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'c1',
            'name': '精选',
            'seed': 's1',
            'durationMinutes': 25,
            'targetM': 2500,
            'coordinates': <Map<String, dynamic>>[
              <String, dynamic>{'lat': 0, 'lng': 0, 'ele': 0},
              <String, dynamic>{'lat': 0, 'lng': 0.001, 'ele': 0},
            ],
            'distanceM': 111.2,
            'encounters': <Object?>[],
          },
        ],
      });
      expect(curated.curatedRoutes, hasLength(1));
      expect(curated.curatedRoutes.first.id, 'c1');
      expect(curated.toJson()['curatedRoutes'], isA<List<dynamic>>());

      final RoamPlace roundTrip = RoamPlace.fromJson(
        _roundTrip(curated.toJson()),
      );
      expect(roundTrip, curated);
      expect(roundTrip.hashCode, curated.hashCode);
      expect(curated, isNot(testRoamPlace()));
    });

    test('RoamRoute 缺省字段与相等性', () {
      final Map<String, dynamic> routeJson = <String, dynamic>{
        'id': 'roam:test:s',
        'placeId': 'test',
        'seed': 's',
        'targetM': 500.0,
        'coordinates': <Map<String, dynamic>>[
          <String, dynamic>{'lat': 0, 'lng': 0, 'ele': 0},
          <String, dynamic>{'lat': 0, 'lng': 0.001, 'ele': 0},
        ],
        'distanceM': 111.2,
        'edgeIds': <String>['e0'],
        'nodeIds': <String>['n0', 'n1'],
      };
      final RoamRoute minimal = RoamRoute.fromJson(routeJson);
      expect(minimal.encounters, isEmpty);
      expect(minimal.graphVersion, isNull);
      expect(minimal.algorithmVersion, isNull);
      expect(minimal.toJson().containsKey('graphVersion'), isFalse);
      expect(minimal.toJson().containsKey('algorithmVersion'), isFalse);

      final RoamRoute roundTrip = RoamRoute.fromJson(
        _roundTrip(minimal.toJson()),
      );
      expect(roundTrip, minimal);
      expect(roundTrip.hashCode, minimal.hashCode);
      expect(minimal, isNot(minimal.copyWith(seed: 'other')));
    });

    test('RoamRouteSeed 缺省字段与相等性', () {
      final Map<String, dynamic> seedJson = <String, dynamic>{
        'id': 'c1',
        'name': '精选',
        'seed': 's1',
        'targetM': 2500.0,
        'coordinates': <Map<String, dynamic>>[
          <String, dynamic>{'lat': 0, 'lng': 0, 'ele': 0},
          <String, dynamic>{'lat': 0, 'lng': 0.001, 'ele': 0},
        ],
        'distanceM': 111.2,
      };
      final RoamRouteSeed minimal = RoamRouteSeed.fromJson(seedJson);
      expect(minimal.durationMinutes, isNull);
      expect(minimal.encounters, isEmpty);
      expect(minimal.toJson().containsKey('durationMinutes'), isFalse);

      final RoamRouteSeed roundTrip = RoamRouteSeed.fromJson(
        _roundTrip(minimal.toJson()),
      );
      expect(roundTrip, minimal);
      expect(roundTrip.hashCode, minimal.hashCode);
      expect(
        minimal,
        isNot(
          RoamRouteSeed.fromJson(<String, dynamic>{
            ...seedJson,
            'durationMinutes': 25,
          }),
        ),
      );
    });

    test('RoamSession 缺省字段与相等性', () {
      final Map<String, dynamic> sessionJson = <String, dynamic>{
        'id': 'session-1',
        'routeId': 'roam:test:s',
        'placeId': 'test',
        'seed': 's',
        'startedAt': '2026-12-27T08:00:00.000Z',
        'endedAt': '2026-12-27T08:25:00.000Z',
        'distanceM': 2500.0,
        'effectiveSeconds': 1500.0,
        'durationMinutes': 25,
        'timerMode': 'countdown',
      };
      final RoamSession minimal = RoamSession.fromJson(sessionJson);
      expect(minimal.graphVersion, isNull);
      expect(minimal.algorithmVersion, isNull);
      expect(minimal.encounters, isEmpty);
      expect(minimal.journalPageId, isNull);
      expect(minimal.trekId, isNull);
      expect(minimal.sessionId, isNull);
      expect(minimal.routeSnapshotJson, isNull);
      expect(minimal.toJson().containsKey('graphVersion'), isFalse);
      expect(minimal.toJson().containsKey('journalPageId'), isFalse);

      final RoamSession roundTrip = RoamSession.fromJson(
        _roundTrip(minimal.toJson()),
      );
      expect(roundTrip, minimal);
      expect(roundTrip.hashCode, minimal.hashCode);
      expect(
        minimal,
        isNot(
          RoamSession.fromJson(<String, dynamic>{
            ...sessionJson,
            'timerMode': 'countup',
          }),
        ),
      );
    });

    test('RoamEncounterSeed 与 RoamEncounter 相等性', () {
      const RoamEncounterSeed seed = RoamEncounterSeed(
        poiId: 'p0',
        name: '咖啡店',
        nameEn: 'Cafe',
        category: RoamPoiCategory.cafe,
        atM: 42,
        lat: 0,
        lng: 0.0005,
        offsetM: 3,
        shortLineKey: 'roamShortCafe',
      );
      const RoamEncounterSeed sameSeed = RoamEncounterSeed(
        poiId: 'p0',
        name: '咖啡店',
        nameEn: 'Cafe',
        category: RoamPoiCategory.cafe,
        atM: 42,
        lat: 0,
        lng: 0.0005,
        offsetM: 3,
        shortLineKey: 'roamShortCafe',
      );
      const RoamEncounterSeed otherSeed = RoamEncounterSeed(
        poiId: 'p1',
        name: '书店',
        category: RoamPoiCategory.bookshop,
        atM: 43,
        lat: 0,
        lng: 0.001,
        offsetM: 4,
        shortLineKey: 'roamShortBookshop',
      );
      expect(seed, sameSeed);
      expect(seed.hashCode, sameSeed.hashCode);
      expect(seed, isNot(otherSeed));

      final RoamEncounterSeed noNameEn = RoamEncounterSeed.fromJson(
        _roundTrip(seed.toJson())..remove('nameEn'),
      );
      expect(noNameEn.nameEn, isNull);
      expect(noNameEn.toJson().containsKey('nameEn'), isFalse);

      final RoamEncounterSeed sameName = RoamEncounterSeed.fromJson(
        <String, dynamic>{
          ..._roundTrip(seed.toJson()),
          'name': 'Cafe',
          'nameEn': 'Cafe',
        },
      );
      expect(sameName.toJson().containsKey('nameEn'), isFalse);

      final RoamEncounter encounter = RoamEncounter(
        poiId: 'p0',
        name: '咖啡店',
        category: RoamPoiCategory.cafe,
        atM: 42,
        atSeconds: 25.2,
        triggeredAt: DateTime.utc(2026, 12, 27, 8, 30),
      );
      final RoamEncounter sameEncounter = RoamEncounter(
        poiId: 'p0',
        name: '咖啡店',
        category: RoamPoiCategory.cafe,
        atM: 42,
        atSeconds: 25.2,
        triggeredAt: DateTime.utc(2026, 12, 27, 8, 30),
      );
      final RoamEncounter otherEncounter = RoamEncounter(
        poiId: 'p0',
        name: '咖啡店',
        category: RoamPoiCategory.cafe,
        atM: 43,
        atSeconds: 25.8,
        triggeredAt: DateTime.utc(2026, 12, 27, 8, 30),
      );
      expect(encounter, sameEncounter);
      expect(encounter.hashCode, sameEncounter.hashCode);
      expect(encounter, isNot(otherEncounter));
    });
  });

  group('漫游服务边界分支', () {
    test('RoamRandom nextInt / nextBool 可复现', () {
      final RoamRandom rng = RoamRandom(42);
      expect(rng.nextInt(10), inInclusiveRange(0, 9));
      expect(rng.nextBool(), isA<bool>());

      final RoamRandom a = RoamRandom(7);
      final RoamRandom b = RoamRandom(7);
      expect(a.nextInt(100), b.nextInt(100));
      expect(a.nextBool(), b.nextBool());
    });

    test('RoamRouteRef 相等性与 hashCode', () {
      const RoamRouteRef ref = RoamRouteRef(placeId: 'paris', seed: 's1');
      const RoamRouteRef same = RoamRouteRef(placeId: 'paris', seed: 's1');
      const RoamRouteRef other = RoamRouteRef(placeId: 'paris', seed: 's2');
      expect(ref, same);
      expect(ref.hashCode, same.hashCode);
      expect(ref, isNot(other));
    });

    test('RoamWalkGenerator 锚点为空时回退到图起点', () {
      final Map<String, dynamic> placeJson = _roundTrip(
        testRoamPlace().toJson(),
      )..['startAnchors'] = <Object?>[];
      final RoamPlace noAnchors = RoamPlace.fromJson(placeJson);
      final RoamRoute route = const RoamWalkGenerator().generate(
        place: noAnchors,
        graph: testRoamGraph(),
        seed: 'fallback',
        targetM: 150,
      );
      expect(route.edgeIds, isNotEmpty);
      expect(route.nodeIds.first, anyOf('n0', 'n2'));
    });

    test('RoamWalkGenerator 无可用起点或无边时抛出 StateError', () {
      final Map<String, dynamic> placeJson = _roundTrip(
        testRoamPlace().toJson(),
      )..['startAnchors'] = <Object?>[];
      final RoamPlace noAnchors = RoamPlace.fromJson(placeJson);
      final RoamGraph graph = testRoamGraph();
      final RoamGraph noStartGraph = RoamGraph(
        placeId: graph.placeId,
        graphVersion: graph.graphVersion,
        nodes: graph.nodes,
        edges: graph.edges,
        pois: graph.pois,
        startNodeIds: const <String>[],
      );
      expect(
        () => const RoamWalkGenerator().generate(
          place: noAnchors,
          graph: noStartGraph,
          seed: 'x',
          targetM: 100,
        ),
        throwsA(isA<StateError>()),
      );

      final RoamGraph noEdgesGraph = RoamGraph(
        placeId: graph.placeId,
        graphVersion: graph.graphVersion,
        nodes: graph.nodes,
        edges: const <RoamEdge>[],
        pois: const <RoamPoi>[],
        startNodeIds: const <String>['n0'],
      );
      expect(
        () => const RoamWalkGenerator().generate(
          place: testRoamPlace(),
          graph: noEdgesGraph,
          seed: 'x',
          targetM: 100,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('RoamEncounterEngine 未传 now 时使用当前时间', () {
      const RoamEncounterSeed seed = RoamEncounterSeed(
        poiId: 'p0',
        name: '咖啡店',
        category: RoamPoiCategory.cafe,
        atM: 10,
        lat: 0,
        lng: 0.0005,
        offsetM: 3,
        shortLineKey: 'roamShortCafe',
      );
      final Set<String> triggered = <String>{};
      final List<RoamEncounter> result = const RoamEncounterEngine().evaluate(
        seeds: const <RoamEncounterSeed>[seed],
        walkedMeters: 10,
        effectiveSeconds: 6,
        triggeredPoiIds: triggered,
      );
      expect(result, hasLength(1));
      expect(result.first.triggeredAt, isA<DateTime>());
      expect(triggered, contains('p0'));
    });
  });
}
