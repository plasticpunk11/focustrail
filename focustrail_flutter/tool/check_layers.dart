import 'dart:io';

/// 分层约束检查（CI 使用，对应迁移计划 §10.1）：
/// 1. `lib/domain/**` 禁止 import Flutter / dart:ui；
/// 2. `lib/features/<a>` 禁止 import `lib/features/<b>`；
/// 3. feature 目录内禁止出现 data/ 或 domain/ 子目录；
/// 4. domain/data/core/shared/features 禁止直接 import Material/Cupertino/
///    material_ui/cupertino_ui；迁移期通过 tool/legacy_material_allowlist.txt
///    记录既有 import，新增或新增用法直接失败（ratchet）；
/// 5. feature 禁止直接使用 Scaffold / ScaffoldMessenger / SnackBar 与
///    路由级 Dialog/Sheet API；
/// 6. core/shared/data/domain 禁止 import lib/app/**；
/// 7. features 禁止 import lib/app/**（迁移期基线 tool/layer_allowlist.txt，
///    2026-12 已清零并删除，规则从此无豁免）；
/// 8. 非 dev 文件禁止 import lib/dev/**；
/// 9. features 只允许通过 lib/data/providers.dart 访问数据层；
/// 11. `lib/core/**` 禁止 import `lib/domain/**`（core 是叶子基础设施层）。
/// 10. domain / data 禁止 import `l10n/**`（多语言边界见
///     docs/i18n-localization-execution-plan.md D1：领域层只产出类型化值）。
/// 12. `lib/shared/**` 只允许依赖显式清单内的层（core / domain / shared /
///     l10n/generated）：shared 依赖 l10n 是历史职责，显式承认而非默认放行。
/// 13. `lib/main.dart` 只允许 import `lib/app/**`（组合根入口）。
///
/// 基线收缩：搬迁完成后运行 `dart run tool/check_layers.dart --update-baseline`。
void main(List<String> args) {
  final bool updateBaseline = args.contains('--update-baseline');
  final List<String> violations = <String>[];

  // 规则 12：shared 可依赖的根前缀（显式清单，不随目录新增自动放行）。
  const List<String> sharedAllowedImports = <String>[
    'core/',
    'domain/',
    'shared/',
    'l10n/generated/',
  ];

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

  // ---- 规则 11：core 禁止反向依赖 domain（既有 5 个文件走基线收口） ----
  // 基线见 `tool/core_domain_allowlist.txt`：只允许历史文件继续依赖，
  // 新增文件一律失败，`geo.dart` 已按本条迁到 domain/services。
  final Set<String> coreDomainBaseline = <String>{};
  final File coreDomainAllowlist = File('tool/core_domain_allowlist.txt');
  if (coreDomainAllowlist.existsSync()) {
    for (final String line in coreDomainAllowlist.readAsLinesSync()) {
      final String trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      coreDomainBaseline.add(trimmed.replaceAll(Platform.pathSeparator, '/'));
    }
  }

  final Directory coreDir = Directory('lib/core');
  if (coreDir.existsSync()) {
    for (final File file
        in coreDir
            .listSync(recursive: true)
            .whereType<File>()
            .where((File f) => f.path.endsWith('.dart'))) {
      final List<String> lines = file.readAsLinesSync();
      for (int i = 0; i < lines.length; i += 1) {
        final RegExpMatch? match = importPattern.firstMatch(lines[i]);
        if (match == null) continue;
        if (match.group(1)!.contains('/domain/')) {
          final String normalized = file.path.replaceAll(
            Platform.pathSeparator,
            '/',
          );
          if (coreDomainBaseline.contains(normalized)) continue;
          violations.add(
            '${file.path}:${i + 1} core 层禁止依赖 domain → ${match.group(1)}',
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

  // ---- 规则 6~9：层方向 ----
  final File layerAllowlistFile = File('tool/layer_allowlist.txt');
  final Map<String, Set<String>> layerBaseline = <String, Set<String>>{};
  if (layerAllowlistFile.existsSync()) {
    for (final String line in layerAllowlistFile.readAsLinesSync()) {
      final String trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final int arrow = trimmed.indexOf('->');
      if (arrow < 0) continue;
      final String source = trimmed.substring(0, arrow).trim();
      final Set<String> targets = trimmed
          .substring(arrow + 2)
          .split(';')
          .map((String value) => value.trim())
          .where((String value) => value.isNotEmpty)
          .toSet();
      layerBaseline[source] = targets;
    }
  }

  String resolveTarget(String source, String raw) {
    if (raw.startsWith('package:focustrail_flutter/')) {
      return raw.substring('package:focustrail_flutter/'.length);
    }
    if (raw.startsWith('package:') || raw.startsWith('dart:')) {
      return '';
    }
    final int slash = source.lastIndexOf('/');
    final String base = slash < 0 ? '' : source.substring(0, slash);
    final List<String> parts = <String>[];
    for (final String segment in '$base/$raw'.split('/')) {
      if (segment.isEmpty || segment == '.') continue;
      if (segment == '..') {
        if (parts.isNotEmpty) parts.removeLast();
      } else {
        parts.add(segment);
      }
    }
    return parts.join('/');
  }

  const Set<String> controlledRoots = <String>{
    'core',
    'shared',
    'data',
    'domain',
  };
  final Set<String> actualDirection = <String>{};
  final List<String> directionDetails = <String>[];

  for (final File file
      in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((File item) => item.path.endsWith('.dart'))) {
    final String source = file.path
        .replaceAll(r'\', '/')
        .replaceFirst(RegExp('^lib/'), '');
    final bool sourceIsDev = source.startsWith('dev/');
    final bool sourceIsFeature = source.startsWith('features/');
    final bool sourceIsControlled = controlledRoots.contains(
      source.split('/').first,
    );

    final List<String> lines = file.readAsLinesSync();
    for (int i = 0; i < lines.length; i += 1) {
      final RegExpMatch? match = importPattern.firstMatch(lines[i]);
      if (match == null) continue;
      final String target = resolveTarget(source, match.group(1)!);
      if (target.isEmpty) continue;

      // 规则 13：main.dart 只允许 import app/（组合根入口）。
      if (source == 'main.dart' && !target.startsWith('app/')) {
        violations.add('$source:${i + 1} main.dart 只允许 import app/ → $target');
      }

      if ((sourceIsFeature || sourceIsControlled) &&
          target.startsWith('app/')) {
        actualDirection.add('$source -> $target');
        directionDetails.add('$source:${i + 1} 禁止反向 import app → $target');
      }

      if (!sourceIsDev && target.startsWith('dev/')) {
        violations.add('$source:${i + 1} 生产代码禁止 import dev → $target');
      }

      if (sourceIsFeature &&
          target.startsWith('data/') &&
          target != 'data/providers.dart') {
        violations.add(
          '$source:${i + 1} feature 只允许 import data/providers.dart → $target',
        );
      }

      // 规则 12：shared 层的跨层依赖必须落在显式清单内（A4-04）。
      if (source.startsWith('shared/')) {
        final bool allowed = sharedAllowedImports.any(
          (String prefix) => target.startsWith(prefix),
        );
        if (!allowed) {
          violations.add(
            '$source:${i + 1} shared 只允许依赖 '
            '${sharedAllowedImports.join(' / ')} → $target',
          );
        }
      }

      // 规则 10：ARB 生成类依赖 Flutter，domain/data 不得引 l10n。
      if ((source.startsWith('domain/') || source.startsWith('data/')) &&
          target.startsWith('l10n/')) {
        violations.add(
          '$source:${i + 1} 多语言边界：domain/data 禁止 import l10n → $target'
          '（改为返回枚举/参数，由 UI 解析，见计划 D1）',
        );
      }
    }
  }

  if (updateBaseline) {
    final Map<String, Set<String>> grouped = <String, Set<String>>{};
    for (final String entry in actualDirection) {
      final int arrow = entry.indexOf(' -> ');
      final String source = entry.substring(0, arrow);
      final String target = entry.substring(arrow + 4);
      grouped.putIfAbsent(source, () => <String>{}).add(target);
    }
    final List<String> sources = grouped.keys.toList()..sort();
    final StringBuffer buffer = StringBuffer()
      ..writeln('# 层方向迁移基线（check_layers.dart 规则 6/7）')
      ..writeln(
        '# 每搬迁一处运行 `dart run tool/check_layers.dart --update-baseline` 收缩；',
      )
      ..writeln('# 各层清零后删除对应行，最终本文件应为空。')
      ..writeln('# 格式：<lib 内相对路径> -> <目标 app 文件>; <目标 app 文件>');
    for (final String source in sources) {
      final List<String> targets = grouped[source]!.toList()..sort();
      buffer.writeln('$source -> ${targets.join('; ')}');
    }
    layerAllowlistFile.writeAsStringSync(buffer.toString());
    stdout.writeln(
      '[check_layers] 已写入层方向基线：${actualDirection.length} 条 / ${sources.length} 个源文件',
    );
    if (violations.isNotEmpty) {
      stderr.writeln('[check_layers] 同时存在 ${violations.length} 处其它违规：');
      for (final String violation in violations) {
        stderr.writeln(' - $violation');
      }
      exitCode = 1;
    }
    return;
  }

  final Set<String> allowedDirection = <String>{};
  for (final MapEntry<String, Set<String>> entry in layerBaseline.entries) {
    for (final String target in entry.value) {
      allowedDirection.add('${entry.key} -> $target');
    }
  }
  final Set<String> newDirection = actualDirection.difference(allowedDirection);
  for (final String detail in directionDetails) {
    final RegExpMatch? match = RegExp(
      r'^(.*?):\d+ 禁止反向 import app → (.*)$',
    ).firstMatch(detail);
    if (match == null) continue;
    if (newDirection.contains('${match.group(1)} -> ${match.group(2)}')) {
      violations.add(detail);
    }
  }
  for (final String entry in allowedDirection.difference(actualDirection)) {
    violations.add('$entry 基线已清理，请删除 tool/layer_allowlist.txt 对应行');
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
