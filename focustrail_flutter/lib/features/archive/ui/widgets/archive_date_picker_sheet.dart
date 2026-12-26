import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../domain/support/date_key.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';

enum ArchivePickerMode { day, week, month, range }

/// 足迹页日期 / 周 / 月 / 自定义区间选择器。
///
/// 纯 widgets + `showAppSheet`，不依赖 `features/schedule`，不调用 Material `showDatePicker`。
class ArchiveDatePickerSheet extends StatefulWidget {
  const ArchiveDatePickerSheet({
    super.key,
    required this.mode,
    required this.today,
    this.selected,
    this.initialRange,
  });

  final ArchivePickerMode mode;
  final DateTime today;
  final DateTime? selected;
  final ArchiveDateRange? initialRange;

  static Future<DateTime?> showDay(
    BuildContext context, {
    required DateTime today,
    DateTime? selected,
  }) => showAppSheet<DateTime>(
    context,
    builder: (BuildContext sheetContext) => ArchiveDatePickerSheet(
      mode: ArchivePickerMode.day,
      today: today,
      selected: selected,
    ),
  );

  static Future<DateTime?> showWeek(
    BuildContext context, {
    required DateTime today,
    DateTime? selected,
  }) => showAppSheet<DateTime>(
    context,
    builder: (BuildContext sheetContext) => ArchiveDatePickerSheet(
      mode: ArchivePickerMode.week,
      today: today,
      selected: selected,
    ),
  );

  static Future<DateTime?> showMonth(
    BuildContext context, {
    required DateTime today,
    DateTime? selected,
  }) => showAppSheet<DateTime>(
    context,
    builder: (BuildContext sheetContext) => ArchiveDatePickerSheet(
      mode: ArchivePickerMode.month,
      today: today,
      selected: selected,
    ),
  );

  static Future<ArchiveDateRange?> showRange(
    BuildContext context, {
    required DateTime today,
    ArchiveDateRange? initialRange,
  }) => showAppSheet<ArchiveDateRange>(
    context,
    builder: (BuildContext sheetContext) => ArchiveDatePickerSheet(
      mode: ArchivePickerMode.range,
      today: today,
      initialRange: initialRange,
    ),
  );

  @override
  State<ArchiveDatePickerSheet> createState() => _ArchiveDatePickerSheetState();
}

class _ArchiveDatePickerSheetState extends State<ArchiveDatePickerSheet> {
  late DateTime _cursor;
  late DateTime? _rangeStart;
  late DateTime? _rangeEnd;
  late int _anchorDay;

  @override
  void initState() {
    super.initState();
    final DateTime base =
        widget.initialRange?.end ?? widget.selected ?? widget.today;
    _cursor = DateTime(base.year, base.month, 1);
    _rangeStart = widget.initialRange?.start;
    _rangeEnd = widget.initialRange?.end;
    _anchorDay = (widget.selected ?? widget.today).day;
  }

  bool get _isRange => widget.mode == ArchivePickerMode.range;

  int get _rangeDays => _rangeStart != null && _rangeEnd != null
      ? ArchiveDateRange(start: _rangeStart!, end: _rangeEnd!).dayCount
      : 0;

  bool get _canConfirm =>
      _rangeStart != null &&
      _rangeEnd != null &&
      _rangeDays >= ArchiveAnalytics.minCustomDays &&
      _rangeDays <= ArchiveAnalytics.maxCustomDays;

  void _popDate(DateTime date) => Navigator.pop(context, date);

  void _popRange() {
    if (!_canConfirm) return;
    Navigator.pop(
      context,
      ArchiveDateRange(start: _rangeStart!, end: _rangeEnd!),
    );
  }

  void _changeMonth(int delta) {
    final DateTime target = DateTime(_cursor.year, _cursor.month + delta, 1);
    final DateTime currentMonth = DateTime(
      widget.today.year,
      widget.today.month,
      1,
    );
    if (target.isAfter(currentMonth)) return;
    setState(() => _cursor = target);
  }

