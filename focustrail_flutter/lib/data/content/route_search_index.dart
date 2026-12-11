import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// P3-10：跨语言路线搜索索引。
///
/// 运行时 catalog 只加载当前 locale 的一份内容（D10），搜索默认只能命中
/// 当前语言的路线名。本索引在启动时一次性加载全部四种语言名 + 官方英文名，
/// 让「任一语言下按中文名 / 英文名 / 日文名 / 繁中名都能搜到同一条路线」。
///
/// 索引是静态派生数据（由 `tool/i18n.dart` 从覆盖层生成），不属于领域模型，
/// 也不影响 `contentVersion`——改索引不动基线 JSON，历史日记渲染不受影响。
class RouteSearchIndex {
  RouteSearchIndex(this._byId);

  final Map<String, List<String>> _byId;

  factory RouteSearchIndex.decode(String raw) {
    final Map<String, dynamic> doc = jsonDecode(raw) as Map<String, dynamic>;
    final Map<String, dynamic> byId =
        doc['byId'] as Map<String, dynamic>? ?? <String, dynamic>{};
    return RouteSearchIndex(
      byId.map(
        (String key, dynamic value) => MapEntry<String, List<String>>(
          key,
          (value as List<dynamic>).cast<String>(),
        ),
      ),
    );
  }

  /// 供搜索 hay 使用的全部别名（去重、保持顺序）。
  List<String> aliasesFor(String routeId) => _byId[routeId] ?? const <String>[];
}

/// 加载索引的 bundle 可注入，便于纯 Dart 单测喂字符串。
final Provider<AssetBundle> searchIndexBundleProvider = Provider<AssetBundle>(
  (Ref ref) => rootBundle,
);

final FutureProvider<RouteSearchIndex> routeSearchIndexProvider =
    FutureProvider<RouteSearchIndex>((Ref ref) async {
      final String raw = await ref
          .watch(searchIndexBundleProvider)
          .loadString('assets/data/route_search_index.json');
      return RouteSearchIndex.decode(raw);
    });
