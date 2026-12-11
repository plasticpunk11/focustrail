import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/clock.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/bottom_nav.dart';
import '../../../core/widgets/fullscreen_page.dart';
import '../../../data/providers.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/plan_occurrence.dart';
import '../../../domain/services/timeline_layout.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../controller/schedule_actions.dart';
import '../controller/schedule_view_controller.dart';
import 'widgets/schedule_editor_sheet.dart';
import 'widgets/schedule_filter_sheet.dart';
import 'widgets/schedule_flexible_sheet.dart';
import 'widgets/schedule_grid.dart';
import 'widgets/schedule_header.dart';
import 'widgets/schedule_now_bar.dart';
import 'widgets/schedule_overlap_sheet.dart';
import 'widgets/schedule_scope_sheet.dart';
import 'widgets/schedule_undo_bar.dart';
import 'widgets/schedule_week_strip.dart';

/// 日程页：日 / 三日 / 周 时间网格（移动端优先）。
class ScheduleView extends ConsumerWidget {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final ScheduleViewState view = ref.watch(scheduleViewProvider);
    final List<PlanOccurrence> occurrences = ref.watch(
      scheduleVisibleOccurrencesProvider,
    );
    final TimelineLayout layout = buildTimelineLayout(
      occurrences: occurrences,
      collapseEmpty: view.collapseEmpty,
      expandedHours: view.expandedHours,
    );
    final DateTime now =
        ref.watch(scheduleNowProvider).valueOrNull ??
        ref.watch(clockProvider)();
    final Map<String, FocusTag> tags = _tagMap(ref);
    final List<DateTime> dates = ref.watch(scheduleVisibleDatesProvider);

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                ScheduleHeader(
                  onToggleFullscreen: () => _openFullscreen(context, ref),
                  onFilter: () => ScheduleFilterSheet.show(context),
                  onCreate: () => _openEditor(context, ref),
                  onOpenFlexible: () => ScheduleFlexibleSheet.show(
                    context,
                    date: view.anchorDate,
                  ),
                ),
                if (view.mode == ScheduleViewMode.day)
                  const ScheduleWeekStrip(),
                ScheduleNowBar(
                  dates: dates,
                  anchorDate: view.anchorDate,
                  occurrences: occurrences,
                  titleOf: (PlanOccurrence occurrence) => occurrence.titleFor(
                    tags[occurrence.tagId]?.name,
                    fallback: AppLocalizations.of(context).scheduleUntitled,
                  ),
                  now: now,
                  isDayMode: view.mode == ScheduleViewMode.day,
                  onStartFocus: (PlanOccurrence occurrence) =>
                      _startFocus(context, ref, occurrence),
                ),
                Expanded(
                  child: ScheduleGrid(
                    dates: dates,
                    occurrences: occurrences,
                    tags: tags,
                    layout: layout,
                    now: now,
                    isDayMode: view.mode == ScheduleViewMode.day,
                    onTapOccurrence: (PlanOccurrence occurrence) =>
                        ScheduleEditorSheet.show(
                          context,
                          occurrence: occurrence,
                        ),
                    onToggleComplete: (PlanOccurrence occurrence) =>
                        setOccurrenceCompleted(
                          ref,
                          occurrence,
                          !occurrence.isCompleted,
                        ),
                    onExpandSegment: (TimelineSegment segment) => ref
                        .read(scheduleViewProvider.notifier)
                        .expandSegment(segment),
                    onCreateAt: (DateTime date, int startMinute) =>
                        ScheduleEditorSheet.show(
                          context,
                          date: date,
                          startMinute: startMinute,
                        ),
                    onTapCluster: (List<PlanOccurrence> occurrences) =>
                        ScheduleOverlapSheet.show(context, occurrences),
                    onOpenFlexibleDate: (DateTime date) =>
                        ScheduleFlexibleSheet.show(context, date: date),
                    onMoveOccurrence: _moveHandler(context, ref),
                    onResizeOccurrence: _resizeHandler(context, ref),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: BottomNav.reservedHeight(context) + 12,
              child: const ScheduleUndoBar(),
            ),
          ],
        ),
      ),
    );
  }

  void _openFullscreen(BuildContext context, WidgetRef ref) {
    final ScheduleViewController controller = ref.read(
      scheduleViewProvider.notifier,
    );
    final ScheduleViewMode previous = ref.read(scheduleViewProvider).mode;
    controller.setMode(ScheduleViewMode.week);
    Navigator.of(context)
        .push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 220),
            reverseTransitionDuration: const Duration(milliseconds: 180),
            pageBuilder: (BuildContext context, _, _) =>
                const _FullscreenSchedule(),
            transitionsBuilder:
                (
                  BuildContext context,
                  Animation<double> animation,
                  Animation<double> secondaryAnimation,
                  Widget child,
                ) => FadeTransition(opacity: animation, child: child),
          ),
        )
        .whenComplete(() => controller.setMode(previous));
  }
}

