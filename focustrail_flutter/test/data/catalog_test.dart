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

        expect(catalog.routes, hasLength(36));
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
      expect(catalog.routes, hasLength(36));
      expect(catalog.focusTags, hasLength(5));
      expect(catalog.regionPresets, hasLength(6));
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

    test('价格分布 free33 / iap2 / pro1，且封面均已映射', () {
      final Map<String, int> counts = <String, int>{};
      for (final route in catalog.routes) {
        counts.update(
          route.priceType.wire,
          (int v) => v + 1,
          ifAbsent: () => 1,
        );
        expect(route.coverImage, startsWith('assets/images/'));
      }
      expect(counts['free'], 33);
      expect(counts['iap'], 2);
      expect(counts['pro'], 1);
    });
  });
}
