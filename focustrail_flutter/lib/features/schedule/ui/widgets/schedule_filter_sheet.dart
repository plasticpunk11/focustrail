import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../domain/services/schedule_stats.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_view_controller.dart';
import '../schedule_l10n.dart';
import '../theme/schedule_palette.dart';
import 'schedule_tag_manager_sheet.dart';

/// 筛选与视图工具：搜索、分类筛选、本周期统计。
class ScheduleFilterSheet extends ConsumerStatefulWidget {
  const ScheduleFilterSheet({super.key});

  static Future<void> show(BuildContext context) => showAppSheet<void>(
    context,
    builder: (BuildContext sheetContext) => const ScheduleFilterSheet(),
  );

  @override
  ConsumerState<ScheduleFilterSheet> createState() =>
      _ScheduleFilterSheetState();
}

class _ScheduleFilterSheetState extends ConsumerState<ScheduleFilterSheet> {
  late final TextEditingController _query = TextEditingController(
    text: ref.read(scheduleViewProvider).query,
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScheduleViewController controller = ref.read(
      scheduleViewProvider.notifier,
    );
    final ScheduleViewState view = ref.watch(scheduleViewProvider);
    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final List<PlanOccurrence> occurrences = ref.watch(
      scheduleVisibleOccurrencesProvider,
    );
    final SchedulePeriodStats stats = computePeriodStats(occurrences);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.scheduleFilterTitle,
                style: AppTextStyles.editorial(
                  size: 19,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 30,
                height: 30,
                child: AppIcon(
                  const KubaiLineIcon(KubaiLineIcons.x),
                  size: 17,
                  color: tokens.inkSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            KubaiDuotoneIcon(
              KubaiDuotoneIcons.search,
              size: 15,
              color: tokens.textMuted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppInput(
                controller: _query,
                placeholder: l10n.scheduleFilterSearchPlaceholder,
                label: l10n.scheduleFilterSearchLabel,
                onChanged: (String value) {
                  controller.setQuery(value);
                  setState(() {});
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Text(
              l10n.scheduleFilterByTag,
              style: AppTextStyles.sans(
                size: 11,
                weight: FontWeight.w600,
                color: tokens.textMuted,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
                ScheduleTagManagerSheet.show(context);
              },
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: <Widget>[
                  KubaiDuotoneIcon(
                    KubaiDuotoneIcons.tags,
                    size: 13,
                    color: tokens.inkSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.scheduleFilterManageTags,
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            _FilterChip(
              label: l10n.commonAll,
              selected: view.tagFilter.isEmpty,
              tokens: tokens,
              onTap: () => controller.clearFilters(),
            ),
            for (final FocusTag tag in tags)
              _FilterChip(
                label: tag.name,
                selected: view.tagFilter.contains(tag.id),
                dot: scheduleTagTheme(context, tag.colorKey).dot,
                tokens: tokens,
                onTap: () => controller.toggleTag(tag.id),
              ),
          ],
        ),
        const SizedBox(height: 18),
        _StatsCard(stats: stats, tokens: tokens),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                label: l10n.scheduleFilterClear,
                variant: AppButtonVariant.ghost,
                height: 42,
                onPressed: () {
                  _query.clear();
                  controller.clearFilters();
                  setState(() {});
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                label: l10n.scheduleFilterDone,
                height: 42,
                labelColor: tokens.ctaInk,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats, required this.tokens});

  final SchedulePeriodStats stats;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double ratio = stats.total == 0 ? 0 : stats.completed / stats.total;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: tokens.bgCanvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.scheduleFilterCompletedThisPeriod,
                style: AppTextStyles.sans(
                  size: 10.5,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${stats.completed}',
                style: AppTextStyles.sans(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              Text(
                ' / ${stats.total}',
                style: AppTextStyles.mono(size: 10.5, color: tokens.textMuted),
              ),
              const Spacer(),
              Text(
                l10n.scheduleFilterScheduledPrefix,
                style: AppTextStyles.sans(
                  size: 10.5,
                  color: tokens.inkSecondary,
                ),
              ),
              Text(
                scheduleDurationLabel(l10n, stats.scheduledMinutes),
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 2,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: ColoredBox(
                      color: tokens.inkPrimary.withValues(alpha: 0.08),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0, 1),
                    heightFactor: 1,
                    child: ColoredBox(
                      color: tokens.inkPrimary.withValues(alpha: 0.75),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
    this.dot,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? tokens.ctaBg : tokens.hairline,
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (dot != null) ...<Widget>[
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w500,
                color: selected ? tokens.ctaInk : tokens.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
