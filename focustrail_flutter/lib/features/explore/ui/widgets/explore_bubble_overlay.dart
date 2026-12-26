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
ExploreBubbleLayout resolveExploreBubbleLayout({
  required Offset anchor,
  required Size size,
}) {
  const double width = 236;
  const double bubbleHeight = 58;
  const double gap = 16;
  if (anchor.dx < -24 ||
      anchor.dy < -24 ||
      anchor.dx > size.width + 24 ||
      anchor.dy > size.height + 24) {
    return const ExploreBubbleLayout(
      visible: false,
      left: 0,
      top: 0,
      width: width,
      tailAbove: false,
    );
  }
  final double maxLeft = (size.width - width - 16)
      .clamp(16.0, double.infinity)
      .toDouble();
  final double left = (anchor.dx - width / 2).clamp(16.0, maxLeft).toDouble();
  final bool below = anchor.dy - bubbleHeight - gap < 64;
  final double rawTop = below ? anchor.dy + 18 : anchor.dy - bubbleHeight - gap;
  final double maxTop = (size.height - bubbleHeight - 96)
      .clamp(64.0, double.infinity)
      .toDouble();
  final double top = rawTop.clamp(64.0, maxTop).toDouble();
  return ExploreBubbleLayout(
    visible: true,
    left: left,
    top: top,
    width: width,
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
    final ExploreBubbleLayout layout = resolveExploreBubbleLayout(
      anchor: anchor,
      size: size,
    );
    if (!layout.visible) return const SizedBox.shrink();
    return Positioned(
      left: layout.left,
      top: layout.top,
      width: layout.width,
      child: RouteBubble(
        route: route,
        tailAbove: layout.tailAbove,
        onTap: onOpenDetail,
      ),
    );
  }
}
