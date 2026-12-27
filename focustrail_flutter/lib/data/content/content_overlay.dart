/// 内容覆盖层深合并（D4）：基线 ← 覆盖层。
///
/// - 数组一律按**下标**对齐（基线顺序即权威；joinKey 仅用于校验）；
/// - 覆盖元素只覆盖 schema 声明的可翻译字段；
/// - 空串 / 缺失键回退基线（运行时永不空白，CI 用 check-content 兜住空值）；
/// - 结构化字段（id / countryCode / terrain / themeCodes / regionParts 等）
///   覆盖层不含，天然保持基线值；
/// - 三种段形状：根数组（routes）/ 列表（focus_tags.focusTags）/
///   对象套列表（narratives.narratives），另有字符串映射与顶层标量。
library;

import 'dart:convert';

import 'content_schema.dart';

/// 把 [overlay]（覆盖层解码结果）合并到 [base]（基线解码结果）上。
///
/// [doc] 提供各 section 的可翻译字段契约；返回合并后的新结构（不改入参）。
Object? mergeDoc(TranslatableDoc doc, Object? base, Object? overlay) {
  if (overlay == null) return base;
  final Map<String, dynamic> overlayRoot = asMap(overlay);

  // 根数组文件（routes / achievements）：覆盖层直接是数组，
  // 也兼容包一层 `{key: [...]}`。必须在 overlayRoot 空判断之前处理，
  // 否则数组型覆盖层会被 asMap 变成空表而整份丢弃。
  if (base is List<dynamic>) {
    final TranslatableSection section = doc.sections.first;
    final Object? overlayList = overlay is List<dynamic>
        ? overlay
        : overlayRoot[section.key];
    return mergeList(section, base, overlayList);
  }
  if (overlayRoot.isEmpty) return base;

  final Map<String, dynamic> baseRoot = asMap(base);
  final Map<String, dynamic> merged = <String, dynamic>{
    for (final MapEntry<String, dynamic> entry in baseRoot.entries)
      entry.key: entry.value,
  };
  for (final TranslatableSection section in doc.sections) {
    final Object? overlaySection = overlayRoot[section.key];
    if (overlaySection == null) continue;

    if (section.isScalar) {
      if (overlaySection is String && overlaySection.isNotEmpty) {
        merged[section.key] = overlaySection;
      }
      continue;
    }
    if (section.isMap) {
      merged[section.key] = mergeMapValues(
        asMap(merged[section.key]),
        asMap(overlaySection),
      );
      continue;
    }
    if (overlaySection is Map<String, dynamic>) {
      // 对象套列表（narratives）：按 routeId 对齐，段按下标。
      final Map<String, dynamic> result = asMap(merged[section.key]);
      for (final MapEntry<String, dynamic> entry in overlaySection.entries) {
        final Object? baseList = result[entry.key];
        if (baseList is List<dynamic>) {
          result[entry.key] = mergeList(section, baseList, entry.value);
        }
      }
      merged[section.key] = result;
      continue;
    }
    if (merged[section.key] is List<dynamic>) {
      merged[section.key] = mergeList(
        section,
        merged[section.key] as List<dynamic>,
        overlaySection,
      );
    }
  }
  return merged;
}

/// 列表合并：按下标对齐，元素内只覆盖声明的可翻译字段。
List<dynamic> mergeList(
  TranslatableSection section,
  List<dynamic> base,
  Object? overlay,
) {
  if (overlay is! List<dynamic> || overlay.isEmpty) return base;
  final List<dynamic> result = <dynamic>[for (final Object? item in base) item];
  for (int i = 0; i < overlay.length && i < result.length; i += 1) {
    final Object? overlayItem = overlay[i];
    final Object? baseItem = result[i];
    if (baseItem is Map<String, dynamic>) {
      result[i] = _mergeFields(section, baseItem, asMap(overlayItem));
    } else if (baseItem is String) {
      // 纯字符串数组（themes[] / weatherPool[] …）：非空即覆盖。
      if (overlayItem is String && overlayItem.isNotEmpty) {
        result[i] = overlayItem;
      }
    }
  }
  return result;
}

/// 字符串映射值合并（routeShortPlaceLabels）：键不变，非空值覆盖。
Map<String, dynamic> mergeMapValues(
  Map<String, dynamic> base,
  Map<String, dynamic> overlay,
) {
  final Map<String, dynamic> result = <String, dynamic>{
    for (final MapEntry<String, dynamic> entry in base.entries)
      entry.key: entry.value,
  };
  for (final MapEntry<String, dynamic> entry in overlay.entries) {
    final Object? value = entry.value;
    if (value is String && value.isNotEmpty && result.containsKey(entry.key)) {
      result[entry.key] = value;
    }
  }
  return result;
}

Map<String, dynamic> _mergeFields(
  TranslatableSection section,
  Map<String, dynamic> base,
  Map<String, dynamic> overlay,
) {
  final Map<String, dynamic> result = <String, dynamic>{
    for (final MapEntry<String, dynamic> entry in base.entries)
      entry.key: entry.value,
  };
  for (final String path in section.fields) {
    final List<String> parts = path.split('.');
    if (parts.length == 1) {
      final String key = _stripListMarker(parts.first);
      final Object? value = overlay[key];
      if (value is String && value.isNotEmpty) {
        result[key] = value;
      } else if (value is List<dynamic> && result[key] is List<dynamic>) {
        result[key] = _mergeStringList(result[key] as List<dynamic>, value);
      }
      continue;
    }
    // `a[].b`：数组元素内字段（milestones[].name）。
    final String head = _stripListMarker(parts.first);
    final String leaf = parts.last;
    final Object? overlayHead = overlay[head];
    final Object? baseHead = result[head];
    if (overlayHead is List<dynamic> && baseHead is List<dynamic>) {
      result[head] = _mergeInnerList(leaf, baseHead, overlayHead);
    }
  }
  return result;
}