class _FullscreenSchedule extends ConsumerWidget {
  const _FullscreenSchedule();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScheduleViewState view = ref.watch(scheduleViewProvider);
    final List<PlanOccurrence> occurrences = ref.watch(
      scheduleVisibleOccurrencesProvider,
    );
    final TimelineLayout layout = buildTimelineLayout(
      occurrences: occurrences,
      collapseEmpty: view.collapseEmpty,
      expandedHours: view.expandedHours,
    );
    final DateTime now =
        ref.watch(scheduleNowProvider).valueOrNull ??
        ref.watch(clockProvider)();

    return FullscreenPage(
      title: AppLocalizations.of(context).tabSchedule,
      child: Column(
        children: <Widget>[
          if (view.mode == ScheduleViewMode.day) const ScheduleWeekStrip(),
          ScheduleNowBar(
            dates: ref.watch(scheduleVisibleDatesProvider),
            anchorDate: view.anchorDate,
            occurrences: occurrences,
            titleOf: (PlanOccurrence occurrence) {
              final Map<String, FocusTag> tags = _tagMap(ref);
              return occurrence.titleFor(
                tags[occurrence.tagId]?.name,
                fallback: AppLocalizations.of(context).scheduleUntitled,
              );
            },
            now: now,
            isDayMode: view.mode == ScheduleViewMode.day,
            onStartFocus: (PlanOccurrence occurrence) =>
                _startFocus(context, ref, occurrence),
          ),
          Expanded(
            child: ScheduleGrid(
              dates: ref.watch(scheduleVisibleDatesProvider),
              occurrences: occurrences,
              tags: _tagMap(ref),
              layout: layout,
              now: now,
              isDayMode: view.mode == ScheduleViewMode.day,
              onTapOccurrence: (PlanOccurrence occurrence) =>
                  ScheduleEditorSheet.show(context, occurrence: occurrence),
              onToggleComplete: (PlanOccurrence occurrence) =>
                  setOccurrenceCompleted(
                    ref,
                    occurrence,
                    !occurrence.isCompleted,
                  ),
              onExpandSegment: (TimelineSegment segment) => ref
                  .read(scheduleViewProvider.notifier)
                  .expandSegment(segment),
              onCreateAt: (DateTime date, int startMinute) =>
                  ScheduleEditorSheet.show(
                    context,
                    date: date,
                    startMinute: startMinute,
                  ),
              onTapCluster: (List<PlanOccurrence> occurrences) =>
                  ScheduleOverlapSheet.show(context, occurrences),
              onOpenFlexibleDate: (DateTime date) =>
                  ScheduleFlexibleSheet.show(context, date: date),
              onMoveOccurrence: _moveHandler(context, ref),
              onResizeOccurrence: _resizeHandler(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}

Map<String, FocusTag> _tagMap(WidgetRef ref) => <String, FocusTag>{
  for (final FocusTag tag
      in ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[])
    tag.id: tag,
};

void _openEditor(BuildContext context, WidgetRef ref) {
  final DateTime anchor = ref.read(scheduleViewProvider).anchorDate;
  ScheduleEditorSheet.show(context, date: anchor);
}

/// 「专注」：写入出发预填后跳到探索页计时。
Future<void> _startFocus(
  BuildContext context,
  WidgetRef ref,
  PlanOccurrence occurrence,
) async {
  final GoRouter router = GoRouter.of(context);
  await prepareFocusFromOccurrence(ref, occurrence);
  if (!context.mounted) return;
  router.go(AppTab.explore.path);
}

void Function(PlanOccurrence, DateTime, int) _moveHandler(
  BuildContext context,
  WidgetRef ref,
) => (PlanOccurrence occurrence, DateTime date, int startMinute) async {
  final ScheduleApplyScope? scope = await _resolveScope(context, occurrence);
  if (scope == null) return;
  await moveScheduleOccurrence(
    ref,
    occurrence,
    date: date,
    startMinute: startMinute,
    scope: scope,
  );
};

void Function(PlanOccurrence, int) _resizeHandler(
  BuildContext context,
  WidgetRef ref,
) => (PlanOccurrence occurrence, int durationMinutes) async {
  final ScheduleApplyScope? scope = await _resolveScope(context, occurrence);
  if (scope == null) return;
  await resizeScheduleOccurrence(
    ref,
    occurrence,
    durationMinutes: durationMinutes,
    scope: scope,
  );
};

/// 非重复条目直接写入；重复条目先问作用范围（取消则不写）。
Future<ScheduleApplyScope?> _resolveScope(
  BuildContext context,
  PlanOccurrence occurrence,
) async {
  if (!occurrence.item.repeats) return ScheduleApplyScope.single;
  return ScheduleScopeSheet.show(context, date: occurrence.date);
}
