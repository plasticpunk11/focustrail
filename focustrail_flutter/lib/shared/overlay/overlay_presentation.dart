import 'package:flutter/widgets.dart';

/// 覆盖层帧的**呈现态**：该帧当前是否是舞台上最后一个活帧。
///
/// 业务状态（`OverlayController` 的栈）在点击时就切换；退场第一帧起
/// 业务栈顶已经变了，但视觉上还在退场。依赖「是否在顶层」做资源门禁
/// 的页面（如 `RouteDetail` 的地图卡）必须读这里，不能读业务栈。
class OverlayFrameScope extends InheritedWidget {
  const OverlayFrameScope({
    super.key,
    required this.isTop,
    required super.child,
  });

  final bool isTop;

  static bool? maybeIsTopOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OverlayFrameScope>()?.isTop;

  static bool isTopOf(BuildContext context) => maybeIsTopOf(context) ?? false;

  @override
  bool updateShouldNotify(OverlayFrameScope oldWidget) =>
      oldWidget.isTop != isTop;
}

/// 舞台级的呈现态：是否没有任何帧（含退场 / 被覆盖帧）。
///
/// 业务栈空不等于舞台上已经没有画面（退场动画仍在播），依赖
/// 「覆盖层是否挡住下层」的逻辑（如探索地图是否可交互）读这个值。
class OverlayPresentationScope extends InheritedWidget {
  const OverlayPresentationScope({
    super.key,
    required this.isEmpty,
    required super.child,
  });

  final bool isEmpty;

  static bool? maybeIsEmptyOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<OverlayPresentationScope>()
      ?.isEmpty;

  static bool isEmptyOf(BuildContext context) =>
      maybeIsEmptyOf(context) ?? true;

  @override
  bool updateShouldNotify(OverlayPresentationScope oldWidget) =>
      oldWidget.isEmpty != isEmpty;
}
