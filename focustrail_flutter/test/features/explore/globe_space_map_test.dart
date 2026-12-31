import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_material_contract.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine_view.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_skeleton.dart';

/// 第一性原理性能计划 2.1（深空烘焙）+ 2.3（过绘/早深度）+ 2.6（加载进度 UI）
/// 的 L0/L1 契约。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String readMaterial(String name) =>
      File('assets/globe/materials/$name.fmat').readAsStringSync();

  String stripComments(String source) => source
      .split('\n')
      .where((String line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  group('2.1 深空烘焙资产', () {
    test('space_field_1k.png 存在且为 1024x512 PNG', () {
      final File file = File(kGlobeSpaceFieldAsset);
      expect(file.existsSync(), isTrue, reason: kGlobeSpaceFieldAsset);
      final List<int> head = file.readAsBytesSync().take(24).toList();
      expect(head.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
      int readU32(int offset) =>
          (head[offset] << 24) |
          (head[offset + 1] << 16) |
          (head[offset + 2] << 8) |
          head[offset + 3];
      expect(readU32(16), 1024);
      expect(readU32(20), 512);
    });

    test('hook/build.dart 以 TextureContent.color 打包深空贴图', () {
      final String hook = File('hook/build.dart').readAsStringSync();
      expect(hook.contains('assets/globe/space_field_1k.png'), isTrue);
      expect(
        hook.contains(
          "'assets/globe/space_field_1k.png': TextureContent.color",
        ),
        isTrue,
      );
    });
  });

  group('2.1 深空材质契约与回退', () {
    test('默认开烘焙深空，清单不变', () {
      expect(kExploreGlobeSpaceMap, isTrue);
      expect(
        globeCoreMaterialAssets(cloudMap: true, spaceMap: true),
        kGlobeCoreMaterialAssets,
      );
    });

    test('回退时只把 space 换回程序化 fmat，其余不动', () {
      final List<String> fallback = globeCoreMaterialAssets(
        cloudMap: true,
        spaceMap: false,
      );
      expect(fallback, <String>[
        'assets/globe/materials/earth.fmat',
        'assets/globe/materials/cloud.fmat',
        'assets/globe/materials/atmosphere.fmat',
        'assets/globe/materials/atmosphere_inner.fmat',
        'assets/globe/materials/space_procedural.fmat',
      ]);
      for (final String path in fallback) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    });

    test('云图与深空两个开关独立回退', () {
      final List<String> both = globeCoreMaterialAssets(
        cloudMap: false,
        spaceMap: false,
      );
      expect(both[0], 'assets/globe/materials/earth_procedural.fmat');
      expect(both[1], 'assets/globe/materials/cloud_procedural.fmat');
      expect(both[4], 'assets/globe/materials/space_procedural.fmat');
    });

    test('space.fmat 读烘焙图：声明 space_map，不再含程序化噪声', () {
      final String space = readMaterial('space');
      final String code = stripComments(space);
      expect(parseFmatMaterialName(space), 'SpaceCinematic');
      expect(parseFmatParameters(space), contains('space_map'));
      expect(code.contains('texture(space_map'), isTrue);
      expect(code.contains('hash31'), isFalse);
      expect(code.contains('fbm3'), isFalse);
      expect(code.contains('vnoise3'), isFalse);
      // 太阳日冕/圆盘仍按 sun_dir 动态叠加。
      expect(code.contains('sun_dir'), isTrue);
      expect(code.contains('night_weight'), isTrue);
    });

    test('程序化回退材质保留原 fbm 实现，且材质名不冲突', () {
      final String space = readMaterial('space_procedural');
      expect(parseFmatMaterialName(space), 'SpaceCinematicProcedural');
      expect(space.contains('float fbm3('), isTrue);
      expect(space.contains('hash31'), isTrue);
      expect(space.contains('space_map'), isFalse);
      expect(
        parseFmatMaterialName(readMaterial('space')),
        isNot(parseFmatMaterialName(space)),
      );
    });

    test('引擎按开关加载并绑定 space_map，太阳参数两条路径都设置', () {
      final String engine = File(
        'lib/features/explore/globe/globe_scene_engine.dart',
      ).readAsStringSync();
      expect(
        engine.contains('if (useSpaceMap) loadTexture(kGlobeSpaceFieldAsset)'),
        isTrue,
      );
      expect(engine.contains("setTextureSource('space_map'"), isTrue);
      expect(engine.contains('spaceMap: useSpaceMap'), isTrue);
    });

    test('视图与 POC 默认走烘焙深空，POC 可用 ?spacemap=0 对照', () {
      final GlobeSceneEngineView view = GlobeSceneEngineView(
        controller: GlobeController(),
      );
      expect(view.useSpaceMap, isTrue);
      final String poc = File(
        'lib/dev/globe_scene_poc_main.dart',
      ).readAsStringSync();
      expect(poc.contains("flagArg('spacemap', true)"), isTrue);
      expect(poc.contains('useSpaceMap: _useSpaceMap'), isTrue);
    });
  });

  group('2.3 过绘与早深度', () {
    test('深空显式排在 opaque 的 render_order 1，地球保持默认 0（先画）', () {
      expect(parseFmatRenderOrder(readMaterial('earth')), isNull);
      expect(parseFmatRenderOrder(readMaterial('space')), 1);
      expect(parseFmatRenderOrder(readMaterial('space_procedural')), 1);
    });

    test('两者都留在 opaque 队列（先于所有透明层），深空无 discard', () {
      for (final String name in <String>[
        'earth',
        'space',
        'space_procedural',
      ]) {
        final String source = readMaterial(name);
        expect(source.contains('blending: opaque'), isTrue, reason: name);
        expect(source.contains('discard'), isFalse, reason: name);
      }
      final String space = readMaterial('space');
      expect(space.contains('depth_test: less_equal'), isTrue);
    });

    test('P05 同构建对照入口：POC ?spacefirst=1 把深空 renderOrder 覆写为 -1', () {
      final String engine = File(
        'lib/features/explore/globe/globe_scene_engine.dart',
      ).readAsStringSync();
      expect(engine.contains('void setSpaceRenderOrder(double order)'), isTrue);
      expect(engine.contains('spaceMat.renderOrder = order'), isTrue);
      final GlobeSceneEngineView view = GlobeSceneEngineView(
        controller: GlobeController(),
        debugSpaceFirst: true,
      );
      expect(view.debugSpaceFirst, isTrue);
      final String poc = File(
        'lib/dev/globe_scene_poc_main.dart',
      ).readAsStringSync();
      expect(poc.contains("flagArg('spacefirst', false)"), isTrue);
      expect(poc.contains('debugSpaceFirst: _spaceFirst'), isTrue);
      final String viewSource = File(
        'lib/features/explore/globe/globe_scene_engine_view.dart',
      ).readAsStringSync();
      expect(viewSource.contains('_engine.setSpaceRenderOrder(-1)'), isTrue);
    });
  });

  group('2.6 骨架态进度与阶段', () {
    testWidgets('默认 GlobeSkeleton 仍只有单个 CustomPaint（无进度/文案）', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(color: Color(0xFF040811), child: GlobeSkeleton()),
        ),
      );
      final CustomPaint paint = tester.widget<CustomPaint>(
        find.byType(CustomPaint),
      );
      expect(paint.painter, isA<GlobeSkeletonPainter>());
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('带阶段文案与进度时画出文案与填充条', (WidgetTester tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: Color(0xFF040811),
            child: GlobeSkeleton(progress: 0.4, label: '正在编译场景…'),
          ),
        ),
      );
      expect(find.text('正在编译场景…'), findsOneWidget);
      final CustomPaint paint = tester.widget<CustomPaint>(
        find.byType(CustomPaint),
      );
      expect(paint.painter, isA<GlobeSkeletonPainter>());
      // 进度条填充宽度 = 132 * 0.4。
      final Iterable<Container> bars = tester
          .widgetList<Container>(find.byType(Container))
          .where((Container c) => c.constraints?.maxWidth == 132 * 0.4);
      expect(bars, isNotEmpty);
    });

    test('视图暴露 loadingLabelBuilder 并接 SceneView.onWarmUpProgress', () {
      final GlobeSceneEngineView view = GlobeSceneEngineView(
        controller: GlobeController(),
        loadingLabelBuilder: (GlobeLoadingPhase phase) => phase.name,
      );
      expect(view.loadingLabelBuilder, isNotNull);
      final String source = File(
        'lib/features/explore/globe/globe_scene_engine_view.dart',
      ).readAsStringSync();
      expect(source.contains('onWarmUpProgress:'), isTrue);
      expect(source.contains('_handleWarmUpProgress('), isTrue);
      expect(source.contains('GlobeLoadingPhase.preparing'), isTrue);
      expect(source.contains('GlobeLoadingPhase.compilingPipelines'), isTrue);
    });

    test('产品壳层按 l10n 传入阶段文案（中/英/繁/日 键均存在）', () {
      final String shell = File(
        'lib/features/explore/globe/explore_map_shell.dart',
      ).readAsStringSync();
      expect(shell.contains('loadingLabelBuilder:'), isTrue);
      expect(shell.contains('l10n.exploreGlobeLoadingPreparing'), isTrue);
      expect(shell.contains('l10n.exploreGlobeLoadingCompiling'), isTrue);
      for (final String name in <String>[
        'app_zh.arb',
        'app_en.arb',
        'app_zh_Hant.arb',
        'app_ja.arb',
      ]) {
        final String arb = File('lib/l10n/arb/$name').readAsStringSync();
        expect(
          arb.contains('"exploreGlobeLoadingPreparing"'),
          isTrue,
          reason: name,
        );
        expect(
          arb.contains('"exploreGlobeLoadingCompiling"'),
          isTrue,
          reason: name,
        );
      }
      final String gen = File(
        'lib/l10n/generated/app_localizations.dart',
      ).readAsStringSync();
      expect(gen.contains('exploreGlobeLoadingPreparing'), isTrue);
      expect(gen.contains('exploreGlobeLoadingCompiling'), isTrue);
    });
  });
}
