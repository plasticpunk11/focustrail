import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/catalog.dart';

/// 启动加载一次的只读目录（routes / encounters / narratives / landmarks / achievements）。
class CatalogRepository {
  CatalogRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  TrailCatalog? _cache;

  Future<TrailCatalog> load({bool forceReload = false}) async {
    final TrailCatalog? cached = _cache;
    if (cached != null && !forceReload) return cached;

    final String routesRaw = await _bundle.loadString(
      'assets/data/routes.json',
    );
    final String encountersRaw = await _bundle.loadString(
      'assets/data/encounters.json',
    );
    final String narrativesRaw = await _bundle.loadString(
      'assets/data/narrative_segments.json',
    );
    final String landmarksRaw = await _bundle.loadString(
      'assets/data/trail_landmarks.json',
    );
    final String achievementsRaw = await _bundle.loadString(
      'assets/data/achievements.json',
    );

    final TrailCatalog catalog = parse(
      routesRaw: routesRaw,
      encountersRaw: encountersRaw,
      narrativesRaw: narrativesRaw,
      landmarksRaw: landmarksRaw,
      achievementsRaw: achievementsRaw,
    );
    _cache = catalog;
    return catalog;
  }

  /// 纯解析入口（单测可直接喂字符串）。
  static TrailCatalog parse({
    required String routesRaw,
    required String encountersRaw,
    required String narrativesRaw,
    required String landmarksRaw,
    required String achievementsRaw,
  }) {
    final TrailCatalog catalog = TrailCatalog.fromJson(
      routesJson: (jsonDecode(routesRaw) as List<dynamic>).cast<Object?>(),
      encountersJson: jsonDecode(encountersRaw) as Map<String, dynamic>,
      narrativesJson: jsonDecode(narrativesRaw) as Map<String, dynamic>,
      landmarksJson: jsonDecode(landmarksRaw) as Map<String, dynamic>,
      achievementsJson: (jsonDecode(achievementsRaw) as List<dynamic>)
          .cast<Object?>(),
    );
    catalog.validateOrThrow();
    return catalog;
  }
}
