import 'dart:typed_data';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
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
import '../../../shared/painting/export.dart';
import '../../../shared/painting/postcard_painter.dart';
import '../controller/collection_controller.dart';
import 'widgets/encounter_postcard_card.dart';

/// 基地 · 奇遇明信片册（对齐 `CollectionModals.tsx` 的 `EncounterBookModal`）。
class EncounterBookView extends ConsumerStatefulWidget {
  const EncounterBookView({super.key});

  @override
  ConsumerState<EncounterBookView> createState() => _EncounterBookViewState();
}

class _EncounterBookViewState extends ConsumerState<EncounterBookView> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<UnlockedEncounter> unlocked =
        ref.watch(unlockedEncountersProvider).valueOrNull ??
        const <UnlockedEncounter>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final EncounterBookFilter filter = ref.watch(encounterBookFilterProvider);
    final String? selectedId = ref.watch(encounterSelectionProvider);

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    final Map<String, String> obtainedAt = <String, String>{
      for (final UnlockedEncounter item in unlocked)
        item.encounterId: item.obtainedAt,
    };
    TrailEncounter? selected;
    if (selectedId != null) {
      for (final TrailEncounter encounter in catalog.encounters) {
        if (encounter.id == selectedId) {
          selected = encounter;
          break;
        }
      }
    }

    return FullscreenPage(
      title: '奇遇明信片册 (${unlocked.length}/${catalog.encounters.length})',
      subtitle: '基地 · 明信片架',
      onClose: _close,
      trailing: selected == null
          ? null
          : AppButton(
              label: '保存明信片 PNG',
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
            label: '明信片筛选',
            expand: true,
            value: filter,
            options: <EncounterBookFilter, String>{
              for (final EncounterBookFilter item in EncounterBookFilter.values)
                item: item.label,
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
                  '暂无已解锁的明信片',
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '每次专注抵达路线沿途里程碑时，将自动收录野生物与山野风景明信片。',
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
                            onTap: () => ref
                                .read(encounterSelectionProvider.notifier)
                                .select(row[i].id),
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        Row(
          children: <Widget>[
            GestureDetector(
              onTap: () =>
                  ref.read(encounterSelectionProvider.notifier).select(null),
              behavior: HitTestBehavior.opaque,
              child: Text(
                '← 返回明信片架',
                style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _sharePostcard(
                encounter,
                route?.name ?? '山野路线',
                ref.read(settingsProvider).valueOrNull?.nickname ?? '山行者',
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
                      '分享',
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
                '查看对应路线：${route.name} →',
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
    try {
      final Uint8List bytes = await renderEncounterPostcardPng(
        encounter: encounter,
        routeName: catalog.routeById(encounter.routeId)?.name ?? '山野路线',
        nickname: nickname,
      );
      await savePngToGallery(bytes, name: 'focustrail-${encounter.id}');
      if (!mounted) return;
      _toast('已保存明信片到相册');
    } on GalleryPermissionDenied {
      if (mounted) _toast('未获得相册保存权限');
    } catch (error) {
      if (mounted) _toast('保存失败：$error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sharePostcard(
    TrailEncounter encounter,
    String routeName,
    String nickname,
  ) async {
    try {
      final Uint8List bytes = await renderEncounterPostcardPng(
        encounter: encounter,
        routeName: routeName,
        nickname: nickname,
      );
      await sharePng(
        bytes,
        name: 'focustrail-${encounter.id}',
        text: '${encounter.title} · ${encounter.subtitle}',
      );
    } catch (error) {
      if (mounted) _toast('分享失败：$error');
    }
  }

  void _toast(String message) {
    showAppToast(context, message: message);
  }

  void _close() {
    ref.read(overlayControllerProvider.notifier).closeIfContains<BookOverlay>();
    ref.read(encounterSelectionProvider.notifier).select(null);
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
                wildlife ? '未邂逅生灵' : '未邂逅胜景',
                style: AppTextStyles.editorial(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '抵达「${route?.name ?? '山路'} · ${encounter.milestoneName}」解锁',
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
