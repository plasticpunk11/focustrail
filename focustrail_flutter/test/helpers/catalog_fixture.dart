import 'dart:convert';
import 'dart:io';

import 'package:focustrail_flutter/domain/models/catalog.dart';

/// 单测辅助：从 `assets/data` 读取并校验目录。
TrailCatalog loadCatalogFromDisk() {
  return CatalogRepositoryParser.parse(
    routesRaw: File('assets/data/routes.json').readAsStringSync(),
    focusTagsRaw: File('assets/data/focus_tags.json').readAsStringSync(),
    narrativesRaw: File(
      'assets/data/narrative_segments.json',
    ).readAsStringSync(),
    landmarksRaw: File('assets/data/trail_landmarks.json').readAsStringSync(),
  );
}

/// 避免测试直接依赖 data 层（domain 亦可如此解析）。
class CatalogRepositoryParser {
  static TrailCatalog parse({
    required String routesRaw,
    required String focusTagsRaw,
    required String narrativesRaw,
    required String landmarksRaw,
  }) {
    final TrailCatalog catalog = TrailCatalog.fromJson(
      routesJson: (jsonDecode(routesRaw) as List<dynamic>).cast<Object?>(),
      encountersJson: jsonDecode(focusTagsRaw) as Map<String, dynamic>,
      narrativesJson: jsonDecode(narrativesRaw) as Map<String, dynamic>,
      landmarksJson: jsonDecode(landmarksRaw) as Map<String, dynamic>,
    );
    catalog.validateOrThrow();
    return catalog;
  }
}

/// 单测辅助：加载完整目录（含 dayparts / 通用模板 / world_now）。
TrailCatalog loadFullCatalogFromDisk() {
  final TrailCatalog catalog = TrailCatalog.fromJson(
    routesJson:
        (jsonDecode(File('assets/data/routes.json').readAsStringSync())
                as List<dynamic>)
            .cast<Object?>(),
    encountersJson:
        jsonDecode(File('assets/data/focus_tags.json').readAsStringSync())
            as Map<String, dynamic>,
    narrativesJson:
        jsonDecode(
              File('assets/data/narrative_segments.json').readAsStringSync(),
            )
            as Map<String, dynamic>,
    landmarksJson:
        jsonDecode(File('assets/data/trail_landmarks.json').readAsStringSync())
            as Map<String, dynamic>,
    daypartsJson:
        jsonDecode(File('assets/data/dayparts.json').readAsStringSync())
            as Map<String, dynamic>,
    genericJson:
        jsonDecode(
              File('assets/data/narrative_generic.json').readAsStringSync(),
            )
            as Map<String, dynamic>,
    worldNowJson:
        jsonDecode(File('assets/data/world_now.json').readAsStringSync())
            as Map<String, dynamic>,
  );
  catalog.validateOrThrow();
  return catalog;
}
