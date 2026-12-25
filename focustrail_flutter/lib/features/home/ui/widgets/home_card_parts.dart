import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/overlay/overlay_controller.dart';

/// 旅程页卡片统一容器装饰（圆角 + 描边 + 柔和投影）。
BoxDecoration homeCardDecoration(DesignTokens tokens, {double radius = 22}) {
  return BoxDecoration(
    color: tokens.bgSurface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: tokens.hairline),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: Color.fromRGBO(0, 0, 0, tokens.isDark ? 0.32 : 0.06),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ],
  );
}

Widget homeDiffBadge(
  DesignTokens tokens,
  AppLocalizations l10n,
  int difficulty,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0x66000000),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      l10n.homeDifficultyShort(difficulty),
      style: AppTextStyles.sans(
        size: 10,
        weight: FontWeight.w600,
        color: const Color(0xFFFFFFFF),
      ),
    ),
  );
}

Widget homeTagChip(DesignTokens tokens, String text, {bool onImage = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: onImage ? const Color(0x33FFFFFF) : tokens.bgElevated,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: AppTextStyles.sans(
        size: 10.5,
        weight: FontWeight.w600,
        color: onImage ? const Color(0xFFFFFFFF) : tokens.inkSecondary,
      ),
    ),
  );
}

Widget homeMiniBar(DesignTokens tokens, double value) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(999),
    child: SizedBox(
      height: 4,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: ColoredBox(color: tokens.bgElevated)),
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0).toDouble(),
              heightFactor: 1,
              child: ColoredBox(color: tokens.inkPrimary),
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
