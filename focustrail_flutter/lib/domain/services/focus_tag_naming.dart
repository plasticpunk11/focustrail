import 'package:characters/characters.dart';

import '../models/enums.dart';
import '../models/focus_tag.dart';

/// 自定义标签名上限（字符数，不是 UTF-16 code unit）。
const int kFocusTagNameMaxLength = 10;

/// 截断到最多 [kFocusTagNameMaxLength] 个**可见字符**。
///
/// 旧实现用 `substring(0, 10)` 截 UTF-16 code unit，emoji / 扩展 B 区生僻字
/// 会被切成孤立代理项（渲染成 � 且写库不可逆）。
String normalizeFocusTagName(String raw) {
  final String clean = raw.trim();
  final Characters chars = clean.characters;
  if (chars.length <= kFocusTagNameMaxLength) return clean;
  return chars.take(kFocusTagNameMaxLength).toString();
}

/// 新标签按六色轮转，保证相邻标签颜色不同（IO / Web 共用）。
TagColorKey nextFocusTagColor(List<FocusTag> existing) {
  final int index = existing.where((FocusTag tag) => !tag.isArchived).length;
  return TagColorKey.values[index % TagColorKey.values.length];
}
