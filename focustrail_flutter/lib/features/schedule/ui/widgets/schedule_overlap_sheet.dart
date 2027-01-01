import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_actions.dart';
import '../../controller/schedule_view_controller.dart';
import '../theme/schedule_palette.dart';
import 'schedule_editor_sheet.dart';

/// 同一时段的重叠安排：逐项完成 / 编辑，或再加一项。
class ScheduleOverlapSheet extends ConsumerWidget {
  const ScheduleOverlapSheet({
    super.key,
    required this.occurrences,
    required this.date,
    required this.startMinute,
  });

  final List<PlanOccurrence> occurrences;
  final DateTime date;
  final int startMinute;

  static Future<void> show(
    BuildContext context,
    List<PlanOccurrence> occurrences,
  ) {
    int start = 24 * 60;
    for (final PlanOccurrence occurrence in occurrences) {
      final int? value = occurrence.startMinute;
      if (value != null && value < start) start = value;
    }
    return showAppSheet<void>(
      context,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      builder: (BuildContext sheetContext) => ScheduleOverlapSheet(
        occurrences: occurrences,
        date: occurrences.first.date,
        startMinute: start == 24 * 60 ? 9 * 60 : start,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<String, FocusTag> tags = <String, FocusTag>{
      for (final FocusTag tag
          in ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[])
        tag.id: tag,
    };
    // 打开时传入的只是快照：勾选完成会写库，必须按 occurrenceId 从最新
    // 当天实例里取行，否则 UI 不刷新、第二次点击仍基于 stale 的
    // `isCompleted` 反复写同一值（A3-schedule-04）。
    final Map<String, PlanOccurrence> latest = <String, PlanOccurrence>{
      for (final PlanOccurrence occurrence in ref.watch(
        scheduleDayOccurrencesProvider(date),
      ))
        occurrence.occurrenceId: occurrence,
    };
    final List<PlanOccurrence> rows = <PlanOccurrence>[
      for (final PlanOccurrence snapshot in occurrences)
        if (latest[snapshot.occurrenceId] != null)
          latest[snapshot.occurrenceId]!,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.scheduleOverlapTitle(rows.length),
          style: AppTextStyles.editorial(
            size: 19,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.scheduleOverlapSubtitle(date),
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
        ),
        const SizedBox(height: 12),
        for (final PlanOccurrence occurrence in rows)
          _OverlapRow(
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
          ),
        const SizedBox(height: 10),
        AppButton(
          label: l10n.scheduleOverlapAdd,
          variant: AppButtonVariant.ghost,
          icon: KubaiLineIcon(
            KubaiLineIcons.plus,
            size: 15,
            color: tokens.inkPrimary,
          ),
          labelColor: tokens.inkPrimary,
          expand: true,
          height: 42,
          onPressed: () {
            Navigator.of(context).pop();
            ScheduleEditorSheet.show(
              context,
              date: date,
              startMinute: startMinute,
            );
          },
        ),
      ],
    );
  }
}

class _OverlapRow extends StatelessWidget {
  const _OverlapRow({
    required this.occurrence,
    required this.tag,
    required this.tokens,
    required this.onToggle,
    required this.onEdit,
  });

  final PlanOccurrence occurrence;
  final FocusTag? tag;
  final DesignTokens tokens;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final TagColorKey colorKey = tag?.colorKey ?? TagColorKey.obsidian;
    final Color dot = scheduleTagTheme(context, colorKey).dot;
    final int? start = occurrence.startMinute;
    String two(int value) => value.toString().padLeft(2, '0');
    final String time = start == null
        ? AppLocalizations.of(context).scheduleFlexibleLabel
        : '${two(start ~/ 60)}:${two(start % 60)}–'
              '${two((start + occurrence.durationMinutes) ~/ 60)}:'
              '${two((start + occurrence.durationMinutes) % 60)}';

    return GestureDetector(
      onTap: onEdit,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tokens.hairline, width: 0.8),
        ),
        child: Row(
          children: <Widget>[
            GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: occurrence.isCompleted ? tokens.ctaBg : null,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: occurrence.isCompleted
                        ? tokens.ctaBg
                        : tokens.hairline,
                    width: 1,
                  ),
                ),
                child: occurrence.isCompleted
                    ? KubaiLineIcon(
                        KubaiLineIcons.check,
                        size: 11,
                        color: tokens.ctaInk,
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          occurrence.titleFor(
                            tag?.name,
                            fallback: AppLocalizations.of(
                              context,
                            ).scheduleUntitled,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 13,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                            decoration: occurrence.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    time,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      color: tokens.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            KubaiLineIcon(
              KubaiLineIcons.pencil,
              size: 14,
              color: tokens.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
