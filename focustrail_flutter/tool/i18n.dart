import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:focustrail_flutter/data/content/content_overlay.dart';
import 'package:focustrail_flutter/data/content/content_schema.dart';

/// 多语言静态检查（CI + 本地）。
///
/// 只认**字符串字面量**里的中文，中文注释不算（这是 v1.0 计划里最容易
/// 误判的一处：2,765 行含中文的行里有一半是注释）。
///
/// 用法：
///   dart run tool/i18n.dart                 # 校验，新增裸中文即失败
///   dart run tool/i18n.dart --list          # 打印全部命中位置
///   dart run tool/i18n.dart --path features/schedule
///   dart run tool/i18n.dart --update-baseline  # 迁移期收缩基线
///   dart run tool/i18n.dart pseudo          # 由 app_zh.arb 生成伪语言 app_zh_XA.arb
///   dart run tool/i18n.dart scaffold        # 由中文基线生成 3+1 语言覆盖层骨架
///   dart run tool/i18n.dart check-content   # 覆盖层键集合/数组长度/空值/残留校验
///   dart run tool/i18n.dart stamp           # 自动 contentVersion → content_meta.json
///   dart run tool/i18n.dart extract         # P6-2 差量清单 → `build/i18n/extract/<locale>.json`
///   dart run tool/i18n.dart index           # P3-10 跨语言搜索索引 → assets/data/route_search_index.json
///
/// 豁免：行内或上一行写 `// i18n-ignore`；`lib/l10n/**` 与 `*.g.dart` 不扫描。
void main(List<String> args) {
  if (args.isNotEmpty) {
    switch (args.first) {
      case 'pseudo':
        _generatePseudo();
        return;
      case 'scaffold':
        _scaffoldOverlays(args.contains('--force'));
        return;
      case 'check-content':
        _checkContent(strict: args.contains('--strict'));
        return;
      case 'stamp':
        _stamp();
        return;
      case 'extract':
        _extract();
        return;
      case 'index':
        _buildSearchIndex();
        return;
    }
  }

  final bool updateBaseline = args.contains('--update-baseline');
  final bool listAll = args.contains('--list');
  final int pathFlag = args.indexOf('--path');
  final String? pathFilter = pathFlag >= 0 && pathFlag + 1 < args.length
      ? args[pathFlag + 1].replaceAll(r'\', '/')
      : null;

  final File baselineFile = File('tool/i18n_baseline.txt');
  final Map<String, int> baseline = _readBaseline(baselineFile);

  final List<File> files =
      Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) => f.path.endsWith('.dart'))
          .where((File f) {
            final String p = _normalize(f.path);
            if (p.contains('/l10n/generated/') || p.startsWith('lib/l10n/')) {
              return false;
            }
            if (p.endsWith('.g.dart')) return false;
            if (pathFilter != null && !p.contains(pathFilter)) return false;
            return true;
          })
          .toList()
        ..sort((File a, File b) => a.path.compareTo(b.path));

  final Map<String, int> counts = <String, int>{};
  final List<String> hits = <String>[];

  for (final File file in files) {
    final String path = _normalize(file.path);
    final String source = file.readAsStringSync();
    final result = parseString(
      content: source,
      path: file.path,
      throwIfDiagnostics: false,
    );
    final LineInfo lineInfo = result.lineInfo;
    final List<String> lines = source.split('\n');

    Token? token = result.unit.beginToken;
    while (token != null && token.type != TokenType.EOF) {
      if (token.type == TokenType.STRING &&
          _hasCjk(token.lexeme) &&
          !_isIgnored(lines, lineInfo.getLocation(token.offset).lineNumber)) {
        counts[path] = (counts[path] ?? 0) + 1;
        if (listAll) {
          final int line = lineInfo.getLocation(token.offset).lineNumber;
          hits.add('$path:$line  ${_preview(token.lexeme)}');
        }
      }
      token = token.next;
    }
  }

  if (listAll) {
    for (final String hit in hits) {
      stdout.writeln(hit);
    }
    stdout.writeln('[i18n] 共 ${hits.length} 处裸中文字面量');
  }

  if (updateBaseline) {
    final StringBuffer buffer = StringBuffer()
      ..writeln('# 裸中文字面量基线（tool/i18n.dart --update-baseline 写入）')
      ..writeln('# 每行：<lib 内路径> = <出现次数>')
      ..writeln('# 规则：只允许减少。迁移时改文件后重跑本命令收缩。');
    final List<String> paths = counts.keys.toList()..sort();
    for (final String path in paths) {
      buffer.writeln('$path = ${counts[path]}');
    }
    baselineFile.writeAsStringSync(buffer.toString());
    stdout.writeln(
      '[i18n] 已写入基线：${paths.length} 个文件 / '
      '${counts.values.fold<int>(0, (int a, int b) => a + b)} 处',
    );
    return;
  }

  final List<String> violations = <String>[];
  final List<String> shrinkable = <String>[];
  for (final MapEntry<String, int> entry in counts.entries) {
    final int allowed = baseline[entry.key] ?? 0;
    if (entry.value > allowed) {
      violations.add(
        '${entry.key}  新增 ${entry.value - allowed} 处'
        '（现 ${entry.value} / 基线 $allowed）',
      );
    } else if (entry.value < allowed) {
      shrinkable.add(
        '${entry.key}  可收缩 ${allowed - entry.value} 处'
        '（现 ${entry.value} / 基线 $allowed）',
      );
    }
  }
  for (final String path in baseline.keys) {
    if (!counts.containsKey(path)) {
      shrinkable.add('$path  已清零，请删除基线行');
    }
  }

  if (shrinkable.isNotEmpty) {
    stdout.writeln('[i18n] 基线可收缩（不阻断）：');
    for (final String line in shrinkable) {
      stdout.writeln('  - $line');
    }
  }
  if (violations.isEmpty) {
    stdout.writeln('[i18n] ok: 无新增裸中文字面量');
    return;
  }
  stderr.writeln('[i18n] 发现 ${violations.length} 个文件新增裸中文字面量：');
  for (final String line in violations) {
    stderr.writeln('  - $line');
  }
  stderr.writeln(
    '提示：改用 AppLocalizations（UI 串）或 catalog（内容），'
    '确属豁免时在该行加 // i18n-ignore',
  );
  exitCode = 1;
}

