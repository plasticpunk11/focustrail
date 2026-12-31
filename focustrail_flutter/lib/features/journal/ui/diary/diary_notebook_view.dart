import 'dart:async';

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
import '../../../../data/providers.dart';
import '../../../../domain/models/diary.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/diary_providers.dart';
import '../journal_feedback.dart';
import 'diary_focus_calendar_sheet.dart';
import 'diary_info_sheet.dart';
import 'diary_l10n.dart';
import 'diary_log_card.dart';
import 'diary_masthead.dart';
import 'diary_waypoint_rail.dart';

/// 日记视图：衬线刊头 + 路标尺 + 行山记录卡列表。
///
/// - 只负责呈现、滚动定位与打开回调；不直接导航（由上层分区容器或测试
///   harness 决定打开方式）；
/// - 月历为底部弹窗，选中日期后滚动定位并短暂高亮；选中无日记日期显示
///   可关闭提示条；
/// - 底部留白对齐底部导航（118）。
class DiaryNotebookView extends ConsumerStatefulWidget {
  const DiaryNotebookView({
    super.key,
    required this.onOpenDiary,
    this.onEmptyCta,
    this.tabs,
    this.today,
  });

  /// 点击卡片：打开对应日记内页。
  final ValueChanged<DiaryEntry> onOpenDiary;

  /// 空态 CTA「去走一段路」；为空时隐藏按钮（例如测试或只读场景）。
  final VoidCallback? onEmptyCta;

  /// 分区页签（由 JournalPage 传入，排在刊头下方）。
  final Widget? tabs;

  /// 今天（测试注入；默认取系统时间）。
  final DateTime? today;

  @override
  ConsumerState<DiaryNotebookView> createState() => _DiaryNotebookViewState();
}

