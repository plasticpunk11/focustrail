import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/l10n/app_locale.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/overlay/overlay_api.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_action_surface.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../core/widgets/app_surface.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/cozy_diary_entry.dart';
import '../../../domain/models/journal_entry.dart';
import '../../../domain/models/route.dart';
import '../../../domain/services/cozy_diary_feed.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cabin/ui/journal_presets.dart';
import 'cozy_diary_l10n.dart';

/// 生活日记：列表、心情筛选、新建、编辑与删除。
class CozyDiaryView extends ConsumerStatefulWidget {
  const CozyDiaryView({super.key, this.initialTrailEntryId});

  /// 可选：从基地最近手账直接展开指定山行日记。
  final String? initialTrailEntryId;

  @override
  ConsumerState<CozyDiaryView> createState() => _CozyDiaryViewState();
}

class _CozyDiaryViewState extends ConsumerState<CozyDiaryView> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _content = TextEditingController();

  /// 「全部」是逻辑哨兵，不是可展示值；展示走 [AppLocalizations]。
  static const String _allMoods = 'all';

  String _mood = _allMoods;
  String _editorMood = kCozyDiaryMoods.first;
  String _routeFilter = 'all';
  CozyDiarySourceFilter _source = CozyDiarySourceFilter.all;
  CozyDiaryEntry? _editingEntry;
  JournalEntry? _readingTrailEntry;
  bool _editing = false;
  bool _busy = false;
  bool _initialEntryResolved = false;

  /// 月日 + 时分；骨架与语言无关，由 intl 按 `localeName` 渲染。
  DateFormat _dateFormatFor(AppLocalizations l10n) =>
      DateFormat.MMMd(l10n.localeName).add_Hm();

  /// 心境筛选标签：`all` 哨兵走「全部」，其余按存储值映射到 ARB。
  String _moodFilterLabel(AppLocalizations l10n, String mood) =>
      mood == _allMoods ? l10n.cozyDiaryFilterAll : cozyMoodLabel(l10n, mood);

  void _resolveInitialEntry(AsyncValue<List<JournalEntry>> trailAsync) {
    if (_initialEntryResolved || widget.initialTrailEntryId == null) return;
    final List<JournalEntry>? entries = trailAsync.valueOrNull;
    if (entries == null && !trailAsync.hasError) return;
    _initialEntryResolved = true;
    final String id = widget.initialTrailEntryId!;
    for (final JournalEntry entry in entries ?? const <JournalEntry>[]) {
      if (entry.id == id) {
        _readingTrailEntry = entry;
        break;
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<CozyDiaryEntry>> cozyAsync = ref.watch(
      cozyDiaryEntriesProvider,
    );
    final AsyncValue<List<JournalEntry>> trailAsync = ref.watch(
      journalEntriesProvider,
    );
    _resolveInitialEntry(trailAsync);
    final AsyncValue<TrailCatalog> catalogAsync = ref.watch(catalogProvider);
    final TrailCatalog? catalog = catalogAsync.valueOrNull;

    if (_readingTrailEntry != null) {
      return _buildTrailDetail(_readingTrailEntry!, catalog);
    }

    if (_editing) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (!didPop) _cancelEdit();
        },
        child: _buildEditor(),
      );
    }

    final List<CozyDiaryFeedItem> feed = buildCozyDiaryFeed(
      cozyEntries: cozyAsync.valueOrNull ?? const <CozyDiaryEntry>[],
      trailEntries: trailAsync.valueOrNull ?? const <JournalEntry>[],
    );
    final ({int cozy, int trail}) counts = countCozyDiaryFeed(feed);
    List<CozyDiaryFeedItem> filtered = filterCozyDiaryFeed(
      items: feed,
      source: _source,
    );
    if (_source == CozyDiarySourceFilter.cozy && _mood != _allMoods) {
      filtered = filtered
          .where((CozyDiaryFeedItem item) => item.mood == _mood)
          .toList();
    }
    if (_source == CozyDiarySourceFilter.trail && _routeFilter != 'all') {
      filtered = filtered
          .where((CozyDiaryFeedItem item) => item.routeId == _routeFilter)
          .toList();
    }

    final bool needsCatalog = _source != CozyDiarySourceFilter.cozy;
    final bool loading =
        cozyAsync.isLoading ||
        trailAsync.isLoading ||
        (needsCatalog && catalogAsync.isLoading);
    final bool failed =
        cozyAsync.hasError ||
        trailAsync.hasError ||
        (needsCatalog && catalogAsync.hasError);

    return FullscreenPage(
      title: l10n.cozyDiaryTitle,
      subtitle: l10n.cozyDiarySubtitle,
      onClose: _close,
      bottomBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: AppButton(
          key: const ValueKey<String>('add-diary'),
          label: l10n.cozyDiaryWriteNew,
          icon: const Icon(LucideIcons.plus, size: 18),
          expand: true,
          onPressed: () => _startEdit(null),
        ),
      ),
      child: loading
          ? const Center(child: AppSpinner(size: 24))
          : failed
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(l10n.cozyDiaryLoadFailed),
                  const SizedBox(height: 12),
                  AppButton(
                    label: l10n.commonRetry,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      ref.invalidate(cozyDiaryEntriesProvider);
                      ref.invalidate(journalEntriesProvider);
                      ref.invalidate(catalogProvider);
                    },
                  ),
                ],
              ),
            )
          : Column(
              children: <Widget>[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    children: <Widget>[
                      _sourceButton(
                        l10n.commonAll,
                        'all',
                        CozyDiarySourceFilter.all,
                        '${counts.cozy + counts.trail}',
                      ),
                      _sourceButton(
                        l10n.cozyDiaryTitle,
                        'cozy',
                        CozyDiarySourceFilter.cozy,
                        '${counts.cozy}',
                      ),
                      _sourceButton(
                        l10n.cozyDiaryTrail,
                        'trail',
                        CozyDiarySourceFilter.trail,
                        '${counts.trail}',
                      ),
                    ],
                  ),
                ),
                if (_source == CozyDiarySourceFilter.cozy)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Row(
                      children: <Widget>[
                        for (final String mood in <String>[
                          _allMoods,
                          ...kCozyDiaryMoods,
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: AppButton(
                              key: ValueKey<String>(
                                'diary-filter-${_moodFilterLabel(l10n, mood)}',
                              ),
                              label: _moodFilterLabel(l10n, mood),
                              height: 40,
                              variant: _mood == mood
                                  ? AppButtonVariant.primary
                                  : AppButtonVariant.outline,
                              onPressed: () => setState(() => _mood = mood),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (_source == CozyDiarySourceFilter.trail)
                  _buildTrailRouteFilter(catalog, trailAsync.valueOrNull),
                Expanded(
                  child: filtered.isEmpty
                      ? _EmptyDiary(
                          source: _source,
                          onAdd: () => _startEdit(null),
                        )
                      : ListView.separated(
                          key: const ValueKey<String>('diary-list'),
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (BuildContext context, int index) =>
                              _buildFeedCard(filtered[index], catalog),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _sourceButton(
    String label,
    String key,
    CozyDiarySourceFilter value,
    String count,
  ) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: AppButton(
      key: ValueKey<String>('diary-source-$key'),
      label: '$label $count',
      height: 40,
      variant: _source == value
          ? AppButtonVariant.primary
          : AppButtonVariant.outline,
      onPressed: () => setState(() {
        _source = value;
        _mood = _allMoods;
        _routeFilter = 'all';
      }),
    ),
  );

  Widget _buildTrailRouteFilter(
    TrailCatalog? catalog,
    List<JournalEntry>? entries,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<String> routeIds = <String>{
      for (final JournalEntry entry in entries ?? const <JournalEntry>[])
        entry.routeId,
    };
    final List<Route> routes = <Route>[
      for (final Route route in catalog?.routes ?? const <Route>[])
        if (routeIds.contains(route.id)) route,
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: AppButton(
              key: const ValueKey<String>('diary-route-all'),
              label: l10n.cozyDiaryAllRoutes,
              height: 40,
              variant: _routeFilter == 'all'
                  ? AppButtonVariant.primary
                  : AppButtonVariant.outline,
              onPressed: () => setState(() => _routeFilter = 'all'),
            ),
          ),
          for (final Route route in routes)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AppButton(
                key: ValueKey<String>('diary-route-${route.id}'),
                label: route.name,
                height: 40,
                variant: _routeFilter == route.id
                    ? AppButtonVariant.primary
                    : AppButtonVariant.outline,
                onPressed: () => setState(() => _routeFilter = route.id),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeedCard(CozyDiaryFeedItem item, TrailCatalog? catalog) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateFormat dateFormat = _dateFormatFor(l10n);
    if (item.source == CozyDiarySource.cozy) {
      final CozyDiaryEntry entry = item.cozyEntry!;
      final String title = displayCozyDiaryTitle(l10n, entry.title);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: AppActionSurface(
              key: ValueKey<String>('diary-card-cozy-${entry.id}'),
              semanticsLabel: l10n.cozyDiaryCozyCardSemantics(
                title,
                cozyMoodLabel(l10n, entry.mood),
              ),
              onTap: () => _startEdit(entry),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        _MoodBadge(label: cozyMoodLabel(l10n, entry.mood)),
                        const SizedBox(width: 6),
                        const _SourceBadge(source: CozyDiarySource.cozy),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            dateFormat.format(entry.createdAt),
                            textAlign: TextAlign.right,
                            style: AppTextStyles.sans(
                              size: 11,
                              color: context.tokens.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 16,
                        weight: FontWeight.w600,
                        color: context.tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.content,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 14,
                        color: context.tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppIconButton(
            key: ValueKey<String>('diary-delete-cozy-${entry.id}'),
            icon: LucideIcons.trash2,
            label: l10n.cozyDiaryDeleteLabel(title),
            variant: AppIconButtonVariant.ghost,
            onPressed: () => _delete(entry),
          ),
        ],
      );
    }

    final JournalEntry entry = item.journalEntry!;
    final Route? route = catalog?.routeById(entry.routeId);
    return AppActionSurface(
      key: ValueKey<String>('trail-diary-card-${entry.id}'),
      semanticsLabel: l10n.cozyDiaryTrailCardSemantics(
        entry.title,
        journalMoodLabel(l10n, entry.mood),
      ),
      onTap: () => setState(() => _readingTrailEntry = entry),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const _SourceBadge(source: CozyDiarySource.trail),
                const SizedBox(width: 6),
                _MoodBadge(label: journalMoodLabel(l10n, entry.mood)),
                const Spacer(),
                Flexible(
                  child: Text(
                    item.hasValidCreatedAt
                        ? dateFormat.format(item.createdAt)
                        : l10n.cozyDiaryDateUnknown,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.sans(
                      size: 11,
                      color: context.tokens.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              entry.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 16,
                weight: FontWeight.w600,
                color: context.tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${route?.name ?? entry.routeId} · '
              '${journalWeatherLabel(l10n, entry.weather)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 12,
                color: context.tokens.inkMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              entry.content,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sans(
                size: 14,
                color: context.tokens.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrailDetail(JournalEntry entry, TrailCatalog? catalog) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Route? route = catalog?.routeById(entry.routeId);
    final DateTime? createdAt = DateTime.tryParse(entry.createdAt)?.toLocal();
    return FullscreenPage(
      title: l10n.cozyDiaryTrail,
      subtitle: route?.name ?? entry.routeId,
      onClose: () => setState(() => _readingTrailEntry = null),
      child: ListView(
        key: const ValueKey<String>('trail-diary-detail'),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Text(
            entry.title,
            style: AppTextStyles.editorial(
              size: 24,
              weight: FontWeight.w600,
              color: context.tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${createdAt == null ? l10n.cozyDiaryDateUnknown : _dateFormatFor(l10n).format(createdAt)}'
            ' · ${journalMoodLabel(l10n, entry.mood)}'
            ' · ${journalWeatherLabel(l10n, entry.weather)}',
            style: AppTextStyles.sans(size: 12, color: context.tokens.inkMuted),
          ),
          const SizedBox(height: 20),
          Text(
            entry.content,
            style: AppTextStyles.sans(
              size: 15,
              height: 1.7,
              color: context.tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 24),
          AppSurface(
            child: Row(
              children: <Widget>[
                const Icon(LucideIcons.lock, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.cozyDiaryReadOnlyNote,
                    style: AppTextStyles.sans(
                      size: 13,
                      color: context.tokens.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditor() {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return FullscreenPage(
      title: _editingEntry == null
          ? l10n.cozyDiaryNewTitle
          : l10n.cozyDiaryEditTitle,
      subtitle: l10n.cozyDiaryEditorSubtitle,
      onClose: _cancelEdit,
      child: ListView(
        key: const ValueKey<String>('diary-editor'),
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String mood in kCozyDiaryMoods)
                AppButton(
                  key: ValueKey<String>(
                    'diary-mood-${_moodFilterLabel(l10n, mood)}',
                  ),
                  label: _moodFilterLabel(l10n, mood),
                  height: 40,
                  variant: _editorMood == mood
                      ? AppButtonVariant.primary
                      : AppButtonVariant.outline,
                  onPressed: () => setState(() => _editorMood = mood),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AppInput(
            key: const ValueKey<String>('diary-title-input'),
            controller: _title,
            label: l10n.cozyDiaryFieldTitle,
            placeholder: l10n.cozyDiaryTitlePlaceholder,
            maxLength: 60,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          AppInput(
            key: const ValueKey<String>('diary-content-input'),
            controller: _content,
            label: l10n.cozyDiaryFieldContent,
            placeholder: l10n.cozyDiaryContentPlaceholder,
            maxLines: 6,
            maxLength: 5000,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          AppButton(
            key: const ValueKey<String>('diary-save'),
            label: l10n.cozyDiarySave,
            expand: true,
            isBusy: _busy,
            onPressed: _content.text.trim().isEmpty ? null : _save,
          ),
          const SizedBox(height: 8),
          AppButton(
            label: l10n.commonCancel,
            variant: AppButtonVariant.outline,
            expand: true,
            onPressed: _busy ? null : _cancelEdit,
          ),
          if (_content.text.trim().isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.cozyDiarySaveHint,
                style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
              ),
            ),
        ],
      ),
    );
  }

  void _startEdit(CozyDiaryEntry? entry) {
    _editingEntry = entry;
    _editorMood = entry?.mood ?? kCozyDiaryMoods.first;
    _title.text = entry?.title ?? '';
    _content.text = entry?.content ?? '';
    setState(() => _editing = true);
  }

  void _cancelEdit() {
    if (_busy) return;
    setState(() {
      _editing = false;
      _editingEntry = null;
    });
  }

  Future<void> _save() async {
    if (_busy || _content.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(cozyRoomStoreProvider)
          .saveDiary(
            id: _editingEntry?.id,
            title: _title.text,
            content: _content.text,
            mood: _editorMood,
          );
      if (!mounted) return;
      final AppLocalizations l10n = AppLocalizations.of(context);
      showAppToast(
        context,
        message: _editingEntry == null
            ? l10n.cozyDiarySavedToast
            : l10n.cozyDiaryUpdatedToast,
      );
      setState(() {
        _editing = false;
        _editingEntry = null;
      });
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: AppLocalizations.of(context).cozyDiarySaveFailedToast,
          destructive: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(CozyDiaryEntry entry) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.cozyDiaryDeleteConfirmTitle,
      message: l10n.cozyDiaryDeleteConfirmBody(entry.title),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(cozyRoomStoreProvider).deleteDiary(entry.id);
      if (!mounted) return;
      showAppToast(context, message: l10n.cozyDiaryDeletedToast);
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: l10n.cozyDiaryDeleteFailedToast,
          destructive: true,
        );
      }
    }
  }

  void _close() {
    ref.read(overlayAPIProvider).closeIfContains<CozyDiaryOverlay>();
  }
}

class _MoodBadge extends StatelessWidget {
  const _MoodBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.sans(size: 11, color: tokens.inkPrimary),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.source});

  final CozyDiarySource source;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool cozy = source == CozyDiarySource.cozy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: cozy ? tokens.ctaBg : tokens.bgElevated,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        cozy ? l10n.cozyDiaryTitle : l10n.cozyDiaryTrail,
        style: AppTextStyles.sans(
          size: 11,
          weight: FontWeight.w600,
          color: cozy ? tokens.ctaInk : tokens.inkPrimary,
        ),
      ),
    );
  }
}

class _EmptyDiary extends StatelessWidget {
  const _EmptyDiary({required this.source, required this.onAdd});

  final CozyDiarySourceFilter source;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool trailOnly = source == CozyDiarySourceFilter.trail;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(LucideIcons.bookOpen, size: 48),
          const SizedBox(height: 12),
          Text(
            trailOnly
                ? l10n.cozyDiaryEmptyTrailTitle
                : l10n.cozyDiaryEmptyTitle,
            style: AppTextStyles.sans(size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            trailOnly ? l10n.cozyDiaryEmptyTrailBody : l10n.cozyDiaryEmptyBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 13,
              color: context.tokens.inkSecondary,
            ),
          ),
          if (!trailOnly) ...<Widget>[
            const SizedBox(height: 16),
            AppButton(
              label: l10n.cozyDiaryWriteShort,
              variant: AppButtonVariant.outline,
              onPressed: onAdd,
            ),
          ],
        ],
      ),
    );
  }
}
