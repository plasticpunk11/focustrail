import 'achievement.dart';
import 'encounter.dart';
import 'focus_tag.dart';
import 'json_utils.dart';
import 'landmark.dart';
import 'narrative.dart';
import 'route.dart';

/// 目录校验失败（fail-fast）。
class CatalogValidationException implements Exception {
  const CatalogValidationException(this.errors);

  final List<String> errors;

  @override
  String toString() =>
      '目录数据校验失败:\n${errors.map((String e) => ' - $e').join('\n')}';
}

/// 启动时加载一次的只读静态目录。
class TrailCatalog {
  TrailCatalog({
    required this.routes,
    required this.encounters,
    required this.focusTags,
    required this.narratives,
    required this.landmarks,
    required this.regionPresets,
    required this.routeShortPlaceLabels,
    required this.achievements,
  });

  /// 从 5 份 assets JSON 的解码结果构造。
  factory TrailCatalog.fromJson({
    required List<Object?> routesJson,
    required Map<String, dynamic> encountersJson,
    required Map<String, dynamic> narrativesJson,
    required Map<String, dynamic> landmarksJson,
    required List<Object?> achievementsJson,
  }) {
    final List<Route> routes = routesJson
        .map((Object? e) => Route.fromJson(jsonMap(e, 'routes[]')))
        .toList(growable: false);
    final List<FocusTag> tags =
        jsonList(encountersJson['focusTags'], 'encounters.focusTags')
            .map((Object? e) => FocusTag.fromJson(jsonMap(e, 'focusTags[]')))
            .toList(growable: false);
    final List<TrailEncounter> encounters =
        jsonList(encountersJson['encounters'], 'encounters.encounters')
            .map(
              (Object? e) =>
                  TrailEncounter.fromJson(jsonMap(e, 'encounters[]')),
            )
            .toList(growable: false);
    final Map<String, dynamic> rawNarratives = jsonMap(
      narrativesJson['narratives'],
      'narratives.narratives',
    );
    final Map<String, List<NarrativeSegment>> narratives =
        <String, List<NarrativeSegment>>{
          for (final MapEntry<String, dynamic> entry in rawNarratives.entries)
            entry.key: jsonList(entry.value, 'narratives.${entry.key}')
                .map(
                  (Object? e) => NarrativeSegment.fromJson(
                    jsonMap(e, 'narratives.${entry.key}[]'),
                  ),
                )
                .toList(growable: false),
        };
    final List<TrailLandmark> landmarks =
        jsonList(landmarksJson['landmarks'], 'landmarks.landmarks')
            .map(
              (Object? e) => TrailLandmark.fromJson(jsonMap(e, 'landmarks[]')),
            )
            .toList(growable: false);
    final List<MapRegionPreset> presets =
        jsonList(landmarksJson['regionPresets'], 'landmarks.regionPresets')
            .map(
              (Object? e) =>
                  MapRegionPreset.fromJson(jsonMap(e, 'regionPresets[]')),
            )
            .toList(growable: false);
    final Map<String, dynamic> rawLabels = jsonMap(
      landmarksJson['routeShortPlaceLabels'],
      'landmarks.routeShortPlaceLabels',
    );
    final Map<String, String> shortLabels = <String, String>{
      for (final MapEntry<String, dynamic> entry in rawLabels.entries)
        entry.key: jsonString(
          entry.value,
          'routeShortPlaceLabels.${entry.key}',
        ),
    };
    final List<AchievementDef> achievements = achievementsJson
        .map(
          (Object? e) => AchievementDef.fromJson(jsonMap(e, 'achievements[]')),
        )
        .toList(growable: false);

    return TrailCatalog(
      routes: routes,
      encounters: encounters,
      focusTags: tags,
      narratives: narratives,
      landmarks: landmarks,
      regionPresets: presets,
      routeShortPlaceLabels: shortLabels,
      achievements: achievements,
    );
  }

  static const int expectedRoutes = 10;
  static const int expectedEncounters = 29;
  static const int expectedBuiltInTags = 5;
  static const int expectedNarrativesPerRoute = 4;
  static const int expectedLandmarks = 21;
  static const int expectedPresets = 6;
  static const int expectedAchievements = 6;

  final List<Route> routes;
  final List<TrailEncounter> encounters;
  final List<FocusTag> focusTags;

  /// routeId → 4 段叙事。
  final Map<String, List<NarrativeSegment>> narratives;
  final List<TrailLandmark> landmarks;
  final List<MapRegionPreset> regionPresets;
  final Map<String, String> routeShortPlaceLabels;
  final List<AchievementDef> achievements;

  /// 叙事兜底路线（与 Web 一致：wugongshan-classic）。
  static const String fallbackNarrativeRouteId = 'wugongshan-classic';

  Route? routeById(String routeId) {
    for (final Route route in routes) {
      if (route.id == routeId) return route;
    }
    return null;
  }

  Route requireRoute(String routeId) {
    final Route? route = routeById(routeId);
    if (route == null) throw StateError('未知路线: $routeId');
    return route;
  }

  TrailEncounter? encounterForMilestone(String routeId, int milestoneIndex) {
    for (final TrailEncounter encounter in encounters) {
      if (encounter.routeId == routeId &&
          encounter.milestoneIndex == milestoneIndex) {
        return encounter;
      }
    }
    return null;
  }

