import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../domain/models/schedule_date.dart';
import '../../../../domain/services/timeline_layout.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 「现在条 + 时间预算轨」：吸顶在周条下方，滚走也不丢。
///
/// 左边回答「现在做什么 / 下一件是什么」，右边只留当前可执行的一个动作；
/// 下方 4px 轨道把一天拆成「已过 / 接下来已排 / 自由」三段并给出读数。
class ScheduleNowBar extends StatelessWidget {
  const ScheduleNowBar({
    super.key,
    required this.dates,
    required this.anchorDate,
    required this.occurrences,
    required this.titleOf,
    required this.now,
    required this.isDayMode,
    this.onStartFocus,
  });

  final List<DateTime> dates;
  final DateTime anchorDate;
  final List<PlanOccurrence> occurrences;
  final String Function(PlanOccurrence) titleOf;
  final DateTime now;
  final bool isDayMode;
  final ValueChanged<PlanOccurrence>? onStartFocus;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int nowMinute = now.hour * 60 + now.minute;
    final bool isToday = isSameDate(anchorDate, now);
    final bool isPast = dateOnly(anchorDate).isBefore(dateOnly(now));

    final List<PlanOccurrence> day = occurrences
        .where(
          (PlanOccurrence occurrence) =>
              !occurrence.isSkipped && isSameDate(occurrence.date, anchorDate),
        )
        .toList(growable: false);
    final List<PlanOccurrence> timed =
        day.where((PlanOccurrence occurrence) => occurrence.hasTime).toList()
          ..sort(
            (PlanOccurrence a, PlanOccurrence b) =>
                a.startMinute!.compareTo(b.startMinute!),
          );

    PlanOccurrence? ongoing;
    if (isToday) {
      for (final PlanOccurrence occurrence in timed) {
        if (occurrence.isCompleted) continue;
        final int start = occurrence.startMinute!;
        if (start <= nowMinute && nowMinute < start + occurrence.durationMinutes) {
          ongoing = occurrence;
          break;
        }
      }
    }

    PlanOccurrence? next;
    for (final PlanOccurrence occurrence in timed) {
      if (occurrence.isCompleted) continue;
      if (isToday && occurrence.startMinute! <= nowMinute) continue;
      if (isPast) break;
      next = occurrence;
      break;
    }
    final PlanOccurrence? target = ongoing ?? next;

    final List<({int start, int end})> spans = <({int start, int end})>[];
    int planned = 0;
    for (final PlanOccurrence occurrence in timed) {
      final int start = occurrence.startMinute!;
      final int end = start + occurrence.durationMinutes;
      if (isPast) break;
      if (isToday) {
        if (occurrence.isCompleted || end <= nowMinute) continue;
        final int from = math.max(start, nowMinute);
        planned += end - from;
        spans.add((start: from, end: end));
        continue;
      }
      if (occurrence.isCompleted) continue;
      planned += end - start;
      spans.add((start: start, end: end));
    }

