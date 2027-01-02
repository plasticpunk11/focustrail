import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final Widget lockHint = Text(
      l10n.exploreLockedMapHint,
      style: AppTextStyles.caption(color: tokens.textOnMedia),
    );
    final Widget unlockAction = AppPressable(
      onTap: onUnlock,
      semanticsLabel: l10n.exploreGoUnlock,
      excludeChildSemantics: true,
      pressedScale: 0.96,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
        alignment: Alignment.center,
        child: Text(
          l10n.exploreGoUnlock,
          textAlign: TextAlign.center,
          style: AppTextStyles.label(size: 13, color: tokens.textOnMedia),
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s3,
                    vertical: AppSpacing.s1,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.photoScrim.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: largeText
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                AppIcon(
                                  const KubaiDuotoneIcon(
                                    KubaiDuotoneIcons.lock,
                                  ),
                                  size: 16,
                                  color: tokens.textOnMedia,
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                Expanded(child: lockHint),
                              ],
                            ),
                            unlockAction,
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            AppIcon(
                              const KubaiDuotoneIcon(KubaiDuotoneIcons.lock),
                              size: 16,
                              color: tokens.textOnMedia,
                            ),
                            const SizedBox(width: AppSpacing.s2),
                            Expanded(child: lockHint),
                            const SizedBox(width: AppSpacing.s1),
                            unlockAction,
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
