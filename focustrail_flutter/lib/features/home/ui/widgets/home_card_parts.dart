import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/overlay/overlay_controller.dart';

/// 旅程页卡片统一容器装饰（圆角 + 描边 + 柔和投影）。
BoxDecoration homeCardDecoration(DesignTokens tokens, {double radius = 16}) {
  return BoxDecoration(
    color: tokens.surfaceDefault,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: tokens.borderHairline),
    boxShadow: AppShadows.sm(tokens),
  );
}

/// 内容摄影暖白画框（`docs/design.md` §3.7.2）：大图 5dp / 缩略图 3dp +
/// 1dp hairline + 柔和阴影；全幅专注背景与地图不加框。
class HomePhotoFrame extends StatelessWidget {
  const HomePhotoFrame({
    super.key,
    required this.child,
    this.frame = 3,
    this.radius = AppRadii.md,
    this.shadow = true,
  });

  final Widget child;
  final double frame;
  final double radius;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final double innerRadius = radius - frame;
    return Container(
      decoration: BoxDecoration(
        color: tokens.photoFrame,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tokens.borderHairline),
        boxShadow: shadow ? AppShadows.sm(tokens) : null,
      ),
      padding: EdgeInsets.all(frame),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius < 0 ? 0 : innerRadius),
        child: child,
      ),
    );
  }
}

Widget homeDiffBadge(
  DesignTokens tokens,
  AppLocalizations l10n,
  int difficulty,
) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s2,
      vertical: AppSpacing.s1,
    ),
    decoration: BoxDecoration(
      color: tokens.surfaceDefault,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      border: Border.all(color: tokens.borderHairline),
      boxShadow: AppShadows.sm(tokens),
    ),
    child: Text(
      l10n.homeDifficultyShort(difficulty),
      style: AppTextStyles.badge(color: tokens.textPrimary),
    ),
  );
}

Widget homeTagChip(DesignTokens tokens, String text, {bool onImage = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s2,
      vertical: AppSpacing.s1,
    ),
    decoration: BoxDecoration(
      color: onImage ? tokens.surfaceDefault : tokens.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      border: Border.all(color: tokens.borderHairline),
      boxShadow: onImage ? AppShadows.sm(tokens) : null,
    ),
    child: Text(
      text,
      style: AppTextStyles.badge(
        color: onImage ? tokens.textPrimary : tokens.textSecondary,
      ),
    ),
  );
}

Widget homeMiniBar(DesignTokens tokens, double value) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(AppRadii.pill),
    child: SizedBox(
      height: 3,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: ColoredBox(color: tokens.surfaceRaised)),
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0).toDouble(),
              heightFactor: 1,
              child: ColoredBox(color: tokens.actionPrimary),
            ),
          ),
        ],
      ),
    ),
  );
}

/// 统一的路线详情打开入口（供各静态卡片调用）。
void openHomeDetail(BuildContext context, String routeId) {
  final ProviderContainer container = ProviderScope.containerOf(context);
  container
      .read(overlayControllerProvider.notifier)
      .open(RouteDetailOverlay(routeId: routeId));
}
