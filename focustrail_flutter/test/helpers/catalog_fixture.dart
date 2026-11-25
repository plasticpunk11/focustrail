import 'dart:convert';
import 'dart:io';

import 'package:focustrail_flutter/domain/models/catalog.dart';

/// 单测辅助：从 `assets/data` 读取并校验目录。
TrailCatalog loadCatalogFromDisk() {
  return CatalogRepositoryParser.parse(
    routesRaw: File('assets/data/routes.json').readAsStringSync(),
    encountersRaw: File('assets/data/encounters.json').readAsStringSync(),
    narrativesRaw: File(
      'assets/data/narrative_segments.json',
    ).readAsStringSync(),
    landmarksRaw: File('assets/data/trail_landmarks.json').readAsStringSync(),
    achievementsRaw: File('assets/data/achievements.json').readAsStringSync(),
  );
}

/// 避免测试直接依赖 data 层（domain 亦可如此解析）。
class CatalogRepositoryParser {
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
