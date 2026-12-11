import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/overlay_api.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/catalog/cozy_collectible_catalog.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/cozy_collectible.dart';
import '../../../domain/models/cozy_profile.dart';
import '../../../domain/models/route.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'cozy_catalog_l10n.dart';
import 'widgets/cozy_collectible_art.dart';

enum _CollectibleSourceFilter { all, cozy, trail }

/// 收集品目录：余额、解锁进度、详情与原子解锁。
class CozyCollectiblesView extends ConsumerStatefulWidget {
  const CozyCollectiblesView({super.key});

  @override
  ConsumerState<CozyCollectiblesView> createState() =>
      _CozyCollectiblesViewState();
}

class _CozyCollectiblesViewState extends ConsumerState<CozyCollectiblesView> {
  _CollectibleSourceFilter _source = _CollectibleSourceFilter.all;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<CozyProfile> profileAsync = ref.watch(cozyProfileProvider);
    final AsyncValue<Set<String>> unlockedAsync = ref.watch(
      cozyUnlockedCollectibleIdsProvider,
    );
    final AsyncValue<TrailCatalog> catalogAsync = ref.watch(catalogProvider);
    final AsyncValue<Set<String>> souvenirAsync = ref.watch(
      souvenirIdsProvider,
    );
    final CozyProfile? profile = profileAsync.valueOrNull;
    final Set<String> unlocked = unlockedAsync.valueOrNull ?? const <String>{};
    final TrailCatalog? catalog = catalogAsync.valueOrNull;
    final Set<String> souvenirs = souvenirAsync.valueOrNull ?? const <String>{};
    final int souvenirOwned = catalog == null
        ? 0
        : catalog.routes
              .where((Route route) => souvenirs.contains(route.souvenir.id))
              .length;

    final bool needsTrail = _source != _CollectibleSourceFilter.cozy;
    final bool loading =
        profileAsync.isLoading ||
        unlockedAsync.isLoading ||
        (needsTrail && (catalogAsync.isLoading || souvenirAsync.isLoading));
    final bool failed =
        profileAsync.hasError ||
        unlockedAsync.hasError ||
        (needsTrail && (catalogAsync.hasError || souvenirAsync.hasError));