    final int past = isToday ? nowMinute : (isPast ? kMinutesPerDay : 0);
    final int free = (kMinutesPerDay - past - planned).clamp(0, kMinutesPerDay);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      decoration: BoxDecoration(
        color: tokens.bgCanvas,
        border: Border(bottom: BorderSide(color: tokens.hairline, width: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 20,
            child: Row(
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _hhmm(nowMinute),
                  style: AppTextStyles.mono(
                    size: 12,
                    weight: FontWeight.w600,
                    height: 1,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _summary(l10n, isToday, isPast, ongoing, next),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sans(
                      size: 12,
                      weight: FontWeight.w500,
                      height: 1.1,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ),
                if (target != null && onStartFocus != null)
                  _FocusPill(
                    tokens: tokens,
                    onTap: () => onStartFocus!(target),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          _BudgetRail(
            tokens: tokens,
            past: past,
            spans: spans,
            nowMinute: isToday ? nowMinute : null,
          ),
          const SizedBox(height: 5),
          _Legend(
            tokens: tokens,
            isToday: isToday,
            isPast: isPast,
            past: past,
            planned: planned,
            free: free,
            scheduledTotal: _scheduledMinutes(timed),
          ),
        ],
      ),
    );
  }

  String _summary(
    AppLocalizations l10n,
    bool isToday,
    bool isPast,
    PlanOccurrence? ongoing,
    PlanOccurrence? next,
  ) {
    if (!isDayMode) {
      final String total = _hm(_visibleScheduledMinutes());
      if (ongoing != null) {
        final int remain =
            ongoing.startMinute! + ongoing.durationMinutes -
            (now.hour * 60 + now.minute);
        return l10n.scheduleNowSummaryMultiRemain(
          dates.length,
          total,
          remain,
        );
      }
      return l10n.scheduleNowSummaryMulti(dates.length, total);
    }
    if (ongoing != null) {
      final int remain =
          ongoing.startMinute! +
          ongoing.durationMinutes -
          (now.hour * 60 + now.minute);
      return l10n.scheduleNowSummaryOngoing(titleOf(ongoing), remain);
    }
    if (next != null) {
      return l10n.scheduleNowSummaryNext(
        _hhmm(next.startMinute!),
        titleOf(next),
      );
    }
    if (isPast) return l10n.scheduleNowDayDone;
    return isToday
        ? l10n.scheduleNowNoRemainingToday
        : l10n.scheduleNowNoTimed;
  }

  int _scheduledMinutes(List<PlanOccurrence> timed) => timed.fold<int>(
    0,
    (int sum, PlanOccurrence occurrence) => sum + occurrence.durationMinutes,
  );

  int _visibleScheduledMinutes() {
    int total = 0;
    for (final PlanOccurrence occurrence in occurrences) {
      if (occurrence.isSkipped || !occurrence.hasTime) continue;
      if (!dates.any(
        (DateTime date) => isSameDate(date, occurrence.date),
      )) {
        continue;
      }
      total += occurrence.durationMinutes;
    }
    return total;
  }
}

class _FocusPill extends StatelessWidget {
  const _FocusPill({required this.tokens, required this.onTap});

  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        label: AppLocalizations.of(context).scheduleNowStartFocusSemantics,
        child: Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          margin: const EdgeInsets.only(left: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.ctaBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(LucideIcons.timer, size: 11, color: tokens.ctaInk),
              const SizedBox(width: 4),
              Text(
                AppLocalizations.of(context).scheduleNowFocus,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  height: 1,
                  color: tokens.ctaInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 4px 预算轨：已过（浅灰）/ 接下来已排（深灰段）/ 现在刻度。
class _BudgetRail extends StatelessWidget {
  const _BudgetRail({
    required this.tokens,
    required this.past,
    required this.spans,
    required this.nowMinute,
  });

  final DesignTokens tokens;
  final int past;
  final List<({int start, int end})> spans;
  final int? nowMinute;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double unit = width / kMinutesPerDay;
        return SizedBox(
          height: 4,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.inkPrimary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (past > 0)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: unit * past,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.inkPrimary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              for (final ({int start, int end}) span in spans)
                Positioned(
                  left: unit * span.start,
                  top: 0,
                  bottom: 0,
                  width: math.max(2, unit * (span.end - span.start)),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.inkPrimary.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              if (nowMinute != null)
                Positioned(
                  left: unit * nowMinute! - 1,
                  top: -3,
                  child: Container(
                    width: 2,
                    height: 10,
                    decoration: BoxDecoration(
                      color: tokens.inkPrimary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.tokens,
    required this.isToday,
    required this.isPast,
    required this.past,
    required this.planned,
    required this.free,
    required this.scheduledTotal,
  });

  final DesignTokens tokens;
  final bool isToday;
  final bool isPast;
  final int past;
  final int planned;
  final int free;
  final int scheduledTotal;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppTextStyles.mono(
      size: 9.5,
      weight: FontWeight.w500,
      height: 1.2,
      color: tokens.inkMuted,
    );
    final TextStyle strong = AppTextStyles.mono(
      size: 9.5,
      weight: FontWeight.w600,
      height: 1.2,
      color: tokens.inkSecondary,
    );
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<InlineSpan> leftSpans;
    if (isToday) {
      leftSpans = <InlineSpan>[
        TextSpan(text: l10n.scheduleNowLegendElapsed),
        TextSpan(text: _hm(past), style: strong),
        TextSpan(text: l10n.scheduleNowLegendPlannedThen),
        TextSpan(text: _hm(planned), style: strong),
      ];
    } else if (isPast) {
      leftSpans = <InlineSpan>[
        TextSpan(text: l10n.scheduleNowLegendElapsed),
        TextSpan(text: '24h', style: strong),
      ];
    } else {
      leftSpans = <InlineSpan>[
        TextSpan(text: l10n.scheduleNowLegendPlanned),
        TextSpan(text: _hm(planned), style: strong),
      ];
    }
    final List<InlineSpan> rightSpans = isPast
        ? <InlineSpan>[
            TextSpan(text: l10n.scheduleNowLegendPlanned),
            TextSpan(text: _hm(scheduledTotal), style: strong),
          ]
        : <InlineSpan>[
            TextSpan(text: l10n.scheduleNowLegendFree),
            TextSpan(text: _hm(free), style: strong),
          ];

    return Row(
      children: <Widget>[
        Expanded(
          child: Text.rich(
            TextSpan(children: leftSpans),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        const SizedBox(width: 8),
        Text.rich(
          TextSpan(children: rightSpans),
          maxLines: 1,
          style: style,
        ),
      ],
    );
  }
}

String _hhmm(int minute) {
  final int clamped = minute.clamp(0, kMinutesPerDay);
  return '${(clamped ~/ 60).toString().padLeft(2, '0')}:'
      '${(clamped % 60).toString().padLeft(2, '0')}';
}

/// 预算读数：`13h05m` / `40m`。
String _hm(int minutes) {
  if (minutes <= 0) return '0m';
  final int hours = minutes ~/ 60;
  final int rest = minutes % 60;
  if (hours == 0) return '${rest}m';
  return '${hours}h${rest.toString().padLeft(2, '0')}m';
}
