import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/cozy_collectible.dart';

/// 收集品统一图形：使用 Lucide 图标，避免在页面层复制一套位图资产。
class CozyCollectibleArt extends StatelessWidget {
  const CozyCollectibleArt({
    super.key,
    required this.item,
    this.size = 72,
    this.dimmed = false,
  });

  final CozyCollectible item;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Opacity(
      opacity: dimmed ? 0.42 : 1,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          iconForType(item.iconType),
          size: size * 0.46,
          color: tokens.inkPrimary,
        ),
      ),
    );
  }
}

IconData iconForType(String type) => switch (type) {
  'rocket' => LucideIcons.rocket,
  'cat' => LucideIcons.cat,
  'vinyl' => LucideIcons.disc3,
  'camera' => LucideIcons.camera,
  'globe' => LucideIcons.globe,
  'trophy' => LucideIcons.trophy,
  'cactus' => LucideIcons.sprout,
  'compass' => LucideIcons.compass,
  _ => LucideIcons.gift,
};
