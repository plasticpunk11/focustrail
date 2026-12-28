import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/repositories/roam_repository.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';

Map<String, dynamic> _readJson(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, dynamic>();

String _readString(String path) => File(path).readAsStringSync();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RoamRepository 运行时加载', () {
    test('rootBundle 加载 places.json 与十三张紧凑图并通过校验', () async {
      final RoamCatalog catalog = await RoamRepository().load();
      expect(catalog.places.map((RoamPlace p) => p.id).toList(), <String>[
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
      expect(catalog.graphs.keys.toSet(), <String>{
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
      });
      expect(catalog.validate(), isEmpty);
      expect(catalog.placeById('paris')?.name, '巴黎');
      expect(catalog.graphFor('kyoto')?.placeId, 'kyoto');
      expect(catalog.graphFor('kyoto')?.nodes, isNotEmpty);
    });

    test('重复 load 命中缓存，forceReload 重新读取', () async {
      final RoamRepository repository = RoamRepository();
      final RoamCatalog first = await repository.load();
      final RoamCatalog second = await repository.load();
      expect(identical(first, second), isTrue);
      final RoamCatalog reloaded = await repository.load(forceReload: true);
      expect(identical(first, reloaded), isFalse);
      expect(reloaded.places.length, first.places.length);
    });
  });

  group('RoamRepository.parse 校验（fail-fast）', () {
    late String placesRaw;
    late Map<String, String> graphsRaw;

    setUp(() {
      placesRaw = _readString('assets/data/roam/places.json');
      final List<dynamic> places = jsonDecode(placesRaw) as List<dynamic>;
      graphsRaw = <String, String>{
        for (final dynamic raw in places)
          (raw as Map<String, dynamic>)['id'] as String: _readString(
            raw['graphAsset'] as String,
          ),
      };
    });

    test('真实文件解析成功', () {
      final RoamCatalog catalog = RoamRepository.parse(
        placesRaw: placesRaw,
        graphsRaw: graphsRaw,
      );
      expect(catalog.places, hasLength(13));
      expect(catalog.graphs, hasLength(13));
    });

    test('缺少紧凑图直接失败', () {
      expect(
        () => RoamRepository.parse(
          placesRaw: placesRaw,
          graphsRaw: const <String, String>{},
        ),
        throwsA(
          isA<RoamCatalogValidationException>().having(
            (RoamCatalogValidationException e) => e.errors.join('\n'),
            'errors',
            contains('缺少紧凑图'),
          ),
        ),
      );
    });

    test('地点 id 重复直接失败', () {
      final List<dynamic> places = jsonDecode(placesRaw) as List<dynamic>;
      places.add(places.first);
      expect(
        () => RoamRepository.parse(
          placesRaw: jsonEncode(places),
          graphsRaw: graphsRaw,
        ),
        throwsA(
          isA<RoamCatalogValidationException>().having(
            (RoamCatalogValidationException e) => e.errors.join('\n'),
            'errors',
            contains('id 重复'),
          ),
        ),
      );
    });

    test('坐标越界直接失败', () {
      final List<dynamic> places = jsonDecode(placesRaw) as List<dynamic>;
      (places.first as Map<String, dynamic>)['centerLat'] = 999;
      expect(
        () => RoamRepository.parse(
          placesRaw: jsonEncode(places),
          graphsRaw: graphsRaw,
        ),
        throwsA(isA<RoamCatalogValidationException>()),
      );
    });

    test('紧凑图边端点缺失直接失败', () {
      final Map<String, dynamic> graph = _readJson(
        'assets/data/roam/graphs/paris.json',
      );
      final List<dynamic> edges = graph['edges'] as List<dynamic>;
      (edges.first as Map<String, dynamic>)['from'] = 999999;
      expect(
        () => RoamRepository.parse(
          placesRaw: placesRaw,
          graphsRaw: <String, String>{...graphsRaw, 'paris': jsonEncode(graph)},
        ),
        throwsA(
          isA<RoamCatalogValidationException>().having(
            (RoamCatalogValidationException e) => e.errors.join('\n'),
            'errors',
            contains('边端点不存在'),
          ),
        ),
      );
    });

    test('POI 距吸附边超过 50m 直接失败', () {
      final Map<String, dynamic> graph = _readJson(
        'assets/data/roam/graphs/paris.json',
      );
      final List<dynamic> places = jsonDecode(placesRaw) as List<dynamic>;
      final Map<String, dynamic> place = places
          .cast<Map<String, dynamic>>()
          .firstWhere((Map<String, dynamic> p) => p['id'] == 'paris');
      final double north =
          (place['bbox'] as Map<String, dynamic>)['north'] as double;
      final List<dynamic> pois = graph['pois'] as List<dynamic>;
      final Map<String, dynamic> poi = pois
          .cast<Map<String, dynamic>>()
          .firstWhere(
            (Map<String, dynamic> p) =>
                (p['lat'] as num).toDouble() <= north - 0.0012,
          );
      poi['lat'] = (poi['lat'] as num).toDouble() + 0.001;
      expect(
        () => RoamRepository.parse(
          placesRaw: placesRaw,
          graphsRaw: <String, String>{...graphsRaw, 'paris': jsonEncode(graph)},
        ),
        throwsA(
          isA<RoamCatalogValidationException>().having(
            (RoamCatalogValidationException e) => e.errors.join('\n'),
            'errors',
            contains('超过 50m'),
          ),
        ),
      );
    });

    test('紧凑图不连通直接失败', () {
      final Map<String, dynamic> graph = _readJson(
        'assets/data/roam/graphs/gulangyu.json',
      );
      final List<dynamic> places = jsonDecode(placesRaw) as List<dynamic>;
      final Map<String, dynamic> gulangyu = places
          .cast<Map<String, dynamic>>()
          .firstWhere((Map<String, dynamic> p) => p['id'] == 'gulangyu');
      final List<dynamic> anchors = gulangyu['startAnchors'] as List<dynamic>;
      final int anchorNodeId =
          (anchors.first as Map<String, dynamic>)['nodeId'] as int;
      final List<dynamic> edges = graph['edges'] as List<dynamic>;
      // 只保留一条与锚点相连的边：其余节点全部孤立。
      final Map<String, dynamic> firstEdge = edges
          .cast<Map<String, dynamic>>()
          .firstWhere(
            (Map<String, dynamic> e) =>
                e['from'] == anchorNodeId || e['to'] == anchorNodeId,
          );
      graph['edges'] = <dynamic>[firstEdge];
      final Set<int> keepNodes = <int>{
        firstEdge['from'] as int,
        firstEdge['to'] as int,
      };
      final List<dynamic> pois = graph['pois'] as List<dynamic>;
      final Set<String> keepPois = <String>{
        ...((firstEdge['pois'] as List<dynamic>?) ?? const <dynamic>[])
            .cast<String>(),
      };
      graph['pois'] = pois
          .where(
            (dynamic p) => keepPois.contains((p as Map<String, dynamic>)['id']),
          )
          .toList();
      graph['startNodeIds'] = keepNodes.toList();
      gulangyu['startAnchors'] = <dynamic>[
        for (final dynamic a in anchors)
          if (keepNodes.contains((a as Map<String, dynamic>)['nodeId'])) a,
      ];
      // 至少保留 2 个锚点：把第二个锚点也指向保留节点。
      final List<dynamic> keptAnchors =
          gulangyu['startAnchors'] as List<dynamic>;
      if (keptAnchors.length < 2) {
        final Map<String, dynamic> copy = Map<String, dynamic>.of(
          keptAnchors.first as Map<String, dynamic>,
        );
        copy['id'] = 'gulangyu-extra';
        keptAnchors.add(copy);
      }
      expect(
        () => RoamRepository.parse(
          placesRaw: jsonEncode(places),
          graphsRaw: <String, String>{
            ...graphsRaw,
            'gulangyu': jsonEncode(graph),
          },
        ),
        throwsA(
          isA<RoamCatalogValidationException>().having(
            (RoamCatalogValidationException e) => e.errors.join('\n'),
            'errors',
            contains('不连通'),
          ),
        ),
      );
    });
  });

  test('RoamGraph 解析真实紧凑图字段', () {
    final Map<String, dynamic> graph = _readJson(
      'assets/data/roam/graphs/paris.json',
    );
    final RoamGraph parsed = RoamGraph.fromJson(graph);
    expect(parsed.placeId, 'paris');
    expect(parsed.nodes.length, greaterThan(100));
    expect(parsed.edges.length, greaterThan(100));
    expect(parsed.pois, isNotEmpty);
    expect(parsed.startNodeIds, isNotEmpty);
  });
}
