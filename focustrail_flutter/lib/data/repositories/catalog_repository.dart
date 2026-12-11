import 'dart:convert';
import 'dart:ui';

import 'package:flutter/services.dart';

import '../../domain/models/catalog.dart';
import '../content/content_overlay.dart';
import '../content/content_schema.dart';

/// 启动加载一次的只读目录（routes / encounters / narratives / landmarks /
/// achievements / dayparts / narrative_generic）。
///
/// 缓存按 locale 分桶：切换语言后重新加载当前语言的内容，旧语言缓存保留
/// （来回切换不重复解析）。
///
/// 内容语言由「中文基线 + 覆盖层深合并」（D4）得到：`zh` 直接用基线，
/// 其余 locale 读取 `assets/data/l10n/<tag>/` 下同名文件，可翻译字段
/// 覆盖基线；空串 / 缺失回退中文（运行时永不空白，空值由 check-content 兜住）。
class CatalogRepository {
  CatalogRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<String, TrailCatalog> _cache = <String, TrailCatalog>{};

  Future<TrailCatalog> load({
    Locale locale = const Locale('zh'),
    bool forceReload = false,
  }) async {
    final String cacheKey = locale.toLanguageTag();
    final TrailCatalog? cached = _cache[cacheKey];
    if (cached != null && !forceReload) return cached;

    final TrailCatalog catalog = await _loadMerged(locale);
    _cache[cacheKey] = catalog;
    return catalog;
  }

  Future<TrailCatalog> _loadMerged(Locale locale) async {
    // 中文基线不建覆盖层目录（S1）；伪语言 zh_XA 复用覆盖层机制做溢出演示。
    final String? tag = _overlayTag(locale);
    final Map<String, Object?> overlays = <String, Object?>{};
    if (tag != null) {
      for (final TranslatableDoc doc in ContentSchema.docs) {
        try {
          final String raw = await _bundle.loadString(
            'assets/data/l10n/$tag/${doc.file}',
            cache: false,
          );
          overlays[doc.file] = decodeJson(raw);
        } catch (_) {
          // 覆盖层缺文件（FlutterError/PlatformException 均可能）：
          // 整文件回退中文基线，check-content 会报缺失。
          continue;
        }
      }
    }

    final Map<String, String> mergedRaw = <String, String>{};
    for (final TranslatableDoc doc in ContentSchema.docs) {
      final String baseRaw = await _bundle.loadString(
        'assets/data/${doc.file}',
      );
      final Object? base = decodeJson(baseRaw);
      final Object? overlay = overlays[doc.file];
      final Object? merged = overlay == null
          ? base
          : mergeDoc(doc, base, overlay);
      mergedRaw[doc.file] = jsonEncode(merged);
    }

    String contentVersion = '';
    try {
      final Map<String, dynamic> meta =
          jsonDecode(await _bundle.loadString('assets/data/content_meta.json'))
              as Map<String, dynamic>;
      contentVersion = meta['contentVersion'] as String? ?? '';
    } catch (_) {
      // content_meta 缺失（未 stamp）时为空串：重建一律回退快照。
    }

    return parse(
      routesRaw: mergedRaw[ContentSchema.routes.file]!,
      encountersRaw: mergedRaw[ContentSchema.encounters.file]!,
      narrativesRaw: mergedRaw[ContentSchema.narrativeSegments.file]!,
      landmarksRaw: mergedRaw[ContentSchema.trailLandmarks.file]!,
      achievementsRaw: mergedRaw[ContentSchema.achievements.file]!,
      daypartsRaw: mergedRaw[ContentSchema.dayparts.file]!,
      genericRaw: mergedRaw[ContentSchema.narrativeGeneric.file]!,
      contentVersion: contentVersion,
    );
  }

  /// 覆盖层目录 tag；null = 中文基线（不读覆盖层）。
  String? _overlayTag(Locale locale) {
    if (locale.languageCode != 'zh') return locale.languageCode;
    final String country = (locale.countryCode ?? '').toUpperCase();
    if (country == 'XA') return 'zh_XA';
    // zh / zh_Hant（scriptCode 不进 country）。
    if (locale.toLanguageTag().toLowerCase().contains('hant')) return 'zh_Hant';
    return null;
  }

  /// 纯解析入口（单测可直接喂字符串）。
  static TrailCatalog parse({
    required String routesRaw,
    required String encountersRaw,
    required String narrativesRaw,
    required String landmarksRaw,
    required String achievementsRaw,
    String? daypartsRaw,
    String? genericRaw,
    String contentVersion = '',
  }) {
    final TrailCatalog catalog = TrailCatalog.fromJson(
      routesJson: (jsonDecode(routesRaw) as List<dynamic>).cast<Object?>(),
      encountersJson: jsonDecode(encountersRaw) as Map<String, dynamic>,
      narrativesJson: jsonDecode(narrativesRaw) as Map<String, dynamic>,
      landmarksJson: jsonDecode(landmarksRaw) as Map<String, dynamic>,
      achievementsJson: (jsonDecode(achievementsRaw) as List<dynamic>)
          .cast<Object?>(),
      daypartsJson: daypartsRaw == null
          ? null
          : jsonDecode(daypartsRaw) as Map<String, dynamic>,
      genericJson: genericRaw == null
          ? null
          : jsonDecode(genericRaw) as Map<String, dynamic>,
      contentVersion: contentVersion,
    );
    catalog.validateOrThrow();
    return catalog;
  }
}
