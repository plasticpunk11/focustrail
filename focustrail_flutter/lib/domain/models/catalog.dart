import 'achievement.dart';
import 'dayparts.dart';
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
      // i18n-ignore: 内部异常消息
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
    this.dayparts = DaypartsCatalog.empty,
    this.genericSegments = const <NarrativeSegment>[],
    this.contentVersion = '',
  });

  /// 从 7 份 assets JSON 的解码结果构造。
  factory TrailCatalog.fromJson({
    required List<Object?> routesJson,
    required Map<String, dynamic> encountersJson,
    required Map<String, dynamic> narrativesJson,
    required Map<String, dynamic> landmarksJson,
    required List<Object?> achievementsJson,
    Map<String, dynamic>? daypartsJson,
    Map<String, dynamic>? genericJson,
    String contentVersion = '',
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

    final DaypartsCatalog dayparts = daypartsJson == null
        ? DaypartsCatalog.empty
        : DaypartsCatalog.fromJson(daypartsJson);
    final List<NarrativeSegment> generic = genericJson == null
        ? const <NarrativeSegment>[]
        : jsonList(genericJson['segments'], 'generic.segments')
              .map(
                (Object? e) => NarrativeSegment.fromJson(
                  jsonMap(e, 'generic.segments[]'),
                ),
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
      dayparts: dayparts,
      genericSegments: generic,
      contentVersion: contentVersion,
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

  /// 时段/天气词池（P3-6）。
  final DaypartsCatalog dayparts;

  /// 通用拾光模板段（无叙事路线占位，4 段，D8）。
  final List<NarrativeSegment> genericSegments;

  /// 内容版本指纹（`tool/i18n.dart stamp` 写入 content_meta.json，
  /// D4/D5）：拾光 renderRef 携带它，切语言重建时判定是否一致。
  final String contentVersion;

  Route? routeById(String routeId) {
    for (final Route route in routes) {
      if (route.id == routeId) return route;
    }
    return null;
  }

  Route requireRoute(String routeId) {
    final Route? route = routeById(routeId);
    if (route == null) throw StateError('未知路线: $routeId'); // i18n-ignore: 内部异常消息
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

  /// 取路线叙事段；缺失返回**空列表**（不再跨路线回落，D8）。
  /// 有无叙事由 `narrativesFor(id).isEmpty` 派生（B10：旧实现还会在
  /// 空列表上抛 `narratives.first` 异常）。
  List<NarrativeSegment> narrativesFor(String routeId) {
    final List<NarrativeSegment>? own = narratives[routeId];
    if (own != null && own.isNotEmpty) return own;
    return const <NarrativeSegment>[];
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

    if (routes.isEmpty) {
      errors.add('routes 为空'); // i18n-ignore: 内部异常消息
    }

    final Set<String> routeIds = <String>{};
    for (final Route route in routes) {
      if (!routeIds.add(route.id)) {
        errors.add('路线 id 重复: ${route.id}'); // i18n-ignore: 内部异常消息
      }
      if (route.coordinates.isEmpty) {
        errors.add('${route.id} 缺少坐标'); // i18n-ignore: 内部异常消息
      }
      for (final LatLngPoint point in route.coordinates) {
        if (point.lat < -90 || point.lat > 90) {
          errors.add('${route.id} 坐标 lat 越界: ${point.lat}'); // i18n-ignore: 内部异常消息
        }
        if (point.lng < -180 || point.lng > 180) {
          errors.add('${route.id} 坐标 lng 越界: ${point.lng}'); // i18n-ignore: 内部异常消息
        }
      }
      if (route.milestones.isEmpty) {
        errors.add('${route.id} 缺少里程碑'); // i18n-ignore: 内部异常消息
        continue;
      }
      if (route.milestones.first.km != 0) {
        errors.add('${route.id} 首个里程碑 km 必须为 0'); // i18n-ignore: 内部异常消息
      }
      for (int i = 1; i < route.milestones.length; i += 1) {
        if (route.milestones[i].km <= route.milestones[i - 1].km) {
          errors.add('${route.id} 里程碑 km 未严格递增（index $i）'); // i18n-ignore: 内部异常消息
        }
      }
      if (!route.milestones.last.isFinish) {
        errors.add('${route.id} 末位里程碑缺少 isFinish'); // i18n-ignore: 内部异常消息
      }
      if (!route.coverImage.startsWith('assets/images/')) {
        errors.add('${route.id} 封面路径未映射为 asset: ${route.coverImage}'); // i18n-ignore: 内部异常消息
      }
      if (route.priceType.wire == 'iap' && route.priceYuan == null) {
        errors.add('${route.id} IAP 路线缺少 priceYuan'); // i18n-ignore: 内部异常消息
      }
    }

    for (final TrailEncounter encounter in encounters) {
      final Route? route = routeById(encounter.routeId);
      if (route == null) {
        errors.add('奇遇 ${encounter.id} 指向未知路线 ${encounter.routeId}'); // i18n-ignore: 内部异常消息
        continue;
      }
      if (encounter.milestoneIndex <= 0 ||
          encounter.milestoneIndex >= route.milestones.length) {
        errors.add(
          // i18n-ignore: 内部异常消息
          '奇遇 ${encounter.id} milestoneIndex 越界: '
          '${encounter.milestoneIndex}/${route.milestones.length}',
        );
      }
    }

    narratives.forEach((String routeId, List<NarrativeSegment> list) {
      if (routeById(routeId) == null) {
        errors.add('叙事指向未知路线: $routeId'); // i18n-ignore: 内部异常消息
        return;
      }
      if (list.isEmpty) {
        errors.add('$routeId 叙事段为空'); // i18n-ignore: 内部异常消息
        return;
      }
      for (final NarrativeSegment segment in list) {
        if (!segment.photoUrl.startsWith('assets/images/')) {
          // i18n-ignore: 内部异常消息
          errors.add('$routeId 叙事图片路径未映射为 asset: ${segment.photoUrl}');
        }
        if (segment.weatherPool.isEmpty ||
            segment.journalTitles.isEmpty ||
            segment.sensoryDetails.isEmpty ||
            segment.reflectionHooks.isEmpty ||
            segment.photoCaptions.isEmpty) {
          errors.add('$routeId 叙事段存在空池: ${segment.placeLabel}'); // i18n-ignore: 内部异常消息
        }
      }
    });

    for (final FocusTag tag in focusTags) {
      if (tag.isCustom) {
        errors.add('内置标签不应为自定义: ${tag.id}'); // i18n-ignore: 内部异常消息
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
