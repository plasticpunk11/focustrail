import 'dart:convert';
import 'dart:io';

/// 伪语言生成：由中文模板生成 `lib/l10n/arb/app_zh_XA.arb`。
///
/// 独立成无 analyzer 依赖的轻量脚本，供 `run_gates.mjs` 的 i18n 新鲜度检查
/// 在低内存 Windows 上直接 `dart tool/i18n_pseudo.dart` 调用（毫秒级、不触发 JIT 大编译）。
/// `tool/i18n.dart pseudo` 复用同一实现，保证 CI 与本地口径一致。
void main(List<String> args) {
  generatePseudo();
}

void generatePseudo() {
  final File template = File('lib/l10n/arb/app_zh.arb');
  final File target = File('lib/l10n/arb/app_zh_XA.arb');
  if (!template.existsSync()) {
    stderr.writeln('[i18n] 缺少模板 ${template.path}');
    exitCode = 1;
    return;
  }

  final Map<String, dynamic> raw =
      jsonDecode(template.readAsStringSync()) as Map<String, dynamic>;
  final Map<String, Object?> out = <String, Object?>{'@@locale': 'zh_XA'};
  for (final MapEntry<String, dynamic> entry in raw.entries) {
    if (entry.key.startsWith('@')) continue;
    final dynamic value = entry.value;
    if (value is! String) continue;
    out[entry.key] = _pseudoValue(value);
  }
  target.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(out)}\n',
  );
  stdout.writeln('[i18n] 已生成伪语言 ${target.path}（${out.length - 1} 个键）');
}

String _pseudoValue(String source) {
  if (source.isEmpty) return source;
  final int width = source.runes.length;
  final String body = _pseudoIcu(source);
  final String padding = '·' * (width * 0.35).round();
  return '⟦$body$padding⟧';
}

/// 只改写 ICU 之外的字面文本：`{count}`、`plural/select/其他选择器名` 保持原样。
String _pseudoIcu(String source) {
  final StringBuffer out = StringBuffer();
  int index = 0;
  while (index < source.length) {
    final String ch = source[index];
    if (ch != '{') {
      out.write(_pseudoText(ch));
      index++;
      continue;
    }
    final int end = _matchingBrace(source, index);
    if (end < 0) {
      out.write(_pseudoText(ch));
      index++;
      continue;
    }
    final String inner = source.substring(index + 1, end);
    final int comma = inner.indexOf(',');
    if (comma < 0) {
      // 纯占位符 `{count}`：原样保留。
      out.write('{$inner}');
    } else {
      out.write('{${inner.substring(0, comma + 1)}');
      out.write(_pseudoSelectors(inner.substring(comma + 1)));
      out.write('}');
    }
    index = end + 1;
  }
  return out.toString();
}

/// 处理 `plural, other{…}` 这一段：选择器与标点原样，`{}` 内正文递归改写。
String _pseudoSelectors(String source) {
  final StringBuffer out = StringBuffer();
  int index = 0;
  while (index < source.length) {
    final String ch = source[index];
    if (ch != '{') {
      out.write(ch);
      index++;
      continue;
    }
    final int end = _matchingBrace(source, index);
    if (end < 0) {
      out.write(ch);
      index++;
      continue;
    }
    out.write('{${_pseudoIcu(source.substring(index + 1, end))}}');
    index = end + 1;
  }
  return out.toString();
}

/// 返回与 [open] 处 `{` 配对的 `}` 下标；不配对返回 -1。
int _matchingBrace(String source, int open) {
  int depth = 0;
  for (int i = open; i < source.length; i++) {
    final String ch = source[i];
    if (ch == '{') depth++;
    if (ch == '}') {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}

const Map<String, String> _pseudoLatin = <String, String>{
  'a': 'á',
  'e': 'é',
  'i': 'í',
  'o': 'ó',
  'u': 'ú',
  'c': 'ç',
  'n': 'ñ',
  's': 'š',
  'y': 'ý',
  'z': 'ž',
  'A': 'Á',
  'E': 'É',
  'I': 'Í',
  'O': 'Ó',
  'U': 'Ú',
  'C': 'Ç',
  'N': 'Ñ',
  'S': 'Š',
  'Y': 'Ý',
  'Z': 'Ž',
};

String _pseudoText(String ch) => _pseudoLatin[ch] ?? ch;
