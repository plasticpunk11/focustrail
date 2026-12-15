import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/route.dart';
import 'route_detail_bottom_cta.dart';
import 'route_detail_data.dart';

/// 覆盖在路线详情底部的开始/升级 CTA。
class RouteDetailBottomLayer extends StatelessWidget {
  const RouteDetailBottomLayer({
    super.key,
    required this.tokens,
    required this.route,
    required this.data,
    required this.limitNotice,
    required this.starting,
    required this.onStart,
    required this.onUpgrade,
  });

  final DesignTokens tokens;
  final Route route;
  final RouteDetailData data;
  final String? limitNotice;
  final bool starting;
  final VoidCallback onStart;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: RouteDetailBottomCta(
        tokens: tokens,
        unlocked: data.unlocked,
        isCompleted: data.isCompleted,
        walkedMeters: data.walkedMeters,
        route: route,
        limitNotice: limitNotice,
        starting: starting,
        onStart: onStart,
        onUpgrade: onUpgrade,
      ),
    );
  }
}
