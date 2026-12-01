import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/overlay/overlay_controller.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_select.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/app_surface.dart';
import '../../../../core/widgets/fullscreen_page.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/journal_entry.dart';
import '../../../../domain/models/route.dart';

/// 表单校验错误文案颜色：来自主题 destructive，保持单一主题来源。
Color _formErrorColor(BuildContext context) =>
    ShadTheme.of(context).colorScheme.destructive;

/// 模态表单字段标签（原 ModalFieldLabel 的排版）。
Widget _fieldLabel(String text, DesignTokens tokens) => Text(
  text,
  style: AppTextStyles.sans(
    size: 12,
    weight: FontWeight.w500,
    color: tokens.inkMuted,
  ),
);

const List<String> kMoodPresets = <String>[
  '沉静心流',
  '充实舒展',
  '从容蓄力',
  '豁然开朗',
  '微倦扎营',
];

const List<String> kWeatherPresets = <String>[
  '晴朗微风',
  '山脊薄雾',
  '云海初开',
  '星夜清寒',
  '林间细雨',
];

/// 书桌 · 旅途日记本（对齐 `BaseModals.tsx` 的 `JournalModal`）。
class JournalModal extends ConsumerStatefulWidget {
  const JournalModal({super.key});

  @override
  ConsumerState<JournalModal> createState() => _JournalModalState();
}

