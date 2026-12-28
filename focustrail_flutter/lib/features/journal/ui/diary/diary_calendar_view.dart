import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../core/widgets/dashed_rounded_box.dart';
import '../../../../core/widgets/inverted_image.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/diary.dart';
import '../../../../domain/support/date_key.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/diary_providers.dart';
import 'diary_l10n.dart';

/// 日记日历视图：月历四态（今天 / 有日记 / 多篇 / 选中） + 选中日列表。
///
/// 交互（对齐原型 JOURNAL 05）：
/// - 单篇日：点击直接打开日记；
/// - 多篇日：点击切换选中（再点取消），下方列表展开当天全部日记并可「收起」；
/// - 有日记未选：下方显示「最近一篇」+「全部 N 篇」（回时间流）；
/// - 空月：显示「这个月」+ 虚线说明；
/// - 切换月份或回本月：清空选中并滚回顶部。
class DiaryCalendarView extends ConsumerStatefulWidget {
  const DiaryCalendarView({
    super.key,
    required this.onOpenDiary,
    this.onShowAll,
    this.initialYear,
    this.initialMonth,
  });

  final ValueChanged<DiaryEntry> onOpenDiary;

  /// 点「全部 N 篇」：切回时间流。
  final VoidCallback? onShowAll;

  /// 初始年月（为空时取今天所在年月；测试可注入）。
  final int? initialYear;
  final int? initialMonth;

  @override
  ConsumerState<DiaryCalendarView> createState() => _DiaryCalendarViewState();
}

class _DiaryCalendarViewState extends ConsumerState<DiaryCalendarView> {
  late int _year;
  late int _month;
  String? _selectedKey;
  final ScrollController _scroll = ScrollController();

  DateTime get _today => DateTime.now();

