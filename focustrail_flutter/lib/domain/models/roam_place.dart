import 'equality.dart';
import 'json_utils.dart';
import 'roam_session.dart';

class RoamStartAnchor {
  const RoamStartAnchor({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.nodeId,
  });

  factory RoamStartAnchor.fromJson(Map<String, dynamic> json) {
    final Object? rawNodeId = json['nodeId'];
    String? nodeId;
    if (rawNodeId is int) {
      nodeId = 'n$rawNodeId';
    } else if (rawNodeId is String && rawNodeId.isNotEmpty) {
      nodeId = rawNodeId.startsWith('n') ? rawNodeId : 'n$rawNodeId';
    }
    return RoamStartAnchor(
      id: jsonString(json['id'], 'roamStartAnchor.id'),
      name: jsonString(json['name'], 'roamStartAnchor.name'),
      lat: jsonDouble(json['lat'], 'roamStartAnchor.lat'),
      lng: jsonDouble(json['lng'], 'roamStartAnchor.lng'),
      nodeId: nodeId,
    );
  }

  final String id;
  final String name;
  final double lat;
  final double lng;
  final String? nodeId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'lat': lat,
    'lng': lng,
    if (nodeId != null)
      'nodeId': int.tryParse(nodeId!.replaceFirst('n', '')) ?? nodeId,
  };

  @override
  bool operator ==(Object other) =>
      other is RoamStartAnchor &&
      other.id == id &&
      other.name == name &&
      other.lat == lat &&
      other.lng == lng &&
      other.nodeId == nodeId;

  @override
  int get hashCode => deepHash(<Object?>[id, name, lat, lng, nodeId]);
}

class RoamPlace {
  const RoamPlace({
    required this.id,
    required this.name,
    required this.englishName,
    required this.country,
    this.countryCode,
    required this.region,
    required this.centerLat,
    required this.centerLng,
    required this.radiusM,
    required this.south,
    required this.west,
    required this.north,
    required this.east,
    required this.blurb,
    required this.tags,
    required this.bestTime,
    required this.coverAsset,
    required this.featured,
    required this.startAnchors,
    required this.graphAsset,
    this.graphVersion,
    this.curatedRoutes = const <RoamRouteSeed>[],
  });

  factory RoamPlace.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> bbox = jsonMap(json['bbox'], 'roamPlace.bbox');
    return RoamPlace(
      id: jsonString(json['id'], 'roamPlace.id'),
      name: jsonString(json['name'], 'roamPlace.name'),
      englishName: jsonString(json['englishName'], 'roamPlace.englishName'),
      country: jsonString(json['country'], 'roamPlace.country'),
      countryCode: jsonStringOrNull(
        json['countryCode'],
        'roamPlace.countryCode',
      ),
      region: jsonString(json['region'], 'roamPlace.region'),
      centerLat: jsonDouble(json['centerLat'], 'roamPlace.centerLat'),
      centerLng: jsonDouble(json['centerLng'], 'roamPlace.centerLng'),
      radiusM: jsonDouble(json['radiusM'], 'roamPlace.radiusM'),
      south: jsonDouble(bbox['south'], 'roamPlace.bbox.south'),
      west: jsonDouble(bbox['west'], 'roamPlace.bbox.west'),
      north: jsonDouble(bbox['north'], 'roamPlace.bbox.north'),
      east: jsonDouble(bbox['east'], 'roamPlace.bbox.east'),
      blurb: jsonString(json['blurb'], 'roamPlace.blurb'),
      tags: jsonList(json['tags'], 'roamPlace.tags')
          .map((Object? e) => jsonString(e, 'roamPlace.tags[]'))
          .toList(growable: false),
      bestTime: jsonString(json['bestTime'], 'roamPlace.bestTime'),
      coverAsset: jsonString(json['coverAsset'], 'roamPlace.coverAsset'),
      featured: json['featured'] == true,
      startAnchors: jsonList(json['startAnchors'], 'roamPlace.startAnchors')
          .map(
            (Object? e) => RoamStartAnchor.fromJson(
              jsonMap(e, 'roamPlace.startAnchors[]'),
            ),
          )
          .toList(growable: false),
      graphAsset: jsonString(json['graphAsset'], 'roamPlace.graphAsset'),
      graphVersion: jsonStringOrNull(
        json['graphVersion'],
        'roamPlace.graphVersion',
      ),
      curatedRoutes:
          jsonListOrNull(json['curatedRoutes'], 'roamPlace.curatedRoutes')
              ?.map(
                (Object? e) => RoamRouteSeed.fromJson(
                  jsonMap(e, 'roamPlace.curatedRoutes[]'),
                ),
              )
              .toList(growable: false) ??
          const <RoamRouteSeed>[],
    );
  }

  final String id;
  final String name;
  final String englishName;
  final String country;
  final String? countryCode;
  final String region;
  final double centerLat;
  final double centerLng;
  final double radiusM;
  final double south;
  final double west;
  final double north;
  final double east;
  final String blurb;
  final List<String> tags;
  final String bestTime;
  final String coverAsset;
  final bool featured;
  final List<RoamStartAnchor> startAnchors;
  final String graphAsset;
  final String? graphVersion;
  final List<RoamRouteSeed> curatedRoutes;

  bool contains(double lat, double lng) =>
      lat >= south && lat <= north && lng >= west && lng <= east;

  List<String> get startAnchorNodeIds => startAnchors
      .map((RoamStartAnchor anchor) => anchor.nodeId)
      .whereType<String>()
      .toList(growable: false);

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'englishName': englishName,
    'country': country,
    if (countryCode != null) 'countryCode': countryCode,
    'region': region,
    'centerLat': centerLat,
    'centerLng': centerLng,
    'radiusM': radiusM,
    'bbox': <String, dynamic>{
      'south': south,
      'west': west,
      'north': north,
      'east': east,
    },
    'blurb': blurb,
    'tags': tags,
    'bestTime': bestTime,
    'coverAsset': coverAsset,
    'featured': featured,
    'startAnchors': startAnchors
        .map((RoamStartAnchor a) => a.toJson())
        .toList(),
    'graphAsset': graphAsset,
    if (graphVersion != null) 'graphVersion': graphVersion,
    'curatedRoutes': curatedRoutes
        .map((RoamRouteSeed r) => r.toJson())
        .toList(),
  };

  @override
  bool operator ==(Object other) =>
      other is RoamPlace &&
      other.id == id &&
      other.name == name &&
      other.englishName == englishName &&
      other.country == country &&
      other.countryCode == countryCode &&
      other.region == region &&
      other.centerLat == centerLat &&
      other.centerLng == centerLng &&
      other.radiusM == radiusM &&
      other.south == south &&
      other.west == west &&
      other.north == north &&
      other.east == east &&
      other.blurb == blurb &&
      deepListEquals(other.tags, tags) &&
      other.bestTime == bestTime &&
      other.coverAsset == coverAsset &&
      other.featured == featured &&
      deepListEquals(other.startAnchors, startAnchors) &&
      other.graphAsset == graphAsset &&
      other.graphVersion == graphVersion &&
      deepListEquals(other.curatedRoutes, curatedRoutes);

  @override
  int get hashCode => deepHash(<Object?>[
    id,
    name,
    englishName,
    country,
    countryCode,
    region,
    centerLat,
    centerLng,
    radiusM,
    south,
    west,
    north,
    east,
    blurb,
    tags,
    bestTime,
    coverAsset,
    featured,
    startAnchors,
    graphAsset,
    graphVersion,
    curatedRoutes,
  ]);
}
