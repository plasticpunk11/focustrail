import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart' show ScenePresentation;
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/globe/cinematic_tokens.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_controller.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_gesture.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_labels.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_scene_engine_view.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_skeleton.dart';
import 'package:focustrail_flutter/features/explore/globe/globe_transition.dart';

/// B5 集成：手势换算、生命周期 ticker 门控、标签覆盖层、Web 呈现方式。
///
/// 全部是不需要 GPU 的 L0/L1 检查：手势只改 [GlobeController] 位姿，
/// 标签层只是 painter 组合，门控是纯函数。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('B5 手势：拖动/双指/惯性', () {
    test('单指拖动按屏幕半径换算经纬度增量', () {
      final GlobeController controller = GlobeController();
      final GlobeGestureTracker gesture = GlobeGestureTracker();
      gesture.start(controller, const Offset(200, 300));
      // 半径 100px → 0.9°/px；右移 10px 经度 -9°，下移 5px 纬度 +4.5°。
      gesture.update(
        controller,
        focalPoint: const Offset(210, 305),
        pointerCount: 1,
        scale: 1,
        radiusPx: 100,
      );
      expect(controller.camera.lon, closeTo(74 - 9, 1e-9));
      expect(controller.camera.lat, closeTo(26 + 4.5, 1e-9));
      expect(controller.isDragging, isTrue);
    });

    test('双指按累计比例做增量缩放，重复同一比例不再放大', () {
      final GlobeController controller = GlobeController();
      final GlobeGestureTracker gesture = GlobeGestureTracker();
      gesture.start(controller, const Offset(200, 300), pointerCount: 2);
      final double d0 = controller.camera.distance;
      // 第一帧建立基准（lastScale=1 → scale=1.25 时才是真正缩放）。
      gesture.update(
        controller,
        focalPoint: const Offset(200, 300),
        pointerCount: 2,
        scale: 1.25,
      );
      expect(controller.camera.distance, closeTo(d0 / 1.25, 1e-9));
      gesture.update(
        controller,
        focalPoint: const Offset(200, 300),
        pointerCount: 2,
        scale: 1.5625,
      );
      expect(controller.camera.distance, closeTo(d0 / 1.5625, 1e-9));
      // 同一累计比重复上报不产生额外缩放。
      gesture.update(
        controller,
        focalPoint: const Offset(200, 300),
        pointerCount: 2,
        scale: 1.5625,
      );
      expect(controller.camera.distance, closeTo(d0 / 1.5625, 1e-9));
    });

    test('双指距离夹在相机距离上下限', () {
      final GlobeController controller = GlobeController();
      final GlobeGestureTracker gesture = GlobeGestureTracker();
      gesture.start(controller, Offset.zero, pointerCount: 2);
      gesture.update(
        controller,
        focalPoint: Offset.zero,
        pointerCount: 2,
        scale: 2,
      );
      gesture.update(
        controller,
        focalPoint: Offset.zero,
        pointerCount: 2,
        scale: 2,
      );
      expect(
        controller.camera.distance,
        greaterThanOrEqualTo(CinematicGlobeTokens.minCameraDistance),
      );
    });

    test('双指抬起后单指拖动不跳变', () {
      final GlobeController controller = GlobeController();
      final GlobeGestureTracker gesture = GlobeGestureTracker();
      gesture.start(controller, const Offset(100, 100), pointerCount: 2);
      gesture.update(
        controller,
        focalPoint: const Offset(100, 100),
        pointerCount: 2,
        scale: 1.5,
      );
      final double lonAfterPinch = controller.camera.lon;
      final double latAfterPinch = controller.camera.lat;
      // 抬起一指：焦点已重锚，10px 位移只产生一次拖动。
      gesture.update(
        controller,
        focalPoint: const Offset(110, 100),
        pointerCount: 1,
        scale: 1.5,
        radiusPx: 200,
      );
      expect(controller.camera.lon, closeTo(lonAfterPinch - 4.5, 1e-9));
      expect(controller.camera.lat, closeTo(latAfterPinch, 1e-9));
    });

    test('抬手结束拖动后惯性推进，静止后不再改位姿', () {
      final GlobeController controller = GlobeController();
      final GlobeGestureTracker gesture = GlobeGestureTracker();
      gesture.start(controller, const Offset(0, 0));
      gesture.update(
        controller,
        focalPoint: const Offset(20, 0),
        pointerCount: 1,
        scale: 1,
        radiusPx: 400,
      );
      gesture.end(controller);
      expect(controller.isDragging, isFalse);
      final double lon = controller.camera.lon;
      controller.tick(0.016);
      expect(controller.camera.lon, isNot(closeTo(lon, 1e-9)));
      for (int i = 0; i < 240; i += 1) {
        controller.tick(0.016);
      }
      final double settled = controller.camera.lon;
      controller.tick(0.016);
      expect(controller.camera.lon, closeTo(settled, 1e-9));
    });

    test('reset 后未 start 的 update 不改位姿', () {
      final GlobeController controller = GlobeController();
      final GlobeGestureTracker gesture = GlobeGestureTracker();
      gesture.start(controller, const Offset(10, 10));
      gesture.reset();
      final double lon = controller.camera.lon;
      gesture.update(
        controller,
        focalPoint: const Offset(60, 10),
        pointerCount: 1,
        scale: 1,
        radiusPx: 100,
      );
      expect(controller.camera.lon, lon);
      expect(gesture.isActive, isFalse);
    });

    test('拖动换算与控制器同口径（右移西、下移南）', () {
      final ({double lat, double lon}) d = globeDragDelta(
        deltaPx: const Offset(12, -8),
        radiusPx: 90,
      );
      expect(d.lon, closeTo(-12, 1e-9));
      expect(d.lat, closeTo(-8, 1e-9));
      expect(globeDragDelta(deltaPx: const Offset(10, 10), radiusPx: 0), (
        lat: 0.0,
        lon: 0.0,
      ));
    });
  });

  group('B5 生命周期：ticker 门控', () {
    test('应用在后台/不可见即停帧', () {
      expect(
        globeShouldTick(active: false, paused: false, ready: true, opacity: 1),
        isFalse,
      );
      expect(
        globeShouldTick(active: true, paused: true, ready: true, opacity: 1),
        isFalse,
      );
    });

    test('资源未就绪或整层已淡出即停帧', () {
      expect(
        globeShouldTick(active: true, paused: false, ready: false, opacity: 1),
        isFalse,
      );
      expect(
        globeShouldTick(active: true, paused: false, ready: true, opacity: 0),
        isFalse,
      );
    });

    test('交接淡出期间仍渲染（避免冻结帧），完全淡出后停帧', () {
      expect(
        globeShouldTick(active: true, paused: false, ready: true, opacity: 0.5),
        isTrue,
      );
      expect(
        globeShouldTick(active: true, paused: false, ready: true, opacity: 1),
        isTrue,
      );
    });
  });

  group('B5 Web 呈现方式', () {
    test('默认 domCanvas，显式 flutter 才走 flutterCanvas', () {
      expect(
        globeScenePresentation('flutter'),
        ScenePresentation.flutterCanvas,
      );
      expect(globeScenePresentation('dom'), ScenePresentation.domCanvas);
      expect(globeScenePresentation(' DOM '), ScenePresentation.domCanvas);
      expect(globeScenePresentation('canvas'), ScenePresentation.flutterCanvas);
    });

    test('2.5：默认开关值为 dom，可用 dart-define 回退', () {
      expect(kExploreGlobePresentation, 'dom');
      expect(globeScenePresentation(), ScenePresentation.domCanvas);
    });
  });

  group('B5 标签覆盖层', () {
    testWidgets('有文案时画出 GlobeLabelsPainter，空文案不占位', (
      WidgetTester tester,
    ) async {
      final GlobeController controller = GlobeController();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 200,
            height: 200,
            child: GlobeLabelLayer(
              controller: controller,
              labels: const <String, String>{'asia': '亚洲'},
            ),
          ),
        ),
      );
      final CustomPaint paint = tester.widget<CustomPaint>(
        find.byType(CustomPaint),
      );
      expect(paint.painter, isA<GlobeLabelsPainter>());
      expect(paint.size, Size.infinite);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 200,
            height: 200,
            child: GlobeLabelLayer(
              controller: controller,
              labels: const <String, String>{},
            ),
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsNothing);
    });

    testWidgets('相机变化触发重绘（跟随地球自转）', (WidgetTester tester) async {
      final GlobeController controller = GlobeController();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 200,
            height: 200,
            child: GlobeLabelLayer(
              controller: controller,
              labels: const <String, String>{'asia': '亚洲'},
            ),
          ),
        ),
      );
      final CustomPaint before = tester.widget<CustomPaint>(
        find.byType(CustomPaint),
      );
      controller.setPose(lon: 20);
      await tester.pump();
      final CustomPaint after = tester.widget<CustomPaint>(
        find.byType(CustomPaint),
      );
      expect(
        (before.painter! as GlobeLabelsPainter).camera.lon,
        isNot((after.painter! as GlobeLabelsPainter).camera.lon),
      );
    });
  });

  group('B5 首帧呈现前不挂浮空覆盖层', () {
    testWidgets('骨架态画径向微光而不是纯黑', (WidgetTester tester) async {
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
    });

    testWidgets('标签层透明度为 0 时不绘制（首帧前由外层控制）', (WidgetTester tester) async {
      final GlobeController controller = GlobeController();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 200,
            height: 200,
            child: GlobeLabelLayer(
              controller: controller,
              labels: const <String, String>{'asia': '亚洲'},
              opacity: 0,
            ),
          ),
        ),
      );
      expect(find.byType(CustomPaint), findsNothing);
    });
  });
}
