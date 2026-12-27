import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/world_now.dart';
import '../../../domain/models/world_postcard_record.dart';
import '../../../domain/services/world_now_engine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/painting/export.dart';
import '../../../shared/painting/poster_actions.dart';
import '../../../shared/painting/world_postcard_painter.dart';

typedef WorldMailboxPostcardRenderer =
    Future<Uint8List> Function({
      required WorldPostcardData data,
      required WorldNowCatalog catalog,
      required Route route,
      String? backNote,
      AppLocalizations? l10n,
      bool landscape,
    });

/// 世界明信片渲染入口（测试可覆盖为轻量渲染器）。
final Provider<WorldMailboxPostcardRenderer>
worldMailboxPostcardRendererProvider = Provider<WorldMailboxPostcardRenderer>(
  (Ref ref) => renderWorldPostcardPng,
);

/// 世界信箱：已收到的世界明信片列表 / 详情 / 寄语编辑 / 保存分享删除。
class WorldMailboxView extends ConsumerStatefulWidget {
  const WorldMailboxView({super.key});

  @override
  ConsumerState<WorldMailboxView> createState() => _WorldMailboxViewState();
}

class _WorldMailboxViewState extends ConsumerState<WorldMailboxView> {
  WorldPostcardRecord? _selected;
  String _placeFilter = '';
  String _seasonFilter = '';
  bool _landscape = false;
  int _chipOffset = 0;
  final TextEditingController _noteController = TextEditingController();
  late final PosterActions _actions;

