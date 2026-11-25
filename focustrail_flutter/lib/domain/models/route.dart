import 'enums.dart';
import 'equality.dart';
import 'json_utils.dart';
import 'milestone.dart';
import 'souvenir.dart';

/// 轨迹经纬度点（含海拔）。
class LatLngPoint {
  const LatLngPoint({required this.lat, required this.lng, required this.ele});

  factory LatLngPoint.fromJson(Map<String, dynamic> json) => LatLngPoint(
    lat: jsonDouble(json['lat'], 'coordinates[].lat'),
    lng: jsonDouble(json['lng'], 'coordinates[].lng'),
    ele: jsonDouble(json['ele'], 'coordinates[].ele'),
  );

  final double lat;
  final double lng;

  /// 海拔（米）。
  final double ele;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'lat': lat,
    'lng': lng,
    'ele': ele,
  };

  LatLngPoint copyWith({double? lat, double? lng, double? ele}) => LatLngPoint(
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    ele: ele ?? this.ele,
  );

  @override
  bool operator ==(Object other) =>
      other is LatLngPoint &&
      other.lat == lat &&
      other.lng == lng &&
      other.ele == ele;

  @override
  int get hashCode => deepHash(<Object?>[lat, lng, ele]);
}

/// 一条徒步路线（10 条静态目录数据）。
class Route {
  const Route({
    required this.id,
    required this.name,
    required this.englishName,
    required this.region,
    required this.country,
    required this.mountainRange,
    required this.themes,
    required this.difficulty,
    required this.distanceKm,
    required this.elevationGainM,
    required this.daysSuggested,
    required this.coverImage,
    required this.priceType,
    required this.intro,
    required this.bestSeason,
    required this.disclaimer,
    required this.coordinates,
    required this.milestones,
    required this.souvenir,
    this.priceYuan,
  }) : assert(difficulty >= 1 && difficulty <= 5, '难度必须为 1..5');

  factory Route.fromJson(Map<String, dynamic> json) => Route(
    id: jsonString(json['id'], 'route.id'),
    name: jsonString(json['name'], 'route.name'),
    englishName: jsonString(json['englishName'], 'route.englishName'),
    region: jsonString(json['region'], 'route.region'),
    country: jsonString(json['country'], 'route.country'),
    mountainRange: jsonString(json['mountainRange'], 'route.mountainRange'),
    themes: jsonList(json['themes'], 'route.themes')
        .map((Object? e) => jsonString(e, 'route.themes[]'))
        .toList(growable: false),
    difficulty: jsonInt(json['difficulty'], 'route.difficulty'),
    distanceKm: jsonDouble(json['distanceKm'], 'route.distanceKm'),
    elevationGainM: jsonInt(json['elevationGainM'], 'route.elevationGainM'),
    daysSuggested: jsonInt(json['daysSuggested'], 'route.daysSuggested'),
    coverImage: jsonString(json['coverImage'], 'route.coverImage'),
    priceType: RoutePriceType.fromWire(
      jsonString(json['priceType'], 'route.priceType'),
    ),
    priceYuan: jsonIntOrNull(json['priceYuan'], 'route.priceYuan'),
    intro: jsonString(json['intro'], 'route.intro'),
    bestSeason: jsonString(json['bestSeason'], 'route.bestSeason'),
    disclaimer: jsonString(json['disclaimer'], 'route.disclaimer'),
    coordinates: jsonList(json['coordinates'], 'route.coordinates')
        .map((Object? e) => LatLngPoint.fromJson(jsonMap(e, 'coordinates[]')))
        .toList(growable: false),
    milestones: jsonList(json['milestones'], 'route.milestones')
        .map((Object? e) => Milestone.fromJson(jsonMap(e, 'milestones[]')))
        .toList(growable: false),
    souvenir: Souvenir.fromJson(jsonMap(json['souvenir'], 'route.souvenir')),
  );

