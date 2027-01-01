import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/clock.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../domain/models/schedule_date.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_view_controller.dart';
import '../schedule_l10n.dart';

/// 一周日期条：星期 / 日期 / 已排时长，点选切换日期，左右滑动翻页。
class ScheduleWeekStrip extends ConsumerStatefulWidget {
  const ScheduleWeekStrip({super.key});

  @override
  ConsumerState<ScheduleWeekStrip> createState() => _ScheduleWeekStripState();
}

class _ScheduleWeekStripState extends ConsumerState<ScheduleWeekStrip> {
  double _dragDx = 0;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScheduleViewState view = ref.watch(scheduleViewProvider);
    final ScheduleViewController controller = ref.read(
      scheduleViewProvider.notifier,
    );
    final DateTime today = dateOnly(ref.watch(clockProvider)());
    final DateTime weekStart = addDays(
      view.anchorDate,
      -(view.anchorDate.weekday - 1),
    );
    // 一次窗口展开、按日期取用，避免 7 个 family provider 各展开一遍
    // （A3-schedule-07）。
    final Map<String, List<PlanOccurrence>> weekOccurrences = ref.watch(
      scheduleWeekOccurrencesProvider,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (DragStartDetails _) => _dragDx = 0,
      onHorizontalDragUpdate: (DragUpdateDetails details) =>
          _dragDx += details.primaryDelta ?? 0,
      onHorizontalDragEnd: (DragEndDetails _) {
        if (_dragDx.abs() > 44) {
          if (_dragDx < 0) {
            controller.next();
          } else {
            controller.previous();
          }
        }
        _dragDx = 0;
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: Row(
          children: <Widget>[
            for (int index = 0; index < 7; index += 1)
              Expanded(
                child: _DayCell(
                  date: addDays(weekStart, index),
                  weekdayLabel: scheduleWeekdayLabel(l10n, index + 1),
                  selected: isSameDate(
                    addDays(weekStart, index),
                    view.anchorDate,
                  ),
                  isToday: isSameDate(addDays(weekStart, index), today),
                  occurrences:
                      weekOccurrences[dateKey(addDays(weekStart, index))] ??
                      const <PlanOccurrence>[],
                  tokens: tokens,
                  onTap: () => controller.selectDate(addDays(weekStart, index)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.weekdayLabel,
    required this.selected,
    required this.isToday,
    required this.occurrences,
    required this.tokens,
    required this.onTap,
  });

  final DateTime date;
  final String weekdayLabel;
  final bool selected;
  final bool isToday;
  final List<PlanOccurrence> occurrences;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String load = _loadLabel(occurrences);
    final Color weekdayColor = selected
        ? tokens.ctaInk.withValues(alpha: 0.62)
        : tokens.textMuted;
    final Color dayColor = selected
        ? tokens.ctaInk
        : isToday
        ? tokens.inkPrimary
        : tokens.inkSecondary;
    final Color loadColor = selected
        ? tokens.ctaInk.withValues(alpha: 0.72)
        : tokens.textMuted;

    return Semantics(
      button: true,
      selected: selected,
      label: AppLocalizations.of(
        context,
      ).scheduleWeekStripSemantics(date, load),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tokens.ctaBg : const Color(0x00000000),
            borderRadius: BorderRadius.circular(12),
            border: isToday && !selected
                ? Border.all(
                    color: tokens.inkPrimary.withValues(alpha: 0.16),
                    width: 0.9,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                weekdayLabel,
                style: AppTextStyles.sans(
                  size: 10.5,
                  weight: FontWeight.w500,
                  height: 1,
                  color: weekdayColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${date.day}',
                style: AppTextStyles.sans(
                  size: 15,
                  weight: FontWeight.w700,
                  height: 1.1,
                  color: dayColor,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                load,
                style: AppTextStyles.mono(
                  size: 9.5,
                  weight: FontWeight.w500,
                  height: 1,
                  color: loadColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 当天已排定时时长：没有安排给「—」，否则 `3h` / `1h30` 这样的紧凑写法。
  static String _loadLabel(List<PlanOccurrence> occurrences) {
    int minutes = 0;
    for (final PlanOccurrence occurrence in occurrences) {
      if (occurrence.isSkipped || !occurrence.hasTime) continue;
      minutes += occurrence.durationMinutes;
    }
    if (minutes <= 0) return '—';
    final int hours = minutes ~/ 60;
    final int rest = minutes % 60;
    if (hours == 0) return '${rest}m';
    if (rest == 0) return '${hours}h';
    return '${hours}h${rest.toString().padLeft(2, '0')}';
  }
}
