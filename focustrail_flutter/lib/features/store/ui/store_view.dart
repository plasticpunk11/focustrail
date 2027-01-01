import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/route.dart';
import '../../../domain/support/billing_policy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../controller/store_controller.dart';
import 'widgets/store_pro_card_section.dart';
import 'widgets/store_route_sections.dart';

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

    // 明确免费策略（ADR-0011）：不展示价格 / 试用 / 恢复购买，全部路线免费开放。
    if (!kIapEnabled) {
      return FullscreenPage(
        title: l10n.storeTitle,
        subtitle: l10n.storeSubtitle,
        onClose: _close,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: <Widget>[
            StoreFreeModeCard(tokens: tokens),
            const SizedBox(height: 24),
            StoreFreeRoutesSection(
              routes: catalog.routes,
              onOpenRoute: _openRoute,
            ),
          ],
        ),
      );
    }

    return FullscreenPage(
      title: l10n.storeTitle,
      subtitle: l10n.storeSubtitle,
      onClose: _close,
      trailing: GestureDetector(
        onTap: _restore,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: <Widget>[
            KubaiLineIcon(
              KubaiLineIcons.rotateCcw,
              size: 12,
              color: tokens.textMuted,
            ),
            const SizedBox(width: 3),
            Text(
              l10n.storeRestorePurchases,
              style: AppTextStyles.sans(size: 12, color: tokens.textMuted),
            ),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          StoreProCardSection(
            tokens: tokens,
            isPro: isPro,
            annual: _annual,
            onBilling: (bool annual) => setState(() => _annual = annual),
            onActivate: _busy ? null : () => _activatePro(catalog),
          ),
          const SizedBox(height: 24),
          StorePaidRoutesSection(
            routes: paidRoutes,
            isPro: isPro,
            unlockedIds: unlockedIds,
            busy: _busy,
            onOpenRoute: _openRoute,
            onActivatePro: () => _activatePro(catalog),
            onUnlockRoute: _unlockRoute,
          ),
          const SizedBox(height: 14),
          StoreFreeRoutesSection(routes: freeRoutes, onOpenRoute: _openRoute),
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

  void _openRoute(Route route) {
    _close();
    ref
        .read(overlayControllerProvider.notifier)
        .open(RouteDetailOverlay(routeId: route.id));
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
