import 'dart:async';

import 'package:flutter/material.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/design_tokens.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/route.dart';
import '../../../shared/route_access.dart';

/// 山野商店（对齐 `StoreModal.tsx`：Pro Demo + 单路线买断 + 恢复购买）。
class StoreView extends ConsumerStatefulWidget {
  const StoreView({super.key});

  @override
  ConsumerState<StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends ConsumerState<StoreView> {
  bool _annual = true;
  String? _toast;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;
    final Set<String> unlockedIds =
        ref.watch(unlockedRouteIdsProvider).valueOrNull ?? const <String>{};
    final bool isPro = appState?.isPro ?? false;

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final List<Route> paidRoutes = catalog.routes
        .where((Route route) => route.priceType != RoutePriceType.free)
        .toList(growable: false);
    final List<Route> freeRoutes = catalog.routes
        .where((Route route) => route.priceType == RoutePriceType.free)
        .toList(growable: false);

    return FullscreenPage(
      title: '山野商店',
      subtitle: '路线与会员权益',
      onClose: _close,
      trailing: GestureDetector(
        onTap: _restore,
        behavior: HitTestBehavior.opaque,
        child: Row(
          children: <Widget>[
            Icon(Icons.restore, size: 12, color: tokens.inkMuted),
            const SizedBox(width: 3),
            Text(
              '恢复购买',
              style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
            ),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: <Widget>[
          if (_toast != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: tokens.inkPrimary.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                _toast!,
                style: AppTextStyles.sans(size: 12, color: tokens.inkPrimary),
              ),
            ),
            const SizedBox(height: 16),
          ],
          _ProCard(
            tokens: tokens,
            isPro: isPro,
            annual: _annual,
            onBilling: (bool annual) => setState(() => _annual = annual),
            onActivate: () => _activatePro(catalog),
          ),
          const SizedBox(height: 24),
          Text(
            '精品路线买断',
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
              onUnlock: route.priceType == RoutePriceType.pro
                  ? () => _activatePro(catalog)
                  : () => _unlockRoute(route),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          Text(
            '免费开放路线 (${freeRoutes.length} 条)',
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
                  if (i > 0) Divider(height: 1, color: tokens.hairline),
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
                            '${freeRoutes[i].distanceKm.toStringAsFixed(1)} km · 免费',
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
    await ref.read(focusStoreProvider).unlockRoute(route.id);
    if (mounted) _showToast('已解锁「${route.name}」');
  }

  Future<void> _activatePro(TrailCatalog catalog) async {
    await ref
        .read(focusStoreProvider)
        .activateProDemo(
          catalog.routes.map((Route route) => route.id).toList(growable: false),
        );
    if (mounted) _showToast('已开启 FocusTrail Pro（Demo 演示权限已激活）');
  }

  Future<void> _restore() async {
    final int count = await ref.read(focusStoreProvider).restorePurchases();
    if (mounted) _showToast('已恢复本地与商店权益（共 $count 条已解锁路线）');
  }

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toast = message);
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _toast = null);
    });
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
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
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
                      '全境山野通行证',
                      style: AppTextStyles.editorial(
                        size: 20,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.auto_awesome_outlined,
                size: 20,
                color: tokens.inkPrimary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final String line in <String>[
            '· 解锁全部精品与 Pro 专属路线',
            '· 无限搁置同时行进的旅程数（免费版上限 3 条）',
            '· 完整旅程分段报告与高清分享海报',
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
                    title: '年付 · 首年 ¥45',
                    hint: '次年起 ¥68/年',
                    selected: annual,
                    tokens: tokens,
                    onTap: () => onBilling(true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BillingOption(
                    title: '月付 · ¥18/月',
                    hint: '随时可取消',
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
            onTap: isPro ? null : onActivate,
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
                  isPro ? '已激活 Pro 全境通行证 ✓' : '免费试用 7 天并开通（Demo 演示）',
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
            '7 天免费试用，到期前 24 小时可随时取消，不产生自动扣费（Demo 本地模拟）',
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
          color: selected ? tokens.bgElevated : Colors.transparent,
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
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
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
                Icon(Icons.check, size: 14, color: tokens.inkMuted),
                const SizedBox(width: 3),
                Text(
                  '已解锁',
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
                  'Pro 专属',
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
              onTap: onUnlock,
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
                    Icon(Icons.lock_outline, size: 12, color: tokens.ctaInk),
                    const SizedBox(width: 4),
                    Text(
                      '¥${route.priceYuan ?? 0}',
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