  @override
  void initState() {
    super.initState();
    _actions = PosterActions(
      fileNameBase: 'focustrail-world-mailbox',
      specBuilder: _posterSpec,
      onStateChanged: () {
        if (mounted) setState(() {});
      },
      isMounted: () => mounted,
      showMessage: (String message, {bool destructive = false}) {
        if (mounted) {
          showAppToast(context, message: message, destructive: destructive);
        }
      },
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<WorldPostcardRecord> records =
        ref.watch(worldPostcardsProvider).valueOrNull ??
        const <WorldPostcardRecord>[];
    final WorldPostcardRecord? selected = _selected;
    if (selected != null) {
      return _buildDetail(context, l10n, selected, records);
    }
    return _buildList(context, l10n, records);
  }

  Widget _buildList(
    BuildContext context,
    AppLocalizations l10n,
    List<WorldPostcardRecord> records,
  ) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final WorldNowCatalog worldNow = catalog?.worldNow ?? WorldNowCatalog.empty;
    final List<WorldPostcardRecord> filtered = records
        .where((WorldPostcardRecord r) {
          if (_placeFilter.isNotEmpty && r.placeId != _placeFilter) {
            return false;
          }
          if (_seasonFilter.isNotEmpty &&
              _seasonOf(r.createdAt) != _seasonFilter) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
    final Set<String> places = <String>{
      for (final WorldPostcardRecord r in records) r.placeId,
    };
    final Set<String> seasons = <String>{
      for (final WorldPostcardRecord r in records) _seasonOf(r.createdAt),
    };
    final Map<String, String> firstByPlace = <String, String>{};
    for (final WorldPostcardRecord r in records.reversed) {
      firstByPlace.putIfAbsent(r.placeId, () => r.id);
    }
    final int seasonCount = seasons.length;
    final Map<String, List<WorldPostcardRecord>> grouped =
        <String, List<WorldPostcardRecord>>{};
    for (final WorldPostcardRecord r in filtered) {
      grouped
          .putIfAbsent(_dateKey(r.createdAt), () => <WorldPostcardRecord>[])
          .add(r);
    }

    return FullscreenPage(
      title: l10n.worldMailboxTitle,
      subtitle: l10n.worldMailboxSubtitle(records.length),
      onClose: _close,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          _AchievementsRow(
            hasFirst: records.isNotEmpty,
            seasonCount: seasonCount,
          ),
          if (records.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            _FilterRow(
              label: l10n.worldMailboxFilterPlace,
              allLabel: l10n.worldMailboxFilterAll,
              selected: _placeFilter,
              options: <String, String>{
                for (final String id in places)
                  id: worldNow.placeById(id)?.name ?? id,
              },
              onSelected: (String value) =>
                  setState(() => _placeFilter = value),
            ),
            const SizedBox(height: 8),
            _FilterRow(
              label: l10n.worldMailboxFilterSeason,
              allLabel: l10n.worldMailboxFilterAll,
              selected: _seasonFilter,
              options: <String, String>{
                for (final String season in seasons)
                  season: _seasonLabel(l10n, season),
              },
              onSelected: (String value) =>
                  setState(() => _seasonFilter = value),
            ),
          ],
          const SizedBox(height: 14),
          if (records.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                l10n.worldMailboxEmpty,
                textAlign: TextAlign.center,
                style: AppTextStyles.sans(
                  size: 12.5,
                  height: 1.5,
                  color: tokens.inkMuted,
                ),
              ),
            )
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                l10n.worldMailboxEmpty,
                textAlign: TextAlign.center,
                style: AppTextStyles.sans(
                  size: 12.5,
                  height: 1.5,
                  color: tokens.inkMuted,
                ),
              ),
            )
          else
            for (final MapEntry<String, List<WorldPostcardRecord>> entry
                in grouped.entries) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 6),
                child: Text(
                  entry.key,
                  style: AppTextStyles.mono(size: 10.5, color: tokens.inkMuted),
                ),
              ),
              for (final WorldPostcardRecord record in entry.value) ...<Widget>[
                _PostcardRow(
                  record: record,
                  placeName:
                      worldNow.placeById(record.placeId)?.name ??
                      record.placeId,
                  first: firstByPlace[record.placeId] == record.id,
                  onTap: () => _openDetail(record),
                ),
                const SizedBox(height: 8),
              ],
            ],
        ],
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    AppLocalizations l10n,
    WorldPostcardRecord record,
    List<WorldPostcardRecord> records,
  ) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final WorldNowCatalog worldNow = catalog?.worldNow ?? WorldNowCatalog.empty;
    final String placeName =
        worldNow.placeById(record.placeId)?.name ?? record.placeId;
    final Uint8List? bytes = _actions.bytes;
    final List<String> chips = _chips(worldNow);
    return FullscreenPage(
      title: l10n.worldMailboxDetailTitle,
      subtitle: placeName,
      onClose: _backToList,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          if (bytes == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: AppSpinner(size: 22)),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                bytes,
                key: ValueKey<String>(
                  'world-mailbox-image-${_landscape ? 'landscape' : 'portrait'}',
                ),
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const Key('world-mailbox-portrait'),
                  label: l10n.worldMailboxPortrait,
                  variant: _landscape
                      ? AppButtonVariant.outline
                      : AppButtonVariant.primary,
                  height: 36,
                  onPressed: _actions.busy ? null : () => _setLandscape(false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  key: const Key('world-mailbox-landscape'),
                  label: l10n.worldMailboxLandscape,
                  variant: _landscape
                      ? AppButtonVariant.primary
                      : AppButtonVariant.outline,
                  height: 36,
                  onPressed: _actions.busy ? null : () => _setLandscape(true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.postcardBackTitle,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.postcardBackHint,
            style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
          ),
          const SizedBox(height: 8),
          if (chips.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final String chip in chips)
                  GestureDetector(
                    key: ValueKey<String>('world-mailbox-chip-$chip'),
                    onTap: _actions.busy
                        ? null
                        : () => _applyNote(record, chip),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.bgElevated,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: tokens.hairline),
                      ),
                      child: Text(
                        chip,
                        style: AppTextStyles.sans(
                          size: 10.5,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              AppButton(
                key: const Key('world-mailbox-shuffle'),
                label: l10n.postcardBackShuffle,
                variant: AppButtonVariant.ghost,
                height: 34,
                onPressed: _actions.busy
                    ? null
                    : () => setState(() => _chipOffset += 4),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AppInput(
            key: const Key('world-mailbox-note'),
            controller: _noteController,
            placeholder: l10n.postcardBackPlaceholder,
            label: l10n.postcardBackTitle,
            maxLines: 3,
            maxLength: 200,
            onChanged: (String value) => _applyNote(record, value),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const Key('world-mailbox-save'),
                  label: l10n.postcardSave,
                  isBusy: _actions.busy,
                  onPressed: _actions.busy ? null : () => _save(record),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  key: const Key('world-mailbox-share'),
                  label: l10n.postcardShare,
                  variant: AppButtonVariant.outline,
                  onPressed: _actions.busy ? null : _actions.share,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppButton(
            key: const Key('world-mailbox-delete'),
            label: l10n.worldMailboxDelete,
            variant: AppButtonVariant.ghost,
            onPressed: _actions.busy ? null : () => _delete(record),
          ),
        ],
      ),
    );
  }

  List<String> _chips(WorldNowCatalog worldNow) {
    final List<String> all = <String>[
      for (final WorldEncouragement item in worldNow.encouragements) item.text,
    ];
    if (all.isEmpty) return const <String>[];
    final int count = all.length < 4 ? all.length : 4;
    return <String>[
      for (int i = 0; i < count; i += 1) all[(_chipOffset + i) % all.length],
    ];
  }

  Future<void> _openDetail(WorldPostcardRecord record) async {
    setState(() {
      _selected = record;
      _landscape = false;
      _chipOffset = 0;
      _noteController.text = record.note ?? '';
    });
    await _actions.generate();
  }

  void _backToList() {
    _actions.close();
    setState(() => _selected = null);
  }

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<WorldMailboxOverlay>();
  }

  Future<void> _setLandscape(bool value) async {
    if (_landscape == value) return;
    setState(() => _landscape = value);
    if (_actions.bytes != null && !_actions.busy) {
      await _actions.generate();
    }
  }

  void _applyNote(WorldPostcardRecord record, String note) {
    final WorldPostcardRecord? selected = _selected;
    if (selected == null) return;
    if (_noteController.text != note) {
      _noteController.text = note;
    }
    final WorldPostcardRecord updated = selected.copyWith(note: note);
    setState(() => _selected = updated);
    unawaited(ref.read(worldPostcardStoreProvider).upsert(updated));
    if (_actions.bytes != null && !_actions.busy) {
      unawaited(_actions.generate());
    }
  }

  Future<void> _save(WorldPostcardRecord record) async {
    await _actions.save();
    if (!mounted) return;
    final WorldPostcardRecord? selected = _selected;
    if (selected == null) return;
    final WorldPostcardRecord saved = selected.copyWith(
      savedAt: DateTime.now().toUtc().toIso8601String(),
    );
    await ref.read(worldPostcardStoreProvider).upsert(saved);
    if (mounted) setState(() => _selected = saved);
  }

  Future<void> _delete(WorldPostcardRecord record) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.worldMailboxDeleteTitle,
      message: l10n.worldMailboxDeleteMessage,
      confirmLabel: l10n.worldMailboxDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(worldPostcardStoreProvider).delete(record.id);
    if (!mounted) return;
    _actions.close();
    setState(() => _selected = null);
  }

  PosterActionSpec _posterSpec() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WorldPostcardRecord? record = _selected;
    return PosterActionSpec(
      render: () async {
        final TrailCatalog? catalog = ref.read(catalogProvider).valueOrNull;
        if (catalog == null || record == null) {
          throw StateError('world mailbox unavailable'); // i18n-ignore: 内部异常消息
        }
        final Route? route = catalog.routeById(record.routeId);
        final WorldPostcardData? data = WorldNowEngine(
          catalog: catalog,
        ).postcardFromRecord(record, route: route);
        if (data == null || route == null) {
          throw StateError('world postcard unavailable'); // i18n-ignore: 内部异常消息
        }
        return ref.read(worldMailboxPostcardRendererProvider)(
          data: data,
          catalog: catalog.worldNow,
          route: route,
          backNote: _noteController.text.trim(),
          l10n: l10n,
          landscape: _landscape,
        );
      },
      messages: PosterMessages(
        generateFailed: (Object error) =>
            l10n.settlementPosterFailed(error.toString()),
        saveFailed: (Object error) => l10n.settlementSaveFailed(
          error is GalleryPermissionDenied
              ? l10n.galleryPermissionDenied
              : error.toString(),
        ),
        shareFailed: (Object error) =>
            l10n.settlementShareFailed(error.toString()),
        saved: l10n.worldMailboxSaved,
        shareText: l10n.worldMailboxShareText(
          record == null ? '' : _placeName(record.placeId),
        ),
      ),
    );
  }

  String _placeName(String placeId) {
    final TrailCatalog? catalog = ref.read(catalogProvider).valueOrNull;
    return catalog?.worldNow.placeById(placeId)?.name ?? placeId;
  }

  static String _dateKey(String iso) {
    final DateTime? parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    final DateTime local = parsed.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }

  static String _seasonOf(String iso) {
    final DateTime? parsed = DateTime.tryParse(iso);
    final int month = parsed?.toLocal().month ?? 1;
    if (month >= 3 && month <= 5) return 'spring';
    if (month >= 6 && month <= 8) return 'summer';
    if (month >= 9 && month <= 11) return 'autumn';
    return 'winter';
  }

  static String _seasonLabel(AppLocalizations l10n, String season) =>
      switch (season) {
        'spring' => l10n.worldMailboxSeasonSpring,
        'summer' => l10n.worldMailboxSeasonSummer,
        'autumn' => l10n.worldMailboxSeasonAutumn,
        _ => l10n.worldMailboxSeasonWinter,
      };
}

