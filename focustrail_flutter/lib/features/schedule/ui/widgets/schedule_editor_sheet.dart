import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:go_router/go_router.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/clock.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/focus_tag.dart';
import '../../../../domain/models/plan_occurrence.dart';
import '../../../../domain/models/recurrence_rule.dart';
import '../../../../domain/models/schedule_date.dart';
import '../../../../domain/services/occurrence_packing.dart';
import '../../../../domain/services/quick_schedule_parser.dart';
import '../../../../domain/services/timeline_layout.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_actions.dart';
import '../../controller/schedule_view_controller.dart';
import '../schedule_l10n.dart';
import '../theme/schedule_palette.dart';
import 'schedule_scope_sheet.dart';

part 'schedule_editor_sections.dart';

enum _ArrangeMode { fixed, flexible }

/// 新建 / 编辑日程：标题、标签、安排方式、日期与重复、时间、时长、备注、
/// 提醒、作用范围与底部操作。
class ScheduleEditorSheet extends ConsumerStatefulWidget {
  const ScheduleEditorSheet({
    super.key,
    this.occurrence,
    this.date,
    this.startMinute,
    this.flexible = false,
  });

  /// null = 新建。
  final PlanOccurrence? occurrence;
  final DateTime? date;
  final int? startMinute;
  final bool flexible;

  static Future<void> show(
    BuildContext context, {
    PlanOccurrence? occurrence,
    DateTime? date,
    int? startMinute,
    bool flexible = false,
  }) => showAppSheetFrame<void>(
    context,
    builder: (BuildContext sheetContext) => ScheduleEditorSheet(
      occurrence: occurrence,
      date: date,
      startMinute: startMinute,
      flexible: flexible,
    ),
  );

  @override
  ConsumerState<ScheduleEditorSheet> createState() =>
      _ScheduleEditorSheetState();
}