  final String id;
  final String name;
  final String englishName;
  final String region;
  final String country;
  final String mountainRange;
  final List<String> themes;
  final int difficulty;
  final double distanceKm;
  final int elevationGainM;
  final int daysSuggested;
  final String coverImage;
  final RoutePriceType priceType;
  final int? priceYuan;
  final String intro;
  final String bestSeason;
  final String disclaimer;
  final List<LatLngPoint> coordinates;
  final List<Milestone> milestones;
  final Souvenir souvenir;

  /// 官方总里程（米），里程碑与轨迹插值均以此为基准。
  double get totalMeters => distanceKm * 1000;

  /// 首段坐标（用于合成叙事时刻的海拔兜底）。
  LatLngPoint get startPoint => coordinates.isEmpty
      ? const LatLngPoint(lat: 0, lng: 0, ele: 0)
      : coordinates.first;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'englishName': englishName,
    'region': region,
    'country': country,
    'mountainRange': mountainRange,
    'themes': themes,
    'difficulty': difficulty,
    'distanceKm': distanceKm,
    'elevationGainM': elevationGainM,
    'daysSuggested': daysSuggested,
    'coverImage': coverImage,
    'priceType': priceType.wire,
    if (priceYuan != null) 'priceYuan': priceYuan,
    'intro': intro,
    'bestSeason': bestSeason,
    'disclaimer': disclaimer,
    'coordinates': coordinates.map((LatLngPoint p) => p.toJson()).toList(),
    'milestones': milestones.map((Milestone m) => m.toJson()).toList(),
    'souvenir': souvenir.toJson(),
  };

  Route copyWith({
    String? id,
    String? name,
    String? englishName,
    String? region,
    String? country,
    String? mountainRange,
    List<String>? themes,
    int? difficulty,
    double? distanceKm,
    int? elevationGainM,
    int? daysSuggested,
    String? coverImage,
    RoutePriceType? priceType,
    int? priceYuan,
    String? intro,
    String? bestSeason,
    String? disclaimer,
    List<LatLngPoint>? coordinates,
    List<Milestone>? milestones,
    Souvenir? souvenir,
  }) => Route(
    id: id ?? this.id,
    name: name ?? this.name,
    englishName: englishName ?? this.englishName,
    region: region ?? this.region,
    country: country ?? this.country,
    mountainRange: mountainRange ?? this.mountainRange,
    themes: themes ?? this.themes,
    difficulty: difficulty ?? this.difficulty,
    distanceKm: distanceKm ?? this.distanceKm,
    elevationGainM: elevationGainM ?? this.elevationGainM,
    daysSuggested: daysSuggested ?? this.daysSuggested,
    coverImage: coverImage ?? this.coverImage,
    priceType: priceType ?? this.priceType,
    priceYuan: priceYuan ?? this.priceYuan,
    intro: intro ?? this.intro,
    bestSeason: bestSeason ?? this.bestSeason,
    disclaimer: disclaimer ?? this.disclaimer,
    coordinates: coordinates ?? this.coordinates,
    milestones: milestones ?? this.milestones,
    souvenir: souvenir ?? this.souvenir,
  );

  @override
  bool operator ==(Object other) =>
      other is Route &&
      other.id == id &&
      other.name == name &&
      other.englishName == englishName &&
      other.region == region &&
      other.country == country &&
      other.mountainRange == mountainRange &&
      deepListEquals<String>(other.themes, themes) &&
      other.difficulty == difficulty &&
      other.distanceKm == distanceKm &&
      other.elevationGainM == elevationGainM &&
      other.daysSuggested == daysSuggested &&
      other.coverImage == coverImage &&
      other.priceType == priceType &&
      other.priceYuan == priceYuan &&
      other.intro == intro &&
      other.bestSeason == bestSeason &&
      other.disclaimer == disclaimer &&
      deepListEquals<LatLngPoint>(other.coordinates, coordinates) &&
      deepListEquals<Milestone>(other.milestones, milestones) &&
      other.souvenir == souvenir;

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    name,
    englishName,
    region,
    country,
    mountainRange,
    themes,
    difficulty,
    distanceKm,
    elevationGainM,
    daysSuggested,
    coverImage,
    priceType,
    priceYuan,
    intro,
    bestSeason,
    disclaimer,
    coordinates,
    milestones,
    souvenir,
  ]);
}
