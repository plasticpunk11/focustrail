import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';

import '../support/roam_fixtures.dart';

void main() {
  group('漫游资产模型', () {
    test('places.json 解析 13 个策展地点且字段完整', () {
      final List<RoamPlace> places = loadRoamPlacesFromDisk();
      expect(places.map((RoamPlace p) => p.id).toList(), <String>[
        'paris',
        'kyoto',
        'gulangyu',
        'matera',
        'cesky-krumlov',
        'tbilisi',
        'hoi-an',
        'old-havana',
        'chefchaouen',
        'bo-kaap',
        'kanazawa',
        'luang-prabang',
        'valparaiso',
      ]);
      for (final RoamPlace place in places) {
        expect(place.name, isNotEmpty);
        expect(place.englishName, isNotEmpty);
        expect(place.graphAsset, startsWith('assets/data/roam/graphs/'));
        expect(place.startAnchors.length, 3);
        expect(place.contains(place.centerLat, place.centerLng), isTrue);
        expect(place.radiusM, greaterThan(0));
        for (final RoamStartAnchor anchor in place.startAnchors) {
          expect(anchor.nodeId, isNotNull);
          expect(place.contains(anchor.lat, anchor.lng), isTrue);
        }
      }
    });

    test('每个地点的紧凑图可解析、连通且锚点存在', () {
      for (final RoamPlace place in loadRoamPlacesFromDisk()) {
        final RoamGraph graph = loadRoamGraphFromDisk(place);
        expect(graph.placeId, place.id);
        expect(graph.graphVersion, place.graphVersion);
        expect(graph.nodes.length, greaterThan(100));
        expect(graph.edges.length, greaterThan(100));
        expect(graph.pois, isNotEmpty);
        expect(graph.startNodeIds, isNotEmpty);
        final Map<String, RoamNode> nodeById = graph.nodeById;
        final Map<String, RoamEdge> edgeById = graph.edgeById;
        final Map<String, RoamPoi> poiById = graph.poiById;
        expect(edgeById.length, graph.edges.length);
        expect(poiById.length, graph.pois.length);
        for (final String nodeId in graph.startNodeIds) {
          expect(nodeById.containsKey(nodeId), isTrue);
        }
        for (final RoamStartAnchor anchor in place.startAnchors) {
          expect(graph.startNodeIds, contains(anchor.nodeId));
          final RoamNode node = nodeById[anchor.nodeId]!;
          expect(place.contains(node.lat, node.lng), isTrue);
          final double distance = haversineMeters(
            LatLngPoint(lat: anchor.lat, lng: anchor.lng, ele: 0),
            LatLngPoint(lat: node.lat, lng: node.lng, ele: 0),
          );
          expect(distance, lessThanOrEqualTo(200));
        }
        for (final RoamEdge edge in graph.edges) {
          expect(nodeById.containsKey(edge.fromNodeId), isTrue);
          expect(nodeById.containsKey(edge.toNodeId), isTrue);
          expect(edge.geometry.length, greaterThanOrEqualTo(2));
          final RoamNode from = nodeById[edge.fromNodeId]!;
          final RoamNode to = nodeById[edge.toNodeId]!;
          expect((edge.geometry.first.lat - from.lat).abs(), lessThan(1e-5));
          expect((edge.geometry.first.lng - from.lng).abs(), lessThan(1e-5));
          expect((edge.geometry.last.lat - to.lat).abs(), lessThan(1e-5));
          expect((edge.geometry.last.lng - to.lng).abs(), lessThan(1e-5));
          expect(edge.lengthM, greaterThan(0));
          for (final String poiId in edge.poiIds) {
            expect(poiById.containsKey(poiId), isTrue);
          }
        }
        for (final RoamPoi poi in graph.pois) {
          expect(place.contains(poi.lat, poi.lng), isTrue);
          expect(poi.shortLineKey, startsWith('roamShort'));
          expect(poi.shortLineKey, poi.category.shortLineKey);
        }
      }
    });

    test('polyline 解码保留端点与中间点', () {
      final RoamGraph graph = loadRoamGraphFromDisk(
        loadRoamPlacesFromDisk().first,
      );
      final RoamEdge edge = graph.edges.firstWhere(
        (RoamEdge e) => e.geometry.length >= 3,
      );
      final List<LatLngPoint> decoded = decodeRoamPolyline(
        // 重新编码前 3 个点，验证解码器与烘焙格式一致。
        _encodeForTest(edge.geometry.take(3).toList()),
      );
      expect(decoded.length, 3);
      for (int i = 0; i < 3; i += 1) {
        expect((decoded[i].lat - edge.geometry[i].lat).abs(), lessThan(1e-5));
        expect((decoded[i].lng - edge.geometry[i].lng).abs(), lessThan(1e-5));
        expect(decoded[i].ele, 0);
      }
    });
  });

  group('漫游模型 JSON 往返', () {
    test('RoamPlace / RoamStartAnchor / RoamPoi / RoamGraph 映射', () {
      final RoamPlace place = testRoamPlace();
      final RoamPlace roundTrip = RoamPlace.fromJson(
        (jsonDecode(jsonEncode(place.toJson())) as Map).cast<String, dynamic>(),
      );
      expect(roundTrip, place);
      expect(roundTrip.startAnchorNodeIds, <String>['n0', 'n2']);
      expect(roundTrip.contains(0.0005, 0.0005), isTrue);
      expect(roundTrip.contains(10, 10), isFalse);

      final RoamGraph graph = testRoamGraph();
      expect(graph.nodeById['n0']!.lat, 0);
      expect(graph.edgeById['e4']!.isDeadEnd, isTrue);
      expect(graph.poiById['p0']!.category, RoamPoiCategory.cafe);
      expect(graph.poiById['p0']!.shortLineKey, 'roamShortCafe');
      expect(graph.edgeById['e0']!.otherNodeId('n0'), 'n1');
      expect(graph.edgeById['e0']!.geometryFrom('n1').first.lng, 0.001);
    });

    test('RoamPoiCategory wire 解析与未知值', () {
      expect(RoamPoiCategory.fromWire('bookshop'), RoamPoiCategory.bookshop);
      expect(RoamPoiCategory.fromWireOrNull('nope'), isNull);
      expect(RoamPoiCategory.fromWireOrNull(null), isNull);
      expect(
        () => RoamPoiCategory.fromWire('nope'),
        throwsA(isA<FormatException>()),
      );
      expect(RoamPoiCategory.sweets.shortLineKey, 'roamShortSweets');
    });

    test('RoamEncounterSeed / RoamEncounter / RoamRoute / RoamSession 往返', () {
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
      final RoamEncounterSeed seedRoundTrip = RoamEncounterSeed.fromJson(
        (jsonDecode(jsonEncode(seed.toJson())) as Map).cast<String, dynamic>(),
      );
      expect(seedRoundTrip, seed);

      final RoamEncounter encounter = RoamEncounter(
        poiId: 'p0',
        name: '咖啡店',
        category: RoamPoiCategory.cafe,
        atM: 42,
        atSeconds: 25.2,
        triggeredAt: DateTime.utc(2026, 12, 27, 8, 30),
      );
      final RoamEncounter encounterRoundTrip = RoamEncounter.fromJson(
        (jsonDecode(jsonEncode(encounter.toJson())) as Map)
            .cast<String, dynamic>(),
      );
      expect(encounterRoundTrip, encounter);

      const RoamRoute route = RoamRoute(
        id: 'roam:test:seed-1',
        placeId: 'test',
        seed: 'seed-1',
        targetM: 500,
        coordinates: <LatLngPoint>[
          LatLngPoint(lat: 0, lng: 0, ele: 0),
          LatLngPoint(lat: 0, lng: 0.001, ele: 0),
        ],
        distanceM: 111.2,
        edgeIds: <String>['e0'],
        nodeIds: <String>['n0', 'n1'],
        encounters: <RoamEncounterSeed>[seed],
        graphVersion: kRoamGraphVersion,
        algorithmVersion: kRoamAlgorithmVersion,
      );
      final RoamRoute routeRoundTrip = RoamRoute.fromJson(
        (jsonDecode(jsonEncode(route.toJson())) as Map).cast<String, dynamic>(),
      );
      expect(routeRoundTrip, route);
      expect(route.copyWith(seed: 'seed-2').seed, 'seed-2');

      final RoamRouteSeed routeSeed = RoamRouteSeed(
        id: 'curated-1',
        name: '精选',
        seed: 'seed-1',
        durationMinutes: 25,
        targetM: 2500,
        coordinates: route.coordinates,
        distanceM: route.distanceM,
        encounters: route.encounters,
      );
      final RoamRouteSeed routeSeedRoundTrip = RoamRouteSeed.fromJson(
        (jsonDecode(jsonEncode(routeSeed.toJson())) as Map)
            .cast<String, dynamic>(),
      );
      expect(routeSeedRoundTrip, routeSeed);

      final RoamSession session = RoamSession(
        id: 'session-1',
        routeId: route.id,
        placeId: 'test',
        seed: 'seed-1',
        graphVersion: kRoamGraphVersion,
        algorithmVersion: kRoamAlgorithmVersion,
        startedAt: '2026-12-27T08:00:00.000Z',
        endedAt: '2026-12-27T08:25:00.000Z',
        distanceM: 2500,
        effectiveSeconds: 1500,
        durationMinutes: 25,
        timerMode: 'countdown',
        encounters: <RoamEncounter>[encounter],
        journalPageId: 'page-1',
        trekId: 'trek-1',
        sessionId: 'focus-1',
        routeSnapshotJson: jsonEncode(route.toJson()),
      );
      final RoamSession sessionRoundTrip = RoamSession.fromJson(
        (jsonDecode(jsonEncode(session.toJson())) as Map)
            .cast<String, dynamic>(),
      );
      expect(sessionRoundTrip, session);
    });
  });
}

String _encodeForTest(List<LatLngPoint> points, {double factor = 1e6}) {
  String encodeSigned(int value) {
    int v = value < 0 ? ~(value << 1) : value << 1;
    final StringBuffer out = StringBuffer();
    while (v >= 0x20) {
      out.writeCharCode((0x20 | (v & 0x1f)) + 63);
      v >>= 5;
    }
    out.writeCharCode(v + 63);
    return out.toString();
  }

  int lastLat = 0;
  int lastLng = 0;
  final StringBuffer out = StringBuffer();
  for (final LatLngPoint point in points) {
    final int lat = (point.lat * factor).round();
    final int lng = (point.lng * factor).round();
    out.write(encodeSigned(lat - lastLat));
    out.write(encodeSigned(lng - lastLng));
    lastLat = lat;
    lastLng = lng;
  }
  return out.toString();
}
