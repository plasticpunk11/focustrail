import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/json_utils.dart';
import '../../domain/models/roam_catalog.dart';
import '../../domain/models/roam_graph.dart';
import '../../domain/models/roam_place.dart';

/// 只读漫游资产仓库：加载 `assets/data/roam/places.json` 与 `graphs/<placeId>.json`。
///
/// 与 `CatalogRepository` 同风格：首次加载后缓存，`validateOrThrow()` fail-fast。
class RoamRepository {
  RoamRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String placesAsset = 'assets/data/roam/places.json';

  final AssetBundle _bundle;
  RoamCatalog? _cache;

  Future<RoamCatalog> load({bool forceReload = false}) async {
    final RoamCatalog? cached = _cache;
    if (cached != null && !forceReload) return cached;
    final String placesRaw = await _bundle.loadString(placesAsset);
    final List<RoamPlace> places = parsePlaces(placesRaw);
    final Map<String, String> graphsRaw = <String, String>{};
    for (final RoamPlace place in places) {
      graphsRaw[place.id] = await _bundle.loadString(place.graphAsset);
    }
    final RoamCatalog catalog = parse(
      placesRaw: placesRaw,
      graphsRaw: graphsRaw,
    );
    _cache = catalog;
    return catalog;
  }

  static List<RoamPlace> parsePlaces(String placesRaw) {
    final List<Object?> raw = jsonList(jsonDecode(placesRaw), 'roamPlaces');
    return raw
        .map((Object? e) => RoamPlace.fromJson(jsonMap(e, 'roamPlaces[]')))
        .toList(growable: false);
  }

  /// 纯解析入口（单测可直接喂字符串）；缺图/结构错误由 `validateOrThrow` 抛出。
  static RoamCatalog parse({
    required String placesRaw,
    required Map<String, String> graphsRaw,
  }) {
    final List<RoamPlace> places = parsePlaces(placesRaw);
    final Map<String, RoamGraph> graphs = <String, RoamGraph>{};
    for (final RoamPlace place in places) {
      final String? graphRaw = graphsRaw[place.id];
      if (graphRaw == null) continue;
      graphs[place.id] = RoamGraph.fromJson(
        jsonMap(jsonDecode(graphRaw), 'roamGraph'),
      );
    }
    final RoamCatalog catalog = RoamCatalog(places: places, graphs: graphs);
    catalog.validateOrThrow();
    return catalog;
  }
}