class _ScheduleEditorSheetState extends ConsumerState<ScheduleEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late String? _tagId;
  late bool _flexible;
  late DateTime _date;
  late int _startMinute;
  late int _duration;
  late RecurrenceFrequency _frequency;
  late Set<int> _weekdays;
  late bool _longTerm;
  DateTime? _endDate;
  late int? _reminder;
  ScheduleApplyScope _scope = ScheduleApplyScope.single;
  bool _showClock = false;
  bool _showMore = false;

  bool get _editing => widget.occurrence != null;

  @override
  void initState() {
    super.initState();
    final PlanOccurrence? occurrence = widget.occurrence;
    final DateTime now = ref.read(clockProvider)();
    final DateTime day = dateOnly(occurrence?.date ?? widget.date ?? now);

    _title = TextEditingController(text: occurrence?.explicitTitle ?? '');
    _notes = TextEditingController(text: occurrence?.notes ?? '');
    _tagId = occurrence?.tagId;
    _flexible = occurrence?.isFlexible ?? widget.flexible;
    _date = day;
    _startMinute =
        occurrence?.startMinute ??
        widget.startMinute ??
        _defaultStartMinute(day, now);
    _duration = occurrence?.durationMinutes ?? 60;
    _frequency =
        occurrence?.item.recurrence.frequency ?? RecurrenceFrequency.none;
    final DateTime? anchor = tryParseDateKey(
      occurrence?.item.startDate ?? dateKey(day),
    );
    _weekdays = occurrence?.item.recurrence.weekdays.isNotEmpty ?? false
        ? <int>{...occurrence!.item.recurrence.weekdays}
        : <int>{if (anchor != null) anchor.weekday};
    _endDate = tryParseDateKey(occurrence?.item.recurrence.endDate);
    _longTerm = _endDate == null;
    // 取「生效值」而非系列值：单次实例可能带 reminderMinutesBefore 覆盖，
    // 用系列值会把用户没动过的字段按系列值覆盖回写（A3-schedule-08）。
    _reminder = occurrence?.reminderMinutesBefore;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  static int _defaultStartMinute(DateTime day, DateTime now) {
    if (!isSameDate(day, now)) return 9 * 60;
    final int next = ((now.hour * 60 + now.minute + 14) ~/ 15) * 15;
    if (next < 8 * 60 || next > 22 * 60 + 30) return 9 * 60;
    return next;
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = ref.watch(clockProvider)();
    final DateTime today = dateOnly(now);
    final List<PlanOccurrence> dayOccurrences = ref.watch(
      scheduleDayOccurrencesProvider(_date),
    );
    final String? selfId = widget.occurrence?.occurrenceId;
    final List<PlanOccurrence> others = <PlanOccurrence>[
      for (final PlanOccurrence occurrence in dayOccurrences)
        if (occurrence.occurrenceId != selfId) occurrence,
    ];
    final List<FocusTag> tags = _tagOptions(ref);
    final bool singleScope =
        _editing &&
        widget.occurrence!.item.repeats &&
        _scope == ScheduleApplyScope.single;

    final int endMinute = _startMinute + _duration;
    final List<PlanOccurrence> overlaps = _flexible
        ? const <PlanOccurrence>[]
        : <PlanOccurrence>[
            for (final PlanOccurrence occurrence in others)
              if (occurrence.startMinute != null &&
                  occurrence.startMinute! < endMinute &&
                  occurrence.startMinute! + occurrence.durationMinutes >
                      _startMinute)
                occurrence,
          ];
    final List<FreeSlot> slots = _flexible
        ? const <FreeSlot>[]
        : findAvailableSlots(
            dayOccurrences: others,
            desiredDurationMinutes: _duration,
            now: isSameDate(_date, today) ? now : null,
            limit: 4,
          );

    return Column(
      children: <Widget>[
        _EditorHeader(
          editing: _editing,
          tokens: tokens,
          onClose: () => Navigator.of(context).pop(),
          onQuickFocus: _startFocus,
          onTomorrow: _moveToTomorrow,
          onDuplicate: _duplicate,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              12 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _BasicsSection(
                  tokens: tokens,
                  titleController: _title,
                  dotColor: _tagColor(tags, tokens),
                  onTitleChanged: (_) => setState(() {}),
                  quickHint: _buildQuickHint(today),
                  tags: tags,
                  tagId: _tagId,
                  tagEnabled: !singleScope,
                  onTagSelect: (String? id) => setState(() => _tagId = id),
                  singleScopeNotice: singleScope
                      ? l10n.scheduleEditorSeriesOnlyNotice
                      : null,
                ),
                _ScheduleSection(
                  tokens: tokens,
                  today: today,
                  flexible: _flexible,
                  date: _date,
                  frequency: _frequency,
                  weekdays: _weekdays,
                  longTerm: _longTerm,
                  endDate: _endDate,
                  startMinute: _startMinute,
                  endMinute: endMinute.clamp(0, kMinutesPerDay),
                  duration: _duration,
                  showClock: _showClock,
                  others: others,
                  slots: slots,
                  overlaps: overlaps,
                  overlapLabel: overlaps.isEmpty
                      ? ''
                      : _overlapLabel(l10n, overlaps, tags),
                  onFlexibleChanged: (bool flexible) =>
                      setState(() => _flexible = flexible),
                  onDateSelected: (DateTime date) =>
                      setState(() => _date = date),
                  onFrequencyChanged: (RecurrenceFrequency value) =>
                      setState(() {
                        _frequency = value;
                        if (value == RecurrenceFrequency.weekly &&
                            _weekdays.isEmpty) {
                          _weekdays = <int>{_date.weekday};
                        }
                      }),
                  onWeekdayToggled: (int day) => setState(() {
                    if (!_weekdays.remove(day)) _weekdays.add(day);
                  }),
                  onLongTermChanged: (bool value) => setState(() {
                    _longTerm = value;
                    if (value) _endDate = null;
                  }),
                  onEndDateChanged: (DateTime date) => setState(() {
                    _endDate = dateOnly(date);
                    _longTerm = false;
                  }),
                  onToggleClock: () => setState(() => _showClock = !_showClock),
                  onStartDelta: (int delta) => setState(() {
                    _startMinute = (_startMinute + delta).clamp(
                      0,
                      kMinutesPerDay - 15,
                    );
                  }),
                  onClockPick: (int minute) => setState(() {
                    _startMinute = minute.clamp(0, kMinutesPerDay - 15);
                    _showClock = false;
                  }),
                  onSeek: (int minute) => setState(() {
                    _startMinute = minute.clamp(0, kMinutesPerDay - _duration);
                  }),
                  onSlotPick: (int minute) =>
                      setState(() => _startMinute = minute),
                  onDurationChanged: (int value) =>
                      setState(() => _duration = value.clamp(15, 480)),
                ),
                _NotesSection(
                  tokens: tokens,
                  notesController: _notes,
                  notesEnabled: !singleScope,
                  showMore: _showMore,
                  reminder: _reminder,
                  onToggleMore: () => setState(() => _showMore = !_showMore),
                  onReminderChanged: (int? value) =>
                      setState(() => _reminder = value),
                  showResetCompletion:
                      _editing &&
                      widget.occurrence!.override?.completionOverride != null,
                  onResetCompletion: _resetCompletion,
                  showScope: _editing && widget.occurrence!.item.repeats,
                  scope: _scope,
                  onScopeSelect: (ScheduleApplyScope scope) =>
                      setState(() => _scope = scope),
                ),
              ],
            ),
          ),
        ),
        _Footer(
          tokens: tokens,
          editing: _editing,
          skipped: widget.occurrence?.isSkipped ?? false,
          onDelete: _delete,
          onSkip: _toggleSkip,
          onCancel: () => Navigator.of(context).pop(),
          onSave: _save,
        ),
      ],
    );
  }

  List<FocusTag> _tagOptions(WidgetRef ref) {
    final List<FocusTag> available = ref.watch(selectableFocusTagsProvider);
    final String? current = widget.occurrence?.tagId;
    if (current == null || available.any((FocusTag tag) => tag.id == current)) {
      return available;
    }
    final List<FocusTag> all =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    for (final FocusTag tag in all) {
      if (tag.id == current) return <FocusTag>[...available, tag];
    }
    return available;
  }

  Color _tagColor(List<FocusTag> tags, DesignTokens tokens) {
    for (final FocusTag tag in tags) {
      if (tag.id == _tagId) {
        return scheduleTagTheme(context, tag.colorKey).dot;
      }
    }
    return tokens.textMuted.withValues(alpha: 0.4);
  }

  String _overlapLabel(
    AppLocalizations l10n,
    List<PlanOccurrence> overlaps,
    List<FocusTag> tags,
  ) {
    final PlanOccurrence first = overlaps.first;
    String name = first.titleFor(null, fallback: l10n.scheduleUntitled);
    for (final FocusTag tag in tags) {
      if (tag.id == first.tagId) {
        name = first.titleFor(tag.name, fallback: l10n.scheduleUntitled);
      }
    }
    return overlaps.length == 1
        ? l10n.scheduleEditorOverlapName(name)
        : l10n.scheduleEditorOverlapCount(overlaps.length);
  }

  Widget? _buildQuickHint(DateTime today) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_title.text.trim().isEmpty) return null;
    // 速记解析按 locale 注入（D7）；未实现语种隐藏提示条（R6，不硬翻正则）。
    final QuickScheduleParser? parser = QuickScheduleParsers.forLanguageCode(
      Localizations.localeOf(context).languageCode,
    );
    if (parser == null) return null;
    final QuickScheduleHint? hint = parser.parse(_title.text, today);
    if (hint == null || !hint.isUseful) return null;
    final int? duration = hint.durationMinutes?.clamp(15, 480);
    final bool dateChanged = !isSameDate(hint.date, _date);
    final bool timeChanged =
        hint.startMinute != null && hint.startMinute != _startMinute;
    final bool durationChanged = duration != null && duration != _duration;
    if (!dateChanged && !timeChanged && !durationChanged) return null;

    final List<String> parts = <String>[
      if (dateChanged) _shortDate(l10n, hint.date, today),
      if (hint.startMinute != null) _hhmm(hint.startMinute!),
      if (duration != null) l10n.scheduleDurationMinutes(duration),
    ];
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: GestureDetector(
        onTap: () => _applyQuickHint(hint, duration),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
          decoration: BoxDecoration(
            color: tokens.bgElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: tokens.hairline, width: 0.8),
          ),
          child: Row(
            children: <Widget>[
              KubaiDuotoneIcon(
                KubaiDuotoneIcons.sparkles,
                size: 13,
                color: tokens.inkSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.scheduleEditorQuickHint(parts.join(' · ')),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: 11,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
              Text(
                l10n.scheduleEditorQuickApply,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _applyQuickHint(QuickScheduleHint hint, int? duration) {
    setState(() {
      _date = hint.date;
      if (hint.startMinute != null) {
        _startMinute = hint.startMinute!;
        _flexible = false;
      }
      if (duration != null) _duration = duration;
      if (hint.title.isNotEmpty) {
        _title.text = hint.title;
        _title.selection = TextSelection.collapsed(offset: hint.title.length);
      }
    });
  }

  static String _shortDate(
    AppLocalizations l10n,
    DateTime date,
    DateTime today,
  ) {
    final int days = daysBetween(today, date);
    if (days == 0) return l10n.scheduleDayToday;
    if (days == 1) return l10n.scheduleDayTomorrow;
    if (days == 2) return l10n.scheduleDayAfterTomorrow;
    return l10n.scheduleDateMonthDay(date);
  }

  RecurrenceRule _buildRule() {
    final String? end = _longTerm
        ? null
        : (_endDate == null ? null : dateKey(_endDate!));
    return switch (_frequency) {
      RecurrenceFrequency.none => RecurrenceRule.once,
      RecurrenceFrequency.daily => RecurrenceRule.daily(endDate: end),
      RecurrenceFrequency.weekdays => RecurrenceRule.workdays(endDate: end),
      RecurrenceFrequency.weekly => RecurrenceRule.weekly(
        _weekdays.toList(growable: false)..sort(),
        endDate: end,
      ),
      RecurrenceFrequency.monthly => RecurrenceRule.monthly(endDate: end),
    };
  }

  ScheduleEntryDraft _draft({DateTime? date, RecurrenceRule? recurrence}) =>
      ScheduleEntryDraft(
        title: _title.text,
        notes: _notes.text,
        tagId: _tagId,
        flexible: _flexible,
        date: date ?? _date,
        startMinute: _startMinute,
        durationMinutes: _duration,
        recurrence: recurrence ?? _buildRule(),
        reminderMinutesBefore: _reminder,
      );

  Future<void> _save() async {
    await saveScheduleEntry(
      ref,
      occurrence: widget.occurrence,
      draft: _draft(),
      scope: _scope,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final PlanOccurrence occurrence = widget.occurrence!;
    ScheduleApplyScope scope = ScheduleApplyScope.all;
    if (occurrence.item.repeats) {
      final ScheduleApplyScope? picked = await ScheduleScopeSheet.show(
        context,
        date: occurrence.date,
      );
      if (picked == null || !mounted) return;
      scope = picked;
    }
    await deleteScheduleEntry(ref, occurrence, scope: scope);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _toggleSkip() async {
    final PlanOccurrence occurrence = widget.occurrence!;
    await setOccurrenceSkipped(ref, occurrence, !occurrence.isSkipped);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _moveToTomorrow() async {
    await saveScheduleEntry(
      ref,
      occurrence: widget.occurrence,
      draft: _draft(date: addDays(_date, 1)),
      scope: ScheduleApplyScope.single,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _duplicate() async {
    await saveScheduleEntry(
      ref,
      draft: _draft(date: addDays(_date, 1), recurrence: RecurrenceRule.once),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _startFocus() async {
    final PlanOccurrence occurrence = widget.occurrence!;
    final GoRouter router = GoRouter.of(context);
    await prepareFocusFromOccurrence(ref, occurrence);
    if (!mounted) return;
    Navigator.of(context).pop();
    router.go(AppTab.explore.path);
  }

  Future<void> _resetCompletion() async {
    await resetOccurrenceCompletion(ref, widget.occurrence!);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

String _hhmm(int minute) {
  final int clamped = minute.clamp(0, kMinutesPerDay);
  final String hour = (clamped ~/ 60).toString().padLeft(2, '0');
  final String rest = (clamped % 60).toString().padLeft(2, '0');
  return '$hour:$rest';
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {required this.tokens});

  final String text;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: AppTextStyles.sans(
          size: 11,
          weight: FontWeight.w600,
          color: tokens.textMuted,
        ),
      ),
    );
  }
}

class _TitleField extends StatelessWidget {
  const _TitleField({
    required this.controller,
    required this.tokens,
    required this.dotColor,
    required this.onChanged,
  });

  final TextEditingController controller;
  final DesignTokens tokens;
  final Color dotColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AppInput(
            controller: controller,
            placeholder: AppLocalizations.of(
              context,
            ).scheduleEditorTitlePlaceholder,
            label: AppLocalizations.of(context).scheduleEditorTitleLabel,
            textInputAction: TextInputAction.done,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    required this.tags,
    required this.selectedId,
    required this.enabled,
    required this.tokens,
    required this.onSelect,
  });

  final List<FocusTag> tags;
  final String? selectedId;
  final bool enabled;
  final DesignTokens tokens;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: IgnorePointer(
        ignoring: !enabled,
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            _Choice(
              label: AppLocalizations.of(context).scheduleEditorNoTag,
              selected: selectedId == null,
              tokens: tokens,
              dense: true,
              onTap: () => onSelect(null),
            ),
            for (final FocusTag tag in tags)
              _Choice(
                label: tag.name,
                selected: selectedId == tag.id,
                tokens: tokens,
                dense: true,
                dot: scheduleTagTheme(context, tag.colorKey).dot,
                onTap: () => onSelect(tag.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({
    required this.dates,
    required this.selected,
    required this.tokens,
    required this.onSelect,
  });

  final List<DateTime> dates;
  final DateTime selected;
  final DesignTokens tokens;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 6),
        itemBuilder: (BuildContext context, int index) {
          final DateTime date = dates[index];
          final bool active = isSameDate(date, selected);
          return GestureDetector(
            key: ValueKey<String>('editor-date-${dateKey(date)}'),
            onTap: () => onSelect(date),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 46,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: active ? tokens.ctaBg : tokens.bgElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active ? tokens.ctaBg : tokens.hairline,
                  width: 0.8,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    scheduleWeekdayLabel(l10n, date.weekday),
                    style: AppTextStyles.sans(
                      size: 9.5,
                      weight: FontWeight.w500,
                      color: active ? tokens.ctaInk : tokens.textMuted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${date.day}',
                    style: AppTextStyles.mono(
                      size: 15,
                      weight: FontWeight.w600,
                      color: active ? tokens.ctaInk : tokens.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RecurrencePicker extends StatelessWidget {
  const _RecurrencePicker({
    required this.frequency,
    required this.weekdays,
    required this.longTerm,
    required this.endDate,
    required this.tokens,
    required this.onFrequency,
    required this.onWeekday,
    required this.onLongTerm,
    required this.onEndDate,
    required this.anchor,
  });

  final RecurrenceFrequency frequency;
  final Set<int> weekdays;
  final bool longTerm;
  final DateTime? endDate;
  final DesignTokens tokens;
  final ValueChanged<RecurrenceFrequency> onFrequency;
  final ValueChanged<int> onWeekday;
  final ValueChanged<bool> onLongTerm;
  final ValueChanged<DateTime> onEndDate;
  final DateTime anchor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool repeats = frequency != RecurrenceFrequency.none;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            _Choice(
              label: l10n.scheduleRecurrenceNone,
              selected: !repeats,
              tokens: tokens,
              onTap: () => onFrequency(RecurrenceFrequency.none),
            ),
            _Choice(
              label: l10n.scheduleRecurrenceDaily,
              selected: frequency == RecurrenceFrequency.daily,
              tokens: tokens,
              onTap: () => onFrequency(RecurrenceFrequency.daily),
            ),
            _Choice(
              label: l10n.scheduleRecurrenceWorkdays,
              selected: frequency == RecurrenceFrequency.weekdays,
              tokens: tokens,
              onTap: () => onFrequency(RecurrenceFrequency.weekdays),
            ),
            _Choice(
              label: l10n.scheduleRecurrenceWeekly,
              selected: frequency == RecurrenceFrequency.weekly,
              tokens: tokens,
              onTap: () => onFrequency(RecurrenceFrequency.weekly),
            ),
            _Choice(
              label: l10n.scheduleRecurrenceMonthly,
              selected: frequency == RecurrenceFrequency.monthly,
              tokens: tokens,
              onTap: () => onFrequency(RecurrenceFrequency.monthly),
            ),
          ],
        ),
        if (frequency == RecurrenceFrequency.weekly)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (int day = 1; day <= 7; day += 1)
                  _Choice(
                    label: scheduleWeekdayLabel(l10n, day),
                    selected: weekdays.contains(day),
                    tokens: tokens,
                    dense: true,
                    onTap: () => onWeekday(day),
                  ),
              ],
            ),
          ),
        if (repeats)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: <Widget>[
                _Choice(
                  label: l10n.scheduleRecurrenceLongTerm,
                  selected: longTerm,
                  tokens: tokens,
                  dense: true,
                  onTap: () => onLongTerm(!longTerm),
                ),
                const SizedBox(width: 6),
                if (!longTerm)
                  _Choice(
                    label: l10n.scheduleRecurrenceEnd(
                      endDate?.month ?? anchor.month,
                      endDate?.day ?? anchor.day,
                    ),
                    selected: true,
                    tokens: tokens,
                    dense: true,
                    onTap: () {},
                  ),
              ],
            ),
          ),
        if (repeats && !longTerm)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _DateStrip(
              dates: <DateTime>[
                for (int i = 1; i <= 28; i += 1) addDays(anchor, i),
              ],
              selected: endDate ?? addDays(anchor, 7),
              tokens: tokens,
              onSelect: onEndDate,
            ),
          ),
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.startMinute,
    required this.endMinute,
    required this.tokens,
    required this.expanded,
    required this.onToggleClock,
    required this.onDelta,
  });

  final int startMinute;
  final int endMinute;
  final DesignTokens tokens;
  final bool expanded;
  final VoidCallback onToggleClock;
  final ValueChanged<int> onDelta;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        _StepButton(
          id: 'editor-time-earlier',
          icon: const KubaiLineIcon(KubaiLineIcons.minus),
          tokens: tokens,
          onTap: () => onDelta(-15),
          semantics: l10n.scheduleTimeEarlier15,
        ),
        GestureDetector(
          onTap: onToggleClock,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.hairline, width: 0.8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _hhmm(startMinute),
                  style: AppTextStyles.mono(
                    size: 16,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                const SizedBox(width: 4),
                AppIcon(
                  expanded
                      ? const KubaiLineIcon(KubaiLineIcons.chevronUp)
                      : const KubaiLineIcon(KubaiLineIcons.chevronDown),
                  size: 13,
                  color: tokens.textMuted,
                ),
              ],
            ),
          ),
        ),
        _StepButton(
          id: 'editor-time-later',
          icon: const KubaiLineIcon(KubaiLineIcons.plus),
          tokens: tokens,
          onTap: () => onDelta(15),
          semantics: l10n.scheduleTimeLater15,
        ),
        const Spacer(),
        Text(
          l10n.scheduleTimeEndAt(_hhmm(endMinute)),
          style: AppTextStyles.sans(
            size: 11,
            weight: FontWeight.w500,
            color: tokens.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tokens,
    required this.onTap,
    required this.semantics,
    this.id,
  });

  final Widget icon;
  final DesignTokens tokens;
  final VoidCallback onTap;
  final String semantics;
  final String? id;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: id == null ? null : ValueKey<String>(id!),
      button: true,
      label: semantics,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          child: AppIcon(icon, size: 15, color: tokens.inkSecondary),
        ),
      ),
    );
  }
}

