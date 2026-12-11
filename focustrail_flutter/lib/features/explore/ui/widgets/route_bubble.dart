import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/route.dart';

/// 地图内联气泡：选中路线的最小信息（名称 / 地区·里程·难度），点击进详情。
///
/// [tailAbove] 为 true 表示气泡位于标记下方、指针朝上（靠近顶部时翻转）。
class RouteBubble extends StatelessWidget {
  const RouteBubble({
    super.key,
    required this.route,
    required this.tokens,
    required this.onTap,
    this.tailAbove = false,
  });

  final Route route;
  final DesignTokens tokens;
  final VoidCallback onTap;
  final bool tailAbove;

  @override
  Widget build(BuildContext context) {
    final Color surface = tokens.bgSurface.withValues(alpha: 0.97);
    return Semantics(
      button: true,
      label: route.name,
      child: GestureDetector(
        key: Key('route-bubble-${route.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.hairline),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.18),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          route.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.editorial(
                            size: 13,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${route.region} · '
                          '${route.distanceKm.toStringAsFixed(1)} km · '
                          '${'★' * route.difficulty}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.mono(
                            size: 10,
                            color: tokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    color: tokens.inkMuted,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: tailAbove ? -5 : null,
              bottom: tailAbove ? null : -5,
              child: Center(
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
