import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/services/route_access.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 付费/限定路线列表区块。
class StorePaidRoutesSection extends StatelessWidget {
  const StorePaidRoutesSection({
    super.key,
    required this.routes,
    required this.isPro,
    required this.unlockedIds,
    required this.busy,
    required this.onOpenRoute,
    required this.onActivatePro,
    required this.onUnlockRoute,
  });

  final List<Route> routes;
  final bool isPro;
  final Set<String> unlockedIds;
  final bool busy;
  final ValueChanged<Route> onOpenRoute;
  final VoidCallback onActivatePro;
  final ValueChanged<Route> onUnlockRoute;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.storePremiumRoutes,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w500,
            letterSpacing: 0.4,
            color: tokens.textMuted,
          ),
        ),
        const SizedBox(height: 10),
        for (final Route route in routes) ...<Widget>[
          _PaidRouteRow(
            route: route,
            tokens: tokens,
            unlocked: RouteAccess.isUnlocked(
              route: route,
              isPro: isPro,
              unlockedRouteIds: unlockedIds,
            ),
            onOpen: () => onOpenRoute(route),
            onUnlock: busy
                ? null
                : route.priceType == RoutePriceType.pro
                ? () => onActivatePro()
                : () => onUnlockRoute(route),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// 免费路线列表区块。
class StoreFreeRoutesSection extends StatelessWidget {
  const StoreFreeRoutesSection({
    super.key,
    required this.routes,
    required this.onOpenRoute,
  });

  final List<Route> routes;
  final ValueChanged<Route> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.storeFreeRoutes(routes.length),
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w500,
            letterSpacing: 0.4,
            color: tokens.textMuted,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < routes.length; i += 1) ...<Widget>[
                if (i > 0) const AppSeparator(),
                GestureDetector(
                  onTap: () => onOpenRoute(routes[i]),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            routes[i].name,
                            style: AppTextStyles.sans(
                              size: 12,
                              weight: FontWeight.w500,
                              color: tokens.inkPrimary,
                            ),
                          ),
                        ),
                        Text(
                          l10n.storeRouteDistanceFree(
                            routes[i].distanceKm.toStringAsFixed(1),
                          ),
                          style: AppTextStyles.mono(
                            size: 11,
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PaidRouteRow extends StatelessWidget {
  const _PaidRouteRow({
    required this.route,
    required this.tokens,
    required this.unlocked,
    required this.onOpen,
    required this.onUnlock,
  });

  final Route route;
  final DesignTokens tokens;
  final bool unlocked;
  final VoidCallback onOpen;
  final VoidCallback? onUnlock;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              onTap: onOpen,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    route.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 14,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${route.region} · ${route.distanceKm.toStringAsFixed(1)} km',
                    style: AppTextStyles.sans(
                      size: 11,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (unlocked)
            Row(
              children: <Widget>[
                KubaiLineIcon(
                  KubaiLineIcons.check,
                  size: 14,
                  color: tokens.textMuted,
                ),
                const SizedBox(width: 3),
                Text(
                  l10n.storeUnlocked,
                  style: AppTextStyles.sans(size: 12, color: tokens.textMuted),
                ),
              ],
            )
          else if (route.priceType == RoutePriceType.pro)
            GestureDetector(
              onTap: onUnlock,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Text(
                  l10n.storeProOnly,
                  style: AppTextStyles.sans(
                    size: 11,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
            )
          else
            GestureDetector(
              onTap: route.priceYuan == null ? null : onUnlock,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: <Widget>[
                    KubaiDuotoneIcon(
                      KubaiDuotoneIcons.lock,
                      size: 12,
                      color: tokens.ctaInk,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      // 付费路线缺价格时不能显示「¥0」并允许购买（A3-store-03）。
                      route.priceYuan == null
                          ? l10n.storePriceTbd
                          : '¥${route.priceYuan}',
                      style: AppTextStyles.sans(
                        size: 11,
                        weight: FontWeight.w500,
                        color: tokens.ctaInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
