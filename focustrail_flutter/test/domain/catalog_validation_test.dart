import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/landmark.dart';
import 'package:focustrail_flutter/domain/models/milestone.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/domain/models/route.dart';

import '../helpers/catalog_fixture.dart';

final TrailCatalog _base = loadCatalogFromDisk();

TrailCatalog catalogWith({
  List<Route>? routes,
  List<FocusTag>? focusTags,
  Map<String, List<NarrativeSegment>>? narratives,
  List<TrailLandmark>? landmarks,
  List<MapRegionPreset>? regionPresets,
  Map<String, String>? labels,
}) => TrailCatalog(
  routes: routes ?? _base.routes,
  focusTags: focusTags ?? _base.focusTags,
  narratives: narratives ?? _base.narratives,
  landmarks: landmarks ?? _base.landmarks,
  regionPresets: regionPresets ?? _base.regionPresets,
  routeShortPlaceLabels: labels ?? _base.routeShortPlaceLabels,
);

void main() {
  final Route route = _base.requireRoute('wugongshan-classic');

  group('TrailCatalog.validate 失败路径', () {
    test('空目录返回全部数量错误', () {
      final TrailCatalog empty = TrailCatalog(
        routes: const <Route>[],
        focusTags: const <FocusTag>[],
        narratives: const <String, List<NarrativeSegment>>{},
        landmarks: const <TrailLandmark>[],
        regionPresets: const <MapRegionPreset>[],
        routeShortPlaceLabels: const <String, String>{},
      );
      final List<String> errors = empty.validate();
      // validate 已改为纯结构校验（目录数量动态化，不再有固定条数契约）。
      expect(errors, contains('routes 为空'));
      expect(
        () => empty.validateOrThrow(),
        throwsA(isA<CatalogValidationException>()),
      );
    });

    test('路线结构错误：重复 id / 坐标越界 / 里程碑异常 / 价格缺失', () {
      final Route bad = route.copyWith(
        coordinates: <LatLngPoint>[
          const LatLngPoint(lat: 91, lng: 200, ele: 0),
        ],
        milestones: <Milestone>[
          const Milestone(
            name: 'start',
            km: 1,
            icon: MilestoneIcon.start,
            note: '',
          ),
          const Milestone(
            name: 'bad',
            km: 0.5,
            icon: MilestoneIcon.camp,
            note: '',
          ),
        ],
        coverImage: '/src/assets/images/x.jpg',
        priceType: RoutePriceType.iap,
      );
      final List<String> errors = catalogWith(
        routes: <Route>[bad, bad],
      ).validate();

      expect(errors, contains('路线 id 重复: ${bad.id}'));
      expect(errors, anyElement(contains('坐标 lat 越界')));
      expect(errors, anyElement(contains('坐标 lng 越界')));
      expect(errors, anyElement(contains('首个里程碑 km 必须为 0')));
      expect(errors, anyElement(contains('里程碑 km 未严格递增')));
      expect(errors, anyElement(contains('末位里程碑缺少 isFinish')));
      expect(errors, anyElement(contains('封面路径未映射为 asset')));
      expect(errors, anyElement(contains('IAP 路线缺少 priceYuan')));
    });

    test('叙事缺失 / 空池 / 图片路径', () {
      final NarrativeSegment segment = _base.narratives[route.id]!.first;
      final List<String> errors = catalogWith(
        routes: <Route>[route],
        narratives: <String, List<NarrativeSegment>>{
          route.id: <NarrativeSegment>[
            segment.copyWith(
              weatherPool: <String>[],
              photoUrl: '/src/assets/images/x.jpg',
            ),
          ],
        },
      ).validate();
      // 段数下限校验已随固定条数契约移除；空池与资产映射仍受保护。
      expect(errors, anyElement(contains('叙事段存在空池')));
      expect(errors, anyElement(contains('叙事图片路径未映射为 asset')));
    });

    test('内置标签不允许标记为自定义', () {
      final List<FocusTag> tags = _base.focusTags
          .map((FocusTag tag) => tag.copyWith(isCustom: true))
          .toList();
      final List<String> errors = catalogWith(focusTags: tags).validate();
      expect(errors, anyElement(contains('内置标签不应为自定义')));
    });

    test('合法目录 validate 为空', () {
      expect(_base.validate(), isEmpty);
    });
  });
}
