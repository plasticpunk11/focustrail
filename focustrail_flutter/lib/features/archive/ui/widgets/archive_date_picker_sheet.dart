import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../domain/support/date_key.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';

/// 统一时间选择结果：日/周/月返回 [date]，自定义返回 [range]。
@immutable
class ArchivePickerResult {
  const ArchivePickerResult({required this.period, this.date, this.range});

  final ArchivePeriod period;
  final DateTime? date;
  final ArchiveDateRange? range;
}

/// 足迹页日期 / 周 / 月 / 自定义区间统一选择器。
///
/// 支持在 Sheet 内切换粒度，纯 widgets + `showAppSheet`，不依赖 `features/schedule`，
/// 不调用 Material `showDatePicker`。
class ArchiveDatePickerSheet extends StatefulWidget {
  const ArchiveDatePickerSheet({
    super.key,
    required this.initialPeriod,
    required this.today,
    this.selected,
    this.initialRange,
  });

  final ArchivePeriod initialPeriod;
  final DateTime today;
  final DateTime? selected;
  final ArchiveDateRange? initialRange;

  static Future<ArchivePickerResult?> show(
    BuildContext context, {
    required ArchivePeriod initialPeriod,
    required DateTime today,
    DateTime? selected,
    ArchiveDateRange? initialRange,
  }) => showAppSheet<ArchivePickerResult>(
    context,
    builder: (BuildContext sheetContext) => ArchiveDatePickerSheet(
      initialPeriod: initialPeriod,
      today: today,
      selected: selected,
      initialRange: initialRange,
    ),
  );

  @override
  State<ArchiveDatePickerSheet> createState() => _ArchiveDatePickerSheetState();
}

