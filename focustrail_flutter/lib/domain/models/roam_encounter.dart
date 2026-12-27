import 'equality.dart';
import 'json_utils.dart';
import 'roam_graph.dart';

/// 路线上的 POI 锚点（构建/生成期确定，运行期按里程触发）。
class RoamEncounterSeed {
  const RoamEncounterSeed({
    required this.poiId,
    required this.name,
    this.nameEn,
    required this.category,
    required this.atM,
    required this.lat,
    required this.lng,
    required this.offsetM,
    required this.shortLineKey,
  });

  factory RoamEncounterSeed.fromJson(Map<String, dynamic> json) =>
      RoamEncounterSeed(
        poiId: jsonString(json['poiId'], 'roamEncounterSeed.poiId'),
        name: jsonString(json['name'], 'roamEncounterSeed.name'),
        nameEn: jsonStringOrNull(json['nameEn'], 'roamEncounterSeed.nameEn'),
        category: RoamPoiCategory.fromWire(
          jsonString(json['category'], 'roamEncounterSeed.category'),
        ),
        atM: jsonDouble(json['atM'], 'roamEncounterSeed.atM'),
        lat: jsonDouble(json['lat'], 'roamEncounterSeed.lat'),
        lng: jsonDouble(json['lng'], 'roamEncounterSeed.lng'),
        offsetM: jsonDouble(json['offsetM'], 'roamEncounterSeed.offsetM'),
        shortLineKey: jsonString(
          json['shortLineKey'],
          'roamEncounterSeed.shortLineKey',
        ),
      );

  final String poiId;
  final String name;
  final String? nameEn;
  final RoamPoiCategory category;
  final double atM;
  final double lat;
  final double lng;
  final double offsetM;
  final String shortLineKey;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'poiId': poiId,
    'name': name,
    if (nameEn != null && nameEn != name) 'nameEn': nameEn,
    'category': category.wire,
    'atM': atM,
    'lat': lat,
    'lng': lng,
    'offsetM': offsetM,
    'shortLineKey': shortLineKey,
  };

  @override
  bool operator ==(Object other) =>
      other is RoamEncounterSeed &&
      other.poiId == poiId &&
      other.name == name &&
      other.nameEn == nameEn &&
      other.category == category &&
      other.atM == atM &&
      other.lat == lat &&
      other.lng == lng &&
      other.offsetM == offsetM &&
      other.shortLineKey == shortLineKey;

  @override
  int get hashCode => deepHash(<Object?>[
    poiId,
    name,
    nameEn,
    category,
    atM,
    lat,
    lng,
    offsetM,
    shortLineKey,
  ]);
}

/// 已触发的漫游 encounter（持久化到会话/快照）。
class RoamEncounter {
  const RoamEncounter({
    required this.poiId,
    required this.name,
    required this.category,
    required this.atM,
    required this.atSeconds,
    required this.triggeredAt,
  });

  factory RoamEncounter.fromJson(Map<String, dynamic> json) => RoamEncounter(
    poiId: jsonString(json['poiId'], 'roamEncounter.poiId'),
    name: jsonString(json['name'], 'roamEncounter.name'),
    category: RoamPoiCategory.fromWire(
      jsonString(json['category'], 'roamEncounter.category'),
    ),
    atM: jsonDouble(json['atM'], 'roamEncounter.atM'),
    atSeconds: jsonDouble(json['atSeconds'], 'roamEncounter.atSeconds'),
    triggeredAt: DateTime.parse(
      jsonString(json['triggeredAt'], 'roamEncounter.triggeredAt'),
    ),
  );

  final String poiId;
  final String name;
  final RoamPoiCategory category;
  final double atM;
  final double atSeconds;
  final DateTime triggeredAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'poiId': poiId,
    'name': name,
    'category': category.wire,
    'atM': atM,
    'atSeconds': atSeconds,
    'triggeredAt': triggeredAt.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is RoamEncounter &&
      other.poiId == poiId &&
      other.name == name &&
      other.category == category &&
      other.atM == atM &&
      other.atSeconds == atSeconds &&
      other.triggeredAt == triggeredAt;

  @override
  int get hashCode =>
      deepHash(<Object?>[poiId, name, category, atM, atSeconds, triggeredAt]);
}
