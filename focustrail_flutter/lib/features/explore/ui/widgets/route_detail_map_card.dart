import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/map/trail_map.dart';

/// 轨迹预览卡：TrailMap preview 模式；未解锁时叠加解锁提示与入口。
class RouteDetailMapCard extends StatelessWidget {
  const RouteDetailMapCard({
    super.key,
    required this.route,
    required this.catalog,
    required this.settings,
    required this.walkedMeters,
    required this.unlocked,
    required this.isTop,
    required this.focusTarget,
    required this.onUnlock,
  });

  final Route route;
  final TrailCatalog catalog;
  final UserSettings settings;
  final double walkedMeters;
  final bool unlocked;
  final bool isTop;
  final MapFocusTarget? focusTarget;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 224,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            TrailMap(
              mode: TrailMapMode.preview,
              theme: settings.theme,
              route: route,
              landmarks: catalog.landmarks,
              shortPlaceLabels: catalog.routeShortPlaceLabels,
              walkedMeters: walkedMeters,
              focusTarget: focusTarget,
              controlsInsets: const EdgeInsets.only(top: 10, right: 10),
              active: isTop,
            ),
            if (!unlocked)
              Positioned(
                left: 10,
                right: 56,
                top: 10,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF000000).withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      const AppIcon(
                        KubaiDuotoneIcon(KubaiDuotoneIcons.lock),
                        size: 14,
                        color: Color(0xFFFFFFFF),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).exploreLockedMapHint,
                          maxLines: 2,
                          style: AppTextStyles.sans(
                            size: 12,
                            height: 1.35,
                            color: const Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // P0：≥44px 命中区的 chip 按钮（原 11px 裸文本链接）。
                      // 行为不变：打开 StoreOverlay。
                      AppPressable(
                        onTap: onUnlock,
                        semanticsLabel: AppLocalizations.of(
                          context,
                        ).exploreGoUnlock,
                        pressedScale: 0.96,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.center,
                          child: Text(
                            AppLocalizations.of(context).exploreGoUnlock,
                            style: AppTextStyles.sans(
                              size: 12,
                              weight: FontWeight.w600,
                              color: const Color(0xFFFFFFFF),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
