import 'json_utils.dart';

/// 单个路线/地点的社交平台搜索关键词集合。
class SocialKeywordSet {
  const SocialKeywordSet({this.zh, this.en, this.ja, this.hashtag});

  factory SocialKeywordSet.fromJson(Map<String, dynamic> json) =>
      SocialKeywordSet(
        zh: jsonStringOrNull(json['zh'], 'socialKeywords.zh'),
        en: jsonStringOrNull(json['en'], 'socialKeywords.en'),
        ja: jsonStringOrNull(json['ja'], 'socialKeywords.ja'),
        hashtag: jsonStringOrNull(json['hashtag'], 'socialKeywords.hashtag'),
      );

  final String? zh;
  final String? en;
  final String? ja;
  final String? hashtag;

  bool get isEmpty =>
      (zh == null || zh!.trim().isEmpty) &&
      (en == null || en!.trim().isEmpty) &&
      (ja == null || ja!.trim().isEmpty) &&
      (hashtag == null || hashtag!.trim().isEmpty);
}

/// `assets/data/social_keywords.json` 的解析结果。
class SocialKeywordsCatalog {
  const SocialKeywordsCatalog({required this.routes, required this.places});

  static const SocialKeywordsCatalog empty = SocialKeywordsCatalog(
    routes: <String, SocialKeywordSet>{},
    places: <String, SocialKeywordSet>{},
  );

  factory SocialKeywordsCatalog.fromJson(Map<String, dynamic> json) =>
      SocialKeywordsCatalog(
        routes: _parseMap(json['routes'], 'socialKeywords.routes'),
        places: _parseMap(json['places'], 'socialKeywords.places'),
      );

  final Map<String, SocialKeywordSet> routes;
  final Map<String, SocialKeywordSet> places;

  SocialKeywordSet? forRoute(String id) => routes[id];

  SocialKeywordSet? forPlace(String id) => places[id];
}

Map<String, SocialKeywordSet> _parseMap(Object? raw, String path) {
  if (raw == null) return const <String, SocialKeywordSet>{};
  final Map<String, dynamic> map = jsonMap(raw, path);
  return <String, SocialKeywordSet>{
    for (final MapEntry<String, dynamic> entry in map.entries)
      entry.key: SocialKeywordSet.fromJson(
        jsonMap(entry.value, '$path.${entry.key}'),
      ),
  };
}
