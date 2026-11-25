import 'dart:ui';

import '../painters/cabin_scene_painter.dart';
import '../scene/cabin_layout.dart';

/// 屏幕坐标 → 逻辑画布 → 命中对象。
///
/// 几何来源与绘制共用 [CabinLayout]，保证「看到的位置」与「点的位置」一致。
CabinObjectId? hitTestCabinObject(Offset localPosition, Size viewportSize) {
  final Offset canvasPoint = CabinScenePainter.toCanvas(
    localPosition,
    viewportSize,
  );
  return CabinLayout.hitTest(canvasPoint);
}
