import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/controller/explore_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_labels.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine_view.dart';
import 'package:focustrail_flutter/shared/map/map_pin_layout.dart';

/// 第一性原理性能计划 Phase 1（无视觉风险修复）的 L0/L1 契约：
/// 1.1 搜索胶囊去 BackdropFilter；1.2 通知分级 / 标签预排版缓存；
/// 1.4 chromeHidden 脱离 ExploreState；1.6 按需渲染默认开。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('1.2 GlobeController 通知分级', () {
    test('位姿变化只通知 pose，不触发 ChangeNotifier', () {
      final GlobeController controller = GlobeController(autoRotate: true);
      int notified = 0;
      int posed = 0;
      controller.addListener(() => notified++);
      controller.pose.addListener(() => posed++);

      controller.startDrag(const Offset(100, 100));
      controller.updateDrag(const Offset(140, 100), 320);
      controller.endDrag();
      controller.zoom(0.9);

      expect(posed, 2, reason: '拖动一次 + 缩放一次各通知一次 pose');
      expect(notified, 0, reason: '位姿不进 ChangeNotifier，避免 widget 重建');
    });

    test('tick 推进自转只走 pose 通知', () {
      final GlobeController controller = GlobeController(autoRotate: true);
      int notified = 0;
      int posed = 0;
      controller.addListener(() => notified++);
      controller.pose.addListener(() => posed++);
      final double before = controller.camera.lon;
      controller.tick(1 / 60);
      expect(controller.camera.lon, isNot(closeTo(before, 1e-9)));
      expect(posed, 1);
      expect(notified, 0);
    });

    test('setSun 是低频语义切换：同时通知 ChangeNotifier 与 pose', () {
      final GlobeController controller = GlobeController();
      int notified = 0;
      int posed = 0;
      controller.addListener(() => notified++);
      controller.pose.addListener(() => posed++);
      controller.setSun(sunAngle: 178, sunLat: -14);
      expect(notified, 1);
      expect(posed, 1);
      expect(controller.camera.sunAngle, 178);
    });

    test('inertia 结束后 isAnimating 归位', () {
      final GlobeController controller = GlobeController();
      expect(controller.isAnimating, isFalse);
      controller.startDrag(const Offset(0, 0));
      controller.updateDrag(const Offset(30, 0), 300);
      controller.endDrag();
      expect(controller.isAnimating, isTrue);
      for (int i = 0; i < 400; i++) {
        controller.tick(1 / 60);
      }
      expect(controller.isAnimating, isFalse);
    });
  });

  group('1.2 标签预排版缓存', () {
    setUp(GlobeLabelTextCache.clear);

    test('同文案/字号/字重/透明度档复用同一个 TextPainter', () {
      final TextPainter a = GlobeLabelTextCache.obtain(
        text: '亚洲',
        fontSize: 11,
        major: true,
        alpha: 0.72,
      );
      final TextPainter b = GlobeLabelTextCache.obtain(
        text: '亚洲',
        fontSize: 11,
        major: true,
        alpha: 0.72,
      );
      expect(identical(a, b), isTrue);
    });

    test('文案或字重变化不串用', () {
      final TextPainter a = GlobeLabelTextCache.obtain(
        text: '亚洲',
        fontSize: 11,
        major: true,
        alpha: 0.72,
      );
      final TextPainter b = GlobeLabelTextCache.obtain(
        text: '欧洲',
        fontSize: 11,
        major: true,
        alpha: 0.72,
      );
      final TextPainter c = GlobeLabelTextCache.obtain(
        text: '太平洋',
        fontSize: 11,
        major: false,
        alpha: 0.52,
      );
      expect(identical(a, b), isFalse);
      expect(identical(a, c), isFalse);
    });

    test('透明度按 1/32 量化：同一档复用、跨档新建', () {
      final TextPainter a = GlobeLabelTextCache.obtain(
        text: '亚洲',
        fontSize: 11,
        major: true,
        alpha: 0.400,
      );
      final TextPainter sameBucket = GlobeLabelTextCache.obtain(
        text: '亚洲',
        fontSize: 11,
        major: true,
        alpha: 0.405,
      );
      final TextPainter otherBucket = GlobeLabelTextCache.obtain(
        text: '亚洲',
        fontSize: 11,
        major: true,
        alpha: 0.500,
      );
      expect(identical(a, sameBucket), isTrue);
      expect(identical(a, otherBucket), isFalse);
    });
  });

  group('1.4 chromeHidden 脱离 ExploreState', () {
    test('setChromeHidden 不改变 ExploreState、不触发 provider 通知', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final ExploreController controller = container.read(
        exploreControllerProvider.notifier,
      );
      int stateChanges = 0;
      container.listen<ExploreState>(exploreControllerProvider, (
        ExploreState? previous,
        ExploreState next,
      ) {
        stateChanges++;
      });
      expect(controller.chromeHidden.value, isFalse);
      controller.setChromeHidden(true);
      expect(controller.chromeHidden.value, isTrue);
      expect(stateChanges, 0, reason: '让位/恢复不应驱动 ExploreView 重建');
    });

    test('打开搜索会清掉让位态', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final ExploreController controller = container.read(
        exploreControllerProvider.notifier,
      );
      controller.setChromeHidden(true);
      expect(controller.chromeHidden.value, isTrue);
      controller.openSearch();
      expect(controller.chromeHidden.value, isFalse);
      expect(container.read(exploreControllerProvider).searchOpen, isTrue);
      controller.setChromeHidden(true);
      controller.closeSearch();
      expect(controller.chromeHidden.value, isTrue, reason: '关闭搜索不等于恢复让位状态');
    });
  });

  group('1.1 / 1.6 源码契约', () {
    test('搜索胶囊不再使用 BackdropFilter / ImageFilter', () {
      // 只看代码行（注释里保留了「原来用 BackdropFilter」的说明）。
      final String source =
          File('lib/features/explore/ui/widgets/explore_search_capsule.dart')
              .readAsLinesSync()
              .where((String line) => !line.trimLeft().startsWith('//'))
              .join('\n');
      expect(source.contains('BackdropFilter'), isFalse);
      expect(source.contains('ImageFilter'), isFalse);
    });

    test('按需渲染开关默认开', () {
      expect(kExploreGlobeOnDemand, isTrue);
    });

    test('时间线探针在非 debug 构建短路（常量定义存在）', () {
      final String source = File(
        'lib/features/explore/globe/globe_timeline.dart',
      ).readAsStringSync();
      expect(source.contains('_kGlobeTimelineEnabled'), isTrue);
      expect(source.contains('kDebugMode'), isTrue);
    });
  });

  group('1.2 Pin 版式纯函数未变', () {
    test('3D 聚类上限与地平线淡出保持参考口径', () {
      expect(kMapPin3DMaxVisible, 8);
      expect(mapPinHorizonOpacity(0.16), 0.0);
      expect(mapPinHorizonOpacity(0.36), 1.0);
      expect(
        mapPinDimOpacity(selected: false, hasSelection: true, threeD: true),
        kMapPinDim3D,
      );
    });
  });
}
