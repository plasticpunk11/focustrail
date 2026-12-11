import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/feedback/toast.dart';
import '../../../../core/overlay/app_confirm.dart';
import '../../../../core/overlay/overlay_controller.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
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
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/cabin_mutations.dart';
import '../journal_presets.dart';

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
  String _mood = kMoodOptions.first;
  String _weather = kWeatherOptions.first;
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TrailCatalog? catalog = ref.watch(catalogProvider).valueOrNull;
    final List<JournalEntry> entries =
        ref.watch(journalEntriesProvider).valueOrNull ?? const <JournalEntry>[];

    if (catalog == null || catalog.routes.isEmpty) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const Center(child: AppSpinner(size: 20)),
      );
    }

    _routeId ??= catalog.routes.first.id;

    return FullscreenPage(
      title: l10n.cabinJournalTitleCount(entries.length),
      subtitle: l10n.cabinJournalSubtitle,
      onClose: _close,
      trailing: AppButton(
        label: _composing
            ? l10n.cabinJournalBackToRead
            : l10n.cabinJournalWriteNew,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        _fieldLabel(l10n.cabinFieldRoute, tokens),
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
        _fieldLabel(l10n.cabinFieldTitle, tokens),
        const SizedBox(height: 6),
        AppInput(
          controller: _title,
          placeholder: l10n.cabinJournalTitlePlaceholder,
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
                  _fieldLabel(l10n.cabinFieldMood, tokens),
                  const SizedBox(height: 6),
                  AppSelect<String>(
                    options: <String, String>{
                      for (final String mood in kMoodOptions)
                        mood: journalMoodLabel(l10n, mood),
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
                  _fieldLabel(l10n.cabinFieldWeather, tokens),
                  const SizedBox(height: 6),
                  AppSelect<String>(
                    options: <String, String>{
                      for (final String weather in kWeatherOptions)
                        weather: journalWeatherLabel(l10n, weather),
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
        _fieldLabel(l10n.cabinFieldBody, tokens),
        const SizedBox(height: 6),
        AppInput(
          controller: _content,
          placeholder: l10n.cabinJournalBodyPlaceholder,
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
          label: l10n.cabinJournalSave,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                label: l10n.cabinJournalAll,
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
                  l10n.cabinJournalEmptyTitle,
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w500,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.cabinJournalEmptyBody,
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
      setState(
        () => _error = AppLocalizations.of(context).cabinJournalValidation,
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(cabinMutationsProvider)
          .addJournal(
            routeId: _routeId!,
            title: title,
            content: content,
            mood: _mood,
            weather: _weather,
          );
      if (!mounted) return;
      _title.clear();
      _content.clear();
    } on Object {
      if (!mounted) return;
      setState(() {
        _error = AppLocalizations.of(context).commonSaveFailed;
      });
    } finally {
      // 无论成败都要复位 busy，否则保存按钮永久转圈（A3-cabin-01）。
      if (mounted) {
        setState(() {
          _saving = false;
          _composing = false;
        });
      }
    }
  }

  Future<void> _delete(String id) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 删除不可撤销：先确认（A3-cabin-04）。
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.cabinDeleteJournalTitle,
      message: l10n.cabinDeleteJournalMessage,
      confirmLabel: l10n.commonDelete,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(cabinMutationsProvider).deleteJournal(id);
    } on Object {
      if (!mounted) return;
      showAppToast(
        context,
        message: l10n.commonDeleteFailed,
        destructive: true,
      );
    }
  }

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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                      l10n.cabinJournalCardMeta(
                        _createdAtLabel(l10n, entry.createdAt),
                        journalMoodLabel(l10n, entry.mood),
                        journalWeatherLabel(l10n, entry.weather),
                      ),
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
                      l10n.cabinJournalRouteLink(route!.name),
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

/// 日记创建日期；无法解析的历史时间沿用旧行为只截取 ISO 前 10 位。
String _createdAtLabel(AppLocalizations l10n, String iso) {
  final DateTime? createdAt = DateTime.tryParse(iso)?.toLocal();
  if (createdAt == null) return iso.length >= 10 ? iso.substring(0, 10) : iso;
  return l10n.cabinJournalDate(createdAt);
}
