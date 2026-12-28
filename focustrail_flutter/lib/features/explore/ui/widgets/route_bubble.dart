import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/route.dart';
import '../../../../shared/map/style_registry.dart';

/// 地图内联气泡：选中路线的最小信息（名称 / 地区·里程·难度），点击进详情。
///
/// [tailAbove] 为 true 表示气泡位于标记下方、指针朝上（靠近顶部时翻转）。
class RouteBubble extends StatelessWidget {
  const RouteBubble({
    super.key,
    required this.route,
    required this.onTap,
    this.tailAbove = false,
    this.surface = MapSurfaceTokens.storybook,
  });

  final Route route;
  final VoidCallback onTap;
  final bool tailAbove;

  /// 气泡所在背景的表面 token：2D 亮色地图与跨交接保持亮面；
  /// `MAP_STYLE_FAMILY=gomap` 深色回退时可传入深色表面。
  final MapSurfaceTokens surface;

  @override
  Widget build(BuildContext context) {
    final Color paper = surface.surface;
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
                color: paper,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: surface.hairline),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: surface.shadow,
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
                            color: surface.ink,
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
                            color: surface.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  AppIcon(
                    const KubaiLineIcon(KubaiLineIcons.chevronRight),
                    size: 16,
                    color: surface.inkMuted,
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
                      color: paper,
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
