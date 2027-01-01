part of 'schedule_editor_sheet.dart';

/// 编辑器顶部栏：标题 + 编辑态快捷动作（专注 / 明天 / 复制）+ 关闭。
class _EditorHeader extends StatelessWidget {
  const _EditorHeader({
    required this.editing,
    required this.tokens,
    required this.onClose,
    required this.onQuickFocus,
    required this.onTomorrow,
    required this.onDuplicate,
  });

  final bool editing;
  final DesignTokens tokens;
  final VoidCallback onClose;
  final VoidCallback onQuickFocus;
  final VoidCallback onTomorrow;
  final VoidCallback onDuplicate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              editing
                  ? l10n.scheduleEditorTitleEdit
                  : l10n.scheduleEditorTitleNew,
              style: AppTextStyles.editorial(
                size: 19,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ),
          if (editing) ...<Widget>[
            _QuickAction(
              label: l10n.scheduleEditorQuickFocus,
              onTap: onQuickFocus,
              tokens: tokens,
            ),
            const SizedBox(width: 6),
            _QuickAction(
              label: l10n.scheduleDayTomorrow,
              onTap: onTomorrow,
              tokens: tokens,
            ),
            const SizedBox(width: 6),
            _QuickAction(
              label: l10n.scheduleEditorQuickDuplicate,
              onTap: onDuplicate,
              tokens: tokens,
            ),
            const SizedBox(width: 4),
          ],
          GestureDetector(
            onTap: onClose,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 30,
              height: 30,
              child: KubaiLineIcon(
                KubaiLineIcons.x,
                size: 17,
                color: tokens.inkSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 基础信息区块：标题、速记提示、标签，以及单次作用域下的只读提示。
class _BasicsSection extends StatelessWidget {
  const _BasicsSection({
    required this.tokens,
    required this.titleController,
    required this.dotColor,
    required this.onTitleChanged,
    required this.quickHint,
    required this.tags,
    required this.tagId,
    required this.tagEnabled,
    required this.onTagSelect,
    required this.singleScopeNotice,
  });

  final DesignTokens tokens;
  final TextEditingController titleController;
  final Color dotColor;
  final ValueChanged<String> onTitleChanged;
  final Widget? quickHint;
  final List<FocusTag> tags;
  final String? tagId;
  final bool tagEnabled;
  final ValueChanged<String?> onTagSelect;
  final String? singleScopeNotice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: tokens.bgCanvas,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: tokens.hairline, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _TitleField(
                controller: titleController,
                tokens: tokens,
                dotColor: dotColor,
                onChanged: onTitleChanged,
              ),
              ?quickHint,
              const SizedBox(height: 10),
              _TagRow(
                tags: tags,
                selectedId: tagId,
                enabled: tagEnabled,
                tokens: tokens,
                onSelect: onTagSelect,
              ),
            ],
          ),
        ),
        if (singleScopeNotice != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              singleScopeNotice!,
              style: AppTextStyles.sans(size: 10.5, color: tokens.textMuted),
            ),
          ),
      ],
    );
  }
}

/// 安排区块：安排方式、日期条、重复规则、时间/时钟/标尺/空档/重叠/时长。
class _ScheduleSection extends StatelessWidget {
  const _ScheduleSection({
    required this.tokens,
    required this.today,
    required this.flexible,
    required this.date,
    required this.frequency,
    required this.weekdays,
    required this.longTerm,
    required this.endDate,
    required this.startMinute,
    required this.endMinute,
    required this.duration,
    required this.showClock,
    required this.others,
    required this.slots,
    required this.overlaps,
    required this.overlapLabel,
    required this.onFlexibleChanged,
    required this.onDateSelected,
    required this.onFrequencyChanged,
    required this.onWeekdayToggled,
    required this.onLongTermChanged,
    required this.onEndDateChanged,
    required this.onToggleClock,
    required this.onStartDelta,
    required this.onClockPick,
    required this.onSeek,
    required this.onSlotPick,
    required this.onDurationChanged,
  });