/// 伪语言：由中文模板生成，用于在翻译落地前压出溢出/截断。
///
/// 产物是 `lib/l10n/arb/app_zh_XA.arb`（locale `zh_XA`）：`qps` 这类伪 locale
/// 会被 gen-l10n 的语言子标签校验拒绝，`XA` 是不存在真实地区的保留区号，
/// 既满足校验也不会与任何真实语言冲突。
///
/// 每个值：拉丁字母换成带音标字符、中日韩字符保留、末尾按 35% 追加填充点
/// 模拟英/日译文变长，整体用 `⟦ … ⟧` 包裹便于一眼识别。
/// 开关：`flutter run --dart-define=I18N_PSEUDO=true`。
void _generatePseudo() {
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

Map<String, int> _readBaseline(File file) {
  final Map<String, int> result = <String, int>{};
  if (!file.existsSync()) return result;
  for (final String raw in file.readAsLinesSync()) {
    final String line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final int mark = line.lastIndexOf(' = ');
    if (mark < 0) continue;
    final String path = line.substring(0, mark).trim();
    final int? count = int.tryParse(line.substring(mark + 3).trim());
    if (count == null) continue;
    result[path] = count;
  }
  return result;
}

/// 行级豁免：当前行或上一行含 `// i18n-ignore`（1 基行号）。
bool _isIgnored(List<String> lines, int lineNumber) {
  bool has(int index) {
    if (index < 0 || index >= lines.length) return false;
    return lines[index].contains('// i18n-ignore');
  }

  return has(lineNumber - 1) || has(lineNumber - 2);
}

bool _hasCjk(String text) {
  for (final int unit in text.codeUnits) {
    if (unit >= 0x4E00 && unit <= 0x9FFF) return true;
    if (unit >= 0x3400 && unit <= 0x4DBF) return true;
  }
  return false;
}

String _preview(String text) {
  final String flat = text.replaceAll('\n', r'\n');
  return flat.length <= 70 ? flat : '${flat.substring(0, 70)}…';
}

String _normalize(String path) => path.replaceAll(r'\', '/');

// ===== 内容层覆盖子命令（D4 / P3-2~P3-4 / P3-11）=====

const JsonEncoder _prettyJson = JsonEncoder.withIndent('  ');

Directory _contentDir(String relative) => Directory(relative);

/// scaffold：由中文基线生成 3+1 语言覆盖层骨架（键齐全、值为空占位）。
///
/// 已存在的覆盖层文件不覆盖（追加新语言/新字段时安全重跑）；`--force` 强制重建。
void _scaffoldOverlays(bool force) {
  int written = 0;
  for (final String tag in <String>[...ContentSchema.overlayLocales, 'zh_XA']) {
    final Directory dir = _contentDir('assets/data/l10n/$tag');
    dir.createSync(recursive: true);
    for (final TranslatableDoc doc in ContentSchema.docs) {
      final File target = File('${dir.path}/${doc.file}');
      if (target.existsSync() && !force) continue;
      final File base = File('assets/data/${doc.file}');
      if (!base.existsSync()) {
        stderr.writeln('[scaffold] 基线缺失: ${base.path}');
        exitCode = 1;
        return;
      }
      final Object? skeleton = scaffoldFrom(
        doc,
        decodeJson(base.readAsStringSync()),
      );
      target.writeAsStringSync('${_prettyJson.convert(skeleton)}\n');
      written++;
    }
  }
  stdout.writeln(
    '[scaffold] 已生成/跳过完成，本次写出 $written 个覆盖层骨架'
    '（已有文件不覆盖，--force 重建）',
  );
}

/// 简体专用字样本（zh_Hant 残留检测；抽样最易暴露的常用字）。
const String _simplifiedOnlyChars = '们发后长这来对说时间无为会东车马鸟语读乐进远';

/// 简体专用字（较全，用于 ja 判定「这条其实还是简体中文」）。
const String _simplifiedOnlyCharsWide =
    '们发后长这来对说时间无为会东车马鸟语读乐进远门关闭开问答让给见现实际体验产业业务单位财务会员权边过还进运动态样样种类别标准准备应该历业务'
    '华龙风飞凤鸣鸡鸭鹅鸟鱼虾贝车轿车轮转账费价钱财货购买卖读写听说读书画笔纸张纪录线缆网络软件硬件数据库存储传输';

/// 文本里出现任一简体专用字 → 判定为简体中文残留。
bool _hasSimplifiedOnly(String text) {
  for (final int unit in text.runes) {
    if (_simplifiedOnlyCharsWide.contains(String.fromCharCode(unit))) {
      return true;
    }
  }
  return false;
}

/// CJK 检测（覆盖层值里的残留中文）。
bool _hasCjkText(String text) {
  for (final int unit in text.runes) {
    if (unit >= 0x4E00 && unit <= 0x9FFF) return true;
  }
  return false;
}

/// check-content：键集合 / 数组长度 / 空值 / 中文残留 / 简繁残留校验。
///
/// 默认空值只告警（翻译未落地阶段）；`--strict` 时空值也阻断（P6-3 之后接 CI）。
void _checkContent({required bool strict}) {
  final List<String> errors = <String>[];
  final List<String> warnings = <String>[];
  int emptyCount = 0;
  int totalLeaf = 0;

  for (final String tag in ContentSchema.overlayLocales) {
    final String dirPath = 'assets/data/l10n/$tag';
    for (final TranslatableDoc doc in ContentSchema.docs) {
      final File overlayFile = File('$dirPath/${doc.file}');
      if (!overlayFile.existsSync()) {
        errors.add('[$tag] 缺少覆盖层文件 ${doc.file}');
        continue;
      }
      final File baseFile = File('assets/data/${doc.file}');
      final Object? base = decodeJson(baseFile.readAsStringSync());
      final Object? overlay;
      try {
        overlay = decodeJson(overlayFile.readAsStringSync());
      } on FormatException catch (e) {
        errors.add('[$tag] ${doc.file} JSON 解析失败: ${e.message}');
        continue;
      }

      // 形状对齐校验（数组长度 / joinKey 集合）。
      _compareShape(doc, base, overlay, tag, errors);

      // 空值与残留统计。
      final String overlayText = _prettyJson.convert(overlay);
      emptyCount += _countEmptyLeaves(overlay);
      totalLeaf += _countLeafValues(overlay);
      if (tag == 'en') {
        // en：非空值出现 CJK 即残留（专名白名单另行维护）。
        for (final String hit in _cjkHits(overlay)) {
          warnings.add('[$tag] ${doc.file} $hit');
        }
        if (_hasCjkText(overlayText.replaceAll('"', ''))) {
          warnings.add('[$tag] ${doc.file} 含中文字符（若为专名请加入白名单）');
        }
      } else if (tag == 'ja') {
        // ja 本身就用汉字，不能按 CJK 判定残留；只报「与中文基线完全相同」
        // 的条目——那才是没翻的简体中文。
        // 例外：日语与中文同形的专名（本八合目、神瀑…）列在
        // `tool/i18n/ja_same_as_base_allowlist.txt`，逐行 `文件<TAB>路径`。
        // 只报「与基线相同且含简体专用字」的条目：日语与中文大量同形
        // （中国/森林/雪山/峡谷…），按字面相同判定会产生成百假警告。
        final Set<String> allow = _jaAllowlist();
        for (final String hit in _identicalToBase(base, overlay)) {
          final String path = hit.split(' = ').first;
          if (allow.contains('${doc.file}	$path')) continue;
          if (!_hasSimplifiedOnly(hit.split(' = ').last)) continue;
          warnings.add('[$tag] ${doc.file} 疑似未翻译（简体残留）：$hit');
        }
      } else {
        for (final int unit in overlayText.runes) {
          final String ch = String.fromCharCode(unit);
          if (_simplifiedOnlyChars.contains(ch)) {
            warnings.add('[$tag] ${doc.file} 疑似简体残留「$ch」');
            break;
          }
        }
      }
    }
  }

  if (emptyCount > 0) {
    final String msg = '覆盖层空值 $emptyCount / $totalLeaf 处（回退中文基线）';
    strict ? errors.add(msg) : warnings.add(msg);
  }

  for (final String line in warnings) {
    stdout.writeln('[check-content] WARN $line');
  }
  if (errors.isEmpty) {
    stdout.writeln(
      '[check-content] ok: 键集合与数组长度一致'
      '（$totalLeaf 个可翻译值，空值 $emptyCount）',
    );
    return;
  }
  for (final String line in errors) {
    stderr.writeln('[check-content] FAIL $line');
  }
  exitCode = 1;
}

void _compareShape(
  TranslatableDoc doc,
  Object? base,
  Object? overlay,
  String tag,
  List<String> errors,
) {
  void expect(bool ok, String message) {
    if (!ok) errors.add('[$tag] ${doc.file} $message');
  }

  if (base is List<dynamic>) {
    final List<dynamic> baseList = base;
    final List<dynamic>? overlayList = overlay is List<dynamic>
        ? overlay
        : null;
    expect(overlayList != null, '覆盖层根应为数组');
    if (overlayList == null) return;
    expect(
      overlayList.length == baseList.length,
      '根数组长度不一致（基线 ${baseList.length} / 覆盖层 ${overlayList.length}）',
    );
    final String? joinKey = doc.sections.first.joinKey;
    if (joinKey != null) {
      final Set<String> baseIds = <String>{
        for (final Object? e in baseList)
          if (e is Map<String, dynamic>) '${e[joinKey]}',
      };
      final Set<String> overlayIds = <String>{
        for (final Object? e in overlayList)
          if (e is Map<String, dynamic>) '${e[joinKey]}',
      };
      expect(setEquals(baseIds, overlayIds), '合并键集合不一致（$joinKey）');
    }
    return;
  }

  final Map<String, dynamic> baseRoot = asMap(base);
  final Map<String, dynamic> overlayRoot = asMap(overlay);
  for (final TranslatableSection section in doc.sections) {
    if (section.isScalar) {
      expect(overlayRoot.containsKey(section.key), '缺顶层标量 ${section.key}');
      continue;
    }
    final Object? baseSection = baseRoot[section.key];
    final Object? overlaySection = overlayRoot[section.key];
    expect(overlaySection != null, '缺顶层段 ${section.key}');
    if (baseSection is List<dynamic> && overlaySection is List<dynamic>) {
      expect(
        overlaySection.length == baseSection.length,
        '${section.key} 数组长度不一致'
        '（基线 ${baseSection.length} / 覆盖层 ${overlaySection.length}）',
      );
      final String? joinKey = section.joinKey;
      if (joinKey != null) {
        final Set<String> baseIds = <String>{
          for (final Object? e in baseSection)
            if (e is Map<String, dynamic>) '${e[joinKey]}',
        };
        final Set<String> overlayIds = <String>{
          for (final Object? e in overlaySection)
            if (e is Map<String, dynamic>) '${e[joinKey]}',
        };
        expect(setEquals(baseIds, overlayIds), '${section.key} 合并键集合不一致');
      }
    }
    if (baseSection is Map<String, dynamic> &&
        overlaySection is Map<String, dynamic>) {
      // 对象套列表（narratives）：键集合 + 每条列表长度。
      final Set<String> baseKeys = baseSection.keys.toSet();
      final Set<String> overlayKeys = overlaySection.keys.toSet();
      expect(setEquals(baseKeys, overlayKeys), '${section.key} 桶键集合不一致');
      for (final String key in baseKeys) {
        final Object? baseList = baseSection[key];
        final Object? overlayList = overlaySection[key];
        if (baseList is List<dynamic> && overlayList is List<dynamic>) {
          expect(
            overlayList.length == baseList.length,
            '${section.key}.$key 段数不一致'
            '（基线 ${baseList.length} / 覆盖层 ${overlayList.length}）',
          );
        } else if (baseList is List<dynamic> || overlayList is List<dynamic>) {
          expect(false, '${section.key}.$key 形状不一致');
        }
      }
    }
    if (section.isMap) {
      final Set<String> baseKeys = asMap(baseSection).keys.toSet();
      final Set<String> overlayKeys = asMap(overlaySection).keys.toSet();
      expect(setEquals(baseKeys, overlayKeys), '${section.key} 映射键集合不一致');
    }
  }
}

bool setEquals(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

int _countEmptyLeaves(Object? node) {
  if (node is String) return node.isEmpty ? 1 : 0;
  if (node is List<dynamic>) {
    return node.fold<int>(0, (int a, Object? e) => a + _countEmptyLeaves(e));
  }
  if (node is Map<String, dynamic>) {
    return node.values.fold<int>(
      0,
      (int a, Object? e) => a + _countEmptyLeaves(e),
    );
  }
  return 0;
}

int _countLeafValues(Object? node) {
  if (node is String) return 1;
  if (node is List<dynamic>) {
    return node.fold<int>(0, (int a, Object? e) => a + _countLeafValues(e));
  }
  if (node is Map<String, dynamic>) {
    return node.values.fold<int>(
      0,
      (int a, Object? e) => a + _countLeafValues(e),
    );
  }
  return 0;
}

/// 收集非空字符串值里含 CJK 的路径（en/ja 残留定位）。
List<String> _cjkHits(Object? node, [String path = '']) {
  final List<String> hits = <String>[];
  if (node is String) {
    if (node.isNotEmpty && _hasCjkText(node)) hits.add('$path: "$node"');
    return hits;
  }
  if (node is List<dynamic>) {
    for (int i = 0; i < node.length; i++) {
      hits.addAll(_cjkHits(node[i], '$path[$i]'));
    }
    return hits;
  }
  if (node is Map<String, dynamic>) {
    for (final MapEntry<String, dynamic> e in node.entries) {
      hits.addAll(_cjkHits(e.value, path.isEmpty ? e.key : '$path.${e.key}'));
    }
  }
  return hits;
}

/// stamp：对 7 份基线 JSON 的规范化串取 sha256 前 12 位 → content_meta.json。
///
/// 手工维护的版本号会忘改，哈希不会（D4）。内容变化 → 哈希变化 →
/// 历史拾光改用快照渲染（D5）。

/// 差量抽取（P6-2）：列出每个语言覆盖层里仍为空、需要翻译的条目。
///
/// 输出 `build/i18n/extract/<locale>.json`，结构：
/// `{"locale": "en", "total": 3804, "files": [{"file": "routes.json", "zh": "..."}]}`
/// 条目中的 `zh` 是中文基线原文，翻完回填覆盖层同路径即可，不改 Dart 代码。

/// ja 残留检测：值与中文基线完全相同且含汉字，说明这条还没翻。
List<String> _identicalToBase(Object? base, Object? overlay) {
  final List<String> hits = <String>[];
  _walkLeaves(overlay, '', (String path, Object? value) {
    if (value is! String || value.trim().isEmpty || !_hasCjkText(value)) return;
    final Object? source = _readPath(base, path);
    if (source is String && source == value) hits.add('$path = $value');
  });
  return hits;
}

/// ja「与中文同形」白名单（`tool/i18n/ja_same_as_base_allowlist.txt`）。
Set<String> _jaAllowlist() {
  final File file = File('tool/i18n/ja_same_as_base_allowlist.txt');
  if (!file.existsSync()) return <String>{};
  return file
      .readAsLinesSync()
      .map((String l) => l.trim())
      .where((String l) => l.isNotEmpty && !l.startsWith('#'))
      .toSet();
}

void _extract() {
  final Directory outDir = Directory('build/i18n/extract')
    ..createSync(recursive: true);
  for (final String tag in ContentSchema.overlayLocales) {
    final List<Map<String, Object?>> files = <Map<String, Object?>>[];
    int total = 0;
    for (final TranslatableDoc doc in ContentSchema.docs) {
      final File baseFile = File('assets/data/${doc.file}');
      if (!baseFile.existsSync()) continue;
      final Object? base = decodeJson(baseFile.readAsStringSync());
      final File overlayFile = File('assets/data/l10n/$tag/${doc.file}');
      final Object? overlay = overlayFile.existsSync()
          ? decodeJson(overlayFile.readAsStringSync())
          : null;
      final List<Map<String, String>> entries = <Map<String, String>>[];
      _walkLeaves(scaffoldFrom(doc, base), '', (String path, Object? _) {
        final Object? zh = _readPath(base, path);
        if (zh is! String || zh.trim().isEmpty) return;
        final Object? current = _readPath(overlay, path);
        if (current is String && current.trim().isNotEmpty) return;
        entries.add(<String, String>{'path': path, 'zh': zh});
      });
      if (entries.isEmpty) continue;
      total += entries.length;
      files.add(<String, Object?>{
        'file': doc.file,
        'count': entries.length,
        'entries': entries,
      });
    }
    final Map<String, Object?> payload = <String, Object?>{
      'locale': tag,
      'total': total,
      'files': files,
    };
    File(
      '${outDir.path}/$tag.json',
    ).writeAsStringSync('${_prettyJson.convert(payload)}\n');
    stdout.writeln(
      '[extract] $tag: $total 条待翻译 → build/i18n/extract/$tag.json',
    );
  }
}

/// 遍历骨架叶子。路径形如 `[0].milestones[1].note` 或 `dayparts.morning`。
void _walkLeaves(
  Object? node,
  String path,
  void Function(String path, Object? value) visit,
) {
  if (node is Map<String, dynamic>) {
    for (final MapEntry<String, dynamic> entry in node.entries) {
      _walkLeaves(
        entry.value,
        path.isEmpty ? entry.key : '$path.${entry.key}',
        visit,
      );
    }
    return;
  }
  if (node is List<dynamic>) {
    for (int i = 0; i < node.length; i += 1) {
      _walkLeaves(node[i], '$path[$i]', visit);
    }
    return;
  }
  visit(path, node);
}

/// 按 [_walkLeaves] 的路径语法取值；缺失返回 null。
Object? _readPath(Object? root, String path) {
  Object? node = root;
  for (final RegExpMatch match in RegExp(
    r'(\.?)([^.[\]]+)|\[(\d+)\]',
  ).allMatches(path)) {
    final String? index = match.group(3);
    if (index != null) {
      if (node is! List<dynamic>) return null;
      final int i = int.parse(index);
      if (i >= node.length) return null;
      node = node[i];
      continue;
    }
    if (node is! Map) return null;
    node = node[match.group(2)];
    if (node == null) return null;
  }
  return node;
}

void _stamp() {
  final StringBuffer buffer = StringBuffer();
  for (final TranslatableDoc doc in ContentSchema.docs) {
    final File file = File('assets/data/${doc.file}');
    if (!file.existsSync()) {
      stderr.writeln('[stamp] 基线缺失: ${file.path}');
      exitCode = 1;
      return;
    }
    final Object? normalized = decodeJson(file.readAsStringSync());
    buffer.write(doc.file);
    buffer.write(_prettyJson.convert(normalized));
  }
  final String version = _sha256Short(buffer.toString());
  final File meta = File('assets/data/content_meta.json');
  meta.writeAsStringSync(
    '${_prettyJson.convert(<String, String>{'contentVersion': version})}\n',
  );
  stdout.writeln('[stamp] contentVersion = $version → ${meta.path}');
}

String _sha256Short(String input) {
  // 纯 Dart FNV-1a 64 位（免 crypto 依赖）：足以做内容变更指纹。
  // 用 BigInt 承载无符号 64 位：Dart 的 int 是有符号的，直接掩码会得到负数，
  // 版本号里出现前导 '-' 会让指纹不稳定地依赖符号。
  final BigInt mask = (BigInt.one << 64) - BigInt.one;
  BigInt hash = BigInt.parse('cbf29ce484222325', radix: 16);
  final BigInt prime = BigInt.parse('100000001b3', radix: 16);
  for (final int unit in input.runes) {
    hash = hash ^ BigInt.from(unit);
    hash = (hash * prime) & mask;
  }
  return hash.toRadixString(16).padLeft(16, '0').substring(0, 12);
}

/// P3-10：从中文基线 + 三语覆盖层生成跨语言搜索索引。
///
/// 每条路线收集：简体名（基线）、en/ja/zh_Hant 覆盖层名、官方 englishName。
/// 日文名本身含假名（汉字+假名混排），无需另造 reading 字段——用户输入
/// 片假名/平假名片段即可命中日文名，符合 D11「不虚构数据」。
void _buildSearchIndex() {
  final File baseFile = File('assets/data/routes.json');
  if (!baseFile.existsSync()) {
    stderr.writeln('[index] 基线缺失: ${baseFile.path}');
    exitCode = 1;
    return;
  }
  final List<dynamic> base =
      decodeJson(baseFile.readAsStringSync()) as List<dynamic>;

  // 覆盖层按 locale 读取；缺文件则跳过（该语言名退化为基线）。
  const List<String> tags = <String>['en', 'ja', 'zh_Hant'];
  final Map<String, List<dynamic>> overlays = <String, List<dynamic>>{};
  for (final String tag in tags) {
    final File f = File('assets/data/l10n/$tag/routes.json');
    if (f.existsSync()) {
      overlays[tag] = decodeJson(f.readAsStringSync()) as List<dynamic>;
    }
  }

  final Map<String, List<String>> byId = <String, List<String>>{};
  for (int i = 0; i < base.length; i++) {
    final Map<String, dynamic> route = base[i] as Map<String, dynamic>;
    final String id = route['id'] as String;
    final List<String> names = <String>[];
    void add(String? v) {
      if (v != null && v.isNotEmpty && !names.contains(v)) names.add(v);
    }

    add(route['name'] as String?); // 简体（基线）
    add(route['englishName'] as String?); // 官方英文名
    for (final String tag in tags) {
      final List<dynamic>? ov = overlays[tag];
      if (ov != null && i < ov.length) {
        add((ov[i] as Map<String, dynamic>)['name'] as String?);
      }
    }
    byId[id] = names;
  }

  final File out = File('assets/data/route_search_index.json');
  out.writeAsStringSync(
    '${_prettyJson.convert(<String, dynamic>{'version': 1, 'byId': byId})}\n',
  );
  stdout.writeln(
    '[index] ${byId.length} 条路线 → ${out.path}（每条含 4 语言名 + englishName）',
  );
}
