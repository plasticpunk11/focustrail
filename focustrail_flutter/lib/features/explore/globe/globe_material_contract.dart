/// `.fmat` 声明的轻量解析与角色参数契约（V0/L0）。
///
/// 只解析 `material { ... }` 里的 `parameters`/`instance_attributes` 名单，
/// 不依赖 Flutter/GPU，供 `flutter test` 在毫秒级校验“引擎设置的参数是否
/// 真的在目标材质里声明”。B3 的两次 `Unknown material parameter` 属于这一类。
library;

/// 从 `.fmat` 源码解析 `parameters: [ ... ]` 中的参数名。
Set<String> parseFmatParameters(String source) {
  final String? block = _bracketBlock(source, 'parameters');
  if (block == null) return <String>{};
  final RegExp entry = RegExp(r'\{\s*name\s*:\s*"([^"]+)"');
  return <String>{
    for (final RegExpMatch match in entry.allMatches(block)) match.group(1)!,
  };
}

/// 从 `.fmat` 源码解析 `instance_attributes: [ ... ]` 中的属性名。
Set<String> parseFmatInstanceAttributes(String source) {
  final String? block = _bracketBlock(source, 'instance_attributes');
  if (block == null) return <String>{};
  // `.fmat` 的实例属性名既可以是字符串，也可以是标识符（dust/stars 都用
  // 未加引号的写法），这里两种都接受。
  final RegExp entry = RegExp(
    r'\{\s*type\s*:\s*\w+\s*,\s*name\s*:\s*(?:"([^"]+)"|(\w+))',
  );
  return <String>{
    for (final RegExpMatch match in entry.allMatches(block))
      match.group(1) ?? match.group(2)!,
  };
}

/// 材质块里的 `name: "..."`。
String? parseFmatMaterialName(String source) {
  final RegExp material = RegExp(r'material\s*\{');
  final RegExpMatch? start = material.firstMatch(source);
  if (start == null) return null;
  final int end = _matchingBrace(source, start.end - 1);
  if (end < 0) return null;
  final RegExp name = RegExp(r'\bname\s*:\s*"([^"]+)"');
  final RegExpMatch? match = name.firstMatch(source.substring(start.end, end));
  return match?.group(1);
}

/// 材质块里的 `render_order: N`（未声明时返回 null）。
int? parseFmatRenderOrder(String source) {
  final RegExpMatch? match = RegExp(
    r'\brender_order\s*:\s*(-?\d+)',
  ).firstMatch(source);
  return match == null ? null : int.parse(match.group(1)!);
}

/// 返回 `key: [ ... ]` 的方括号内容；找不到返回 null。
String? _bracketBlock(String source, String key) {
  final RegExpMatch? match = RegExp('\\b$key\\s*:\\s*\\[').firstMatch(source);
  if (match == null) return null;
  final int start = match.end - 1;
  int depth = 0;
  bool inString = false;
  for (int i = start; i < source.length; i++) {
    final String c = source[i];
    if (c == '"') {
      inString = !inString;
      continue;
    }
    if (inString) continue;
    if (c == '[') depth++;
    if (c == ']') {
      depth--;
      if (depth == 0) return source.substring(start + 1, i);
    }
  }
  return null;
}

/// 从 `{` 开始找配对的 `}`；支持字符串里的花括号与注释里的花括号。
int _matchingBrace(String source, int openIndex) {
  int depth = 0;
  bool inString = false;
  bool inLineComment = false;
  bool inBlockComment = false;
  for (int i = openIndex; i < source.length; i++) {
    final String c = source[i];
    final String next = i + 1 < source.length ? source[i + 1] : '';
    if (inLineComment) {
      if (c == '\n') inLineComment = false;
      continue;
    }
    if (inBlockComment) {
      if (c == '*' && next == '/') {
        inBlockComment = false;
        i++;
      }
      continue;
    }
    if (!inString && c == '/' && next == '/') {
      inLineComment = true;
      i++;
      continue;
    }
    if (!inString && c == '/' && next == '*') {
      inBlockComment = true;
      i++;
      continue;
    }
    if (c == '"') {
      inString = !inString;
      continue;
    }
    if (inString) continue;
    if (c == '{') depth++;
    if (c == '}') {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}
