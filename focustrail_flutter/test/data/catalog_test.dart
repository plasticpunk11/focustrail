import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';

TrailCatalog loadCatalog() {
  final Object? routes = jsonDecode(
    File('assets/data/routes.json').readAsStringSync(),
  );
  final Object? encounters = jsonDecode(
    File('assets/data/encounters.json').readAsStringSync(),
  );
  final Object? narratives = jsonDecode(
    File('assets/data/narrative_segments.json').readAsStringSync(),
  );
  final Object? landmarks = jsonDecode(
    File('assets/data/trail_landmarks.json').readAsStringSync(),
  );
  final Object? achievements = jsonDecode(
    File('assets/data/achievements.json').readAsStringSync(),
  );
  return TrailCatalog.fromJson(
    routesJson: routes! as List<Object?>,
    encountersJson: encounters! as Map<String, dynamic>,
    narrativesJson: narratives! as Map<String, dynamic>,
    landmarksJson: landmarks! as Map<String, dynamic>,
    achievementsJson: achievements! as List<Object?>,
  );
}

void main() {
  group('静态目录 JSON 校验', () {
    final TrailCatalog catalog = loadCatalog();

    test('结构校验零错误', () {
      expect(catalog.validate(), isEmpty);
    });

    test('条目数量与 Web 一致', () {
      expect(catalog.routes, hasLength(10));
      expect(catalog.encounters, hasLength(29));
      expect(catalog.focusTags, hasLength(5));
      expect(catalog.narratives.keys, hasLength(10));
      expect(
        catalog.narratives.values.fold<int>(
          0,
          (int sum, List<Object?> list) => sum + list.length,
        ),
        40,
      );
      expect(catalog.landmarks, hasLength(21));
      expect(catalog.regionPresets, hasLength(6));
      expect(catalog.achievements, hasLength(6));
      expect(catalog.routeShortPlaceLabels, hasLength(10));
    });

    test('每条路线 4 段叙事且图片映射为 asset 路径', () {
      for (final String routeId in catalog.narratives.keys) {
        final segments = catalog.narratives[routeId]!;
        expect(segments, hasLength(4), reason: routeId);
        for (final segment in segments) {
          expect(segment.photoUrl, startsWith('assets/images/'));
        }
      }
    });

    test('价格分布 free5 / iap4 / pro1，且封面均已映射', () {
      final Map<String, int> counts = <String, int>{};
      for (final route in catalog.routes) {
        counts.update(
          route.priceType.wire,
          (int v) => v + 1,
          ifAbsent: () => 1,
        );
        expect(route.coverImage, startsWith('assets/images/'));
      }
      expect(counts['free'], 5);
      expect(counts['iap'], 4);
      expect(counts['pro'], 1);
    });

    test('奇遇 milestoneIndex 均落在路线里程碑范围内', () {
      for (final encounter in catalog.encounters) {
        final route = catalog.routeById(encounter.routeId)!;
        expect(encounter.milestoneIndex, greaterThan(0));
        expect(
          encounter.milestoneIndex,
          lessThan(route.milestones.length),
          reason: encounter.id,
        );
      }
    });
  });
}
