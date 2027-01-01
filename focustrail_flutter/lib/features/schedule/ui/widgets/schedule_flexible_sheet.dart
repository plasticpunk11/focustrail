import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/clock.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../domain/models/schedule_date.dart';
import '../../../../domain/services/occurrence_packing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_actions.dart';
import '../../controller/schedule_view_controller.dart';
import '../schedule_l10n.dart';
import '../theme/schedule_palette.dart';
import 'schedule_editor_sheet.dart';

/// 当日弹性待办抽屉：完成、排入空档、顺延明天、编辑。
class ScheduleFlexibleSheet extends ConsumerWidget {
  const ScheduleFlexibleSheet({super.key, required this.date});

  final DateTime date;

  static Future<void> show(BuildContext context, {required DateTime date}) =>
      showAppSheet<void>(
        context,
        builder: (BuildContext sheetContext) =>
            ScheduleFlexibleSheet(date: date),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = ref.watch(clockProvider)();
    final List<PlanOccurrence> day = ref.watch(
      scheduleDayOccurrencesProvider(date),
    );
    final Map<String, FocusTag> tags = <String, FocusTag>{
      for (final FocusTag tag
          in ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[])
        tag.id: tag,
    };
    final List<PlanOccurrence> flexible = day
        .where((PlanOccurrence occurrence) => occurrence.isFlexible)
        .toList(growable: false);
    final List<PlanOccurrence> timed = day
        .where((PlanOccurrence occurrence) => occurrence.startMinute != null)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.scheduleFlexibleTitle,
          style: AppTextStyles.editorial(
            size: 20,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.scheduleFlexibleSubtitle(
            date,
            scheduleWeekdayLabel(l10n, date.weekday),
          ),
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.scheduleFlexibleProgress(
            flexible.where((PlanOccurrence o) => o.isCompleted).length,
            flexible.length,
          ),
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
        ),
        const SizedBox(height: 12),
        if (flexible.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tokens.hairline, width: 0.8),
            ),
            child: Row(
              children: <Widget>[
                KubaiDuotoneIcon(
                  KubaiDuotoneIcons.inbox,
                  size: 18,
                  color: tokens.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.scheduleFlexibleEmpty,
                    style: AppTextStyles.sans(
                      size: 12,
                      color: tokens.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        for (final PlanOccurrence occurrence in flexible)
          _FlexibleRow(
            occurrence: occurrence,
            tag: tags[occurrence.tagId],
            tokens: tokens,
            onToggle: () => setOccurrenceCompleted(
              ref,
              occurrence,
              !occurrence.isCompleted,
            ),
            onEdit: () {
              Navigator.of(context).pop();
              ScheduleEditorSheet.show(context, occurrence: occurrence);
            },
            onSchedule: () {
              final List<FreeSlot> slots = findAvailableSlots(
                dayOccurrences: timed,
                desiredDurationMinutes: occurrence.durationMinutes,
                now: isSameDate(date, now) ? now : null,
                limit: 1,
              );
              if (slots.isEmpty) {
                Navigator.of(context).pop();
                ScheduleEditorSheet.show(context, occurrence: occurrence);
                return;
              }
              Navigator.of(context).pop();
              moveScheduleOccurrence(
                ref,
                occurrence,
                date: date,
                startMinute: slots.first.startMinute,
                scope: ScheduleApplyScope.single,
              );
            },
            onTomorrow: () {
              Navigator.of(context).pop();
              moveScheduleOccurrence(
                ref,
                occurrence,
                date: addDays(date, 1),
                scope: ScheduleApplyScope.single,
              );
            },
          ),
        const SizedBox(height: 10),
        AppButton(
          label: l10n.scheduleFlexibleAdd,
          icon: KubaiLineIcon(
            KubaiLineIcons.plus,
            size: 15,
            color: tokens.ctaInk,
          ),
          labelColor: tokens.ctaInk,
          height: 44,
          expand: true,
          onPressed: () {
            Navigator.of(context).pop();
            ScheduleEditorSheet.show(context, date: date, flexible: true);
          },
        ),
      ],
    );
  }
}

class _FlexibleRow extends StatelessWidget {
  const _FlexibleRow({
    required this.occurrence,
    required this.tag,
    required this.tokens,
    required this.onToggle,
    required this.onEdit,
    required this.onSchedule,
    required this.onTomorrow,
  });

  final PlanOccurrence occurrence;
  final FocusTag? tag;
  final DesignTokens tokens;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onSchedule;
  final VoidCallback onTomorrow;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color dot = scheduleTagTheme(
      context,
      tag?.colorKey ?? TagColorKey.obsidian,
    ).dot;
    final bool done = occurrence.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: tokens.hairline, width: 0.8),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: onToggle,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done ? tokens.ctaBg : null,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: done
                          ? tokens.ctaBg
                          : tokens.inkPrimary.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: done
                      ? KubaiLineIcon(
                          KubaiLineIcons.check,
                          size: 10,
                          color: tokens.ctaInk,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 9),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: GestureDetector(
                  onTap: onEdit,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    occurrence.titleFor(
                      tag?.name,
                      fallback: l10n.scheduleUntitled,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(
                      size: 13,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ),
              Text(
                tag?.name ?? l10n.scheduleFlexibleFallbackTag,
                style: AppTextStyles.sans(size: 10.5, color: tokens.textMuted),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '·',
                  style: AppTextStyles.sans(
                    size: 10.5,
                    color: tokens.textMuted,
                  ),
                ),
              ),
              Text(
                scheduleDurationShort(l10n, occurrence.durationMinutes),
                style: AppTextStyles.mono(size: 9.5, color: tokens.textMuted),
              ),
            ],
          ),
          if (!done)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 29),
              child: Row(
                children: <Widget>[
                  _MiniAction(
                    label: l10n.scheduleFlexibleScheduleIntoGap,
                    tokens: tokens,
                    onTap: onSchedule,
                  ),
                  const SizedBox(width: 6),
                  _MiniAction(
                    label: l10n.scheduleFlexibleMoveTomorrow,
                    tokens: tokens,
                    onTap: onTomorrow,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.label,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tokens.hairline, width: 0.8),
        ),
        child: Text(
          label,
          style: AppTextStyles.sans(
            size: 10.5,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}
