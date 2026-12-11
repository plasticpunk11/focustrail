import 'dart:typed_data';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/l10n/app_locale.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_segmented_control.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/encounter.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/user_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/postcard_painter.dart';
import '../controller/collection_controller.dart';
import 'widgets/encounter_postcard_card.dart';

/// 基地 · 奇遇明信片册（对齐 `CollectionModals.tsx` 的 `EncounterBookModal`）。
class EncounterBookView extends ConsumerStatefulWidget {
  const EncounterBookView({super.key, this.initialEncounterId});

  /// 可选：从基地最近明信片直接打开对应详情。
  final String? initialEncounterId;

  @override
  ConsumerState<EncounterBookView> createState() => _EncounterBookViewState();
}

class _EncounterBookViewState extends ConsumerState<EncounterBookView> {
  bool _saving = false;
  bool _initialSelectionResolved = false;
  String? _selectedEncounterId;

  void _resolveInitialSelection(TrailCatalog? catalog) {
    if (_initialSelectionResolved ||
        widget.initialEncounterId == null ||
        catalog == null) {
      return;
    }
    _initialSelectionResolved = true;
    final String id = widget.initialEncounterId!;
    if (catalog.encounters.any((TrailEncounter item) => item.id == id)) {
      _selectedEncounterId = id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<UnlockedEncounter> unlocked =
        ref.watch(unlockedEncountersProvider).valueOrNull ??
        const <UnlockedEncounter>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final EncounterBookFilter filter = ref.watch(encounterBookFilterProvider);

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    // 同一奇遇可重复解锁（重走路线）：展示「最近一次获得」而不是流里
    // 最后一条，否则日期可能偏旧（A3-coll-02）。
    final Map<String, String> obtainedAt = <String, String>{};
    for (final UnlockedEncounter item in unlocked) {
      final String? previous = obtainedAt[item.encounterId];
      if (previous == null || _isLater(item.obtainedAt, previous)) {
        obtainedAt[item.encounterId] = item.obtainedAt;
      }
    }
    _resolveInitialSelection(catalog);
    TrailEncounter? selected;
    if (_selectedEncounterId != null) {
      for (final TrailEncounter encounter in catalog.encounters) {
        if (encounter.id == _selectedEncounterId) {
          selected = encounter;
          break;
        }
      }
    }

    return FullscreenPage(
      title: l10n.collectionEncounterBookTitle(
        unlocked.length,
        catalog.encounters.length,
      ),
      subtitle: l10n.collectionEncounterBookSubtitle,
      onClose: _close,
      trailing: selected == null
          ? null
          : AppButton(
              label: l10n.collectionSavePostcardPng,
              variant: AppButtonVariant.outline,
              height: 40,
              icon: const Icon(LucideIcons.download, size: 14),
              isBusy: _saving,
              onPressed: () =>
                  _savePostcard(selected!, catalog, settings.nickname),
            ),
      child: selected != null
          ? _buildDetail(selected, catalog, obtainedAt, tokens)
          : _buildList(catalog, obtainedAt, filter, tokens),
    );
  }

  Widget _buildList(
    TrailCatalog catalog,
    Map<String, String> obtainedAt,
    EncounterBookFilter filter,
    DesignTokens tokens,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<TrailEncounter> filtered = catalog.encounters
        .where((TrailEncounter encounter) {
          switch (filter) {
            case EncounterBookFilter.wildlife:
              return encounter.kind == EncounterKind.wildlife;
            case EncounterBookFilter.vista:
              return encounter.kind == EncounterKind.vista;
            case EncounterBookFilter.unlocked:
              return obtainedAt.containsKey(encounter.id);
            case EncounterBookFilter.all:
              return true;
          }
        })
        .toList(growable: false);

    final List<List<TrailEncounter>> rows = <List<TrailEncounter>>[];
    for (int i = 0; i < filtered.length; i += 2) {
      rows.add(
        filtered.sublist(i, i + 2 > filtered.length ? filtered.length : i + 2),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline),
          ),
          child: AppSegmentedControl<EncounterBookFilter>(
            label: l10n.collectionPostcardFilter,
            expand: true,
            value: filter,
            options: <EncounterBookFilter, String>{
              for (final EncounterBookFilter item in EncounterBookFilter.values)
                item: switch (item) {
                  EncounterBookFilter.all => l10n.collectionFilterAll,
                  EncounterBookFilter.wildlife => l10n.collectionFilterWildlife,
                  EncounterBookFilter.vista => l10n.collectionFilterVista,
                  EncounterBookFilter.unlocked => l10n.collectionFilterUnlocked,
                },
            },
            onChanged: (EncounterBookFilter item) =>
                ref.read(encounterBookFilterProvider.notifier).select(item),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: tokens.bgSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.hairline),
            ),
            child: Column(
              children: <Widget>[
                Icon(LucideIcons.eye, size: 26, color: tokens.inkMuted),
                const SizedBox(height: 8),
                Text(
                  l10n.collectionNoUnlockedPostcards,
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.collectionEncounterEmptyHint,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                ),
              ],
            ),
          )
        else
          for (final List<TrailEncounter> row in rows) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int i = 0; i < row.length; i += 1) ...<Widget>[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: obtainedAt.containsKey(row[i].id)
                        ? GestureDetector(
                            onTap: () => setState(
                              () => _selectedEncounterId = row[i].id,
                            ),
                            behavior: HitTestBehavior.opaque,
                            child: EncounterPostcardCard(
                              encounter: row[i],
                              routeName: catalog
                                  .routeById(row[i].routeId)
                                  ?.name,
                              obtainedAt: obtainedAt[row[i].id],
                              compact: true,
                            ),
                          )
                        : _LockedEncounterTile(
                            encounter: row[i],
                            route: catalog.routeById(row[i].routeId),
                            tokens: tokens,
                            onTap: () {
                              _close();
                              if (catalog.routeById(row[i].routeId) != null) {
                                ref
                                    .read(overlayControllerProvider.notifier)
                                    .open(
                                      RouteDetailOverlay(
                                        routeId: row[i].routeId,
                                      ),
                                    );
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

  Widget _buildDetail(
    TrailEncounter encounter,
    TrailCatalog catalog,
    Map<String, String> obtainedAt,
    DesignTokens tokens,
  ) {
    final Route? route = catalog.routeById(encounter.routeId);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        Row(
          children: <Widget>[
            GestureDetector(
              onTap: () => setState(() => _selectedEncounterId = null),
              behavior: HitTestBehavior.opaque,
              child: Text(
                l10n.collectionBackToPostcards,
                style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _sharePostcard(
                encounter,
                route?.name ?? l10n.collectionFallbackRoute,
                displayNickname(
                  AppLocalizations.of(context),
                  ref.read(settingsProvider).valueOrNull?.nickname,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(LucideIcons.share, size: 14, color: tokens.inkPrimary),
                    const SizedBox(width: 5),
                    Text(
                      l10n.commonShare,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w500,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        EncounterPostcardCard(
          encounter: encounter,
          routeName: route?.name,
          obtainedAt: obtainedAt[encounter.id],
        ),
        if (route != null) ...<Widget>[
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () {
              _close();
              ref
                  .read(overlayControllerProvider.notifier)
                  .open(RouteDetailOverlay(routeId: route.id));
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tokens.hairline),
              ),
              child: Text(
                l10n.collectionViewRoute(route.name),
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w500,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _savePostcard(
    TrailEncounter encounter,
    TrailCatalog catalog,
    String nickname,
  ) async {
    setState(() => _saving = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final Uint8List bytes = await renderEncounterPostcardPng(
        encounter: encounter,
        routeName:
            catalog.routeById(encounter.routeId)?.name ??
            l10n.collectionFallbackRoute,
        nickname: nickname,
        l10n: l10n,
      );
      await savePngToGallery(bytes, name: 'focustrail-${encounter.id}');
      if (!mounted) return;
      _toast(l10n.collectionPostcardSaved);
    } on GalleryPermissionDenied {
      if (mounted) _toast(l10n.collectionGalleryPermissionDenied);
    } catch (error) {
      if (mounted) _toast(l10n.collectionSaveFailed(error.toString()));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sharePostcard(
    TrailEncounter encounter,
    String routeName,
    String nickname,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      final Uint8List bytes = await renderEncounterPostcardPng(
        encounter: encounter,
        routeName: routeName,
        nickname: nickname,
        l10n: l10n,
      );
      await sharePng(
        bytes,
        name: 'focustrail-${encounter.id}',
        text: '${encounter.title} · ${encounter.subtitle}',
      );
    } catch (error) {
      if (mounted) _toast(l10n.collectionShareFailed(error.toString()));
    }
  }

  void _toast(String message) {
    showAppToast(context, message: message);
  }

  void _close() {
    ref.read(overlayControllerProvider.notifier).closeIfContains<BookOverlay>();
  }
}

class _LockedEncounterTile extends StatelessWidget {
  const _LockedEncounterTile({
    required this.encounter,
    required this.route,
    required this.tokens,
    required this.onTap,
  });

  final TrailEncounter encounter;
  final Route? route;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool wildlife = encounter.kind == EncounterKind.wildlife;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: 0.75,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.bgElevated,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: tokens.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    wildlife ? LucideIcons.eye : LucideIcons.mountain,
                    size: 14,
                    color: tokens.inkMuted,
                  ),
                  const Spacer(),
                  Icon(LucideIcons.lock, size: 14, color: tokens.inkMuted),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                wildlife
                    ? l10n.collectionEncounterNotMetWildlife
                    : l10n.collectionEncounterNotMetVista,
                style: AppTextStyles.editorial(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                l10n.collectionEncounterUnlockHint(
                  route?.name ?? l10n.collectionFallbackTrail,
                  encounter.milestoneName,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 10,
                  height: 1.4,
                  color: tokens.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `b` 是否晚于 `a`（ISO 串可直接比较；解析失败时按字符串比较兜底）。
bool _isLater(String a, String b) {
  final DateTime? left = DateTime.tryParse(a);
  final DateTime? right = DateTime.tryParse(b);
  if (left != null && right != null) return left.isAfter(right);
  return a.compareTo(b) > 0;
}
