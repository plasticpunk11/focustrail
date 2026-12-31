import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine_view.dart';

/// 第一性原理性能计划 2.4（core-first 渐进揭幕）的 L0/L1 契约：
/// 核心层（地球/云/双层大气/深空）先揭幕；极光/行星带/尘粒/星场/流星/国界
/// 在首帧之后分片预编译并挂进场景。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const List<String> coreMaterials = <String>[
    'assets/globe/materials/earth.fmat',
    'assets/globe/materials/cloud.fmat',
    'assets/globe/materials/atmosphere.fmat',
    'assets/globe/materials/atmosphere_inner.fmat',
    'assets/globe/materials/space.fmat',
  ];

  group('2.4 加载分段清单', () {
    test('核心层只含 地球/云/双层大气/深空，顺序与结果下标一致', () {
      expect(kGlobeCoreMaterialAssets, coreMaterials);
    });

    test('延后层含极光×6、行星带、星场、尘粒、引导线×3、流星×4、国界×2', () {
      expect(kGlobeDeferredMaterialAssets, <String>[
        ...List<String>.filled(6, 'assets/globe/materials/aurora.fmat'),
        'assets/globe/materials/ring.fmat',
        'assets/globe/materials/stars.fmat',
        'assets/globe/materials/dust.fmat',
        ...List<String>.filled(3, 'assets/globe/materials/guide.fmat'),
        ...List<String>.filled(4, 'assets/globe/materials/meteor.fmat'),
        ...List<String>.filled(2, 'assets/globe/materials/border.fmat'),
      ]);
    });

    test('两段清单不重叠，且核心层不含任何一个延后层材质', () {
      final Set<String> core = kGlobeCoreMaterialAssets.toSet();
      final Set<String> deferred = kGlobeDeferredMaterialAssets.toSet();
      expect(core.intersection(deferred), isEmpty);
      expect(core, isNot(contains('assets/globe/materials/aurora.fmat')));
      expect(core, isNot(contains('assets/globe/materials/ring.fmat')));
    });

    test('清单里的材质资产都存在', () {
      for (final String path in <String>{
        ...kGlobeCoreMaterialAssets,
        ...kGlobeDeferredMaterialAssets,
      }) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    });
  });

  group('2.4 引擎分段契约', () {
    final String source = File(
      'lib/features/explore/globe/globe_scene_engine.dart',
    ).readAsStringSync();
    final int coreStart = source.indexOf('Future<void> loadCore(');
    final int deferredStart = source.indexOf('Future<void> loadDeferred(');

    test('loadCore 只加载核心层，不引用延后层清单', () {
      expect(coreStart, greaterThan(0));
      expect(deferredStart, greaterThan(coreStart));
      final String coreBody = source.substring(coreStart, deferredStart);
      expect(coreBody.contains('globeCoreMaterialAssets('), isTrue);
      expect(coreBody.contains('cloudMap: useCloudMap'), isTrue);
      expect(coreBody.contains('spaceMap: useSpaceMap'), isTrue);
      expect(coreBody.contains('kGlobeDeferredMaterialAssets'), isFalse);
      expect(coreBody.contains('aurora.fmat'), isFalse);
      expect(coreBody.contains('starfield.json'), isFalse);
    });

    test('loadDeferred 用屏幕外预热帧分片预编译后再挂进场景', () {
      final String deferredBody = source.substring(deferredStart);
      expect(deferredBody.contains('kGlobeDeferredMaterialAssets'), isTrue);
      expect(deferredBody.contains('rootBundle.loadString('), isTrue);
      expect(deferredBody.contains('scene.warmUp('), isTrue);
      expect(deferredBody.contains('includeOffscreen: true'), isTrue);
      expect(deferredBody.contains('extraNodes: <Node>[deferredRoot]'), isTrue);
      expect(deferredBody.contains('sliceBudget'), isTrue);
      final int prepareAt = deferredBody.indexOf('scene.warmUp(');
      final int addAt = deferredBody.indexOf('scene.add(deferredRoot)');
      expect(addAt, greaterThan(prepareAt), reason: '先预编译，再进可见场景');
    });

    test('dispose 后延后加载不会继续改场景', () {
      expect(source.contains('_disposed'), isTrue);
      expect(
        source.contains('identical(_scene, scene)'),
        isTrue,
        reason: 'await 之后要确认场景仍是同一个且未被释放',
      );
    });

    test('一次性 load 仍可用（回退路径：核心 + 延后全量）', () {
      final int loadStart = source.indexOf('Future<void> load(');
      expect(loadStart, greaterThan(0));
      final String loadBody = source.substring(loadStart, coreStart);
      expect(loadBody.contains('loadCore('), isTrue);
      expect(loadBody.contains('preparePipelines: false'), isTrue);
    });
  });

  group('2.4 视图开关与调用时序', () {
    test('core-first 开关默认开，分片预算 8ms', () {
      expect(kExploreGlobeProgressiveReveal, isTrue);
      expect(kExploreGlobeDeferredSlice, const Duration(milliseconds: 8));
    });

    test('视图默认开启渐进揭幕，可注入 onLayersReady', () {
      final GlobeSceneEngineView view = GlobeSceneEngineView(
        controller: GlobeController(),
        onLayersReady: () {},
      );
      expect(view.progressiveReveal, isTrue);
      expect(view.onLayersReady, isNotNull);
      expect(
        GlobeSceneEngineView(controller: GlobeController()).progressiveReveal,
        kExploreGlobeProgressiveReveal,
      );
    });

    test('先 loadCore 揭幕，首帧后从 post-frame 启动延后层', () {
      final String source = File(
        'lib/features/explore/globe/globe_scene_engine_view.dart',
      ).readAsStringSync();
      final int coreAt = source.indexOf('_engine.loadCore(');
      final int firstFrameAt = source.indexOf('_scheduleDeferredLoad();');
      final int deferredAt = source.indexOf('_engine.loadDeferred(');
      expect(coreAt, greaterThan(0));
      expect(firstFrameAt, greaterThan(coreAt));
      final String scheduleBody = source.substring(
        source.indexOf('void _scheduleDeferredLoad()'),
        source.indexOf('Future<void> _startDeferredLoad()'),
      );
      expect(
        deferredAt,
        greaterThan(source.indexOf('void _scheduleDeferredLoad()')),
      );
      expect(
        scheduleBody.contains('widget.progressiveReveal'),
        isTrue,
        reason: '回退开关关闭时不走延后段',
      );
      expect(scheduleBody.contains('addPostFrameCallback'), isTrue);
    });

    test('延后层阶段结束（含失败）都会触发 onLayersReady', () {
      final String source = File(
        'lib/features/explore/globe/globe_scene_engine_view.dart',
      ).readAsStringSync();
      final int start = source.indexOf('Future<void> _startDeferredLoad()');
      final int end = source.indexOf('void _applyWidgetState()');
      expect(start, greaterThan(0));
      expect(end, greaterThan(start));
      final String body = source.substring(start, end);
      expect(body.contains('catch'), isTrue);
      expect(body.contains('widget.onLayersReady?.call();'), isTrue);
    });

    test('POC 等全层就绪才置 ready（避免截图/基准抓半成品）', () {
      final String source = File(
        'lib/dev/globe_scene_poc_main.dart',
      ).readAsStringSync();
      expect(source.contains('onLayersReady: _onLayersReady'), isTrue);
      expect(source.contains('progressiveReveal: _progressive'), isTrue);
      expect(source.contains("flagArg('progressive', true)"), isTrue);
      final int firstFrameStart = source.indexOf('void _onFirstFrame()');
      final int layersReadyStart = source.indexOf('void _onLayersReady()');
      expect(firstFrameStart, greaterThan(0));
      expect(layersReadyStart, greaterThan(firstFrameStart));
      final String firstFrameBody = source.substring(
        firstFrameStart,
        layersReadyStart,
      );
      expect(
        firstFrameBody.contains('if (!_progressive) globePocSetReady(true)'),
        isTrue,
      );
      expect(
        source.substring(layersReadyStart).contains('globePocSetReady(true)'),
        isTrue,
      );
    });
  });
}
