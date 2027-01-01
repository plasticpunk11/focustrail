import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../domain/models/diary.dart';
import '../../../../domain/support/date_key.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'diary_l10n.dart';
import 'diary_round_button.dart';

/// 专注出勤月历底部弹窗。
///
/// 返回被点选日期的 `dateKey`（`YYYY-MM-DD`）；点关闭或下滑关闭返回 null。
/// 选中日期是否存在于日记由调用方判断（不存在时列表显示可关闭提示条）。
Future<String?> showDiaryFocusCalendarSheet(
  BuildContext context, {
  required List<DiaryEntry> entries,
  required int initialYear,
  required int initialMonth,
  DateTime? today,
}) {
  final DateTime now = today ?? DateTime.now();
  return showAppSheet<String>(
    context,
    builder: (BuildContext sheetContext) => _DiaryFocusCalendarSheet(
      entries: entries,
      initialYear: initialYear,
      initialMonth: initialMonth,
      today: DateTime(now.year, now.month, now.day),
    ),
  );
}

class _DiaryFocusCalendarSheet extends StatefulWidget {
  const _DiaryFocusCalendarSheet({
    required this.entries,
    required this.initialYear,
    required this.initialMonth,
    required this.today,
  });

  final List<DiaryEntry> entries;
  final int initialYear;
  final int initialMonth;
  final DateTime today;

  @override
  State<_DiaryFocusCalendarSheet> createState() =>
      _DiaryFocusCalendarSheetState();
}

