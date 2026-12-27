import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/social_keywords.dart';

/// 加载 Flutter 专用关键词资产；失败时回退空表（由名称兜底）。
class SocialKeywordsLoader {
  SocialKeywordsLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String assetPath = 'assets/data/social_keywords.json';

  final AssetBundle _bundle;
  SocialKeywordsCatalog? _cache;

  Future<SocialKeywordsCatalog> load() async {
    final SocialKeywordsCatalog? cached = _cache;
    if (cached != null) return cached;
    try {
      final String raw = await _bundle.loadString(assetPath);
      final Object? decoded = jsonDecode(raw);
      final SocialKeywordsCatalog catalog = decoded is Map<String, dynamic>
          ? SocialKeywordsCatalog.fromJson(decoded)
          : SocialKeywordsCatalog.empty;
      _cache = catalog;
      return catalog;
    } catch (_) {
      _cache = SocialKeywordsCatalog.empty;
      return SocialKeywordsCatalog.empty;
    }
  }
}