class _DiaryNotebookViewState extends ConsumerState<DiaryNotebookView> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _viewportKey = GlobalKey(debugLabel: 'diary-list-viewport');
  final Map<String, GlobalKey> _groupKeys = <String, GlobalKey>{};

  int? _railYear;
  int? _railMonth;
  DateTime? _noticeDate;
  String? _highlightDateKey;
  Timer? _highlightTimer;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _highlightTimer?.cancel();
    super.dispose();
  }

  GlobalKey _groupKey(String dateKey) =>
      _groupKeys.putIfAbsent(dateKey, () => GlobalKey());

  static List<DiaryDateGroup> _dateGroups(DiaryBook book) {
    final List<DiaryDateGroup> groups = <DiaryDateGroup>[];
    for (final DiaryMonthGroup month in groupDiariesByMonth(book.entries)) {
      groups.addAll(month.dates);
    }
    return groups;
  }

  DateTime _now() => widget.today ?? DateTime.now();

  int _railYearFor(DiaryBook book) {
    final int? stored = _railYear;
    if (stored != null) return stored;
    if (book.entries.isNotEmpty) return book.entries.first.endedAt.year;
    return _now().year;
  }

  int _railMonthFor(DiaryBook book) {
    final int? stored = _railMonth;
    if (stored != null) return stored;
    if (book.entries.isNotEmpty) return book.entries.first.endedAt.month;
    return _now().month;
  }

  void _onScroll() {
    if (!mounted) return;
    final DiaryBook book = ref.read(diaryBookProvider);
    final List<DiaryDateGroup> groups = _dateGroups(book);
    if (groups.isEmpty) return;
    final RenderBox? viewport =
        _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null || !viewport.hasSize) return;
    int activeIndex = 0;
    for (int i = 0; i < groups.length; i += 1) {
      final RenderObject? render = _groupKeys[groups[i].dateKey]?.currentContext
          ?.findRenderObject();
      if (render is! RenderBox || !render.hasSize) continue;
      final double dy = render
          .localToGlobal(Offset.zero, ancestor: viewport)
          .dy;
      if (dy <= 22) {
        activeIndex = i;
      } else {
        break;
      }
    }
    if (_scroll.hasClients) {
      final ScrollPosition position = _scroll.position;
      if (position.hasContentDimensions &&
          position.maxScrollExtent > 0 &&
          position.pixels >= position.maxScrollExtent - 4) {
        activeIndex = groups.length - 1;
      }
    }
    final DateTime date = groups[activeIndex].date;
    if (date.year != _railYear || date.month != _railMonth) {
      setState(() {
        _railYear = date.year;
        _railMonth = date.month;
      });
    }
  }

  void _scrollToDate(String dateKey, {bool highlight = true}) {
    final BuildContext? target = _groupKeys[dateKey]?.currentContext;
    if (target == null) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    Scrollable.ensureVisible(
      target,
      alignment: 0.0,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    if (!highlight) return;
    _highlightTimer?.cancel();
    setState(() => _highlightDateKey = dateKey);
    _highlightTimer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      if (_highlightDateKey == dateKey) {
        setState(() => _highlightDateKey = null);
      }
    });
  }

  void _scrollToMonth(int year, int month) {
    final DiaryBook book = ref.read(diaryBookProvider);
    final List<DiaryDateGroup> groups = _dateGroups(book);
    DiaryDateGroup? target;
    for (final DiaryDateGroup group in groups) {
      if (group.date.year == year && group.date.month == month) {
        target = group;
        break;
      }
    }
    if (target == null) {
      showJournalFeedback(
        context,
        message: AppLocalizations.of(
          context,
        ).journalDiaryNoDiaryInMonth(year, month),
      );
      return;
    }
    setState(() {
      _railYear = year;
      _railMonth = month;
    });
    _scrollToDate(target.dateKey, highlight: false);
  }

  Future<void> _openCalendar(DiaryBook book) async {
    final DateTime now = _now();
    final String? picked = await showDiaryFocusCalendarSheet(
      context,
      entries: book.entries,
      initialYear: _railYearFor(book),
      initialMonth: _railMonthFor(book),
      today: now,
    );
    if (!mounted || picked == null) return;
    final DateTime? date = DateTime.tryParse(picked);
    if (date == null) return;
    if ((book.byDate[picked] ?? const <DiaryEntry>[]).isNotEmpty) {
      setState(() => _noticeDate = null);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToDate(picked);
      });
    } else {
      setState(() => _noticeDate = DateTime(date.year, date.month, date.day));
    }
  }

  void _showAll() {
    setState(() => _noticeDate = null);
    if (!_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
      return;
    }
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loading = ref.watch(diaryLoadingProvider);
    final Object? error = ref.watch(diaryErrorProvider);
    final DiaryBook book = ref.watch(diaryBookProvider);
    final int railYear = _railYearFor(book);
    final int railMonth = _railMonthFor(book);
    final List<DiaryDateGroup> groups = _dateGroups(book);
    final Set<int> monthsWithEntries = <int>{
      for (final DiaryEntry entry in book.entries)
        if (entry.endedAt.year == railYear) entry.endedAt.month,
    };
    final bool ready = !loading && error == null;
    final String meta = ready
        ? '${l10n.journalDiaryDateCount(book.entries.length)} · '
              '${diaryFocusMinutesLabel(l10n, book.totalFocusMinutes)}'
        : '';

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            DiaryMasthead(
              title: l10n.journalDiaryTitle,
              meta: meta,
              onCalendar: ready ? () => _openCalendar(book) : null,
              onAll: _showAll,
              onInfo: () => showDiaryInfoSheet(context),
            ),
            if (widget.tabs != null) widget.tabs!,
            if (_noticeDate != null)
              Container(
                key: const ValueKey<String>('diary-date-notice'),
                margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
                decoration: BoxDecoration(
                  color: tokens.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.journalDiaryNoDiaryOnDate(
                          _noticeDate!.month,
                          _noticeDate!.day,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 12,
                          height: 1.5,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppPressable(
                      key: const ValueKey<String>('diary-date-notice-clear'),
                      onTap: _showAll,
                      semanticsLabel: l10n.journalDiaryViewAll,
                      excludeChildSemantics: true,
                      child: SizedBox(
                        height: 44,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Center(
                            child: Text(
                              l10n.journalDiaryViewAll,
                              maxLines: 1,
                              style: AppTextStyles.sans(
                                size: 12,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _buildBody(
                tokens: tokens,
                l10n: l10n,
                loading: loading,
                error: error,
                book: book,
                groups: groups,
                railYear: railYear,
                railMonth: railMonth,
                monthsWithEntries: monthsWithEntries,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody({
    required DesignTokens tokens,
    required AppLocalizations l10n,
    required bool loading,
    required Object? error,
    required DiaryBook book,
    required List<DiaryDateGroup> groups,
    required int railYear,
    required int railMonth,
    required Set<int> monthsWithEntries,
  }) {
    if (loading) {
      return const Center(child: AppSpinner(size: 24));
    }
    if (error != null) {
      return AppPage(
        errorMessage: l10n.journalLoadFailed,
        onRetry: () => ref.invalidate(sessionsProvider),
        child: const SizedBox.shrink(),
      );
    }
    if (book.entries.isEmpty) {
      return _DiaryEmptyState(onCta: widget.onEmptyCta);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 10, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DiaryWaypointRail(
            year: railYear,
            month: railMonth,
            monthsWithEntries: monthsWithEntries,
            onTapMonth: _scrollToMonth,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: SizedBox.expand(
              key: _viewportKey,
              child: SingleChildScrollView(
                key: const PageStorageKey<String>('journal-diary-timeline'),
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 118),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final DiaryDateGroup group in groups)
                      _DateGroup(
                        key: _groupKey(group.dateKey),
                        group: group,
                        highlighted: _highlightDateKey == group.dateKey,
                        onOpenDiary: widget.onOpenDiary,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateGroup extends StatelessWidget {
  const _DateGroup({
    super.key,
    required this.group,
    required this.highlighted,
    required this.onOpenDiary,
  });

  final DiaryDateGroup group;
  final bool highlighted;
  final ValueChanged<DiaryEntry> onOpenDiary;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey<String>('diary-date-group-${group.dateKey}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final DiaryEntry entry in group.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DiaryLogCard(
              key: ValueKey<String>('diary-card-${entry.id}'),
              entry: entry,
              highlighted: highlighted,
              onTap: () => onOpenDiary(entry),
            ),
          ),
      ],
    );
  }
}

class _DiaryEmptyState extends StatelessWidget {
  const _DiaryEmptyState({required this.onCta});

  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      key: const PageStorageKey<String>('journal-diary-timeline-empty'),
      padding: const EdgeInsets.fromLTRB(18, 36, 18, 118),
      child: DashedRoundedBox(
        radius: 16,
        color: tokens.hairline,
        fill: tokens.bgSurface.withValues(alpha: tokens.isDark ? 0.72 : 0.6),
        padding: const EdgeInsets.fromLTRB(18, 34, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tokens.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: AppIcon(
                const KubaiLineIcon(KubaiLineIcons.book),
                size: 26,
                color: tokens.warning,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.journalDiaryEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.editorial(
                size: 19,
                weight: FontWeight.w600,
                height: 1.35,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              l10n.journalDiaryEmptyBody,
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(
                size: 12.5,
                height: 1.75,
                color: tokens.inkSecondary,
              ),
            ),
            if (onCta != null) ...<Widget>[
              const SizedBox(height: 18),
              Semantics(
                button: true,
                label: l10n.journalDiaryEmptyCta,
                excludeSemantics: true,
                child: AppPressable(
                  onTap: onCta,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tokens.ctaBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.journalDiaryEmptyCta,
                      style: AppTextStyles.sans(
                        size: 13,
                        weight: FontWeight.w600,
                        color: tokens.ctaInk,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
