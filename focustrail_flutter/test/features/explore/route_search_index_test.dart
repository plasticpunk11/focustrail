import 'dart:io';

import 'package:focustrail_flutter/data/content/route_search_index.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/features/explore/controller/explore_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/catalog_fixture.dart';

void main() {
  group('P3-10 跨语言路线搜索索引', () {
    late RouteSearchIndex index;
    late List<Route> routes;

    setUpAll(() {
      index = RouteSearchIndex.decode(
        File('assets/data/route_search_index.json').readAsStringSync(),
      );
      routes = loadCatalogFromDisk().routes;
    });

    // 各语言查询串 -> 期望命中的路线 id。
    const Map<String, String> queries = <String, String>{
      '富士山吉田线': 'fuji-yoshida', // 中文名
      'Fuji Yoshida': 'fuji-yoshida', // 官方英文名（大小写不敏感）
      'Mt. Fuji': 'fuji-yoshida', // englishName
      '富士山吉田ルート': 'fuji-yoshida', // 日文名（含片假名）
      'ルート': 'fuji-yoshida', // 日文假名片段
      '富士山吉田線': 'fuji-yoshida', // 繁中名
      '熊野古道': 'kumano-nakahechi', // 中文名
      'Kumano Kodo': 'kumano-nakahechi', // 英文名
      '熊野古道中辺路': 'kumano-nakahechi', // 日文名
      '熊野古道中邊路': 'kumano-nakahechi', // 繁中名
      'Wugong Mountain': 'wugongshan-classic', // en 覆盖层名
      '武功山經典穿越': 'wugongshan-classic', // 繁中名
    };

    for (final MapEntry<String, String> q in queries.entries) {
      test('查询「${q.key}」命中 ${q.value}', () {
        final List<Route> hits = filterRoutes(
          routes,
          ExploreState(searchQuery: q.key),
          searchIndex: index,
        );
        expect(
          hits.map((Route r) => r.id),
          contains(q.value),
          reason: '跨语言索引应让「${q.key}」命中 ${q.value}',
        );
      });
    }

    test('不传索引时退化为当前 locale 字段匹配', () {
      // 中文基线 catalog 下，英文别名仍经 englishName 命中，退化路径不报错。
      final List<Route> hits = filterRoutes(
        routes,
        const ExploreState(searchQuery: 'Kumano Kodo'),
      );
      expect(hits, isNotEmpty);
    });

    test('筛选条件仍与搜索叠加生效', () {
      final List<Route> hits = filterRoutes(
        routes,
        const ExploreState(
          searchQuery: '富士山',
          regionFilter: RegionFilter.china,
        ),
        searchIndex: index,
      );
      // 富士山在日本，中国境内筛选应排除。
      expect(
        hits.map((Route r) => r.id),
        isNot(contains('fuji-yoshida')),
      );
    });
  });
}