class _ClockPad extends StatelessWidget {
  const _ClockPad({required this.tokens, required this.onPick});

  final DesignTokens tokens;
  final ValueChanged<int> onPick;

  static const List<int> _quick = <int>[8, 9, 12, 14, 19, 21];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tokens.hairline, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final int hour in _quick)
                  _Choice(
                    label: '${hour.toString().padLeft(2, '0')}:00',
                    selected: false,
                    tokens: tokens,
                    dense: true,
                    onTap: () => onPick(hour * 60),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: <Widget>[
                for (int hour = 0; hour < 24; hour += 1)
                  GestureDetector(
                    onTap: () => onPick(hour * 60),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 42,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tokens.bgSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: tokens.hairline, width: 0.8),
                      ),
                      child: Text(
                        hour.toString().padLeft(2, '0'),
                        style: AppTextStyles.mono(
                          size: 10,
                          color: tokens.inkSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationRow extends StatelessWidget {
  const _DurationRow({
    required this.duration,
    required this.tokens,
    required this.onChanged,
  });

  final int duration;
  final DesignTokens tokens;
  final ValueChanged<int> onChanged;

  static const List<int> _presets = <int>[30, 45, 60, 90, 120];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        _StepButton(
          icon: const KubaiLineIcon(KubaiLineIcons.minus),
          tokens: tokens,
          semantics: l10n.scheduleDurationDecrease15,
          onTap: () => onChanged(duration - 15),
        ),
        SizedBox(
          width: 52,
          child: Text(
            scheduleDurationShort(l10n, duration),
            textAlign: TextAlign.center,
            style: AppTextStyles.mono(
              size: 14,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
        ),
        _StepButton(
          icon: const KubaiLineIcon(KubaiLineIcons.plus),
          tokens: tokens,
          semantics: l10n.scheduleDurationIncrease15,
          onTap: () => onChanged(duration + 15),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 5,
            runSpacing: 5,
            children: <Widget>[
              for (final int preset in _presets)
                _Choice(
                  label: '$preset',
                  selected: duration == preset,
                  tokens: tokens,
                  dense: true,
                  onTap: () => onChanged(preset),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayRuler extends StatelessWidget {
  const _DayRuler({
    required this.occurrences,
    required this.startMinute,
    required this.durationMinutes,
    required this.tokens,
    required this.onSeek,
  });

  final List<PlanOccurrence> occurrences;
  final int startMinute;
  final int durationMinutes;
  final DesignTokens tokens;
  final ValueChanged<int> onSeek;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        double x(int minute) => minute / kMinutesPerDay * width;
        return GestureDetector(
          onTapDown: (TapDownDetails details) => onSeek(
            snapMinute(
              (details.localPosition.dx / width * kMinutesPerDay).round(),
            ),
          ),
          child: SizedBox(
            height: 40,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: tokens.bgElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: tokens.hairline, width: 0.8),
                    ),
                  ),
                ),
                for (final PlanOccurrence occurrence in occurrences)
                  if (occurrence.startMinute != null)
                    Positioned(
                      left: x(occurrence.startMinute!),
                      top: 6,
                      width: math.max(2, x(occurrence.durationMinutes)),
                      height: 28,
                      child: Container(
                        decoration: BoxDecoration(
                          color: tokens.textMuted.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                Positioned(
                  left: x(startMinute),
                  top: 4,
                  width: math.max(3, x(durationMinutes)),
                  height: 32,
                  child: Container(
                    decoration: BoxDecoration(
                      color: tokens.ctaBg,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MoreSection extends StatelessWidget {
  const _MoreSection({
    required this.expanded,
    required this.tokens,
    required this.reminder,
    required this.onToggle,
    required this.onReminder,
  });

  final bool expanded;
  final DesignTokens tokens;
  final int? reminder;
  final VoidCallback onToggle;
  final ValueChanged<int?> onReminder;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          onTap: onToggle,
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: <Widget>[
              Text(
                l10n.scheduleEditorMore,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: tokens.textMuted,
                ),
              ),
              const SizedBox(width: 4),
              AppIcon(
                expanded
                    ? const KubaiLineIcon(KubaiLineIcons.chevronUp)
                    : const KubaiLineIcon(KubaiLineIcons.chevronDown),
                size: 13,
                color: tokens.textMuted,
              ),
            ],
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                _Choice(
                  label: l10n.scheduleReminderAtStart,
                  selected: reminder == 0,
                  tokens: tokens,
                  dense: true,
                  onTap: () => onReminder(0),
                ),
                for (final int minutes in <int>[5, 10, 15])
                  _Choice(
                    label: l10n.scheduleReminderBefore(minutes),
                    selected: reminder == minutes,
                    tokens: tokens,
                    dense: true,
                    onTap: () => onReminder(minutes),
                  ),
                _Choice(
                  label: l10n.commonClose,
                  selected: reminder == -1,
                  tokens: tokens,
                  dense: true,
                  onTap: () => onReminder(-1),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScopePicker extends StatelessWidget {
  const _ScopePicker({
    required this.scope,
    required this.tokens,
    required this.onSelect,
  });

  final ScheduleApplyScope scope;
  final DesignTokens tokens;
  final ValueChanged<ScheduleApplyScope> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        for (final (ScheduleApplyScope value, String label, String hint)
            in <(ScheduleApplyScope, String, String)>[
              (
                ScheduleApplyScope.single,
                l10n.scheduleApplySingle,
                l10n.scheduleApplySingleHint,
              ),
              (
                ScheduleApplyScope.thisAndFuture,
                l10n.scheduleApplyThisAndFuture,
                l10n.scheduleApplyThisAndFutureHint,
              ),
              (
                ScheduleApplyScope.all,
                l10n.scheduleApplyAll,
                l10n.scheduleApplyAllHint,
              ),
            ])
          GestureDetector(
            key: ValueKey<String>('editor-scope-${value.name}'),
            onTap: () => onSelect(value),
            behavior: HitTestBehavior.opaque,
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: scope == value ? tokens.ctaBg : tokens.bgElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: scope == value ? tokens.ctaBg : tokens.hairline,
                  width: 0.8,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          label,
                          style: AppTextStyles.sans(
                            size: 13,
                            weight: FontWeight.w600,
                            color: scope == value
                                ? tokens.ctaInk
                                : tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hint,
                          style: AppTextStyles.sans(
                            size: 10.5,
                            color: scope == value
                                ? tokens.ctaInk.withValues(alpha: 0.72)
                                : tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (scope == value)
                    KubaiLineIcon(
                      KubaiLineIcons.check,
                      size: 15,
                      color: tokens.ctaInk,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.tokens,
    required this.editing,
    required this.skipped,
    required this.onDelete,
    required this.onSkip,
    required this.onCancel,
    required this.onSave,
  });

  final DesignTokens tokens;
  final bool editing;
  final bool skipped;
  final VoidCallback onDelete;
  final VoidCallback onSkip;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        border: Border(top: BorderSide(color: tokens.hairline, width: 0.8)),
      ),
      child: Row(
        children: <Widget>[
          if (editing) ...<Widget>[
            AppButton(
              label: l10n.commonDelete,
              variant: AppButtonVariant.ghost,
              height: 40,
              labelColor: tokens.danger,
              onPressed: onDelete,
            ),
            const SizedBox(width: 4),
            AppButton(
              label: skipped
                  ? l10n.scheduleFooterRestore
                  : l10n.scheduleFooterSkip,
              variant: AppButtonVariant.ghost,
              height: 40,
              onPressed: onSkip,
            ),
          ],
          const Spacer(),
          AppButton(
            label: l10n.commonCancel,
            variant: AppButtonVariant.ghost,
            height: 40,
            onPressed: onCancel,
          ),
          const SizedBox(width: 8),
          AppButton(
            label: l10n.commonSave,
            height: 40,
            labelColor: tokens.ctaInk,
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
    this.dense = false,
    this.dot,
  });

  final String label;
  final bool selected;
  final DesignTokens tokens;
  final VoidCallback onTap;
  final bool dense;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 9 : 12,
          vertical: dense ? 6 : 8,
        ),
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
                size: dense ? 11 : 12,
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

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.onTap,
    required this.tokens,
  });

  final String label;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: tokens.hairline, width: 0.8),
        ),
        child: Text(
          label,
          style: AppTextStyles.sans(
            size: 11,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}