class _JournalModalState extends ConsumerState<JournalModal> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _content = TextEditingController();
  bool _composing = false;
  String _routeFilter = 'all';
  String? _routeId;
  String _mood = kMoodPresets.first;
  String _weather = kWeatherPresets.first;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<JournalEntry> entries =
        ref.watch(journalEntriesProvider).valueOrNull ?? const <JournalEntry>[];

    if (catalog == null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    _routeId ??= catalog.routes.first.id;

    return FullscreenPage(
      title: '山行日记 (${entries.length})',
      subtitle: '书桌 · 旅途日记本',
      onClose: _close,
      trailing: AppButton(
        label: _composing ? '返回阅读' : '写一篇日记',
        variant: AppButtonVariant.outline,
        height: 40,
        icon: Icon(
          _composing ? LucideIcons.arrowLeft : LucideIcons.plus,
          size: 14,
        ),
        onPressed: () => setState(() {
          _composing = !_composing;
          _error = null;
        }),
      ),
      child: _composing
          ? _buildCompose(catalog)
          : _buildList(tokens, catalog, entries),
    );
  }

  Widget _buildCompose(TrailCatalog catalog) {
    final DesignTokens tokens = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        _fieldLabel('关联路线', tokens),
        const SizedBox(height: 6),
        AppSelect<String>(
          initialValue: _routeId,
          options: <String, String>{
            for (final Route route in catalog.routes)
              route.id: '${route.name} · ${route.region}',
          },
          onChanged: (String value) => setState(() => _routeId = value),
        ),
        const SizedBox(height: 16),
        _fieldLabel('日记标题', tokens),
        const SizedBox(height: 6),
        AppInput(
          controller: _title,
          placeholder: '例如：翻过山脊后的静谧黄昏',
          maxLength: 40,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _fieldLabel('心境', tokens),
                  const SizedBox(height: 6),
                  AppSelect<String>(
                    options: <String, String>{
                      for (final String mood in kMoodPresets) mood: mood,
                    },
                    initialValue: _mood,
                    onChanged: (String value) => setState(() => _mood = value),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _fieldLabel('天气', tokens),
                  const SizedBox(height: 6),
                  AppSelect<String>(
                    options: <String, String>{
                      for (final String weather in kWeatherPresets)
                        weather: weather,
                    },
                    initialValue: _weather,
                    onChanged: (String value) =>
                        setState(() => _weather = value),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _fieldLabel('日记正文', tokens),
        const SizedBox(height: 6),
        AppInput(
          controller: _content,
          placeholder: '写下这段专注旅程的心绪、断点时刻或灵感片段…',
          maxLength: 500,
          maxLines: 5,
        ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: AppTextStyles.sans(
              size: 12,
              color: _formErrorColor(context),
            ),
          ),
        ],
        const SizedBox(height: 20),
        AppButton(
          label: '合上日记本并保存',
          expand: true,
          isBusy: _saving,
          onPressed: _save,
        ),
      ],
    );
  }

  Widget _buildList(
    DesignTokens tokens,
    TrailCatalog catalog,
    List<JournalEntry> entries,
  ) {
    final Set<String> routeIdsWithEntries = <String>{
      for (final JournalEntry entry in entries) entry.routeId,
    };
    final List<Route> filterRoutes = catalog.routes
        .where((Route route) => routeIdsWithEntries.contains(route.id))
        .toList(growable: false);
    final List<JournalEntry> filtered = _routeFilter == 'all'
        ? entries
        : entries
              .where((JournalEntry entry) => entry.routeId == _routeFilter)
              .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              _FilterChip(
                label: '全部日记',
                selected: _routeFilter == 'all',
                tokens: tokens,
                onTap: () => setState(() => _routeFilter = 'all'),
              ),
              for (final Route route in filterRoutes)
                _FilterChip(
                  label: route.name,
                  selected: _routeFilter == route.id,
                  tokens: tokens,
                  onTap: () => setState(() => _routeFilter = route.id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          AppSurface(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: <Widget>[
                Icon(LucideIcons.bookOpen, size: 26, color: tokens.inkMuted),
                const SizedBox(height: 8),
                Text(
                  '书桌上还没有这一线的笔记',
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '点击右上角「写一篇日记」，记录每次专注走过的山路。',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                ),
              ],
            ),
          )
        else
          for (final JournalEntry entry in filtered) ...<Widget>[
            _JournalCard(
              entry: entry,
              route: catalog.routeById(entry.routeId),
              tokens: tokens,
              onDelete: () => _delete(entry.id),
              onOpenRoute: () {
                final Route? route = catalog.routeById(entry.routeId);
                if (route == null) return;
                _close();
                ref
                    .read(overlayControllerProvider.notifier)
                    .open(RouteDetailOverlay(routeId: route.id));
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    final String content = _content.text.trim();
    if (title.isEmpty || content.isEmpty) {
      setState(() => _error = '请填写日记标题和正文内容');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await ref
        .read(focusStoreProvider)
        .addJournalEntry(
          routeId: _routeId!,
          title: title,
          content: content,
          mood: _mood,
          weather: _weather,
        );
    if (!mounted) return;
    _title.clear();
    _content.clear();
    setState(() {
      _saving = false;
      _composing = false;
    });
  }

  Future<void> _delete(String id) =>
      ref.read(focusStoreProvider).deleteJournalEntry(id);

  void _close() {
    ref
        .read(overlayControllerProvider.notifier)
        .closeIfContains<BaseModalOverlay>();
  }
}

class _JournalCard extends StatelessWidget {
  const _JournalCard({
    required this.entry,
    required this.route,
    required this.tokens,
    required this.onDelete,
    required this.onOpenRoute,
  });

  final JournalEntry entry;
  final Route? route;
  final DesignTokens tokens;
  final VoidCallback onDelete;
  final VoidCallback onOpenRoute;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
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
                      '${formatDateZh(entry.createdAt)} · ${entry.mood} · '
                      '${entry.weather}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.title,
                      style: AppTextStyles.editorial(
                        size: 16,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tokens.hairline),
                  ),
                  child: Icon(
                    LucideIcons.trash2,
                    size: 16,
                    color: tokens.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.content,
            style: AppTextStyles.sans(
              size: 13,
              height: 1.65,
              color: tokens.inkSecondary,
            ),
          ),
          if (route != null) ...<Widget>[
            const SizedBox(height: 10),
            const AppSeparator(),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: GestureDetector(
                    onTap: onOpenRoute,
                    child: Text(
                      '路线：${route!.name} →',
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ),
                ),
                Text(
                  route!.region,
                  style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.ctaBg : tokens.bgSurface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? const Color(0x00000000) : tokens.hairline,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: selected ? FontWeight.w500 : FontWeight.w400,
              color: selected ? tokens.ctaInk : tokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
