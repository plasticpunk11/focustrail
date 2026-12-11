import 'package:flutter/widgets.dart';

import '../theme/design_tokens.dart';
import 'app_pressable.dart';

/// 自定义可点击卡片：由公共层统一 Focus、Semantics、键盘与按压反馈
/// （迁移计划 §5.4 / H7）。
///
/// 与 [AppSurface]（不可点或整卡可点的标准 ShadCard 容器）和
/// [AppActionRow]（单行列表行）的分工：本组件面向整卡可点、内容完全
/// 自定义的场景（如带封面的旅程卡）。按压反馈用 AnimatedScale，
/// 不改变布局边界；键盘 Enter/Space 由 Focus 统一处理。
class AppActionSurface extends StatelessWidget {
  const AppActionSurface({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = 16,
    this.semanticsLabel,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final String? semanticsLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final BorderRadius borderRadius = BorderRadius.circular(radius);

    final Widget surface = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: borderRadius,
        border: Border.all(color: tokens.hairline),
      ),
      child: ClipRRect(borderRadius: borderRadius, child: child),
    );

    return AppPressable(
      onTap: onTap,
      enabled: enabled,
      semanticsLabel: semanticsLabel,
      pressedScale: 0.98,
      child: surface,
    );
  }
}
