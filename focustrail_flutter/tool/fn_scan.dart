import 'dart:io';

/// 单函数长度扫描（附录 A.4）。
///
/// 用法（在 focustrail_flutter/ 下）：
///   dart run tool/fn_scan.dart
///   dart run tool/fn_scan.dart --max-lines=200 --top=20
///
/// 只做告警，不因超阈值失败；用于 `run_gates` 与本地重构前定位大函数。
void main(List<String> args) {
  int maxLines = 200;
  int top = 20;
  for (final String arg in args) {
    if (arg.startsWith('--max-lines=')) {
      maxLines = int.tryParse(arg.substring('--max-lines='.length)) ?? maxLines;
    } else if (arg.startsWith('--top=')) {
      top = int.tryParse(arg.substring('--top='.length)) ?? top;
    }
  }

  final Directory lib = Directory('lib');
  if (!lib.existsSync()) {
    stderr.writeln('[fn_scan] 未找到 lib/，请在 focustrail_flutter/ 下运行');
    exitCode = 1;
    return;
  }

  final List<_FunctionEntry> entries = <_FunctionEntry>[];
  final List<File> files =
      lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((File file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((File a, File b) => a.path.compareTo(b.path));

  for (final File file in files) {
    final String path = file.path.replaceAll(r'\', '/');
    if (path.endsWith('.g.dart') || path.contains('/l10n/generated/')) {
      continue;
    }
    final List<String> lines = file.readAsLinesSync();
    int depth = 0;
    String? currentName;
    int currentDepth = 0;
    int startLine = 0;

    for (int i = 0; i < lines.length; i += 1) {
      final String stripped = _stripLine(lines[i]);
      if (currentName == null && depth <= 6) {
        final RegExpMatch? match = _signature.firstMatch(stripped);
        if (match != null) {
          currentName = match.group(1);
          currentDepth = depth;
          startLine = i + 1;
        }
      }
      for (final int rune in stripped.runes) {
        if (rune == 0x7B) {
          depth += 1;
        } else if (rune == 0x7D) {
          depth -= 1;
        }
      }
      if (currentName != null && depth <= currentDepth && i + 1 > startLine) {
        entries.add(
          _FunctionEntry(i - startLine + 2, currentName, path, startLine),
        );
        currentName = null;
      }
    }
    if (currentName != null) {
      entries.add(
        _FunctionEntry(
          lines.length - startLine + 1,
          currentName,
          path,
          startLine,
        ),
      );
    }
  }

  entries.sort((_FunctionEntry a, _FunctionEntry b) {
    final int byLines = b.lines.compareTo(a.lines);
    if (byLines != 0) return byLines;
    final int byPath = a.path.compareTo(b.path);
    return byPath != 0 ? byPath : a.startLine.compareTo(b.startLine);
  });

  stdout.writeln('== 最长函数体 Top $top ==');
  for (final _FunctionEntry entry in entries.take(top)) {
    stdout.writeln(
      '${entry.lines.toString().padLeft(5)}  '
      '${entry.name.padRight(40)} ${entry.path}:${entry.startLine}',
    );
  }

  final List<_FunctionEntry> warnings = entries
      .where((_FunctionEntry entry) => entry.lines > maxLines)
      .toList();
  stdout.writeln('');
  stdout.writeln('[fn_scan] 单函数 >$maxLines 行：${warnings.length} 个（告警，不阻断）');
  for (final _FunctionEntry entry in warnings) {
    stdout.writeln(
      '  - ${entry.lines} 行 ${entry.name} '
      '${entry.path}:${entry.startLine}',
    );
  }
}

final RegExp _signature = RegExp(
  r'^\s{2,6}(?:static\s+|const\s+|final\s+)?[A-Za-z_<>,\.\?\[\]\s]+\s+'
  r'([A-Za-z_]\w*)\s*\([^;]*\)\s*(?:async\s*)?\{\s*$',
);

String _stripLine(String line) {
  String result = line.replaceAll(RegExp(r"'(\\.|[^'\\])*'"), "''");
  result = result.replaceAll(RegExp(r'"(\\.|[^"\\])*"'), '""');
  final int comment = result.indexOf('//');
  if (comment >= 0) {
    result = result.substring(0, comment);
  }
  return result;
}

class _FunctionEntry {
  const _FunctionEntry(this.lines, this.name, this.path, this.startLine);

  final int lines;
  final String name;
  final String path;
  final int startLine;
}
