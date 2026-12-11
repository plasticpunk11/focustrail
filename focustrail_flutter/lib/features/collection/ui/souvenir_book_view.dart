import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/route.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../controller/collection_controller.dart';

/// 基地 · 纪念品收藏册（对齐 `CollectionModals.tsx` 的 `SouvenirBookModal`）。
class SouvenirBookView extends ConsumerWidget {
  const SouvenirBookView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final Set<String> owned =
        ref.watch(souvenirIdsProvider).valueOrNull ?? const <String>{};
    final String? selectedRouteId = ref.watch(souvenirSelectionProvider);

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    final Route? selected = selectedRouteId == null
        ? null
        : catalog.routeById(selectedRouteId);

    return FullscreenPage(
      title: l10n.collectionSouvenirBookTitle(
        owned.length,
        catalog.routes.length,
      ),
      subtitle: l10n.collectionSouvenirBookSubtitle,
      onClose: () => _close(ref),
      child: selected != null
          ? _buildDetail(ref, tokens, selected)
          : _buildGrid(ref, tokens, catalog, owned),
    );
  }

  Widget _buildGrid(
    WidgetRef ref,
    DesignTokens tokens,
    TrailCatalog catalog,
    Set<String> owned,
  ) {
    final List<List<Route>> rows = <List<Route>>[];
    for (int i = 0; i < catalog.routes.length; i += 2) {
      rows.add(
        catalog.routes.sublist(
          i,
          i + 2 > catalog.routes.length ? catalog.routes.length : i + 2,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        for (final List<Route> row in rows) ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int i = 0; i < row.length; i += 1) ...<Widget>[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _SouvenirTile(
                    route: row[i],
                    owned: owned.contains(row[i].souvenir.id),
                    tokens: tokens,
                    onTap: () {
                      if (owned.contains(row[i].souvenir.id)) {
                        ref
                            .read(souvenirSelectionProvider.notifier)
                            .select(row[i].id);
                      } else {
                        _close(ref);
                        ref
                            .read(overlayControllerProvider.notifier)
                            .open(RouteDetailOverlay(routeId: row[i].id));
                      }
                    },
                  ),
                ),
              ],
              if (row.length == 1) const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildDetail(WidgetRef ref, DesignTokens tokens, Route route) {
    final AppLocalizations l10n = AppLocalizations.of(ref.context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        GestureDetector(
          onTap: () =>
              ref.read(souvenirSelectionProvider.notifier).select(null),
          behavior: HitTestBehavior.opaque,
          child: Text(
            l10n.collectionBackToSouvenirs,
            style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: tokens.bgElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Icon(
                  LucideIcons.sparkles,
                  size: 28,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                route.souvenir.subtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
              ),
              const SizedBox(height: 4),
              Text(
                route.souvenir.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.editorial(
                  size: 24,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                route.souvenir.story,
                textAlign: TextAlign.center,
                style: AppTextStyles.sans(
                  size: 12,
                  height: 1.65,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: () {
                  _close(ref);
                  ref
                      .read(overlayControllerProvider.notifier)
                      .open(RouteDetailOverlay(routeId: route.id));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: tokens.hairline),
                  ),
                  child: Text(
                    l10n.collectionViewRouteNoArrow(route.name),
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w500,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _close(WidgetRef ref) {
    ref.read(overlayControllerProvider.notifier).closeIfContains<BookOverlay>();
    ref.read(souvenirSelectionProvider.notifier).select(null);
  }
}

class _SouvenirTile extends StatelessWidget {
  const _SouvenirTile({
    required this.route,
    required this.owned,
    required this.tokens,
    required this.onTap,
  });

  final Route route;
  final bool owned;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: owned ? 1 : 0.7,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: owned ? tokens.bgSurface : tokens.bgElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Icon(
                  owned ? LucideIcons.sparkles : LucideIcons.lock,
                  size: 17,
                  color: owned ? tokens.inkPrimary : tokens.inkMuted,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                owned ? route.souvenir.name : l10n.collectionSouvenirLocked,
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
                owned
                    ? route.souvenir.subtitle
                    : l10n.collectionSouvenirUnlockHint(route.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
