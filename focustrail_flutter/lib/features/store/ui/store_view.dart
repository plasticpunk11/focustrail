import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_separator.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/route.dart';
import '../../../domain/services/route_access.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../controller/store_controller.dart';

/// 山野商店（对齐 `StoreModal.tsx`：Pro Demo + 单路线买断 + 恢复购买）。
class StoreView extends ConsumerStatefulWidget {
  const StoreView({super.key});

  @override
  ConsumerState<StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends ConsumerState<StoreView> {
  StoreActions get _actions => ref.read(storeActionsProvider);

  bool _annual = true;

  /// 购买/恢复动作的防重入：连点会重复弹 toast、重复写库（A3-store-01）。
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final Set<String> unlockedIds =
        ref.watch(unlockedRouteIdsProvider).valueOrNull ?? const <String>{};
    final bool isPro = appState?.isPro ?? false;

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    final List<Route> paidRoutes = catalog.routes
        .where((Route route) => route.priceType != RoutePriceType.free)
        .toList(growable: false);
    final List<Route> freeRoutes = catalog.routes
        .where((Route route) => route.priceType == RoutePriceType.free)
        .toList(growable: false);

    return FullscreenPage(
      title: l10n.storeTitle,
      subtitle: l10n.storeSubtitle,
      onClose: _close,
      trailing: GestureDetector(
        onTap: _restore,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: <Widget>[
            Icon(LucideIcons.rotateCcw, size: 12, color: tokens.inkMuted),
            const SizedBox(width: 3),
            Text(
              l10n.storeRestorePurchases,
              style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
            ),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          _ProCard(
            tokens: tokens,
            isPro: isPro,
            annual: _annual,
            onBilling: (bool annual) => setState(() => _annual = annual),
            onActivate: _busy ? null : () => _activatePro(catalog),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.storePremiumRoutes,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w500,
              letterSpacing: 0.4,
              color: tokens.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          for (final Route route in paidRoutes) ...<Widget>[
            _PaidRouteRow(
              route: route,
              tokens: tokens,
              unlocked: RouteAccess.isUnlocked(
                route: route,
                isPro: isPro,
                unlockedRouteIds: unlockedIds,
              ),
              onOpen: () {
                _close();
                ref
                    .read(overlayControllerProvider.notifier)
                    .open(RouteDetailOverlay(routeId: route.id));
              },
              onUnlock: _busy
                  ? null
                  : route.priceType == RoutePriceType.pro
                  ? () => _activatePro(catalog)
                  : () => _unlockRoute(route),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          Text(
            l10n.storeFreeRoutes(freeRoutes.length),
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w500,
              letterSpacing: 0.4,
              color: tokens.inkMuted,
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
                for (int i = 0; i < freeRoutes.length; i += 1) ...<Widget>[
                  if (i > 0) const AppSeparator(),
                  GestureDetector(
                    onTap: () {
                      _close();
                      ref
                          .read(overlayControllerProvider.notifier)
                          .open(RouteDetailOverlay(routeId: freeRoutes[i].id));
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              freeRoutes[i].name,
                              style: AppTextStyles.sans(
                                size: 12,
                                weight: FontWeight.w500,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ),
                          Text(
                            l10n.storeRouteDistanceFree(
                              freeRoutes[i].distanceKm.toStringAsFixed(1),
                            ),
                            style: AppTextStyles.mono(
                              size: 11,
                              color: tokens.inkMuted,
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
      ),
    );
  }

  Future<void> _unlockRoute(Route route) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _actions.unlockRoute(route.id);
      if (mounted) {
        _showToast(
          AppLocalizations.of(context).storeRouteUnlockedToast(route.name),
        );
      }
    } on Object {
      if (mounted) {
        _showToast(
          AppLocalizations.of(context).commonSaveFailed,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _activatePro(TrailCatalog catalog) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _actions.activateProDemo(catalog);
      if (mounted) {
        _showToast(AppLocalizations.of(context).storeProActivatedToast);
      }
    } on Object {
      if (mounted) {
        _showToast(
          AppLocalizations.of(context).commonSaveFailed,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // 返回的是「当前已解锁路线总数」（含 Pro 写入的免费路线），
      // 不是本次恢复的购买数（A3-store-02）——文案已按此语义书写。
      final int count = await _actions.restorePurchases();
      if (mounted) {
        _showToast(AppLocalizations.of(context).storeRestoreToast(count));
      }
    } on Object {
      if (mounted) {
        _showToast(
          AppLocalizations.of(context).commonSaveFailed,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showToast(String message, {bool destructive = false}) {
    showAppToast(context, message: message, destructive: destructive);
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<StoreOverlay>();
  }
}

class _ProCard extends StatelessWidget {
  const _ProCard({
    required this.tokens,
    required this.isPro,
    required this.annual,
    required this.onBilling,
    required this.onActivate,
  });

  final DesignTokens tokens;
  final bool isPro;
  final bool annual;
  final ValueChanged<bool> onBilling;
  final VoidCallback? onActivate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.inkPrimary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'FOCUSTRAIL PRO',
                      style: AppTextStyles.sans(
                        size: 11,
                        letterSpacing: 1.5,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.storeProPassTitle,
                      style: AppTextStyles.editorial(
                        size: 20,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.sparkles, size: 20, color: tokens.inkPrimary),
            ],
          ),
          const SizedBox(height: 12),
          for (final String line in <String>[
            l10n.storeProBenefitRoutes,
            l10n.storeProBenefitJourneys,
            l10n.storeProBenefitReports,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: AppTextStyles.sans(
                  size: 12,
                  height: 1.5,
                  color: tokens.inkSecondary,
                ),
              ),
            ),
          if (!isPro) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _BillingOption(
                    title: l10n.storeAnnualPrice,
                    hint: l10n.storeAnnualRenewal,
                    selected: annual,
                    tokens: tokens,
                    onTap: () => onBilling(true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BillingOption(
                    title: l10n.storeMonthlyPrice,
                    hint: l10n.storeCancelAnytime,
                    selected: !annual,
                    tokens: tokens,
                    onTap: () => onBilling(false),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          GestureDetector(
            onTap: isPro || onActivate == null ? null : onActivate,
            behavior: HitTestBehavior.opaque,
            child: Opacity(
              opacity: isPro ? 0.6 : 1,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.ctaBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  isPro ? l10n.storeProActive : l10n.storeStartTrial,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: tokens.ctaInk,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.storeTrialDisclaimer,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(size: 10, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _BillingOption extends StatelessWidget {
  const _BillingOption({
    required this.title,
    required this.hint,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String title;
  final String hint;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? tokens.bgElevated : const Color(0x00000000),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? tokens.inkPrimary : tokens.hairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              hint,
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
          ],
        ),
      ),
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
                    style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (unlocked)
            Row(
              children: <Widget>[
                Icon(LucideIcons.check, size: 14, color: tokens.inkMuted),
                const SizedBox(width: 3),
                Text(
                  l10n.storeUnlocked,
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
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
                    Icon(LucideIcons.lock, size: 12, color: tokens.ctaInk),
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
