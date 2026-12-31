import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('B3 星场资产', () {
    test('4200 星 + 65 hero，方向单位化、色温/相位/尺寸有界', () async {
      final String raw = await rootBundle.loadString(
        'assets/globe/starfield.json',
      );
      final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
      final List<dynamic> stars = json['stars'] as List<dynamic>;
      expect(stars.length, 4200);
      int hero = 0;
      for (final dynamic item in stars) {
        final List<dynamic> s = item as List<dynamic>;
        final double x = (s[0] as num).toDouble();
        final double y = (s[1] as num).toDouble();
        final double z = (s[2] as num).toDouble();
        final double len = math.sqrt(x * x + y * y + z * z);
        expect(len, closeTo(1.0, 1e-3));
        final double size = (s[3] as num).toDouble();
        expect(size, greaterThan(0));
        expect((s[4] as num).toInt(), inInclusiveRange(0, 4));
        final double phase = (s[5] as num).toDouble();
        expect(phase, greaterThanOrEqualTo(0));
        expect(phase, lessThanOrEqualTo(math.pi * 2 + 1e-6));
        if ((s[6] as num).toInt() == 1) hero++;
      }
      expect(hero, 65);
    });
  });

  group('B3 材质声明', () {
    Future<String> fmat(String name) =>
        rootBundle.loadString('assets/globe/materials/$name.fmat');

    test('星场实例属性与参考 PSF 参数', () async {
      final String src = await fmat('stars');
      expect(src, contains('blending: additive'));
      expect(src, contains('instance_attributes'));
      for (final String attr in <String>['center', 'size', 'phase', 'spike']) {
        expect(src, contains('name: $attr'));
      }
      expect(src, contains('GetInstancePhase()'));
      expect(src, contains('GetInstanceSpike()'));
      expect(src, contains('exp(-d * d * 95.0)'));
    });

    test('尘粒点精灵材质：软边圆盘 + 顶点色相位闪烁', () async {
      // 参考 createKeplerianDustBelt 的 gl_PointSize 语义由实例化四边形 +
      // 顶点阶段广告牌承载；B6 起开普勒漂移也在顶点阶段按 time 复算。
      final String src = await fmat('dust');
      expect(src, contains('render_order: 4'));
      expect(src, contains('smoothstep(0.5, 0.04, d)'));
      expect(src, contains('GetVertexColor()'));
      expect(src, contains('instance_attributes'));
      expect(src, contains('name: seed'));
      expect(src, contains('0.032 / pow(radius, 1.5)'));
      expect(src, contains('instance_seed.w * 4.6 / depth'));
      expect(src, contains('* 0.26'));
    });

    test('国界/引导线/流星/行星带材质契约', () async {
      final String border = await fmat('border');
      expect(border, contains('render_order: 3'));
      expect(border, contains('GetUV0().y'));
      final String guide = await fmat('guide');
      expect(guide, contains('render_order: 4'));
      expect(guide, contains('dash_count'));
      final String meteor = await fmat('meteor');
      expect(meteor, contains('blending: additive'));
      expect(meteor, contains('pow(max(uv.x, 0.0), 3.4)'));
      final String ring = await fmat('ring');
      expect(ring, contains('layer_fade'));
      expect(ring, contains('discard'));
    });
  });

  group('B3 POC 太阳方向切换', () {
    test('setSun 更新相机太阳并通知监听者', () {
      final GlobeController controller = GlobeController();
      int notified = 0;
      controller.addListener(() => notified++);
      final double oldLat = controller.camera.sunLat;
      controller.setSun(sunAngle: 178, sunLat: -14);
      expect(controller.camera.sunAngle, 178);
      expect(controller.camera.sunLat, -14);
      expect(controller.camera.sunLat, isNot(oldLat));
      expect(notified, 1);
    });
  });
}