  final DesignTokens tokens;
  final DateTime today;
  final bool flexible;
  final DateTime date;
  final RecurrenceFrequency frequency;
  final Set<int> weekdays;
  final bool longTerm;
  final DateTime? endDate;
  final int startMinute;
  final int endMinute;
  final int duration;
  final bool showClock;
  final List<PlanOccurrence> others;
  final List<FreeSlot> slots;
  final List<PlanOccurrence> overlaps;
  final String overlapLabel;
  final ValueChanged<bool> onFlexibleChanged;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<RecurrenceFrequency> onFrequencyChanged;
  final ValueChanged<int> onWeekdayToggled;
  final ValueChanged<bool> onLongTermChanged;
  final ValueChanged<DateTime> onEndDateChanged;
  final VoidCallback onToggleClock;
  final ValueChanged<int> onStartDelta;
  final ValueChanged<int> onClockPick;
  final ValueChanged<int> onSeek;
  final ValueChanged<int> onSlotPick;
  final ValueChanged<int> onDurationChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Row(
            children: <Widget>[
              Text(
                l10n.scheduleEditorArrangeMode,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: tokens.textMuted,
                ),
              ),
              const Spacer(),
              Text(
                flexible
                    ? l10n.scheduleEditorFlexibleHint
                    : l10n.scheduleEditorFixedHint,
                style: AppTextStyles.sans(size: 10, color: tokens.textMuted),
              ),
            ],
          ),
        ),
        AppSegmentedControl<_ArrangeMode>(
          options: <_ArrangeMode, String>{
            _ArrangeMode.fixed: l10n.scheduleEditorArrangeFixed,
            _ArrangeMode.flexible: l10n.scheduleEditorArrangeFlexible,
          },
          value: flexible ? _ArrangeMode.flexible : _ArrangeMode.fixed,
          expand: true,
          label: l10n.scheduleEditorArrangeMode,
          onChanged: (_ArrangeMode mode) =>
              onFlexibleChanged(mode == _ArrangeMode.flexible),
        ),
        _SectionLabel(l10n.scheduleEditorDateSection, tokens: tokens),
        _DateStrip(
          dates: <DateTime>[for (int i = -1; i < 14; i += 1) addDays(today, i)],
          selected: date,
          tokens: tokens,
          onSelect: onDateSelected,
        ),
        const SizedBox(height: 10),
        _RecurrencePicker(
          frequency: frequency,
          weekdays: weekdays,
          longTerm: longTerm,
          endDate: endDate,
          tokens: tokens,
          onFrequency: onFrequencyChanged,
          onWeekday: onWeekdayToggled,
          onLongTerm: onLongTermChanged,
          onEndDate: onEndDateChanged,
          anchor: date,
        ),
        if (!flexible) ...<Widget>[
          _SectionLabel(l10n.scheduleEditorTimeSection, tokens: tokens),
          _TimeRow(
            startMinute: startMinute,
            endMinute: endMinute,
            tokens: tokens,
            expanded: showClock,
            onToggleClock: onToggleClock,
            onDelta: onStartDelta,
          ),
          if (showClock) _ClockPad(tokens: tokens, onPick: onClockPick),
          const SizedBox(height: 10),
          _DayRuler(
            occurrences: others,
            startMinute: startMinute,
            durationMinutes: duration,
            tokens: tokens,
            onSeek: onSeek,
          ),
          if (slots.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final FreeSlot slot in slots)
                    _Choice(
                      label:
                          '${_hhmm(slot.startMinute)}–${_hhmm(slot.endMinute)}',
                      selected: false,
                      tokens: tokens,
                      dense: true,
                      onTap: () => onSlotPick(slot.startMinute),
                    ),
                ],
              ),
            ),
          if (overlaps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: <Widget>[
                  KubaiLineIcon(
                    KubaiLineIcons.rows,
                    size: 12,
                    color: tokens.warning,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      l10n.scheduleEditorOverlapNotice(overlapLabel),
                      style: AppTextStyles.sans(
                        size: 10.5,
                        color: tokens.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          _DurationRow(
            duration: duration,
            tokens: tokens,
            onChanged: onDurationChanged,
          ),
        ],
      ],
    );
  }
}

/// 备注区块：备注输入、更多设置（提醒）、重置完成态、重复作用域。
class _NotesSection extends StatelessWidget {
  const _NotesSection({
    required this.tokens,
    required this.notesController,
    required this.notesEnabled,
    required this.showMore,
    required this.reminder,
    required this.onToggleMore,
    required this.onReminderChanged,
    required this.showResetCompletion,
    required this.onResetCompletion,
    required this.showScope,
    required this.scope,
    required this.onScopeSelect,
  });

  final DesignTokens tokens;
  final TextEditingController notesController;
  final bool notesEnabled;
  final bool showMore;
  final int? reminder;
  final VoidCallback onToggleMore;
  final ValueChanged<int?> onReminderChanged;
  final bool showResetCompletion;
  final VoidCallback onResetCompletion;
  final bool showScope;
  final ScheduleApplyScope scope;
  final ValueChanged<ScheduleApplyScope> onScopeSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _SectionLabel(l10n.scheduleEditorNotesSection, tokens: tokens),
        AppInput(
          controller: notesController,
          placeholder: l10n.scheduleEditorNotesPlaceholder,
          maxLines: 3,
          enabled: notesEnabled,
          label: l10n.scheduleEditorNotesSection,
        ),
        const SizedBox(height: 12),
        _MoreSection(
          expanded: showMore,
          tokens: tokens,
          reminder: reminder,
          onToggle: onToggleMore,
          onReminder: onReminderChanged,
        ),
        if (showResetCompletion)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: onResetCompletion,
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: <Widget>[
                  AppIcon(
                    const KubaiLineIcon(KubaiLineIcons.rotateCcw),
                    size: 13,
                    color: tokens.inkSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.scheduleEditorResetAuto,
                    style: AppTextStyles.sans(
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (showScope) ...<Widget>[
          _SectionLabel(l10n.scheduleEditorScopeSection, tokens: tokens),
          _ScopePicker(scope: scope, tokens: tokens, onSelect: onScopeSelect),
        ],
      ],
    );
  }
}
