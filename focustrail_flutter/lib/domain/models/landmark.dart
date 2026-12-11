import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';

/// 地图地标类型。
enum LandmarkKind implements WireEnum {
  peak('peak'),
  water('water'),
  town('town'),
  pass('pass');

  const LandmarkKind(this.wire);

  @override
  final String wire;

  static LandmarkKind fromWire(String value) {
    for (final LandmarkKind k in values) {
      if (k.wire == value) return k;
    }
    throw FormatException('未知地标类型: $value'); // i18n-ignore: 内部异常消息
  }
}

/// 路线周边真实地理地标。
class TrailLandmark {
  const TrailLandmark({
    required this.id,
    required this.routeId,
    required this.name,
    required this.subtitle,
    required this.kind,
    required this.lat,
    required this.lng,
    this.eleM,
  });

  factory TrailLandmark.fromJson(Map<String, dynamic> json) => TrailLandmark(
    id: jsonString(json['id'], 'landmark.id'),
    routeId: jsonString(json['routeId'], 'landmark.routeId'),
    name: jsonString(json['name'], 'landmark.name'),
    subtitle: jsonString(json['subtitle'], 'landmark.subtitle'),
    kind: LandmarkKind.fromWire(jsonString(json['kind'], 'landmark.kind')),
    lat: jsonDouble(json['lat'], 'landmark.lat'),
    lng: jsonDouble(json['lng'], 'landmark.lng'),
    eleM: json['eleM'] == null
        ? null
        : jsonDouble(json['eleM'], 'landmark.eleM'),
  );

  final String id;
  final String routeId;
  final String name;
  final String subtitle;
  final LandmarkKind kind;
  final double lat;
  final double lng;
  final double? eleM;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'routeId': routeId,
    'name': name,
    'subtitle': subtitle,
    'kind': kind.wire,
    'lat': lat,
    'lng': lng,
    if (eleM != null) 'eleM': eleM,
  };

  @override
  bool operator ==(Object other) =>
      other is TrailLandmark &&
      other.id == id &&
      other.routeId == routeId &&
      other.name == name &&
      other.subtitle == subtitle &&
      other.kind == kind &&
      other.lat == lat &&
      other.lng == lng &&
      other.eleM == eleM;

  @override
  int get hashCode =>
      deepHash(<Object?>[id, routeId, name, subtitle, kind, lat, lng, eleM]);
}

/// 地图经纬度包围盒。
class GeoBounds {
  const GeoBounds({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  /// Web 数据结构：`[[south, west], [north, east]]`。
  factory GeoBounds.fromJson(Object? value, String path) {
    final List<Object?> rows = jsonList(value, path);
    if (rows.length != 2) {
      throw FormatException('$path 应为两组 [lat, lng]'); // i18n-ignore: 内部异常消息
    }
    final List<Object?> sw = jsonList(rows[0], '$path[0]');
    final List<Object?> ne = jsonList(rows[1], '$path[1]');
    if (sw.length != 2 || ne.length != 2) {
      throw FormatException('$path 每组应为 [lat, lng]'); // i18n-ignore: 内部异常消息
    }
    return GeoBounds(
      south: jsonDouble(sw[0], '$path[0][0]'),
      west: jsonDouble(sw[1], '$path[0][1]'),
      north: jsonDouble(ne[0], '$path[1][0]'),
      east: jsonDouble(ne[1], '$path[1][1]'),
    );
  }

  final double south;
  final double west;
  final double north;
  final double east;

  List<List<double>> toJson() => <List<double>>[
    <double>[south, west],
    <double>[north, east],
  ];

  @override
  bool operator ==(Object other) =>
      other is GeoBounds &&
      other.south == south &&
      other.west == west &&
      other.north == north &&
      other.east == east;

  @override
  int get hashCode => deepHash(<Object?>[south, west, north, east]);
}

/// 探索页的区域预设。
class MapRegionPreset {
  const MapRegionPreset({
    required this.id,
    required this.label,
    required this.bounds,
    this.maxZoom,
  });

  factory MapRegionPreset.fromJson(Map<String, dynamic> json) =>
      MapRegionPreset(
        id: jsonString(json['id'], 'preset.id'),
        label: jsonString(json['label'], 'preset.label'),
        bounds: GeoBounds.fromJson(json['bounds'], 'preset.bounds'),
        maxZoom: jsonIntOrNull(json['maxZoom'], 'preset.maxZoom'),
      );

  final String id;
  final String label;
  final GeoBounds bounds;
  final int? maxZoom;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'label': label,
    'bounds': bounds.toJson(),
    if (maxZoom != null) 'maxZoom': maxZoom,
  };

  @override
  bool operator ==(Object other) =>
      other is MapRegionPreset &&
      other.id == id &&
      other.label == label &&
      other.bounds == bounds &&
      other.maxZoom == maxZoom;

  @override
  int get hashCode => deepHash(<Object?>[id, label, bounds, maxZoom]);
}
