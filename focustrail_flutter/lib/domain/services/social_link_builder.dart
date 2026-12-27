import '../models/roam_place.dart';
import '../models/route.dart';
import '../models/social_keywords.dart';
import '../models/social_platform.dart';

enum SocialTargetKind { route, place }

/// 路线或漫游地点的外跳目标（与具体模型解耦，便于纯函数测试）。
class SocialTarget {
  const SocialTarget({
    required this.kind,
    required this.id,
    required this.name,
    required this.englishName,
    required this.countryCode,
    this.keywords,
  });

  factory SocialTarget.fromRoute(Route route, {SocialKeywordSet? keywords}) =>
      SocialTarget(
        kind: SocialTargetKind.route,
        id: route.id,
        name: route.name,
        englishName: route.englishName,
        countryCode: route.countryCode,
        keywords: keywords,
      );

  factory SocialTarget.fromPlace(
    RoamPlace place, {
    SocialKeywordSet? keywords,
  }) => SocialTarget(
    kind: SocialTargetKind.place,
    id: place.id,
    name: place.name,
    englishName: place.englishName,
    countryCode: place.countryCode,
    keywords: keywords,
  );

  final SocialTargetKind kind;
  final String id;
  final String name;
  final String englishName;
  final String? countryCode;
  final SocialKeywordSet? keywords;

  bool get isDomestic => countryCode == 'CN';

  SocialTarget withKeywords(SocialKeywordSet? keywords) => SocialTarget(
    kind: kind,
    id: id,
    name: name,
    englishName: englishName,
    countryCode: countryCode,
    keywords: keywords,
  );
}

/// 社交平台关键词选择与 URI 构造（纯函数）。
class SocialLinkBuilder {
  const SocialLinkBuilder._();

  static const List<SocialPlatform> domesticOrder = <SocialPlatform>[
    SocialPlatform.xiaohongshu,
    SocialPlatform.douyin,
    SocialPlatform.bilibili,
    SocialPlatform.instagram,
    SocialPlatform.tiktok,
    SocialPlatform.youtube,
  ];

  static const List<SocialPlatform> overseasOrder = <SocialPlatform>[
    SocialPlatform.instagram,
    SocialPlatform.tiktok,
    SocialPlatform.youtube,
    SocialPlatform.xiaohongshu,
    SocialPlatform.douyin,
    SocialPlatform.bilibili,
  ];

  static List<SocialPlatform> orderedPlatforms({required bool domestic}) =>
      domestic ? domesticOrder : overseasOrder;

  static String resolveKeyword(SocialPlatform platform, SocialTarget target) {
    if (platform.keywordKind == SocialKeywordKind.hashtag) {
      return resolveHashtag(target);
    }
    return resolveSearchKeyword(target, domestic: platform.isDomestic);
  }

  static String resolveSearchKeyword(
    SocialTarget target, {
    required bool domestic,
  }) {
    final SocialKeywordSet? keywords = target.keywords;
    if (domestic) {
      return _nonEmpty(keywords?.zh) ?? _nonEmpty(target.name) ?? target.id;
    }
    if (target.countryCode == 'JP') {
      final String? ja = _nonEmpty(keywords?.ja);
      if (ja != null) return ja;
    }
    return _nonEmpty(keywords?.en) ??
        _nonEmpty(target.englishName) ??
        _nonEmpty(target.name) ??
        target.id;
  }

  static String resolveHashtag(SocialTarget target) {
    final String? configured = _nonEmpty(target.keywords?.hashtag);
    if (configured != null) {
      final String cleaned = _sanitizeHashtag(configured);
      if (cleaned.isNotEmpty) return cleaned;
    }
    final String slug = _slug(target.englishName);
    if (slug.isNotEmpty) return slug;
    final String idSlug = _slug(target.id);
    if (idSlug.isNotEmpty) return idSlug;
    return _sanitizeHashtag(target.name);
  }

  static Uri buildAppUri(
    SocialPlatform platform,
    String keyword, {
    SocialDevicePlatform device = SocialDevicePlatform.android,
  }) {
    final String template = platform.schemeTemplateFor(device);
    return Uri.parse(template.replaceAll('{kw}', Uri.encodeComponent(keyword)));
  }

  static Uri buildWebUri(SocialPlatform platform, String keyword) {
    return Uri.parse(
      platform.webTemplate.replaceAll('{kw}', Uri.encodeComponent(keyword)),
    );
  }

  static String _sanitizeHashtag(String raw) {
    final String trimmed = raw.trim().replaceFirst(RegExp(r'^#+'), '');
    return trimmed.replaceAll(RegExp(r'\s+'), '');
  }

  static String _slug(String raw) {
    return raw.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  static String? _nonEmpty(String? value) {
    final String? trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
