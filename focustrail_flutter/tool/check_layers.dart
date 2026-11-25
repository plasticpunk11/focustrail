import 'dart:io';

/// 分层约束检查（CI 使用，对应迁移计划 §10.1）：
/// 1. `lib/domain/**` 禁止 import Flutter / dart:ui；
/// 2. `lib/features/<a>` 禁止 import `lib/features/<b>`；
/// 3. feature 目录内禁止出现 data/ 或 domain/ 子目录；
/// 4. domain/data/core/shared/features 禁止直接 import Material/Cupertino/
///    material_ui/cupertino_ui；迁移期通过 tool/legacy_material_allowlist.txt
///    记录既有 import，新增或新增用法直接失败（ratchet）；
/// 5. feature 禁止直接使用 Scaffold / ScaffoldMessenger / SnackBar 与
///    路由级 Dialog/Sheet API。
void main() {
  final List<String> violations = <String>[];

  final RegExp importPattern = RegExp(
    r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
  );

  // ---- 迁移期 Material 临时基线 ----
  final Map<String, Set<String>> legacyImports = <String, Set<String>>{};
  final Map<String, Set<String>> legacyApis = <String, Set<String>>{};
  final File allowlistFile = File('tool/legacy_material_allowlist.txt');
  if (allowlistFile.existsSync()) {
    for (final String line in allowlistFile.readAsLinesSync()) {
      final String trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final int arrow = trimmed.indexOf('->');
      if (arrow < 0) continue;
      final String path = trimmed.substring(0, arrow).trim();
      String importsPart = trimmed.substring(arrow + 2);
      Set<String> apis = <String>{};
      final int apiMark = importsPart.indexOf('APIs:');
      if (apiMark >= 0) {
        apis = importsPart
            .substring(apiMark + 5)
            .split(';')
            .map((String s) => s.trim())
            .where((String s) => s.isNotEmpty)
            .toSet();
        importsPart = importsPart.substring(0, apiMark);
      }
      final Set<String> imports = importsPart
          .split(';')
          .map((String s) => s.trim())
          .where((String s) => s.isNotEmpty && s != '-')
          .toSet();
      legacyImports[path] = imports;
      legacyApis[path] = apis;
    }
  }

  bool isForbiddenMaterial(String target) =>
      target == 'package:flutter/material.dart' ||
      target == 'package:flutter/cupertino.dart' ||
      target.startsWith('package:material_ui/') ||
      target.startsWith('package:cupertino_ui/');

  // 注意：不把裸 'Scaffold' 列入——它会误匹配 ScaffoldMessenger 与注释。
  // 精确 API 由词边界正则判断。
  final List<RegExp> forbiddenApis = <RegExp>[
    RegExp(r'\bScaffold\b(?!Messenger)'),
    RegExp(r'\bScaffoldMessenger\b'),
    RegExp(r'\bSnackBar\b'),
    RegExp(r'\bshowDialog\s*\('),
    RegExp(r'\bshowModalBottomSheet\s*\('),
    RegExp(r'\bshowShadDialog\s*\('),
    RegExp(r'\bshowShadSheet\s*\('),
  ];
  const List<String> forbiddenApiNames = <String>[
    'Scaffold',
    'ScaffoldMessenger',
    'SnackBar',
    'showDialog(',
    'showModalBottomSheet(',
    'showShadDialog(',
    'showShadSheet(',
  ];

  // ---- 规则 1：domain 零 Flutter 依赖 ----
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

  // ---- 规则 2/3/4/5：feature 与其它受控层 ----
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
      // 规则 2：feature 之间禁止互相 import。
      for (final File file
          in feature
              .listSync(recursive: true)
              .whereType<File>()
              .where((File f) => f.path.endsWith('.dart'))) {
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i += 1) {
          final RegExpMatch? match = importPattern.firstMatch(lines[i]);
          if (match == null) continue;
          final RegExpMatch? other = RegExp(
            r'features/([a-z0-9_]+)/',
          ).firstMatch(match.group(1)!);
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

  for (final String rootName in <String>[
    'lib/domain',
    'lib/data',
    'lib/core',
    'lib/shared',
    'lib/features',
  ]) {
    final Directory root = Directory(rootName);
    if (!root.existsSync()) continue;
    for (final File file
        in root
            .listSync(recursive: true)
            .whereType<File>()
            .where((File f) => f.path.endsWith('.dart'))) {
      final String path = file.path.replaceAll(r'\', '/');
      final List<String> lines = file.readAsLinesSync();

      final Set<String> foundMaterial = <String>{};
      for (int i = 0; i < lines.length; i += 1) {
        final RegExpMatch? match = importPattern.firstMatch(lines[i]);
        if (match != null && isForbiddenMaterial(match.group(1)!)) {
          foundMaterial.add(match.group(1)!);
        }
      }
      final Set<String> allowedImports = legacyImports[path] ?? <String>{};
      for (final String import in foundMaterial.difference(allowedImports)) {
        violations.add('$path 新增 Material/Cupertino import → $import');
      }
      // 基线已清空的 import 若仍存在，视为未迁移干净。
      if (allowedImports.isNotEmpty && foundMaterial.isEmpty) {
        violations.add('$path 已移除 Material import，请同步删除 allowlist 基线行');
      }

      if (rootName == 'lib/features') {
        final String source = lines.join('\n');
        final Set<String> allowedApis = legacyApis[path] ?? <String>{};
        for (int i = 0; i < forbiddenApis.length; i += 1) {
          if (!forbiddenApis[i].hasMatch(source)) continue;
          final String name = forbiddenApiNames[i];
          if (!allowedApis.contains(name)) {
            violations.add('$path feature 禁止直接使用 Material/Sheet API → $name');
          }
        }
      }
    }
  }

  // allowlist 中出现但文件已不存在或路径错误 → 提示清理
  for (final String path in legacyImports.keys) {
    if (!File(path).existsSync()) {
      violations.add('$path allowlist 基线文件不存在，请删除对应行');
    }
  }

  if (violations.isEmpty) {
    stdout.writeln(
      '[check_layers] ok: domain 零 Flutter 依赖、feature 无交叉 import、'
      'Material ratchet 无新增',
    );
    return;
  }
  stderr.writeln('[check_layers] 发现 ${violations.length} 处违规：');
  for (final String violation in violations) {
    stderr.writeln(' - $violation');
  }
  exitCode = 1;
}
