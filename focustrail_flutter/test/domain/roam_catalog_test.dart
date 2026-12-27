import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_encounter.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/domain/models/roam_session.dart';
import 'package:focustrail_flutter/domain/models/route.dart';

import '../support/roam_fixtures.dart';

Map<String, dynamic> _readJson(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, dynamic>();

List<Map<String, dynamic>> _readPlaces() =>
    (jsonDecode(File('assets/data/roam/places.json').readAsStringSync())
            as List<dynamic>)
        .map((dynamic e) => (e as Map).cast<String, dynamic>())
        .toList();

String _encode(Object? value) => jsonEncode(value);

void main() {
  group('RoamCatalog 校验', () {
    test('真实资产通过校验', () {
      final List<Map<String, dynamic>> placesJson = _readPlaces();
      final Map<String, String> graphsRaw = <String, String>{
        for (final Map<String, dynamic> raw in placesJson)
          raw['id'] as String: File(
            raw['graphAsset'] as String,
          ).readAsStringSync(),
      };
      final RoamCatalog catalog = RoamCatalog(
        places: placesJson
            .map((Map<String, dynamic> e) => RoamPlace.fromJson(e))
            .toList(growable: false),
        graphs: <String, RoamGraph>{
          for (final MapEntry<String, String> entry in graphsRaw.entries)
            entry.key: RoamGraph.fromJson(
              (jsonDecode(entry.value) as Map).cast<String, dynamic>(),
            ),
        },
      );
      expect(catalog.validate(), isEmpty);
      expect(catalog.placeById('paris')?.name, '巴黎');
      expect(catalog.graphFor('paris')?.placeId, 'paris');
      expect(catalog.placeById('unknown'), isNull);
      expect(catalog.graphFor('unknown'), isNull);
    });

    test('测试夹具通过校验', () {
      final RoamCatalog catalog = RoamCatalog(
        places: <RoamPlace>[testRoamPlace()],
        graphs: <String, RoamGraph>{'test': testRoamGraph()},
      );
      expect(catalog.validate(), isEmpty);
    });

    test('重复地点 id / 空地点列表', () {
      final RoamPlace place = testRoamPlace();
      const RoamCatalog empty = RoamCatalog(
        places: <RoamPlace>[],
        graphs: <String, RoamGraph>{},
      );
      expect(empty.validate(), contains('places 为空'));
      final RoamCatalog duplicate = RoamCatalog(
        places: <RoamPlace>[place, place],
        graphs: <String, RoamGraph>{'test': testRoamGraph()},
      );
      expect(
        duplicate.validate().any((String e) => e.contains('id 重复')),
        isTrue,
      );
    });

    test('缺少紧凑图 / 紧凑图指向未知地点', () {
      final RoamPlace place = testRoamPlace();
      final RoamCatalog missing = RoamCatalog(
        places: <RoamPlace>[place],
        graphs: const <String, RoamGraph>{},
      );
      expect(missing.validate().any((String e) => e.contains('缺少紧凑图')), isTrue);
      final RoamCatalog extra = RoamCatalog(
        places: <RoamPlace>[place],
        graphs: <String, RoamGraph>{
          'test': testRoamGraph(),
          'ghost': testRoamGraph(),
        },
      );
      expect(extra.validate().any((String e) => e.contains('未知地点')), isTrue);
    });

    test('地点坐标 / bbox / 锚点校验', () {
      final RoamPlace base = testRoamPlace();
      final RoamPlace badCenter = RoamPlace(
        id: base.id,
        name: base.name,
        englishName: base.englishName,
        country: base.country,
        countryCode: base.countryCode,
        region: base.region,
        centerLat: 999,
        centerLng: base.centerLng,
        radiusM: base.radiusM,
        south: base.south,
        west: base.west,
        north: base.north,
        east: base.east,
        blurb: base.blurb,
        tags: base.tags,
        bestTime: base.bestTime,
        coverAsset: base.coverAsset,
        featured: base.featured,
        startAnchors: base.startAnchors,
        graphAsset: base.graphAsset,
        graphVersion: base.graphVersion,
      );
      final RoamCatalog catalog = RoamCatalog(
        places: <RoamPlace>[badCenter],
        graphs: <String, RoamGraph>{'test': testRoamGraph()},
      );
      expect(
        catalog.validate().any((String e) => e.contains('中心坐标越界')),
        isTrue,
      );

      final RoamPlace badAnchor = RoamPlace(
        id: base.id,
        name: base.name,
        englishName: base.englishName,
        country: base.country,
        countryCode: base.countryCode,
        region: base.region,
        centerLat: base.centerLat,
        centerLng: base.centerLng,
        radiusM: base.radiusM,
        south: base.south,
        west: base.west,
        north: base.north,
        east: base.east,
        blurb: base.blurb,
        tags: base.tags,
        bestTime: base.bestTime,
        coverAsset: base.coverAsset,
        featured: base.featured,
        startAnchors: const <RoamStartAnchor>[
          RoamStartAnchor(id: 'a0', name: '起点', lat: 0, lng: 0, nodeId: 'n9'),
          RoamStartAnchor(
            id: 'a2',
            name: '起点 2',
            lat: 0.001,
            lng: 0.001,
            nodeId: 'n2',
          ),
        ],
        graphAsset: base.graphAsset,
        graphVersion: base.graphVersion,
      );
      final RoamCatalog anchorCatalog = RoamCatalog(
        places: <RoamPlace>[badAnchor],
        graphs: <String, RoamGraph>{'test': testRoamGraph()},
      );
      expect(
        anchorCatalog.validate().any((String e) => e.contains('未知节点')),
        isTrue,
      );
    });

    test('紧凑图边端点 / 几何 / POI 吸附距离 / 连通性校验', () {
      final RoamPlace place = testRoamPlace();
      final RoamGraph graph = testRoamGraph();
      final RoamEdge badEdge = RoamEdge(
        id: 'bad',
        fromNodeId: 'n0',
        toNodeId: 'n9',
        geometry: graph.edges.first.geometry,
        lengthM: 100,
        roadClass: 'footway',
        scenicWeight: 1,
        isDeadEnd: false,
      );
      final RoamCatalog endpointCatalog = RoamCatalog(
        places: <RoamPlace>[place],
        graphs: <String, RoamGraph>{
          'test': RoamGraph(
            placeId: graph.placeId,
            graphVersion: graph.graphVersion,
            nodes: graph.nodes,
            edges: <RoamEdge>[...graph.edges, badEdge],
            pois: graph.pois,
            startNodeIds: graph.startNodeIds,
          ),
        },
      );
      expect(
        endpointCatalog.validate().any((String e) => e.contains('边端点不存在')),
        isTrue,
      );

      const RoamPoi farPoi = RoamPoi(
        id: 'far',
        name: '远处',
        category: RoamPoiCategory.cafe,
        lat: 0.0025,
        lng: 0.0015,
        shortLineKey: 'roamShortCafe',
      );
      final RoamCatalog poiCatalog = RoamCatalog(
        places: <RoamPlace>[place],
        graphs: <String, RoamGraph>{
          'test': RoamGraph(
            placeId: graph.placeId,
            graphVersion: graph.graphVersion,
            nodes: graph.nodes,
            edges: <RoamEdge>[
              ...graph.edges,
              const RoamEdge(
                id: 'far-edge',
                fromNodeId: 'n2',
                toNodeId: 'n4',
                geometry: <LatLngPoint>[
                  LatLngPoint(lat: 0.001, lng: 0.001, ele: 0),
                  LatLngPoint(lat: 0.002, lng: 0, ele: 0),
                ],
                lengthM: 111,
                roadClass: 'path',
                poiIds: <String>['far'],
                scenicWeight: 1,
                isDeadEnd: true,
              ),
            ],
            pois: <RoamPoi>[...graph.pois, farPoi],
            startNodeIds: graph.startNodeIds,
          ),
        },
      );
      expect(
        poiCatalog.validate().any((String e) => e.contains('超过 35m')),
        isTrue,
      );

      final RoamCatalog disconnected = RoamCatalog(
        places: <RoamPlace>[place],
        graphs: <String, RoamGraph>{
          'test': RoamGraph(
            placeId: graph.placeId,
            graphVersion: graph.graphVersion,
            nodes: graph.nodes,
            edges: graph.edges
                .where((RoamEdge e) => e.id != 'e2' && e.id != 'e3')
                .toList(growable: false),
            pois: graph.pois
                .where((RoamPoi p) => p.id != 'p2' && p.id != 'p3')
                .toList(growable: false),
            startNodeIds: graph.startNodeIds,
          ),
        },
      );
      expect(
        disconnected.validate().any((String e) => e.contains('不连通')),
        isTrue,
      );
    });

    test('精选路线 encounter atM 必须严格递增且在里程内', () {
      final RoamPlace base = testRoamPlace();
      final RoamPlace place = RoamPlace(
        id: base.id,
        name: base.name,
        englishName: base.englishName,
        country: base.country,
        countryCode: base.countryCode,
        region: base.region,
        centerLat: base.centerLat,
        centerLng: base.centerLng,
        radiusM: base.radiusM,
        south: base.south,
        west: base.west,
        north: base.north,
        east: base.east,
        blurb: base.blurb,
        tags: base.tags,
        bestTime: base.bestTime,
        coverAsset: base.coverAsset,
        featured: base.featured,
        startAnchors: base.startAnchors,
        graphAsset: base.graphAsset,
        graphVersion: base.graphVersion,
        curatedRoutes: const <RoamRouteSeed>[
          RoamRouteSeed(
            id: 'curated',
            name: '精选',
            seed: 's',
            targetM: 100,
            coordinates: <LatLngPoint>[
              LatLngPoint(lat: 0, lng: 0, ele: 0),
              LatLngPoint(lat: 0, lng: 0.001, ele: 0),
            ],
            distanceM: 100,
            encounters: <RoamEncounterSeed>[
              RoamEncounterSeed(
                poiId: 'p0',
                name: '咖啡店',
                category: RoamPoiCategory.cafe,
                atM: 60,
                lat: 0,
                lng: 0.0005,
                offsetM: 3,
                shortLineKey: 'roamShortCafe',
              ),
              RoamEncounterSeed(
                poiId: 'p1',
                name: '书店',
                category: RoamPoiCategory.bookshop,
                atM: 20,
                lat: 0.0005,
                lng: 0.001,
                offsetM: 3,
                shortLineKey: 'roamShortBookshop',
              ),
            ],
          ),
        ],
      );
      final RoamCatalog catalog = RoamCatalog(
        places: <RoamPlace>[place],
        graphs: <String, RoamGraph>{'test': testRoamGraph()},
      );
      expect(
        catalog.validate().any((String e) => e.contains('atM 未严格递增')),
        isTrue,
      );
    });

    test('validateOrThrow 抛出 RoamCatalogValidationException', () {
      const RoamCatalog catalog = RoamCatalog(
        places: <RoamPlace>[],
        graphs: <String, RoamGraph>{},
      );
      expect(
        catalog.validateOrThrow,
        throwsA(isA<RoamCatalogValidationException>()),
      );
    });
  });

  test('真实 places.json 与紧凑图 JSON 可往返解析', () {
    final List<Map<String, dynamic>> placesJson = _readPlaces();
    final Map<String, dynamic> first = placesJson.first;
    final RoamPlace place = RoamPlace.fromJson(first);
    expect(place.toJson()['id'], place.id);
    final Map<String, dynamic> graphJson = _readJson(place.graphAsset);
    final RoamGraph graph = RoamGraph.fromJson(graphJson);
    expect(graph.placeId, place.id);
    expect(_encode(graphJson).isNotEmpty, isTrue);
  });
}
