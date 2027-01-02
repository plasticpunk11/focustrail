import 'package:flutter/widgets.dart' hide Route;

import '../../../../domain/models/route.dart';
import 'route_bubble.dart';

/// 内联气泡位置计算结果（纯函数，便于脱离地图引擎测试）。
class ExploreBubbleLayout {
  const ExploreBubbleLayout({
    required this.visible,
    required this.left,
    required this.top,
    required this.width,
    required this.tailAbove,
  });

  final bool visible;
  final double left;
  final double top;
  final double width;
  final bool tailAbove;
}

/// 按地图标记锚点计算内联气泡位置与朝向（与原 `_buildBubble` 口径一致）。
///
/// [bubbleWidth] / [bubbleHeight] 由调用方传入实际排版尺寸，支持 200% 字号下
/// 气泡随内容增高而不越界；默认值保持 236 × 58 的常规版式。
ExploreBubbleLayout resolveExploreBubbleLayout({
  required Offset anchor,
  required Size size,
  double bubbleWidth = 236,
  double bubbleHeight = 58,
  bool? tailAbove,
}) {
  const double gap = 16;
  if (anchor.dx < -24 ||
      anchor.dy < -24 ||
      anchor.dx > size.width + 24 ||
      anchor.dy > size.height + 24) {
    return ExploreBubbleLayout(
      visible: false,
      left: 0,
      top: 0,
      width: bubbleWidth,
      tailAbove: false,
    );
  }
  final double maxLeft = (size.width - bubbleWidth - 16)
      .clamp(16.0, double.infinity)
      .toDouble();
  final double left = (anchor.dx - bubbleWidth / 2)
      .clamp(16.0, maxLeft)
      .toDouble();
  final bool below = tailAbove ?? anchor.dy - bubbleHeight - gap < 64;
  final double rawTop = below ? anchor.dy + 18 : anchor.dy - bubbleHeight - gap;
  final double maxTop = (size.height - bubbleHeight - 96)
      .clamp(64.0, double.infinity)
      .toDouble();
  final double top = rawTop.clamp(64.0, maxTop).toDouble();
  return ExploreBubbleLayout(
    visible: true,
    left: left,
    top: top,
    width: bubbleWidth,
    tailAbove: below,
  );
}

/// 选中路线的地图内联气泡浮层（Stack 直接子节点）。
class ExploreBubbleOverlay extends StatelessWidget {
  const ExploreBubbleOverlay({
    super.key,
    required this.route,
    required this.anchor,
    required this.size,
    required this.onOpenDetail,
  });

  final Route route;
  final Offset anchor;
  final Size size;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final bool visible = resolveExploreBubbleLayout(
      anchor: anchor,
      size: size,
    ).visible;
    if (!visible) return const SizedBox.shrink();
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final bool tailAbove = anchor.dy < 140 * scale;
    return CustomSingleChildLayout(
      delegate: _ExploreBubbleLayoutDelegate(
        anchor: anchor,
        size: size,
        tailAbove: tailAbove,
      ),
      child: RouteBubble(
        route: route,
        onTap: onOpenDetail,
        tailAbove: tailAbove,
      ),
    );
  }
}

class _ExploreBubbleLayoutDelegate extends SingleChildLayoutDelegate {
  const _ExploreBubbleLayoutDelegate({
    required this.anchor,
    required this.size,
    required this.tailAbove,
  });

  final Offset anchor;
  final Size size;
  final bool tailAbove;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final double maxWidth = (size.width - 32).clamp(200.0, 236.0);
    return BoxConstraints(
      minWidth: maxWidth,
      maxWidth: maxWidth,
      maxHeight: size.height,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final ExploreBubbleLayout layout = resolveExploreBubbleLayout(
      anchor: anchor,
      size: size,
      bubbleWidth: childSize.width,
      bubbleHeight: childSize.height,
      tailAbove: tailAbove,
    );
    return Offset(layout.left, layout.top);
  }

  @override
  bool shouldRelayout(_ExploreBubbleLayoutDelegate oldDelegate) =>
      oldDelegate.anchor != anchor ||
      oldDelegate.size != size ||
      oldDelegate.tailAbove != tailAbove;
}
