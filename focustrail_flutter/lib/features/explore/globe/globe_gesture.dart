import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'globe_controller.dart';

/// 3D 地球手势 → 相机位姿的换算。
///
/// 只处理“手势如何改相机”的纯逻辑：单指拖动换算经纬度增量、双指按累计
/// 比例做增量缩放、抬手结束惯性起点。`flutter_scene` 路径
/// （[GlobeSceneEngineView]）调这里。
///
/// 交接判定仍由 `ExploreMapShell` 的 `Listener`（pointer down/up + 滚轮）
/// 负责；本类只管拖动/缩放手势本身的位姿换算。
class GlobeGestureTracker {
  double _lastScale = 1.0;
  int _pointers = 0;
  bool _active = false;

  bool get isActive => _active;
  int get pointerCount => _pointers;

  /// 手势开始：清掉上一次的残留累计比，锚定起始焦点。
  void start(
    GlobeController controller,
    Offset focalPoint, {
    int pointerCount = 1,
  }) {
    _active = true;
    _lastScale = 1.0;
    _pointers = pointerCount;
    controller.startDrag(focalPoint);
  }

  /// 手势更新：`pointerCount ≥ 2` 走缩放，否则按屏幕半径拖动球体。
  ///
  /// `scale` 是 Flutter 给的**相对手势起点**的累计比，因此每次只应用
  /// `上次累计比 / 本次累计比`（或反之），连续 update 才不会把缩放放大成
  /// 指数过冲。手指数变化时重锚焦点，避免双指抬起后单指位移跳变。
  void update(
    GlobeController controller, {
    required Offset focalPoint,
    required int pointerCount,
    required double scale,
    double radiusPx = 0,
  }) {
    if (!_active) return;
    if (pointerCount >= 2) {
      if (scale.isFinite && scale > 0) {
        if (_pointers < 2) {
          _lastScale = scale;
        } else {
          final double delta = _lastScale / scale;
          if (delta.isFinite && delta > 0 && delta != 1.0) {
            controller.zoom(delta);
          }
          _lastScale = scale;
        }
      }
      _pointers = 2;
      // 缩放不产生经纬度位移；重锚焦点让后续单指拖动从当前位置继续。
      controller.startDrag(focalPoint);
      return;
    }
    _pointers = 1;
    controller.updateDrag(focalPoint, radiusPx);
  }

  /// 手势结束：结束拖动，让 [GlobeController.tick] 接管惯性。
  void end(GlobeController controller) {
    _active = false;
    _pointers = 0;
    _lastScale = 1.0;
    controller.endDrag();
  }

  /// 手势被系统取消/视图被替换时的静默复位（不写相机）。
  void reset() {
    _active = false;
    _pointers = 0;
    _lastScale = 1.0;
  }
}

/// 单指位移换算的经纬度增量（度），导出给测试与投影自检复用。
@visibleForTesting
({double lat, double lon}) globeDragDelta({
  required Offset deltaPx,
  required double radiusPx,
}) {
  if (radiusPx <= 0) return (lat: 0, lon: 0);
  final double degPerPx = 90.0 / radiusPx;
  return (lat: deltaPx.dy * degPerPx, lon: -deltaPx.dx * degPerPx);
}