    return FullscreenPage(
      title: l10n.cozyCollectiblesTitle,
      subtitle: l10n.cozyCollectiblesSubtitle,
      onClose: () => ref
          .read(overlayAPIProvider)
          .closeIfContains<CozyCollectiblesOverlay>(),
      trailing: profile == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(LucideIcons.circleDollarSign, size: 16),
                  const SizedBox(width: 4),
                  Text('${profile.coins}', style: AppTextStyles.mono(size: 12)),
                ],
              ),
            ),
      child: loading
          ? const Center(child: AppSpinner(size: 24))
          : failed
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(l10n.cozyCollectiblesLoadFailed),
                  const SizedBox(height: 12),
                  AppButton(
                    label: l10n.commonRetry,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      ref.invalidate(cozyProfileProvider);
                      ref.invalidate(cozyUnlockedCollectibleIdsProvider);
                      ref.invalidate(catalogProvider);
                      ref.invalidate(souvenirIdsProvider);
                    },
                  ),
                ],
              ),
            )
          : profile == null || (needsTrail && catalog == null)
          ? const SizedBox.shrink()
          : LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int columns = constraints.maxWidth < 360 ? 2 : 3;
                const double gap = 12;
                final double cardWidth =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                final bool showCozy = _source != _CollectibleSourceFilter.trail;
                final bool showTrail = _source != _CollectibleSourceFilter.cozy;
                return SingleChildScrollView(
                  key: const ValueKey<String>('collectible-grid'),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: <Widget>[
                            _sourceButton(
                              l10n.commonAll,
                              'all',
                              _CollectibleSourceFilter.all,
                            ),
                            _sourceButton(
                              l10n.cozyCollectiblesTitle,
                              'cozy',
                              _CollectibleSourceFilter.cozy,
                            ),
                            _sourceButton(
                              l10n.cozyCollectiblesTrail,
                              'trail',
                              _CollectibleSourceFilter.trail,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppSurface(
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.cozyCollectiblesProgressTitle,
                                    style: AppTextStyles.sans(
                                      size: 15,
                                      weight: FontWeight.w600,
                                      color: tokens.inkPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.cozyCollectiblesProgress(
                                      unlocked.length,
                                      cozyCollectibles.length,
                                      souvenirOwned,
                                      catalog?.routes.length ?? 0,
                                    ),
                                    style: AppTextStyles.sans(
                                      size: 12,
                                      color: tokens.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${profile.coins}',
                              style: AppTextStyles.mono(
                                size: 13,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showCozy) ...<Widget>[
                        const SizedBox(height: 20),
                        _sectionTitle(
                          tokens,
                          l10n.cozyCollectiblesTitle,
                          l10n.cozyCollectiblesCozyUnlockHint,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: <Widget>[
                            for (final CozyCollectible item in cozyCollectibles)
                              SizedBox(
                                width: cardWidth,
                                child: _CollectibleCard(
                                  item: item,
                                  unlocked: unlocked.contains(item.id),
                                  onTap: () => _openDetails(context, item),
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (showTrail) ...<Widget>[
                        const SizedBox(height: 24),
                        _sectionTitle(
                          tokens,
                          l10n.cozyCollectiblesTrail,
                          l10n.cozyCollectiblesTrailSectionHint,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: <Widget>[
                            for (final Route route
                                in catalog?.routes ?? const <Route>[])
                              SizedBox(
                                width: cardWidth,
                                child: _SouvenirCard(
                                  route: route,
                                  owned: souvenirs.contains(route.souvenir.id),
                                  onTap: () => _openTrailDetails(
                                    context,
                                    route,
                                    souvenirs.contains(route.souvenir.id),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _sourceButton(
    String label,
    String key,
    _CollectibleSourceFilter value,
  ) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: AppButton(
      key: ValueKey<String>('collectible-source-$key'),
      label: label,
      height: 40,
      variant: _source == value
          ? AppButtonVariant.primary
          : AppButtonVariant.outline,
      onPressed: () => setState(() => _source = value),
    ),
  );

  Widget _sectionTitle(DesignTokens tokens, String title, String subtitle) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: AppTextStyles.sans(
              size: 18,
              weight: FontWeight.w700,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
          ),
        ],
      );

  Future<void> _openDetails(BuildContext context, CozyCollectible item) =>
      showAppSheet<void>(
        context,
        builder: (BuildContext sheetContext) =>
            _CollectibleDetailSheet(item: item),
      );

  Future<void> _openTrailDetails(
    BuildContext context,
    Route route,
    bool owned,
  ) => showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) =>
        _SouvenirDetailSheet(route: route, owned: owned),
  );
}

class _SouvenirCard extends StatelessWidget {
  const _SouvenirCard({
    required this.route,
    required this.owned,
    required this.onTap,
  });

  final Route route;
  final bool owned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppActionSurface(
      key: ValueKey<String>('souvenir-card-${route.souvenir.id}'),
      semanticsLabel: l10n.cozySouvenirSemantics(
        route.souvenir.name,
        owned ? l10n.cozyCollectibleOwned : l10n.cozyCollectibleLocked,
      ),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: owned ? tokens.bgElevated : tokens.bgCanvas,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tokens.hairline),
              ),
              child: Icon(
                owned ? LucideIcons.sparkles : LucideIcons.lock,
                size: 24,
                color: owned ? tokens.inkPrimary : tokens.inkMuted,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              owned ? route.souvenir.name : l10n.cozySouvenirLockedTitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 14,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              owned
                  ? route.souvenir.subtitle
                  : l10n.cozySouvenirUnlockHint(route.name),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SouvenirDetailSheet extends StatelessWidget {
  const _SouvenirDetailSheet({required this.route, required this.owned});

  final Route route;
  final bool owned;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tokens.hairline),
            ),
            child: Icon(
              owned ? LucideIcons.sparkles : LucideIcons.lock,
              size: 30,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          owned ? route.souvenir.name : l10n.cozySouvenirLockedTitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.editorial(
            size: 22,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${route.name} · ${route.region}',
          textAlign: TextAlign.center,
          style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
        ),
        const SizedBox(height: 14),
        Text(
          owned
              ? route.souvenir.story
              : l10n.cozySouvenirLockedBody(route.name),
          style: AppTextStyles.sans(
            size: 14,
            height: 1.6,
            color: tokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 18),
        AppButton(
          label: l10n.cozyCollectibleReadOnly,
          expand: true,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _CollectibleCard extends StatelessWidget {
  const _CollectibleCard({
    required this.item,
    required this.unlocked,
    required this.onTap,
  });

  final CozyCollectible item;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = cozyCollectibleName(l10n, item.id);
    return AppActionSurface(
      key: ValueKey<String>('collectible-card-${item.id}'),
      semanticsLabel: unlocked
          ? l10n.cozyCollectibleSemanticsUnlocked(name)
          : l10n.cozyCollectibleSemanticsPrice(name, item.price),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            CozyCollectibleArt(item: item, dimmed: !unlocked),
            const SizedBox(height: 10),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 14,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              unlocked
                  ? cozyCollectibleCategory(l10n, item.id)
                  : l10n.cozyCollectiblePrice(item.price),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 12,
                color: unlocked ? tokens.inkSecondary : tokens.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectibleDetailSheet extends ConsumerStatefulWidget {
  const _CollectibleDetailSheet({required this.item});

  final CozyCollectible item;

  @override
  ConsumerState<_CollectibleDetailSheet> createState() =>
      _CollectibleDetailSheetState();
}

class _CollectibleDetailSheetState
    extends ConsumerState<_CollectibleDetailSheet> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CozyProfile? profile = ref.watch(cozyProfileProvider).valueOrNull;
    final Set<String> unlocked =
        ref.watch(cozyUnlockedCollectibleIdsProvider).valueOrNull ??
        const <String>{};
    final bool isUnlocked = unlocked.contains(widget.item.id);
    final bool canAfford = (profile?.coins ?? 0) >= widget.item.price;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(child: CozyCollectibleArt(item: widget.item, size: 108)),
        const SizedBox(height: 16),
        Text(
          cozyCollectibleName(l10n, widget.item.id),
          textAlign: TextAlign.center,
          style: AppTextStyles.sans(
            size: 20,
            weight: FontWeight.w700,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          cozyCollectibleCategory(l10n, widget.item.id),
          textAlign: TextAlign.center,
          style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
        ),
        const SizedBox(height: 12),
        Text(
          cozyCollectibleDescription(l10n, widget.item.id),
          style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(LucideIcons.circleDollarSign, size: 17),
            const SizedBox(width: 6),
            Text(
              l10n.cozyCollectibleBalance(profile?.coins ?? 0),
              style: AppTextStyles.mono(size: 13, color: tokens.inkPrimary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (isUnlocked)
          AppButton(
            label: l10n.cozyCollectibleKeep,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          )
        else
          AppButton(
            key: const ValueKey<String>('collectible-unlock'),
            label: canAfford
                ? l10n.cozyCollectibleUnlockFor(widget.item.price)
                : l10n.cozyCollectibleCoinsShort(widget.item.price),
            expand: true,
            isBusy: _busy,
            onPressed: canAfford ? _unlock : null,
          ),
      ],
    );
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final CozyUnlockResult result = await ref
          .read(cozyRoomStoreProvider)
          .unlockCollectible(widget.item.id, price: widget.item.price);
      if (!mounted) return;
      switch (result) {
        case CozyUnlockResult.unlocked:
          showAppToast(
            context,
            message: l10n.cozyCollectibleUnlockedToast(
              cozyCollectibleName(l10n, widget.item.id),
            ),
          );
          Navigator.of(context).pop();
        case CozyUnlockResult.alreadyUnlocked:
          showAppToast(context, message: l10n.cozyCollectibleAlreadyUnlocked);
          Navigator.of(context).pop();
        case CozyUnlockResult.insufficientCoins:
          showAppToast(
            context,
            message: l10n.cozyCollectibleInsufficientCoins,
            destructive: true,
          );
        case CozyUnlockResult.notFound:
          showAppToast(
            context,
            message: l10n.cozyCollectibleNotFound,
            destructive: true,
          );
      }
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: l10n.cozyCollectibleUnlockFailed,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