class _DiaryFocusCalendarSheetState extends State<_DiaryFocusCalendarSheet> {
  late int _year;
  late int _month;
  late Map<String, List<DiaryEntry>> _byDate;
  late String _todayKey;

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear;
    _month = widget.initialMonth;
    _todayKey = dateKey(widget.today);
    _byDate = _indexByDate(widget.entries);
  }

  static Map<String, List<DiaryEntry>> _indexByDate(List<DiaryEntry> entries) {
    final Map<String, List<DiaryEntry>> byDate = <String, List<DiaryEntry>>{};
    for (final DiaryEntry entry in entries) {
      byDate.putIfAbsent(entry.dateKey, () => <DiaryEntry>[]).add(entry);
    }
    return byDate;
  }

  void _shift(int delta) {
    final DateTime next = DateTime(_year, _month + delta, 1);
    setState(() {
      _year = next.year;
      _month = next.month;
    });
  }

  void _goToday() {
    setState(() {
      _year = widget.today.year;
      _month = widget.today.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DiaryMonthSummary summary = summarizeDiaryMonth(
      widget.entries,
      _year,
      _month,
    );
    final DiaryCalendarMonth month = buildDiaryCalendarMonth(
      year: _year,
      month: _month,
      byDate: _byDate,
    );
    final DateTime monthDate = DateTime(_year, _month, 1);
    return Column(
      key: const ValueKey<String>('diary-calendar-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.journalDiarySelectDate,
                    style: AppTextStyles.editorial(
                      size: 18,
                      weight: FontWeight.w600,
                      height: 1.35,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.journalDiaryCalendarSheetSub,
                    style: AppTextStyles.sans(
                      size: 11.5,
                      height: 1.6,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            DiaryRoundButton(
              key: const ValueKey<String>('diary-calendar-close'),
              icon: const KubaiLineIcon(KubaiLineIcons.x),
              label: l10n.commonClose,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        Container(
          key: const ValueKey<String>('diary-calendar-summary'),
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                diaryYearMonthLabel(l10n, monthDate),
                style: AppTextStyles.mono(
                  size: 9.5,
                  weight: FontWeight.w600,
                  height: 1.5,
                  color: tokens.inkPrimary,
                ),
              ),
              for (final String part in diaryMonthSummaryParts(l10n, summary))
                Text(
                  part,
                  style: AppTextStyles.mono(
                    size: 9.5,
                    weight: FontWeight.w500,
                    height: 1.5,
                    color: tokens.inkSecondary,
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: <Widget>[
              DiaryRoundButton(
                key: const ValueKey<String>('diary-calendar-prev'),
                icon: const KubaiLineIcon(KubaiLineIcons.chevronLeft),
                label: l10n.journalDiaryPrevMonth,
                onPressed: () => _shift(-1),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      diaryYearMonthLabel(l10n, monthDate),
                      maxLines: 1,
                      style: AppTextStyles.editorial(
                        size: 15,
                        weight: FontWeight.w600,
                        height: 1.3,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              DiaryRoundButton(
                key: const ValueKey<String>('diary-calendar-next'),
                icon: const KubaiLineIcon(KubaiLineIcons.chevronRight),
                label: l10n.journalDiaryNextMonth,
                onPressed: () => _shift(1),
              ),
              const SizedBox(width: 8),
              _TodayPill(
                key: const ValueKey<String>('diary-calendar-today'),
                label: l10n.journalDiaryToday,
                onTap: _goToday,
                tokens: tokens,
              ),
            ],
          ),
        ),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: <Widget>[
                for (int w = DateTime.monday; w <= DateTime.sunday; w += 1)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        diaryWeekdayShort(l10n, w),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: AppTextStyles.mono(
                          size: 9.5,
                          weight: FontWeight.w500,
                          height: 1.2,
                          color: tokens.textMuted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Column(
          children: <Widget>[
            for (int row = 0; row < month.cells.length; row += 7)
              Row(
                children: <Widget>[
                  for (int col = 0; col < 7; col += 1)
                    Expanded(
                      child:
                          row + col < month.cells.length &&
                              month.cells[row + col] != null
                          ? _DayCell(
                              key: ValueKey<String>(
                                'diary-calendar-day-${month.cells[row + col]!.dateKey}',
                              ),
                              cell: month.cells[row + col]!,
                              isToday:
                                  month.cells[row + col]!.dateKey == _todayKey,
                              month: _month,
                              l10n: l10n,
                              tokens: tokens,
                              onTap: () => Navigator.of(
                                context,
                              ).pop(month.cells[row + col]!.dateKey),
                            )
                          : const SizedBox(height: 46),
                    ),
                ],
              ),
          ],
        ),
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: diaryHairlineSoft(tokens), width: 1),
            ),
          ),
          child: Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _LegendItem(
                marker: Container(
                  width: 4,
                  height: 9,
                  decoration: BoxDecoration(
                    color: tokens.warning,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                label: l10n.journalDiaryCalendarLegendFocus,
                tokens: tokens,
              ),
              _LegendItem(
                marker: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: tokens.inkPrimary, width: 1.5),
                  ),
                ),
                label: l10n.journalDiaryCalendarLegendToday,
                tokens: tokens,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayPill extends StatelessWidget {
  const _TodayPill({
    super.key,
    required this.label,
    required this.onTap,
    required this.tokens,
  });

  final String label;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.96,
      semanticsLabel: label,
      excludeChildSemantics: true,
      child: SizedBox(
        height: 44,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: tokens.hairline, width: 1),
            ),
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                height: 1.4,
                color: tokens.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.marker,
    required this.label,
    required this.tokens,
  });

  final Widget marker;
  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        marker,
        const SizedBox(width: 5),
        Text(
          label,
          maxLines: 1,
          style: AppTextStyles.sans(
            size: 10.5,
            height: 1.4,
            color: tokens.textMuted,
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.cell,
    required this.isToday,
    required this.month,
    required this.l10n,
    required this.tokens,
    required this.onTap,
  });

  final DiaryCalendarCell cell;
  final bool isToday;
  final int month;
  final AppLocalizations l10n;
  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final int minutes = cell.focusMinutes;
    final double barHeight = diaryFocusBarHeight(minutes);
    final String aria = cell.entries.isEmpty
        ? l10n.journalDiaryCalendarDayAriaNone(month, cell.day)
        : l10n.journalDiaryCalendarDayAria(
            month,
            cell.day,
            cell.entries.length,
          );
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.94,
      semanticsLabel: aria,
      excludeChildSemantics: true,
      child: SizedBox(
        height: 46,
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: isToday
                      ? Border.all(color: tokens.inkPrimary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${cell.day}',
                  maxLines: 1,
                  style: AppTextStyles.mono(
                    size: 12,
                    weight: FontWeight.w500,
                    height: 1.2,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 10,
                width: double.infinity,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: barHeight <= 0
                      ? const SizedBox.shrink()
                      : Container(
                          width: 4,
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: tokens.warning,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
