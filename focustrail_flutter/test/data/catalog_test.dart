import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/repositories/catalog_repository.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/pending_moment.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/services/narrative_engine.dart';
import 'package:focustrail_flutter/domain/services/track_geometry.dart';

int routeCountOnDisk() =>
    (jsonDecode(File('assets/data/routes.json').readAsStringSync())
            as List<Object?>)
        .length;

TrailCatalog loadCatalog() {
  final Object? routes = jsonDecode(
    File('assets/data/routes.json').readAsStringSync(),
  );
  final Object? focusTags = jsonDecode(
    File('assets/data/focus_tags.json').readAsStringSync(),
  );
  final Object? narratives = jsonDecode(
    File('assets/data/narrative_segments.json').readAsStringSync(),
  );
  final Object? landmarks = jsonDecode(
    File('assets/data/trail_landmarks.json').readAsStringSync(),
  );
  return TrailCatalog.fromJson(
    routesJson: routes! as List<Object?>,
    encountersJson: focusTags! as Map<String, dynamic>,
    narrativesJson: narratives! as Map<String, dynamic>,
    landmarksJson: landmarks! as Map<String, dynamic>,
  );
}

void main() {
  group('CatalogRepository 运行时加载', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    for (final Locale locale in <Locale>[
      const Locale('zh'),
      const Locale('en'),
      const Locale('ja'),
      const Locale('zh', 'Hant'),
    ]) {
      test('$locale 合并全部内容文件并通过校验', () async {
        final TrailCatalog catalog = await CatalogRepository().load(
          locale: locale,
          forceReload: true,
        );

        expect(catalog.routes, hasLength(routeCountOnDisk()));
        expect(catalog.genericSegments, hasLength(4));
        expect(catalog.dayparts.dayparts, hasLength(5));
      });
    }

    test('通用叙事没有专属照片时回退到当前路线封面', () async {
      final TrailCatalog catalog = await CatalogRepository().load(
        forceReload: true,
      );
      final Route route = catalog.routes.firstWhere(
        (Route item) => catalog.narrativesFor(item.id).isEmpty,
      );
      final DateTime now = DateTime.utc(2026, 12, 14, 10, 20);
      final MomentOutputs outputs = NarrativeEngine(catalog: catalog)
          .assembleMomentOutputs(
            route: route,
            pendingMoments: <PendingMoment>[
              PendingMoment(
                id: 'generic-1',
                segmentIndex: 0,
                momentIndex: 0,
                triggeredAtIso: now.toIso8601String(),
                triggerMeters: 0,
                milestoneName: '',
                elevationM: 1000,
                weather: '',
                briefHint: '',
                kind: MomentKind.photo,
                triggerEffectiveSeconds: 600,
              ),
            ],
            focusTag: null,
            effectiveSeconds: 900,
            sessionId: 'sess-generic',
            abandoned: false,
            now: now,
          );

      expect(outputs.photos, hasLength(1));
      expect(outputs.photos.single.imageUrl, route.coverImage);
    });
  });

  group('静态目录 JSON 校验', () {
    final TrailCatalog catalog = loadCatalog();

    test('结构校验零错误', () {
      expect(catalog.validate(), isEmpty);
    });

    test('路线数量与基础分类', () {
      expect(catalog.routes, hasLength(routeCountOnDisk()));
      expect(catalog.focusTags, hasLength(5));
      expect(catalog.regionPresets, hasLength(6));
    });

    test('全库几何硬校验：无 >300m 长段、几何/声明里程比 0.97–1.03', () {
      for (final route in catalog.routes) {
        double geoMeters = 0;
        double maxSeg = 0;
        for (int i = 1; i < route.coordinates.length; i += 1) {
          final double seg = haversineMeters(
            route.coordinates[i - 1],
            route.coordinates[i],
          );
          geoMeters += seg;
          if (seg > maxSeg) maxSeg = seg;
        }
        expect(maxSeg, lessThanOrEqualTo(300), reason: route.id);
        final double ratio = geoMeters / (route.distanceKm * 1000);
        expect(ratio, inInclusiveRange(0.97, 1.03), reason: route.id);
      }
    });

    test('有叙事的路线均为 4 段且图片映射为 asset', () {
      for (final String routeId in catalog.narratives.keys) {
        final segments = catalog.narratives[routeId]!;
        expect(segments, hasLength(4), reason: routeId);
        for (final segment in segments) {
          expect(
            segment.photoUrl,
            startsWith('assets/images/'),
            reason: routeId,
          );
        }
      }
    });

    test('价格分布与目录总量自洽，且封面均已映射', () {
      final Map<String, int> counts = <String, int>{};
      for (final route in catalog.routes) {
        counts.update(
          route.priceType.wire,
          (int v) => v + 1,
          ifAbsent: () => 1,
        );
        expect(route.coverImage, startsWith('assets/images/'));
      }
      expect(
        counts.values.fold<int>(0, (int sum, int n) => sum + n),
        catalog.routes.length,
      );
      // B0 删除唯一 pro 路线后，B2 以 huayhuash-circuit 恢复三档权益。
      expect(counts['iap'], 2);
      expect(counts['pro'], 1);
    });
  });
}