  void _changeYear(int delta) {
    final int year = _cursor.year + delta;
    if (year > widget.today.year) return;
    setState(() => _cursor = DateTime(year, _cursor.month, 1));
  }

  void _onDayTap(DateTime day) {
    if (!_isRange) {
      if (widget.mode == ArchivePickerMode.month) {
        final int lastDay = DateTime(day.year, day.month + 1, 0).day;
        if (day.year == widget.today.year && day.month == widget.today.month) {
          _popDate(widget.today);
        } else {
          _popDate(
            DateTime(
              day.year,
              day.month,
              _anchorDay > lastDay ? lastDay : _anchorDay,
            ),
          );
        }
      } else {
        _popDate(day);
      }
      return;
    }

    setState(() {
      if (_rangeStart == null ||
          _rangeEnd != null ||
          day.isBefore(_rangeStart!)) {
        _rangeStart = day;
        _rangeEnd = null;
        return;
      }
      if (day == _rangeStart) return;
      _rangeEnd = day;
    });
  }

  void _applyPreset(int days) {
    final DateTime today = widget.today;
    setState(() {
      _rangeStart = _addDays(today, -(days - 1));
      _rangeEnd = today;
      _cursor = DateTime(today.year, today.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final String title = switch (widget.mode) {
      ArchivePickerMode.day => l10n.archivePickerDayTitle,
      ArchivePickerMode.week => l10n.archivePickerWeekTitle,
      ArchivePickerMode.month => l10n.archivePickerMonthTitle,
      ArchivePickerMode.range => l10n.archivePickerRangeTitle,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          title,
          style: AppTextStyles.sans(
            size: 18,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 14),
        if (widget.mode == ArchivePickerMode.month)
          _MonthBody(
            cursorYear: _cursor.year,
            today: widget.today,
            selected: widget.selected,
            anchorDay: _anchorDay,
            canPrev: _cursor.year > 1,
            canNext: _cursor.year < widget.today.year,
            onPrev: () => _changeYear(-1),
            onNext: () => _changeYear(1),
            onSelect: _onDayTap,
          )
        else ...<Widget>[
          _MonthHeader(
            label: l10n.archiveYearMonth(_cursor),
            canPrev: _cursor.year > 1 || _cursor.month > 1,
            canNext: _cursor.isBefore(
              DateTime(widget.today.year, widget.today.month, 1),
            ),
            prevLabel: l10n.archivePickerPrevMonth,
            nextLabel: l10n.archivePickerNextMonth,
            onPrev: () => _changeMonth(-1),
            onNext: () => _changeMonth(1),
          ),
          const SizedBox(height: 10),
          _WeekdayRow(l10n: l10n, tokens: tokens),
          const SizedBox(height: 6),
          _CalendarGrid(
            cursor: _cursor,
            today: widget.today,
            mode: widget.mode,
            selected: widget.selected,
            rangeStart: _rangeStart,
            rangeEnd: _rangeEnd,
            onTap: _onDayTap,
          ),
        ],
        const SizedBox(height: 12),
        _Footer(
          mode: widget.mode,
          today: widget.today,
          rangeStart: _rangeStart,
          rangeEnd: _rangeEnd,
          rangeDays: _rangeDays,
          canConfirm: _canConfirm,
          onPreset: _applyPreset,
          onReselect: () => setState(() {
            _rangeStart = null;
            _rangeEnd = null;
          }),
          onToday: () => _popDate(widget.today),
          onConfirm: _popRange,
        ),
      ],
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.label,
    required this.canPrev,
    required this.canNext,
    required this.prevLabel,
    required this.nextLabel,
    required this.onPrev,
    required this.onNext,
  });

  final String label;
  final bool canPrev;
  final bool canNext;
  final String prevLabel;
  final String nextLabel;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Row(
      children: <Widget>[
        Semantics(
          button: true,
          enabled: canPrev,
          label: prevLabel,
          child: GestureDetector(
            key: const ValueKey<String>('archive-picker-prev'),
            behavior: HitTestBehavior.opaque,
            onTap: canPrev ? onPrev : null,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                LucideIcons.chevronLeft,
                size: 18,
                color: canPrev
                    ? tokens.inkPrimary
                    : tokens.inkMuted.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextStyles.sans(
                size: 15,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          enabled: canNext,
          label: nextLabel,
          child: GestureDetector(
            key: const ValueKey<String>('archive-picker-next'),
            behavior: HitTestBehavior.opaque,
            onTap: canNext ? onNext : null,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: canNext
                    ? tokens.inkPrimary
                    : tokens.inkMuted.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow({required this.l10n, required this.tokens});

  final AppLocalizations l10n;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final List<String> labels = <String>[
      l10n.archiveWeekdayMondayFull,
      l10n.archiveWeekdayTuesdayFull,
      l10n.archiveWeekdayWednesdayFull,
      l10n.archiveWeekdayThursdayFull,
      l10n.archiveWeekdayFridayFull,
      l10n.archiveWeekdaySaturdayFull,
      l10n.archiveWeekdaySundayFull,
    ];
    return Row(
      children: <Widget>[
        for (final String label in labels)
          Expanded(
            child: Center(
              child: Text(
                label,
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
              ),
            ),
          ),
      ],
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.cursor,
    required this.today,
    required this.mode,
    required this.selected,
    required this.rangeStart,
    required this.rangeEnd,
    required this.onTap,
  });

  final DateTime cursor;
  final DateTime today;
  final ArchivePickerMode mode;
  final DateTime? selected;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime first = DateTime(cursor.year, cursor.month, 1);
    final int leading = first.weekday - DateTime.monday;
    final int daysInMonth = DateTime(cursor.year, cursor.month + 1, 0).day;
    final DateTime? selectedWeekStart = mode == ArchivePickerMode.week
        ? ArchiveAnalytics.startOfPeriod(ArchivePeriod.week, selected ?? today)
        : null;
    final int selectedDays = rangeStart != null && rangeEnd != null
        ? ArchiveDateRange(start: rangeStart!, end: rangeEnd!).dayCount
        : 0;
    final DateTime? maxHighlight = selectedDays > ArchiveAnalytics.maxCustomDays
        ? _addDays(rangeStart!, ArchiveAnalytics.maxCustomDays - 1)
        : null;

    return Column(
      children: <Widget>[
        for (int row = 0; row < 6; row += 1) ...<Widget>[
          Row(
            children: <Widget>[
              for (int col = 0; col < 7; col += 1) ...<Widget>[
                Expanded(
                  child: _dayAt(
                    context,
                    row,
                    col,
                    leading,
                    daysInMonth,
                    selectedWeekStart,
                    maxHighlight,
                  ),
                ),
              ],
            ],
          ),
          if (row < 5) const SizedBox(height: 2),
        ],
      ],
    );
  }

  Widget _dayAt(
    BuildContext context,
    int row,
    int col,
    int leading,
    int daysInMonth,
    DateTime? selectedWeekStart,
    DateTime? maxHighlight,
  ) {
    final int index = row * 7 + col - leading;
    if (index < 0 || index >= daysInMonth) {
      return const SizedBox(height: 44);
    }
    final DateTime day = DateTime(cursor.year, cursor.month, index + 1);
    final bool disabled = day.isAfter(today);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final String dateText = l10n.archiveDateMedium(day);
    final bool isToday = day == today;
    final bool isStart = rangeStart == day;
    final bool isEnd = rangeEnd == day;
    final bool inRange =
        rangeStart != null &&
        rangeEnd != null &&
        (maxHighlight == null || !day.isAfter(maxHighlight)) &&
        !day.isBefore(rangeStart!) &&
        !day.isAfter(rangeEnd!);
    final bool weekSelected =
        selectedWeekStart != null &&
        !day.isBefore(selectedWeekStart) &&
        day.isBefore(_addDays(selectedWeekStart, 7));

    String semanticsLabel;
    if (disabled) {
      semanticsLabel = l10n.archivePickerDisabledSemantics(dateText);
    } else if (mode == ArchivePickerMode.week && selectedWeekStart != null) {
      final DateTime weekEnd = _addDays(selectedWeekStart, 6);
      semanticsLabel = l10n.archivePickerWeekRangeSemantics(
        archiveDayRangeLabel(l10n, selectedWeekStart, weekEnd, today: today),
      );
    } else if (mode == ArchivePickerMode.range && isStart) {
      semanticsLabel = l10n.archivePickerSelectedStartSemantics(dateText);
    } else if (mode == ArchivePickerMode.range && isEnd) {
      semanticsLabel = l10n.archivePickerSelectedEndSemantics(dateText);
    } else if (mode == ArchivePickerMode.range && inRange) {
      semanticsLabel = l10n.archivePickerInRangeSemantics(dateText);
    } else {
      semanticsLabel = l10n.archivePickerDaySemantics(
        dateText,
        archiveWeekdayFull(l10n, day),
      );
    }

    final bool solid =
        isStart ||
        isEnd ||
        weekSelected ||
        (mode == ArchivePickerMode.day && selected == day) ||
        (mode == ArchivePickerMode.week && day == selected);
    final bool rangeBackground = inRange && !solid;

    return Semantics(
      button: !disabled,
      enabled: !disabled,
      selected: solid || inRange,
      label: semanticsLabel,
      child: GestureDetector(
        key: ValueKey<String>('archive-picker-day-${dateKey(day)}'),
        behavior: HitTestBehavior.opaque,
        onTap: disabled ? null : () => onTap(day),
        child: Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: solid
                ? tokens.inkPrimary
                : (rangeBackground
                      ? tokens.inkPrimary.withValues(alpha: 0.14)
                      : const Color(0x00000000)),
            borderRadius: BorderRadius.circular(10),
            border: !solid && isToday
                ? Border.all(color: tokens.inkPrimary, width: 1.5)
                : null,
          ),
          child: Text(
            '${day.day}',
            style: AppTextStyles.sans(
              size: 13,
              weight: FontWeight.w500,
              color: disabled
                  ? tokens.inkMuted.withValues(alpha: 0.35)
                  : (solid ? tokens.bgSurface : tokens.inkPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthBody extends StatelessWidget {
  const _MonthBody({
    required this.cursorYear,
    required this.today,
    required this.selected,
    required this.anchorDay,
    required this.canPrev,
    required this.canNext,
    required this.onPrev,
    required this.onNext,
    required this.onSelect,
  });

  final int cursorYear;
  final DateTime today;
  final DateTime? selected;
  final int anchorDay;
  final bool canPrev;
  final bool canNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    return Column(
      children: <Widget>[
        _MonthHeader(
          label: l10n.archiveYearLabel(cursorYear),
          canPrev: canPrev,
          canNext: canNext,
          prevLabel: l10n.archivePickerPrevYear,
          nextLabel: l10n.archivePickerNextYear,
          onPrev: onPrev,
          onNext: onNext,
        ),
        const SizedBox(height: 10),
        for (int row = 0; row < 3; row += 1) ...<Widget>[
          Row(
            children: <Widget>[
              for (int col = 0; col < 4; col += 1) ...<Widget>[
                Expanded(child: _monthCell(row * 4 + col + 1, l10n, tokens)),
              ],
            ],
          ),
          if (row < 2) const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _monthCell(int month, AppLocalizations l10n, DesignTokens tokens) {
    final DateTime first = DateTime(cursorYear, month, 1);
    final bool disabled = first.isAfter(DateTime(today.year, today.month, 1));
    final int lastDay = DateTime(cursorYear, month + 1, 0).day;
    final DateTime effective = DateTime(
      cursorYear,
      month,
      anchorDay > lastDay ? lastDay : anchorDay,
    );
    final bool isSelected =
        selected != null &&
        selected!.year == cursorYear &&
        selected!.month == month;
    return Semantics(
      button: !disabled,
      enabled: !disabled,
      selected: isSelected,
      label: disabled
          ? l10n.archivePickerDisabledSemantics(l10n.archiveYearMonth(first))
          : l10n.archiveYearMonth(first),
      child: GestureDetector(
        key: ValueKey<String>('archive-picker-month-$cursorYear-$month'),
        behavior: HitTestBehavior.opaque,
        onTap: disabled ? null : () => onSelect(effective),
        child: Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? tokens.inkPrimary
                : (first.year == today.year && first.month == today.month
                      ? tokens.bgElevated
                      : const Color(0x00000000)),
            borderRadius: BorderRadius.circular(10),
            border:
                !isSelected &&
                    first.year == today.year &&
                    first.month == today.month
                ? Border.all(color: tokens.inkPrimary, width: 1.5)
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.archiveMonthShort(first),
              maxLines: 1,
              style: AppTextStyles.sans(
                size: 13,
                weight: FontWeight.w500,
                color: disabled
                    ? tokens.inkMuted.withValues(alpha: 0.35)
                    : (isSelected ? tokens.bgSurface : tokens.inkPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.mode,
    required this.today,
    required this.rangeStart,
    required this.rangeEnd,
    required this.rangeDays,
    required this.canConfirm,
    required this.onPreset,
    required this.onReselect,
    required this.onToday,
    required this.onConfirm,
  });

  final ArchivePickerMode mode;
  final DateTime today;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final int rangeDays;
  final bool canConfirm;
  final ValueChanged<int> onPreset;
  final VoidCallback onReselect;
  final VoidCallback onToday;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;

    if (mode != ArchivePickerMode.range) {
      final String label = switch (mode) {
        ArchivePickerMode.day => l10n.archivePickerToday,
        ArchivePickerMode.week => l10n.archivePickerThisWeek,
        ArchivePickerMode.month => l10n.archivePickerThisMonth,
        ArchivePickerMode.range => '',
      };
      return Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          button: true,
          child: GestureDetector(
            key: const ValueKey<String>('archive-picker-quick'),
            behavior: HitTestBehavior.opaque,
            onTap: onToday,
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.bgElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                label,
                style: AppTextStyles.sans(
                  size: 13,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final String hint = rangeDays > ArchiveAnalytics.maxCustomDays
        ? l10n.archivePickerMaxDaysHint
        : (rangeDays == 1 ? l10n.archivePickerMinDaysHint : '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            _QuickChip(
              key: const ValueKey<String>('archive-picker-last-7'),
              label: l10n.archivePickerLast7Days,
              tokens: tokens,
              onTap: () => onPreset(7),
            ),
            const SizedBox(width: 8),
            _QuickChip(
              key: const ValueKey<String>('archive-picker-last-30'),
              label: l10n.archivePickerLast30Days,
              tokens: tokens,
              onTap: () => onPreset(30),
            ),
            const Spacer(),
            Semantics(
              button: true,
              child: GestureDetector(
                key: const ValueKey<String>('archive-picker-reselect'),
                behavior: HitTestBehavior.opaque,
                onTap: onReselect,
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: Text(
                      l10n.archivePickerReselect,
                      style: AppTextStyles.sans(
                        size: 13,
                        weight: FontWeight.w500,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (rangeStart != null && rangeEnd != null) ...<Widget>[
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${archiveDayRangeLabel(l10n, rangeStart!, rangeEnd!, today: today, fullEnd: true)} · ${l10n.archiveCustomRangeDays(rangeDays)}',
              style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
            ),
          ),
        ],
        if (hint.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            hint,
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
        ],
        const SizedBox(height: 10),
        Semantics(
          button: true,
          enabled: canConfirm,
          child: GestureDetector(
            key: const ValueKey<String>('archive-picker-confirm'),
            behavior: HitTestBehavior.opaque,
            onTap: canConfirm ? onConfirm : null,
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: canConfirm ? tokens.ctaBg : tokens.bgElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                canConfirm
                    ? l10n.archivePickerConfirmDays(rangeDays)
                    : l10n.archivePickerConfirmDays(rangeDays.clamp(1, 366)),
                style: AppTextStyles.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: canConfirm ? tokens.ctaInk : tokens.inkMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    super.key,
    required this.label,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.bgElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w500,
                color: tokens.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

DateTime _addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);
