import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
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

/// 生活日记：列表、心情筛选、新建、编辑与删除。
class CozyDiaryView extends ConsumerStatefulWidget {
  const CozyDiaryView({super.key});

  @override
  ConsumerState<CozyDiaryView> createState() => _CozyDiaryViewState();
}

class _CozyDiaryViewState extends ConsumerState<CozyDiaryView> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _content = TextEditingController();
  final DateFormat _dateFormat = DateFormat('MM月dd日 HH:mm', 'zh_CN');

  String _mood = '全部';
  String _editorMood = '开心';
  String _routeFilter = 'all';
  CozyDiarySourceFilter _source = CozyDiarySourceFilter.all;
  CozyDiaryEntry? _editingEntry;
  JournalEntry? _readingTrailEntry;
  bool _editing = false;
  bool _busy = false;

  static const List<String> moods = <String>['开心', '平静', '灵感', '小确幸'];

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<CozyDiaryEntry>> cozyAsync = ref.watch(
      cozyDiaryEntriesProvider,
    );
    final AsyncValue<List<JournalEntry>> trailAsync = ref.watch(
      journalEntriesProvider,
    );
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
    if (_source == CozyDiarySourceFilter.cozy && _mood != '全部') {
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
      title: '生活日记',
      subtitle: '生活随记与山行日记 · 只读合并展示',
      onClose: _close,
      bottomBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: AppButton(
          key: const ValueKey<String>('add-diary'),
          label: '写一篇生活日记',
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
                  const Text('日记加载失败'),
                  const SizedBox(height: 12),
                  AppButton(
                    label: '重试',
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
                        '全部',
                        'all',
                        CozyDiarySourceFilter.all,
                        '${counts.cozy + counts.trail}',
                      ),
                      _sourceButton(
                        '生活日记',
                        'cozy',
                        CozyDiarySourceFilter.cozy,
                        '${counts.cozy}',
                      ),
                      _sourceButton(
                        '山行日记',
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
                        for (final String mood in <String>['全部', ...moods])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: AppButton(
                              key: ValueKey<String>('diary-filter-$mood'),
                              label: mood,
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
        _mood = '全部';
        _routeFilter = 'all';
      }),
    ),
  );

  Widget _buildTrailRouteFilter(
    TrailCatalog? catalog,
    List<JournalEntry>? entries,
  ) {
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
              label: '全部路线',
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
    if (item.source == CozyDiarySource.cozy) {
      final CozyDiaryEntry entry = item.cozyEntry!;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: AppActionSurface(
              key: ValueKey<String>('diary-card-cozy-${entry.id}'),
              semanticsLabel: '${entry.title}，${entry.mood}，编辑生活日记',
              onTap: () => _startEdit(entry),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        _MoodBadge(mood: entry.mood),
                        const SizedBox(width: 6),
                        const _SourceBadge(source: CozyDiarySource.cozy),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            _dateFormat.format(entry.createdAt),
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
            label: '删除${entry.title}',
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
      semanticsLabel: '${entry.title}，山行日记，${entry.mood}，只读',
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
                _MoodBadge(mood: entry.mood),
                const Spacer(),
                Flexible(
                  child: Text(
                    item.hasValidCreatedAt
                        ? _dateFormat.format(item.createdAt)
                        : '日期未知',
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
              '${route?.name ?? entry.routeId} · ${entry.weather}',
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
    final Route? route = catalog?.routeById(entry.routeId);
    final DateTime? createdAt = DateTime.tryParse(entry.createdAt)?.toLocal();
    return FullscreenPage(
      title: '山行日记',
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
            '${createdAt == null ? '日期未知' : _dateFormat.format(createdAt)} · ${entry.mood} · ${entry.weather}',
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
                    '山行日记为只读展示，请在山行日记原页面管理。',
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
    return FullscreenPage(
      title: _editingEntry == null ? '记一篇新日记' : '编辑日记',
      subtitle: '正文不能为空，标题留空会自动命名为“无题随记”',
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
              for (final String mood in moods)
                AppButton(
                  key: ValueKey<String>('diary-mood-$mood'),
                  label: mood,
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
            label: '标题',
            placeholder: '无题随记',
            maxLength: 60,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          AppInput(
            key: const ValueKey<String>('diary-content-input'),
            controller: _content,
            label: '今天发生了什么',
            placeholder: '写下此刻想留住的小事…',
            maxLines: 6,
            maxLength: 5000,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          AppButton(
            key: const ValueKey<String>('diary-save'),
            label: '保存日记',
            expand: true,
            isBusy: _busy,
            onPressed: _content.text.trim().isEmpty ? null : _save,
          ),
          const SizedBox(height: 8),
          AppButton(
            label: '取消',
            variant: AppButtonVariant.outline,
            expand: true,
            onPressed: _busy ? null : _cancelEdit,
          ),
          if (_content.text.trim().isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '请先写下正文再保存',
                style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
              ),
            ),
        ],
      ),
    );
  }

  void _startEdit(CozyDiaryEntry? entry) {
    _editingEntry = entry;
    _editorMood = entry?.mood ?? '开心';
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
      showAppToast(context, message: _editingEntry == null ? '日记已保存' : '日记已更新');
      setState(() {
        _editing = false;
        _editingEntry = null;
      });
    } catch (_) {
      if (mounted) {
        showAppToast(context, message: '保存失败，请重试', destructive: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(CozyDiaryEntry entry) async {
    final bool confirmed = await showAppConfirm(
      context: context,
      title: '删除这篇日记？',
      message: '“${entry.title}”删除后无法恢复。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(cozyRoomStoreProvider).deleteDiary(entry.id);
      if (!mounted) return;
      showAppToast(context, message: '日记已删除');
    } catch (_) {
      if (mounted) {
        showAppToast(context, message: '删除失败，请重试', destructive: true);
      }
    }
  }

  void _close() {
    ref.read(overlayAPIProvider).closeIfContains<CozyDiaryOverlay>();
  }
}

class _MoodBadge extends StatelessWidget {
  const _MoodBadge({required this.mood});

  final String mood;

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
        mood,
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
    final bool cozy = source == CozyDiarySource.cozy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: cozy ? tokens.ctaBg : tokens.bgElevated,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        cozy ? '生活日记' : '山行日记',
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
    final bool trailOnly = source == CozyDiarySourceFilter.trail;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(LucideIcons.bookOpen, size: 48),
          const SizedBox(height: 12),
          Text(
            trailOnly ? '还没有山行日记' : '这一栏还没有日记',
            style: AppTextStyles.sans(size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            trailOnly ? '在山行日记原页面记录专注旅程' : '写下今天发生在小屋的故事吧',
            textAlign: TextAlign.center,
            style: AppTextStyles.sans(
              size: 13,
              color: context.tokens.inkSecondary,
            ),
          ),
          if (!trailOnly) ...<Widget>[
            const SizedBox(height: 16),
            AppButton(
              label: '写日记',
              variant: AppButtonVariant.outline,
              onPressed: onAdd,
            ),
          ],
        ],
      ),
    );
  }
}
