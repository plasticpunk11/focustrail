import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_material_contract.dart';

/// L0 材质契约（V0）：
/// 1. `.fmat` 解析必须越过 `default: [...]` 数组，拿到完整参数名单；
/// 2. 引擎按角色批量设置的参数，必须在对应材质的声明里；
/// 3. 引擎源码里出现的参数名，至少被某个 `.fmat` 声明（防拼写漂移）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const List<String> materials = <String>[
    'earth',
    'cloud',
    'atmosphere',
    'atmosphere_inner',
    'ring',
    'space',
    'stars',
    'dust',
    'guide',
    'meteor',
    'border',
    'aurora',
  ];

  // 与 `globe_scene_engine.dart` 的 _timeMaterials/_sunMaterials/
  // _lightingMaterials 列表保持一致；改列表时同步这里。
  const Map<String, List<String>> roleMaterials = <String, List<String>>{
    'time': <String>[
      'earth',
      'cloud',
      'ring',
      'guide',
      'dust',
      'stars',
      'aurora',
    ],
    'sun': <String>[
      'earth',
      'cloud',
      'atmosphere',
      'atmosphere_inner',
      'ring',
      'space',
      'guide',
      'dust',
      'aurora',
    ],
    'lighting': <String>[
      'earth',
      'cloud',
      'atmosphere',
      'atmosphere_inner',
      'ring',
      'guide',
      'aurora',
    ],
  };
  const Map<String, List<String>> roleParameters = <String, List<String>>{
    'time': <String>['time'],
    'sun': <String>['sun_dir'],
    'lighting': <String>['terminator_enabled', 'night_weight'],
  };

  Future<Map<String, Set<String>>> loadDeclarations() async {
    final Map<String, Set<String>> declarations = <String, Set<String>>{};
    for (final String name in materials) {
      final String source = await rootBundle.loadString(
        'assets/globe/materials/$name.fmat',
      );
      declarations[name] = parseFmatParameters(source);
    }
    return declarations;
  }

  test('解析器越过 default 数组，拿到完整参数名单', () async {
    final Map<String, Set<String>> declarations = await loadDeclarations();
    expect(declarations['earth'], contains('sun_dir'));
    expect(declarations['earth'], contains('day_map'));
    expect(declarations['earth'], contains('dark_map'));
    expect(declarations['cloud'], contains('night_map'));
    expect(declarations['ring'], contains('terminator_enabled'));
    expect(declarations['dust'], isNot(contains('terminator_enabled')));
  });

  test('每个材质有名称与非空参数表', () async {
    for (final String name in materials) {
      final String source = await rootBundle.loadString(
        'assets/globe/materials/$name.fmat',
      );
      expect(parseFmatMaterialName(source), isNotNull, reason: name);
      expect(parseFmatParameters(source), isNotEmpty, reason: name);
    }
  });

  test('角色批量设置的参数在目标材质中声明', () async {
    final Map<String, Set<String>> declarations = await loadDeclarations();
    final List<String> missing = <String>[];
    for (final MapEntry<String, List<String>> role in roleMaterials.entries) {
      for (final String material in role.value) {
        for (final String param in roleParameters[role.key]!) {
          if (!declarations[material]!.contains(param)) {
            missing.add('${role.key}/$material missing $param');
          }
        }
      }
    }
    expect(missing, isEmpty, reason: missing.join('\n'));
  });

  test('引擎源码里的参数名至少被一个 .fmat 声明', () async {
    final String engine = await File(
      'lib/features/explore/globe/globe_scene_engine.dart',
    ).readAsString();
    final RegExp setter = RegExp(
      r"set(?:Float|Vec2|Vec3|Vec4|Mat3|Mat4|Color|TextureSource)\('([^']+)'",
    );
    final Set<String> referenced = <String>{
      for (final RegExpMatch match in setter.allMatches(engine))
        match.group(1)!,
    };
    final Map<String, Set<String>> declarations = await loadDeclarations();
    final Set<String> allDeclared = <String>{
      for (final Set<String> params in declarations.values) ...params,
      // 2.1：程序化回退材质（space_procedural 等）保留原 fmat 的参数声明，
      // 这里按目录扫描全部 .fmat，规则仍是「至少被一个 .fmat 声明」。
      for (final FileSystemEntity entity in Directory(
        'assets/globe/materials',
      ).listSync())
        if (entity is File && entity.path.endsWith('.fmat'))
          ...parseFmatParameters(entity.readAsStringSync()),
    };
    final List<String> unknown =
        referenced.where((String name) => !allDeclared.contains(name)).toList()
          ..sort();
    expect(unknown, isEmpty, reason: '未在任何 .fmat 声明: $unknown');
  });

  test('render_order 解析（环=4、国界=3）', () async {
    final String border = await rootBundle.loadString(
      'assets/globe/materials/border.fmat',
    );
    final String ring = await rootBundle.loadString(
      'assets/globe/materials/ring.fmat',
    );
    expect(parseFmatRenderOrder(ring), 4);
    expect(parseFmatRenderOrder(border), 3);
    expect(
      parseFmatRenderOrder('material {\n  name: "x",\n  render_order: 4,\n}'),
      4,
    );
  });

  test('尘粒实例只上传静态种子，轨道由顶点阶段的 time 复算（B6）', () async {
    final String dust = await rootBundle.loadString(
      'assets/globe/materials/dust.fmat',
    );
    expect(parseFmatInstanceAttributes(dust), <String>{'seed'});
    expect(parseFmatParameters(dust), contains('time'));
  });
}