class _AchievementsRow extends StatelessWidget {
  const _AchievementsRow({required this.hasFirst, required this.seasonCount});

  final bool hasFirst;
  final int seasonCount;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        _Badge(
          icon: LucideIcons.mail,
          label: l10n.worldMailboxAchievementFirst,
          active: hasFirst,
          tokens: tokens,
        ),
        _Badge(
          icon: LucideIcons.sparkles,
          label: seasonCount >= 4
              ? l10n.worldMailboxAchievementSeasons
              : l10n.worldMailboxAchievementSeasonsProgress(seasonCount),
          active: seasonCount >= 4,
          tokens: tokens,
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.active,
    required this.tokens,
  });

  final IconData icon;
  final String label;
  final bool active;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? tokens.bgElevated : tokens.bgSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 12,
            color: active ? tokens.inkPrimary : tokens.inkMuted,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTextStyles.sans(
              size: 10.5,
              color: active ? tokens.inkPrimary : tokens.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.label,
    required this.allLabel,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String label;
  final String allLabel;
  final String selected;
  final Map<String, String> options;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
        ),
        const SizedBox(height: 5),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              _FilterChip(
                label: allLabel,
                selected: selected.isEmpty,
                onTap: () => onSelected(''),
              ),
              for (final MapEntry<String, String> entry in options.entries)
                _FilterChip(
                  label: entry.value,
                  selected: selected == entry.key,
                  onTap: () => onSelected(entry.key),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? tokens.inkPrimary : tokens.bgElevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? tokens.inkPrimary : tokens.hairline,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 11,
              color: selected ? tokens.bgSurface : tokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PostcardRow extends StatelessWidget {
  const _PostcardRow({
    required this.record,
    required this.placeName,
    required this.first,
    required this.onTap,
  });

  final WorldPostcardRecord record;
  final String placeName;
  final bool first;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      key: ValueKey<String>('world-mailbox-item-${record.id}'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tokens.bgElevated,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.hairline),
              ),
              child: Icon(LucideIcons.mail, size: 17, color: tokens.inkPrimary),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          placeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 13.5,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                      ),
                      if (first)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.bgElevated,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: tokens.hairline),
                          ),
                          child: Text(
                            l10n.worldMailboxFirstBadge,
                            style: AppTextStyles.sans(
                              size: 9.5,
                              color: tokens.inkSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    record.note == null || record.note!.isEmpty
                        ? l10n.postcardBackEmpty
                        : record.note!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(
                      size: 11.5,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(LucideIcons.chevronRight, size: 15, color: tokens.inkMuted),
          ],
        ),
      ),
    );
  }
}