  /// 取路线叙事段，缺省回落到 wugongshan（Web 行为）。
  List<NarrativeSegment> narrativesFor(String routeId) {
    final List<NarrativeSegment>? own = narratives[routeId];
    if (own != null && own.isNotEmpty) return own;
    final List<NarrativeSegment>? fallback =
        narratives[fallbackNarrativeRouteId];
    if (fallback != null && fallback.isNotEmpty) return fallback;
    throw StateError('缺少叙事兜底路线 $fallbackNarrativeRouteId');
  }

  FocusTag? focusTagById(String? tagId) {
    if (tagId == null) return null;
    for (final FocusTag tag in focusTags) {
      if (tag.id == tagId) return tag;
    }
    return null;
  }

  String shortLabelFor(String routeId) =>
      routeShortPlaceLabels[routeId] ?? routeId;

  /// 结构性校验；返回全部错误（空表示通过）。
  List<String> validate() {
    final List<String> errors = <String>[];

    void expectCount(int actual, int expected, String label) {
      if (actual != expected) {
        errors.add('$label 应为 $expected，实际 $actual');
      }
    }

    expectCount(routes.length, expectedRoutes, 'routes');
    expectCount(encounters.length, expectedEncounters, 'encounters');
    expectCount(focusTags.length, expectedBuiltInTags, '内置标签');
    expectCount(landmarks.length, expectedLandmarks, 'landmarks');
    expectCount(regionPresets.length, expectedPresets, '区域预设');
    expectCount(achievements.length, expectedAchievements, 'achievements');
    expectCount(routeShortPlaceLabels.length, expectedRoutes, '路线短标签');

    final Set<String> routeIds = <String>{};
    for (final Route route in routes) {
      if (!routeIds.add(route.id)) {
        errors.add('路线 id 重复: ${route.id}');
      }
      if (route.coordinates.isEmpty) {
        errors.add('${route.id} 缺少坐标');
      }
      for (final LatLngPoint point in route.coordinates) {
        if (point.lat < -90 || point.lat > 90) {
          errors.add('${route.id} 坐标 lat 越界: ${point.lat}');
        }
        if (point.lng < -180 || point.lng > 180) {
          errors.add('${route.id} 坐标 lng 越界: ${point.lng}');
        }
      }
      if (route.milestones.isEmpty) {
        errors.add('${route.id} 缺少里程碑');
        continue;
      }
      if (route.milestones.first.km != 0) {
        errors.add('${route.id} 首个里程碑 km 必须为 0');
      }
      for (int i = 1; i < route.milestones.length; i += 1) {
        if (route.milestones[i].km <= route.milestones[i - 1].km) {
          errors.add('${route.id} 里程碑 km 未严格递增（index $i）');
        }
      }
      if (!route.milestones.last.isFinish) {
        errors.add('${route.id} 末位里程碑缺少 isFinish');
      }
      if (!route.coverImage.startsWith('assets/images/')) {
        errors.add('${route.id} 封面路径未映射为 asset: ${route.coverImage}');
      }
      if (route.priceType.wire == 'iap' && route.priceYuan == null) {
        errors.add('${route.id} IAP 路线缺少 priceYuan');
      }
    }

    for (final TrailEncounter encounter in encounters) {
      final Route? route = routeById(encounter.routeId);
      if (route == null) {
        errors.add('奇遇 ${encounter.id} 指向未知路线 ${encounter.routeId}');
        continue;
      }
      if (encounter.milestoneIndex <= 0 ||
          encounter.milestoneIndex >= route.milestones.length) {
        errors.add(
          '奇遇 ${encounter.id} milestoneIndex 越界: '
          '${encounter.milestoneIndex}/${route.milestones.length}',
        );
      }
    }

    expectCount(narratives.length, expectedRoutes, '叙事路线');
    int segmentTotal = 0;
    for (final Route route in routes) {
      final List<NarrativeSegment>? list = narratives[route.id];
      if (list == null) {
        errors.add('${route.id} 缺少叙事段落');
        continue;
      }
      segmentTotal += list.length;
      if (list.length != expectedNarrativesPerRoute) {
        errors.add(
          '${route.id} 叙事段应为 $expectedNarrativesPerRoute，实际 ${list.length}',
        );
      }
      for (final NarrativeSegment segment in list) {
        if (!segment.photoUrl.startsWith('assets/images/')) {
          errors.add('${route.id} 叙事图片路径未映射为 asset: ${segment.photoUrl}');
        }
        if (segment.weatherPool.isEmpty ||
            segment.journalTitles.isEmpty ||
            segment.sensoryDetails.isEmpty ||
            segment.reflectionHooks.isEmpty ||
            segment.photoCaptions.isEmpty) {
          errors.add('${route.id} 叙事段存在空池: ${segment.placeLabel}');
        }
      }
    }
    expectCount(
      segmentTotal,
      expectedRoutes * expectedNarrativesPerRoute,
      '叙事总段数',
    );

    for (final FocusTag tag in focusTags) {
      if (tag.isCustom) {
        errors.add('内置标签不应为自定义: ${tag.id}');
      }
    }

    return errors;
  }

  /// 校验失败直接抛异常（启动期 fail-fast）。
  void validateOrThrow() {
    final List<String> errors = validate();
    if (errors.isNotEmpty) throw CatalogValidationException(errors);
  }
}