class _ArchiveDatePickerSheetState extends State<ArchiveDatePickerSheet> {
  late ArchivePeriod _mode;
  late DateTime _cursor;
  late DateTime? _rangeStart;
  late DateTime? _rangeEnd;
  late int _anchorDay;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialPeriod;
    final DateTime base =
        widget.initialRange?.end ?? widget.selected ?? widget.today;
    _cursor = DateTime(base.year, base.month, 1);
    _rangeStart = widget.initialRange?.start;
    _rangeEnd = widget.initialRange?.end;
    _anchorDay = (widget.selected ?? widget.today).day;
  }

  bool get _isRange => _mode == ArchivePeriod.custom;

  int get _rangeDays => _rangeStart != null && _rangeEnd != null
      ? ArchiveDateRange(start: _rangeStart!, end: _rangeEnd!).dayCount
      : 0;

  bool get _canConfirm =>
      _rangeStart != null &&
      _rangeEnd != null &&
      _rangeDays >= ArchiveAnalytics.minCustomDays &&
      _rangeDays <= ArchiveAnalytics.maxCustomDays;

  void _changeMode(ArchivePeriod mode) {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      if (_isRange) {
        _rangeStart = widget.initialRange?.start;
        _rangeEnd = widget.initialRange?.end;
        if (_rangeStart != null) {
          _cursor = DateTime(_rangeStart!.year, _rangeStart!.month, 1);
        }
      } else {
        _rangeStart = null;
        _rangeEnd = null;
      }
    });
  }

  void _popDate(DateTime date) {
    assert(_mode != ArchivePeriod.custom, 'custom range uses _popRange');
    Navigator.pop(context, ArchivePickerResult(period: _mode, date: date));
  }

  void _popRange() {
    if (!_canConfirm) return;
    Navigator.pop(
      context,
      ArchivePickerResult(
        period: ArchivePeriod.custom,
        range: ArchiveDateRange(start: _rangeStart!, end: _rangeEnd!),
      ),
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
      if (_mode == ArchivePeriod.month) {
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
    final String title = switch (_mode) {
      ArchivePeriod.day => l10n.archivePickerDayTitle,
      ArchivePeriod.week => l10n.archivePickerWeekTitle,
      ArchivePeriod.month => l10n.archivePickerMonthTitle,
      ArchivePeriod.custom => l10n.archivePickerRangeTitle,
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
        const SizedBox(height: 12),
        _ModeSwitcher(mode: _mode, onModeSelected: _changeMode),
        const SizedBox(height: 12),
        if (_mode == ArchivePeriod.month)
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
            mode: _mode,
            selected: widget.selected,
            rangeStart: _rangeStart,
            rangeEnd: _rangeEnd,
            onTap: _onDayTap,
          ),
        ],
        const SizedBox(height: 12),
        _Footer(
          mode: _mode,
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

/// Sheet 内切换 日 / 周 / 月 / 自定义；点击即切换日历模式。
class _ModeSwitcher extends StatelessWidget {
  const _ModeSwitcher({required this.mode, required this.onModeSelected});

  static const List<ArchivePeriod> options = <ArchivePeriod>[
    ArchivePeriod.day,
    ArchivePeriod.week,
    ArchivePeriod.month,
    ArchivePeriod.custom,
  ];

  final ArchivePeriod mode;
  final ValueChanged<ArchivePeriod> onModeSelected;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.archivePeriodSemantics,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: <Widget>[
            for (final ArchivePeriod option in options)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: option == mode,
                  child: GestureDetector(
                    key: ValueKey<String>('archive-picker-mode-${option.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onModeSelected(option),
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: option == mode
                            ? tokens.bgSurface
                            : const Color(0x00000000),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: option == mode && !tokens.isDark
                            ? const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x120B0B0C),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          archivePeriodShortLabel(l10n, option),
                          maxLines: 1,
                          style: AppTextStyles.sans(
                            size: 14,
                            weight: FontWeight.w500,
                            color: option == mode
                                ? tokens.inkPrimary
                                : tokens.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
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
              child: AppIcon(
                const KubaiLineIcon(KubaiLineIcons.chevronLeft),
                size: 18,
                color: canPrev
                    ? tokens.inkPrimary
                    : tokens.textMuted.withValues(alpha: 0.4),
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
              child: AppIcon(
                const KubaiLineIcon(KubaiLineIcons.chevronRight),
                size: 18,
                color: canNext
                    ? tokens.inkPrimary
                    : tokens.textMuted.withValues(alpha: 0.4),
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
                style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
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
  final ArchivePeriod mode;
  final DateTime? selected;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final DateTime first = DateTime(cursor.year, cursor.month, 1);
    final int leading = first.weekday - DateTime.monday;
    final int daysInMonth = DateTime(cursor.year, cursor.month + 1, 0).day;
    final DateTime? selectedWeekStart = mode == ArchivePeriod.week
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
    } else if (mode == ArchivePeriod.week && selectedWeekStart != null) {
      final DateTime weekEnd = _addDays(selectedWeekStart, 6);
      semanticsLabel = l10n.archivePickerWeekRangeSemantics(
        archiveDayRangeLabel(l10n, selectedWeekStart, weekEnd, today: today),
      );
    } else if (mode == ArchivePeriod.custom && isStart) {
      semanticsLabel = l10n.archivePickerSelectedStartSemantics(dateText);
    } else if (mode == ArchivePeriod.custom && isEnd) {
      semanticsLabel = l10n.archivePickerSelectedEndSemantics(dateText);
    } else if (mode == ArchivePeriod.custom && inRange) {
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
        (mode == ArchivePeriod.day && selected == day) ||
        (mode == ArchivePeriod.week && day == selected);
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
                  ? tokens.textMuted.withValues(alpha: 0.35)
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
                    ? tokens.textMuted.withValues(alpha: 0.35)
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

  final ArchivePeriod mode;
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

    if (mode != ArchivePeriod.custom) {
      final String label = switch (mode) {
        ArchivePeriod.day => l10n.archivePickerToday,
        ArchivePeriod.week => l10n.archivePickerThisWeek,
        ArchivePeriod.month => l10n.archivePickerThisMonth,
        ArchivePeriod.custom => '',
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
                  color: canConfirm ? tokens.ctaInk : tokens.textMuted,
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