  @override
  void initState() {
    super.initState();
    final DateTime now = _today;
    _year = widget.initialYear ?? now.year;
    _month = widget.initialMonth ?? now.month;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goToMonth(int year, int month) {
    setState(() {
      _year = year;
      _month = month;
      _selectedKey = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _shiftMonth(int delta) {
    int year = _year;
    int month = _month + delta;
    if (month < 1) {
      month = 12;
      year -= 1;
    } else if (month > 12) {
      month = 1;
      year += 1;
    }
    _goToMonth(year, month);
  }

  void _backToThisMonth() {
    final DateTime now = _today;
    _goToMonth(now.year, now.month);
  }

  void _onDayTap(DiaryCalendarCell cell) {
    if (cell.entries.isEmpty) return;
    if (cell.entries.length == 1) {
      widget.onOpenDiary(cell.entries.first);
      return;
    }
    setState(() {
      _selectedKey = _selectedKey == cell.dateKey ? null : cell.dateKey;
    });
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(diaryLoadingProvider);
    final Object? error = ref.watch(diaryErrorProvider);
    final Map<String, List<DiaryEntry>> byDate = ref.watch(diaryByDateProvider);

    if (loading) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: const SafeArea(
          bottom: false,
          child: Center(child: AppSpinner(size: 24)),
        ),
      );
    }
    if (error != null) {
      return ColoredBox(
        color: tokens.bgCanvas,
        child: SafeArea(
          bottom: false,
          child: AppPage(
            errorMessage: l10n.journalLoadFailed,
            onRetry: () => ref.invalidate(sessionsProvider),
            child: const SizedBox.shrink(),
          ),
        ),
      );
    }

    final DiaryCalendarMonth data = buildDiaryCalendarMonth(
      year: _year,
      month: _month,
      byDate: byDate,
    );
    final List<DiaryEntry> monthEntries = <DiaryEntry>[
      for (final DiaryCalendarCell? cell in data.cells)
        if (cell != null) ...cell.entries,
    ]..sort(_byEndedAtDesc);
    final List<DiaryEntry>? selectedEntries = _selectedKey == null
        ? null
        : byDate[_selectedKey!];
    final bool filteringMulti =
        selectedEntries != null && selectedEntries.length > 1;
    final List<DiaryEntry> listItems = filteringMulti
        ? selectedEntries
        : monthEntries.take(1).toList(growable: false);

    final DateTime now = _today;
    final bool isCurrentMonth = _year == now.year && _month == now.month;
    final String todayKeyStr = todayKey(now: now);

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          controller: _scroll,
          key: PageStorageKey<String>('journal-diary-calendar-$_year-$_month'),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 118),
          physics: const AlwaysScrollableScrollPhysics(),
          children: <Widget>[
            _MonthNav(
              year: _year,
              month: _month,
              entryCount: data.entryCount,
              showBackToNow: !isCurrentMonth,
              onPrev: () => _shiftMonth(-1),
              onNext: () => _shiftMonth(1),
              onBackToNow: _backToThisMonth,
              tokens: tokens,
              l10n: l10n,
            ),
            const SizedBox(height: 12),
            _WeekdayRow(l10n: l10n, tokens: tokens),
            const SizedBox(height: 4),
            _CalendarGrid(
              data: data,
              todayKeyStr: todayKeyStr,
              selectedKey: _selectedKey,
              onDayTap: _onDayTap,
              tokens: tokens,
              l10n: l10n,
            ),
            const SizedBox(height: 10),
            _Legend(tokens: tokens, l10n: l10n),
            _ListHead(
              filteringMulti: filteringMulti,
              monthEntryCount: monthEntries.length,
              monthEntriesEmpty: data.isEmpty,
              selectedKey: _selectedKey,
              selectedCount: listItems.length,
              onClearSelected: () => setState(() => _selectedKey = null),
              onShowAll: widget.onShowAll,
              tokens: tokens,
              l10n: l10n,
            ),
            if (listItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 0),
                child: DashedRoundedBox(
                  radius: 14,
                  color: tokens.hairline,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    children: <Widget>[
                      Text(
                        l10n.journalDiaryCalendarEmpty,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.sans(
                          size: 12,
                          height: 1.7,
                          color: tokens.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.journalDiaryEmptyBody,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.sans(
                          size: 12,
                          height: 1.7,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final DiaryEntry entry in listItems)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _CalendarRow(
                    entry: entry,
                    onTap: () => widget.onOpenDiary(entry),
                    tokens: tokens,
                    l10n: l10n,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

int _byEndedAtDesc(DiaryEntry a, DiaryEntry b) {
  final int cmp = b.endedAt.compareTo(a.endedAt);
  return cmp != 0 ? cmp : a.id.compareTo(b.id);
}

class _MonthNav extends StatelessWidget {
  const _MonthNav({
    required this.year,
    required this.month,
    required this.entryCount,
    required this.showBackToNow,
    required this.onPrev,
    required this.onNext,
    required this.onBackToNow,
    required this.tokens,
    required this.l10n,
  });

  final int year;
  final int month;
  final int entryCount;
  final bool showBackToNow;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onBackToNow;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        _RoundIconButton(
          icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
          label: l10n.archivePickerPrevMonth,
          color: tokens.inkSecondary,
          onTap: onPrev,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                diaryYearMonthLabel(l10n, DateTime(year, month, 1)),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.sans(
                  size: 17,
                  weight: FontWeight.w600,
                  height: 1.3,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Text(
                    l10n.journalDiaryDateCount(entryCount),
                    style: AppTextStyles.sans(
                      size: 11.5,
                      height: 1.35,
                      color: tokens.inkSecondary,
                    ),
                  ),
                  if (showBackToNow) ...<Widget>[
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: l10n.journalDiaryBackToThisMonth,
                      excludeSemantics: true,
                      child: AppPressable(
                        onTap: onBackToNow,
                        pressedScale: 0.98,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 44),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(
                            l10n.journalDiaryBackToThisMonth,
                            style: AppTextStyles.sans(
                              size: 12,
                              weight: FontWeight.w600,
                              height: 1.3,
                              color: tokens.warning,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        _RoundIconButton(
          icon: const KubaiLineIcon(KubaiLineIcons.arrowRight),
          label: l10n.archivePickerNextMonth,
          color: tokens.inkSecondary,
          onTap: onNext,
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.94,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Align(
            alignment: Alignment.center,
            child: AppIcon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow({required this.l10n, required this.tokens});

  final AppLocalizations l10n;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: <Widget>[
          for (
            int weekday = DateTime.monday;
            weekday <= DateTime.sunday;
            weekday += 1
          )
            Expanded(
              child: Text(
                diaryWeekdayShort(l10n, weekday),
                textAlign: TextAlign.center,
                style: AppTextStyles.sans(
                  size: 12,
                  color: tokens.inkSecondary,
                  height: 1.3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.data,
    required this.todayKeyStr,
    required this.selectedKey,
    required this.onDayTap,
    required this.tokens,
    required this.l10n,
  });

  final DiaryCalendarMonth data;
  final String todayKeyStr;
  final String? selectedKey;
  final ValueChanged<DiaryCalendarCell> onDayTap;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final int rows = data.cells.length ~/ 7;
    return Column(
      children: <Widget>[
        for (int row = 0; row < rows; row += 1)
          Padding(
            padding: EdgeInsets.only(top: row == 0 ? 0 : 2),
            child: Row(
              children: <Widget>[
                for (int col = 0; col < 7; col += 1)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: _cellFor(data.cells[row * 7 + col]),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cellFor(DiaryCalendarCell? cell) {
    if (cell == null) return const SizedBox(height: 48);
    final bool hasEntry = cell.entries.isNotEmpty;
    final bool multi = cell.entries.length > 1;
    final bool isToday = cell.dateKey == todayKeyStr;
    final bool selected = cell.dateKey == selectedKey;

    final String aria = hasEntry
        ? l10n.journalDiaryCalendarDayAria(
            data.month,
            cell.day,
            cell.entries.length,
          )
        : l10n.journalDiaryCalendarDayAriaNone(data.month, cell.day);

    final Color numColor = isToday
        ? tokens.ctaInk
        : hasEntry
        ? tokens.inkPrimary
        : tokens.inkSecondary;

    final Widget content = Opacity(
      // 无日记日 .45；今天保持 1（即使无日记）。
      opacity: hasEntry || isToday ? 1 : 0.45,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: selected
              ? tokens.inkPrimary.withValues(alpha: 0.07)
              : const Color(0x00000000),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isToday ? tokens.warning : const Color(0x00000000),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${cell.day}',
                style: AppTextStyles.sans(
                  size: 15,
                  weight: hasEntry ? FontWeight.w700 : FontWeight.w600,
                  height: 1,
                  color: numColor,
                ),
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (hasEntry) _Dot(color: tokens.warning),
                  if (multi) ...<Widget>[
                    const SizedBox(width: 2),
                    _Dot(color: tokens.warning),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: hasEntry,
      selected: selected,
      label: aria,
      excludeSemantics: true,
      child: AppPressable(
        enabled: hasEntry,
        onTap: () => onDayTap(cell),
        pressedScale: 0.96,
        child: content,
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.tokens, required this.l10n});

  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppTextStyles.sans(
      size: 11.5,
      height: 1.5,
      color: tokens.inkSecondary,
    );
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        runSpacing: 4,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _Dot(color: tokens.warning),
              const SizedBox(width: 5),
              Text(l10n.journalDiaryCalendarLegendEntry, style: style),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _Dot(color: tokens.warning),
              const SizedBox(width: 2),
              _Dot(color: tokens.warning),
              const SizedBox(width: 5),
              Text(l10n.journalDiaryCalendarLegendMulti, style: style),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: tokens.warning,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(l10n.journalDiaryCalendarLegendToday, style: style),
            ],
          ),
        ],
      ),
    );
  }
}

class _ListHead extends StatelessWidget {
  const _ListHead({
    required this.filteringMulti,
    required this.monthEntryCount,
    required this.monthEntriesEmpty,
    required this.selectedKey,
    required this.selectedCount,
    required this.onClearSelected,
    required this.onShowAll,
    required this.tokens,
    required this.l10n,
  });

  final bool filteringMulti;
  final int monthEntryCount;
  final bool monthEntriesEmpty;
  final String? selectedKey;
  final int selectedCount;
  final VoidCallback onClearSelected;
  final VoidCallback? onShowAll;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final TextStyle strong = AppTextStyles.sans(
      size: 14,
      weight: FontWeight.w600,
      height: 1.4,
      color: tokens.inkPrimary,
    );
    final TextStyle action = AppTextStyles.sans(
      size: 12,
      weight: FontWeight.w600,
      color: tokens.warning,
    );
    Widget? trailing;
    String title;
    if (filteringMulti && selectedKey != null) {
      final DateTime date = _parseDateKey(selectedKey!);
      title = l10n.journalDiaryCalendarSelectedHead(
        date.month,
        date.day,
        selectedCount,
      );
      trailing = _HeadAction(
        label: l10n.journalDiaryCollapse,
        onTap: onClearSelected,
        style: action,
      );
    } else if (!monthEntriesEmpty) {
      title = l10n.journalDiaryLatestOne;
      final VoidCallback? showAll = onShowAll;
      if (showAll != null) {
        trailing = _HeadAction(
          label: l10n.journalDiaryAllCount(monthEntryCount),
          onTap: showAll,
          style: action,
        );
      }
    } else {
      title = l10n.journalDiaryCalendarMonthHeading;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: strong,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

DateTime _parseDateKey(String key) {
  final List<String> parts = key.split('-');
  return DateTime(
    int.tryParse(parts[0]) ?? 1970,
    parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1,
    parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1,
  );
}

class _HeadAction extends StatelessWidget {
  const _HeadAction({
    required this.label,
    required this.onTap,
    required this.style,
  });

  final String label;
  final VoidCallback onTap;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(label, style: style),
        ),
      ),
    );
  }
}

class _CalendarRow extends StatelessWidget {
  const _CalendarRow({
    required this.entry,
    required this.onTap,
    required this.tokens,
    required this.l10n,
  });

  final DiaryEntry entry;
  final VoidCallback onTap;
  final DesignTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final DateTime date = entry.endedAt;
    return Semantics(
      button: true,
      label: l10n.journalDiaryOpenAria(entry.title),
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.985,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: diaryHairlineSoft(tokens), width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 36,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '${date.day}',
                        style: AppTextStyles.sans(
                          size: 17,
                          weight: FontWeight.w600,
                          height: 1.25,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        diaryWeekdayFull(l10n, date),
                        style: AppTextStyles.sans(
                          size: 11.5,
                          height: 1.25,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (entry.coverImage.isNotEmpty) ...<Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 44,
                      height: 44,
                      color: tokens.bgElevated,
                      child: InvertedImage(
                        assetPath: entry.coverImage,
                        cacheWidth: 132,
                        fallback: ColoredBox(color: tokens.bgElevated),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        entry.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 14,
                          weight: FontWeight.w600,
                          height: 1.45,
                          color: tokens.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${diaryKindLabel(l10n, entry.kind)} · ${entry.routeName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          height: 1.4,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
