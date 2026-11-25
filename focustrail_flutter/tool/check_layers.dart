import 'dart:io';

/// 分层约束检查（CI 使用）：
/// 1. `lib/domain/**` 禁止 import Flutter / dart:ui；
/// 2. `lib/features/<a>` 禁止 import `lib/features/<b>`；
/// 3. feature 目录内禁止出现 data/ 或 domain/ 子目录。
void main() {
  final List<String> violations = <String>[];

  final RegExp importPattern = RegExp(
    r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
  );

  final Directory domainDir = Directory('lib/domain');
  if (domainDir.existsSync()) {
    for (final File file
        in domainDir
            .listSync(recursive: true)
            .whereType<File>()
            .where((File f) => f.path.endsWith('.dart'))) {
      final List<String> lines = file.readAsLinesSync();
      for (int i = 0; i < lines.length; i += 1) {
        final RegExpMatch? match = importPattern.firstMatch(lines[i]);
        if (match == null) continue;
        final String target = match.group(1)!;
        if (target.startsWith('package:flutter/') || target == 'dart:ui') {
          violations.add(
            '${file.path}:${i + 1} domain 层禁止依赖 Flutter → $target',
          );
        }
      }
    }
  }

  final Directory featuresDir = Directory('lib/features');
  if (featuresDir.existsSync()) {
    for (final Directory feature
        in featuresDir.listSync().whereType<Directory>()) {
      final String featureName = feature.uri.pathSegments.last;
      for (final Directory forbidden in <Directory>[
        Directory('${feature.path}/data'),
        Directory('${feature.path}/domain'),
      ]) {
        if (forbidden.existsSync()) {
          violations.add('${forbidden.path} 不允许存在（feature 只允许 ui/controller）');
        }
      }
      for (final File file
          in feature
              .listSync(recursive: true)
              .whereType<File>()
              .where((File f) => f.path.endsWith('.dart'))) {
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i += 1) {
          final RegExpMatch? match = importPattern.firstMatch(lines[i]);
          if (match == null) continue;
          final String target = match.group(1)!;
          final RegExpMatch? other = RegExp(
            r'features/([a-z0-9_]+)/',
          ).firstMatch(target);
          if (other != null && other.group(1) != featureName) {
            violations.add(
              '${file.path}:${i + 1} feature 之间禁止互相 import '
              '（$featureName → ${other.group(1)}）',
            );
          }
        }
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('[check_layers] ok: domain 零 Flutter 依赖、feature 无交叉 import');
    return;
  }
  stderr.writeln('[check_layers] 发现 ${violations.length} 处违规：');
  for (final String violation in violations) {
    stderr.writeln(' - $violation');
  }
  exitCode = 1;
}