List<dynamic> _mergeStringList(List<dynamic> base, List<dynamic> overlay) {
  final List<dynamic> result = <dynamic>[for (final Object? e in base) e];
  for (int i = 0; i < overlay.length && i < result.length; i += 1) {
    final Object? value = overlay[i];
    if (value is String && value.isNotEmpty) result[i] = value;
  }
  return result;
}

List<dynamic> _mergeInnerList(
  String leafPath,
  List<dynamic> base,
  List<dynamic> overlay,
) {
  final List<dynamic> result = <dynamic>[for (final Object? e in base) e];
  for (int i = 0; i < overlay.length && i < result.length; i += 1) {
    if (result[i] is! Map<String, dynamic>) continue;
    final Object? value = asMap(overlay[i])[leafPath];
    if (value is String && value.isNotEmpty) {
      result[i] = <String, dynamic>{
        for (final MapEntry<String, dynamic> e
            in (result[i] as Map<String, dynamic>).entries)
          e.key: e.value,
      }..[leafPath] = value;
    }
  }
  return result;
}

String _stripListMarker(String segment) =>
    segment.endsWith('[]') ? segment.substring(0, segment.length - 2) : segment;

/// 沿 schema 提取一份基线的覆盖层镜像（骨架：可翻译值全部空占位）。
///
/// [fillValues] 为 true 时保留基线现值（翻译清单 / 差量抽取用），
/// false 时输出空串骨架。
Object? extractOverlay(
  TranslatableDoc doc,
  Object? base, {
  bool fillValues = false,
}) {
  String str(Object? v) => fillValues ? (v is String ? v : '') : '';
  List<String> strList(Object? v) => v is List<dynamic>
      ? <String>[
          for (final Object? e in v) fillValues ? (e is String ? e : '') : '',
        ]
      : <String>[];

  dynamic scaffoldItem(Object? item) {
    if (item is! Map<String, dynamic>) return fillValues ? item : item;
    final Map<String, dynamic> out = <String, dynamic>{};
    if (doc.sections.any(
      (TranslatableSection s) =>
          s.joinKey != null && item.containsKey(s.joinKey),
    )) {
      final String? joinKey = doc.sections
          .firstWhere(
            (TranslatableSection s) =>
                s.joinKey != null && item.containsKey(s.joinKey),
          )
          .joinKey;
      out[joinKey!] = item[joinKey];
    }
    for (final String path in doc._allFields()) {
      final List<String> parts = path.split('.');
      if (parts.length == 1) {
        final String key = _stripListMarker(parts.first);
        final Object? value = item[key];
        out[key] = value is List<dynamic> ? strList(value) : str(value);
        continue;
      }
      final String head = _stripListMarker(parts.first);
      final String leaf = parts.last;
      final Object? baseHead = item[head];
      if (baseHead is List<dynamic>) {
        out[head] = <dynamic>[
          for (final Object? e in baseHead)
            e is Map<String, dynamic>
                ? <String, dynamic>{leaf: str(e[leaf])}
                : e,
        ];
      }
    }
    return out;
  }

  if (base is List<dynamic>) {
    return <dynamic>[for (final Object? item in base) scaffoldItem(item)];
  }

  final Map<String, dynamic> baseRoot = asMap(base);
  final Map<String, dynamic> out = <String, dynamic>{};
  for (final TranslatableSection section in doc.sections) {
    if (section.isScalar) {
      out[section.key] = str(baseRoot[section.key]);
      continue;
    }
    final Object? baseSection = baseRoot[section.key];
    if (section.isMap) {
      out[section.key] = <String, dynamic>{
        for (final MapEntry<String, dynamic> entry in asMap(
          baseSection,
        ).entries)
          entry.key: str(entry.value),
      };
      continue;
    }
    if (baseSection is List<dynamic>) {
      out[section.key] = <dynamic>[
        for (final Object? item in baseSection) scaffoldItem(item),
      ];
      continue;
    }
    if (baseSection is Map<String, dynamic>) {
      // 对象套列表（narratives）。
      out[section.key] = <String, dynamic>{
        for (final MapEntry<String, dynamic> entry in baseSection.entries)
          entry.key: entry.value is List<dynamic>
              ? <dynamic>[
                  for (final Object? item in entry.value as List<dynamic>)
                    scaffoldItem(item),
                ]
              : entry.value,
      };
    }
  }
  return out;
}

/// 生成空占位骨架。
Object? scaffoldFrom(TranslatableDoc doc, Object? base) =>
    extractOverlay(doc, base);

Map<String, dynamic> asMap(Object? value) =>
    value is Map<String, dynamic> ? value : <String, dynamic>{};

/// 解码 JSON 文本（失败抛 [FormatException]，调用方决定 fail-fast 策略）。
Object? decodeJson(String raw) => jsonDecode(raw);

extension _DocFields on TranslatableDoc {
  /// 汇总全部 sections 的字段路径（骨架元素的键顺序随声明顺序）。
  List<String> _allFields() {
    final List<String> result = <String>[];
    for (final TranslatableSection section in sections) {
      result.addAll(section.fields);
    }
    return result;
  }
}
