import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_material_contract.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine_view.dart';

/// 第一性原理性能计划 2.2（云层着色器简化）的 L0 契约：
/// cloud.fmat / earth.fmat 改读离线烘焙云图（R=cumulus、G=cirrus）；
/// 保留程序化 fmat 作为回退（`EXPLORE_GLOBE_CLOUD_MAP=false` / POC `?cloudmap=0`）。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String readMaterial(String name) =>
      File('assets/globe/materials/$name.fmat').readAsStringSync();

  group('2.2 烘焙云图资产', () {
    test('cloud_field_2k.png 存在且为 2048x1024 PNG', () {
      final File file = File(kGlobeCloudFieldAsset);
      expect(file.existsSync(), isTrue, reason: kGlobeCloudFieldAsset);
      final List<int> head = file.readAsBytesSync().take(24).toList();
      expect(head.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
      int readU32(int offset) =>
          (head[offset] << 24) |
          (head[offset + 1] << 16) |
          (head[offset + 2] << 8) |
          head[offset + 3];
      expect(readU32(16), 2048);
      expect(readU32(20), 1024);
    });

    test('hook/build.dart 以线性数据（TextureContent.data）打包云图', () {
      final String hook = File('hook/build.dart').readAsStringSync();
      expect(hook.contains('assets/globe/cloud_field_2k.png'), isTrue);
      expect(
        hook.contains("'assets/globe/cloud_field_2k.png': TextureContent.data"),
        isTrue,
      );
    });
  });

  group('2.2 材质切换清单', () {
    test('默认（云图）核心层清单不变', () {
      expect(kExploreGlobeCloudMap, isTrue);
      expect(globeCoreMaterialAssets(cloudMap: true), kGlobeCoreMaterialAssets);
    });

    test('回退时只把 earth/cloud 换回程序化 fmat，其余不动', () {
      final List<String> fallback = globeCoreMaterialAssets(cloudMap: false);
      expect(fallback, <String>[
        'assets/globe/materials/earth_procedural.fmat',
        'assets/globe/materials/cloud_procedural.fmat',
        'assets/globe/materials/atmosphere.fmat',
        'assets/globe/materials/atmosphere_inner.fmat',
        'assets/globe/materials/space.fmat',
      ]);
      for (final String path in fallback) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    });
  });

  group('2.2 云层材质契约', () {
    test('cloud.fmat 读云图：声明 cloud_map 采样器，不再含程序化噪声', () {
      final String cloud = readMaterial('cloud');
      final String code = cloud
          .split('\n')
          .where((String line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      expect(parseFmatParameters(cloud), contains('cloud_map'));
      expect(code.contains('texture(cloud_map'), isTrue);
      expect(code.contains('hash31'), isFalse);
      expect(code.contains('fbm3'), isFalse);
      expect(code.contains('vnoise3'), isFalse);
    });

    test('earth.fmat 读云图，且关云时整段跳过采样', () {
      final String earth = readMaterial('earth');
      expect(parseFmatParameters(earth), contains('cloud_map'));
      expect(earth.contains('texture(cloud_map'), isTrue);
      expect(earth.contains('if (uCloudsEnabled > 0.5)'), isTrue);
      // 极冠/海面/城市微闪仍用程序化噪声：hash31 仍在，但云函数不再调用 fbm3。
      final int start = earth.indexOf('float sampleClouds(');
      expect(start, greaterThan(0));
      final int end = earth.indexOf('void Surface(', start);
      final String cloudFn = earth.substring(start, end);
      expect(cloudFn.contains('texture(cloud_map'), isTrue);
      expect(cloudFn.contains('fbm3'), isFalse);
    });

    test('程序化回退材质保留原 fbm 实现，且材质名不冲突', () {
      final String cloud = readMaterial('cloud_procedural');
      final String earth = readMaterial('earth_procedural');
      expect(parseFmatMaterialName(cloud), 'CloudCinematicProcedural');
      expect(parseFmatMaterialName(earth), 'EarthCinematicProcedural');
      expect(cloud.contains('float sampleClouds('), isTrue);
      expect(cloud.contains('fbm3'), isTrue);
      expect(cloud.contains('hash31'), isTrue);
      expect(cloud.contains('cloud_map'), isFalse);
      expect(earth.contains('float sampleClouds('), isTrue);
      expect(earth.contains('fbm3'), isTrue);
      expect(earth.contains('cloud_map'), isFalse);
      expect(parseFmatParameters(readMaterial('cloud')), contains('night_map'));
      expect(parseFmatParameters(readMaterial('cloud')), contains('cloud_map'));
    });

    test('地球与云层采样同一漂移常数（云影与云层不撕裂）', () {
      final String earth = readMaterial('earth');
      final String cloud = readMaterial('cloud');
      const String drift = 'const float CUMULUS_UV_DRIFT = 0.00070;';
      expect(earth.contains(drift), isTrue);
      expect(cloud.contains(drift), isTrue);
    });
  });

  group('2.2 引擎接线契约', () {
    final String engine = File(
      'lib/features/explore/globe/globe_scene_engine.dart',
    ).readAsStringSync();

    test('loadCore 按开关加载云图并绑到 earth/cloud 的 cloud_map', () {
      expect(
        engine.contains('if (useCloudMap) loadTexture(kGlobeCloudFieldAsset)'),
        isTrue,
      );
      expect(engine.contains("setTextureSource('cloud_map'"), isTrue);
      expect(engine.contains('cloudMap: useCloudMap'), isTrue);
    });

    test('视图与 POC 默认走云图，POC 可用 ?cloudmap=0 对照', () {
      final GlobeSceneEngineView view = GlobeSceneEngineView(
        controller: GlobeController(),
      );
      expect(view.useCloudMap, isTrue);
      expect(kExploreGlobeCloudMap, isTrue);
      final String poc = File(
        'lib/dev/globe_scene_poc_main.dart',
      ).readAsStringSync();
      expect(poc.contains("flagArg('cloudmap', true)"), isTrue);
      expect(poc.contains('useCloudMap: _useCloudMap'), isTrue);
    });
  });
}
