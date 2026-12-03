import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/clock.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/services/pending_schedule_departure.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/bottom_nav.dart';
import '../../../data/providers.dart';
import '../../../domain/models/focus_tag.dart';
import '../../../domain/models/plan_block.dart';
import '../../../domain/models/user_settings.dart';
import '../controller/schedule_controller.dart';
import 'widgets/schedule_editor_sheet.dart';

const double _tlStart = 360; // 06:00
const double _tlEnd = 1440; // 24:00
const double _tlHourH = 54;

const List<String> _wdLabels = <String>['一', '二', '三', '四', '五', '六', '日'];

String _fmtTime(int minute) {
  final int h = (minute ~/ 60) % 24;
  final int m = minute % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

String _durLabel(int min) {
  if (min >= 60) {
    final int h = min ~/ 60;
    final int m = min % 60;
    return m == 0 ? '${h}h' : '${h}h${m.toString().padLeft(2, '0')}';
  }
  return '${min}m';
}

String _goalHint(int done, int goal, int hour) {
  final int left = goal - done > 0 ? goal - done : 0;
  if (left <= 0) return '今日目标已达成，剩下的都是额外收获。';
  if (hour >= 23) return '还差 $left 分钟，夜深了，明天继续也好。';
  if (hour < 11) return '还差 $left 分钟，上午正是专注的好时候。';
  if (hour < 18) return '还差 $left 分钟，下午有空就出发。';
  return '还差 $left 分钟，晚上有空随时出发。';
}

class ScheduleView extends ConsumerWidget {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DesignTokens tokens = context.tokens;
    final DateTime now =
        ref.watch(scheduleTickProvider).valueOrNull ??
        ref.watch(clockProvider)();
    final ScheduleDayData data = ref.watch(scheduleDayDataProvider);
    final List<WeekDaySummary> overview = ref.watch(scheduleWeekOverviewProvider);
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final List<FocusTag> tags =
        ref.watch(focusTagsProvider).valueOrNull ?? const <FocusTag>[];
    final Map<String, String> tagNames = <String, String>{
      for (final FocusTag tag in tags) tag.id: tag.name,
    };
    final ScheduleEditorRequest? editing = ref.watch(scheduleEditorProvider);
    final ScheduleUndo? undo = ref.watch(scheduleUndoProvider);

    void depart(PlanBlock block) {
      final DateTime now = ref.read(clockProvider)();
      ref.read(pendingScheduleDepartureProvider.notifier).state =
          PendingScheduleDeparture(
            blockId: block.id,
            durationMinutes: block.durationMinutes,
            tagId: block.tagId,
            createdAt: now,
          );
      unawaited(
        ref.read(focusStoreProvider).markPlanBlockStarted(block.id, now: now),
      );
      context.go(AppTab.explore.path);
    }

    return ColoredBox(
      color: tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            ListView(
              padding: EdgeInsets.fromLTRB(
                22,
                18,
                22,
                BottomNav.reservedHeight(context) + 96,
              ),
              children: <Widget>[
                _Header(
                  tokens: tokens,
                  enabled: settings.scheduleEnabled,
                  onToggle: (bool value) => ref
                      .read(focusStoreProvider)
                      .updateSettings(
                        (UserSettings s) => s.copyWith(scheduleEnabled: value),
                      ),
                ),
                const SizedBox(height: 16),
                _Note(tokens: tokens),
                const SizedBox(height: 16),
                _WeekOverview(
                  tokens: tokens,
                  overview: overview,
                  selected: data.weekday,
                  todayWeekday: now.weekday,
                  onSelect: (int weekday) =>
                      ref.read(scheduleFilterProvider.notifier).select(weekday),
                ),
                const SizedBox(height: 14),
                _Timeline(
                  tokens: tokens,
                  data: data,
                  tagNames: tagNames,
                  onEdit: (PlanBlock b) =>
                      ref.read(scheduleEditorProvider.notifier).state =
                          ScheduleEditorRequest(
                            block: b,
                            initialWeekday: data.weekday,
                          ),
                ),
                const SizedBox(height: 24),
                _FreeSection(
                  tokens: tokens,
                  data: data,
                  tagNames: tagNames,
                  onToggleDone: (PlanBlock block) => ref
                      .read(focusStoreProvider)
                      .upsertPlanBlock(block.copyWith(done: !block.done)),
                  onEdit: (PlanBlock b) =>
                      ref.read(scheduleEditorProvider.notifier).state =
                          ScheduleEditorRequest(
                            block: b,
                            initialWeekday: data.weekday,
                          ),
                  onEditGoal: () => ref
                      .read(overlayControllerProvider.notifier)
                      .open(const SettingsOverlay()),
                ),
              ],
            ),
            Positioned(
              right: 20,
              bottom: BottomNav.reservedHeight(context) + 16,
              child: _Fab(
                tokens: tokens,
                onTap: () => ref.read(scheduleEditorProvider.notifier).state =
                    ScheduleEditorRequest(initialWeekday: data.weekday),
              ),
            ),
            if (editing != null)
              Positioned.fill(
                child: ScheduleEditorSheet(
                  request: editing,
                  onDepart: (PlanBlock block) {
                    ref.read(scheduleEditorProvider.notifier).state = null;
                    depart(block);
                  },
                ),
              ),
            if (undo != null && undo.blocks.isNotEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: BottomNav.reservedHeight(context) + 12,
                child: _UndoBanner(
                  key: ValueKey<Object>(undo),
                  tokens: tokens,
                  count: undo.blocks.length,
                  onUndo: () {
                    ref
                        .read(focusStoreProvider)
                        .upsertPlanBlocks(undo.blocks);
                    ref.read(scheduleUndoProvider.notifier).state = null;
                  },
                  onExpire: () =>
                      ref.read(scheduleUndoProvider.notifier).state = null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.tokens,
    required this.enabled,
    required this.onToggle,
  });

  final DesignTokens tokens;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '每周课表 · 计划是提醒，不是强制',
                style: AppTextStyles.sans(
                  size: 11,
                  letterSpacing: 0.6,
                  color: tokens.inkMuted,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '专注课表',
                style: AppTextStyles.editorial(
                  size: 30,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AppSwitch(
          label: '课表提醒',
          value: enabled,
          showLabel: false,
          onChanged: onToggle,
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.hairline),
      ),
      child: Text(
        '定好时间的到点轻提醒，没定时间的随手记下——课表帮你省下决定的时间，而不是约束你。',
        style: AppTextStyles.sans(size: 11.5, height: 1.65, color: tokens.inkSecondary),
      ),
    );
  }
}

class _WeekOverview extends StatelessWidget {
  const _WeekOverview({
    required this.tokens,
    required this.overview,
    required this.selected,
    required this.todayWeekday,
    required this.onSelect,
  });

  final DesignTokens tokens;
  final List<WeekDaySummary> overview;
  final int selected;
  final int todayWeekday;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final int today = todayWeekday;
    return Row(
      children: <Widget>[
        for (final WeekDaySummary day in overview)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: day.weekday == overview.last.weekday ? 0 : 6,
              ),
              child: _DayCell(
                tokens: tokens,
                summary: day,
                selected: day.weekday == selected,
                isToday: day.weekday == today,
                onTap: () => onSelect(day.weekday),
              ),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.tokens,
    required this.summary,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DesignTokens tokens;
  final WeekDaySummary summary;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = selected ? tokens.ctaInk : tokens.inkSecondary;
    final String sum = summary.isEmpty
        ? '空'
        : '${summary.planCount}计·${summary.freeCount}自';
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: selected ? tokens.ctaBg : tokens.bgSurface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? tokens.ctaBg : tokens.hairline,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _wdLabels[summary.weekday - 1],
                  style: AppTextStyles.sans(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: fg,
                  ),
                ),
                if (isToday) ...<Widget>[
                  const SizedBox(width: 3),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: fg.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Text(
              sum,
              style: AppTextStyles.mono(
                size: 8.5,
                color: fg.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlacedBlock {
  const _PlacedBlock(this.block, this.col, this.ncols);
  final PlanBlock block;
  final int col;
  final int ncols;
}

List<_PlacedBlock> _layoutColumns(List<PlanBlock> plans) {
  final List<_PlacedBlock> out = <_PlacedBlock>[];
  final List<List<PlanBlock>> clusters = <List<PlanBlock>>[];
  List<PlanBlock>? current;
  int clusterMaxEnd = 0;
  for (final PlanBlock b in plans) {
    final int start = b.startMinute ?? 0;
    final int end = start + b.durationMinutes;
    if (current == null || start >= clusterMaxEnd) {
      current = <PlanBlock>[];
      clusters.add(current);
      clusterMaxEnd = start;
    }
    current.add(b);
    if (end > clusterMaxEnd) clusterMaxEnd = end;
  }
  for (final List<PlanBlock> cluster in clusters) {
    final List<int> colEnds = <int>[];
    final List<int> cols = <int>[];
    for (final PlanBlock b in cluster) {
      final int start = b.startMinute ?? 0;
      final int end = start + b.durationMinutes;
      int placed = -1;
      for (int i = 0; i < colEnds.length; i++) {
        if (colEnds[i] <= start) {
          placed = i;
          colEnds[i] = end;
          break;
        }
      }
      if (placed < 0) {
        placed = colEnds.length;
        colEnds.add(end);
      }
      cols.add(placed);
    }
    final int ncols = colEnds.length;
    for (int i = 0; i < cluster.length; i++) {
      out.add(_PlacedBlock(cluster[i], cols[i], ncols));
    }
  }
  return out;
}

class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.tokens,
    required this.data,
    required this.tagNames,
    required this.onEdit,
  });

  final DesignTokens tokens;
  final ScheduleDayData data;
  final Map<String, String> tagNames;
  final ValueChanged<PlanBlock> onEdit;

  @override
  Widget build(BuildContext context) {
    const double totalH = (_tlEnd - _tlStart) / 60 * _tlHourH;
    final int hours = ((_tlEnd - _tlStart) / 60).round();
    final List<_PlacedBlock> placed = _layoutColumns(data.plans);
    final String? nextId = data.isToday
        ? data.plans
              .where((PlanBlock b) => (b.startMinute ?? 0) > data.nowMinute)
              .map((PlanBlock b) => b.id)
              .cast<String?>()
              .firstWhere((String? _) => true, orElse: () => null)
        : null;
    final bool showNow =
        data.isToday && data.nowMinute >= _tlStart && data.nowMinute < _tlEnd;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 42,
          height: totalH,
          child: Stack(
            children: <Widget>[
              for (int i = 0; i <= hours; i++)
                Positioned(
                  top: i * _tlHourH - 6,
                  right: 4,
                  child: Text(
                    '${(_tlStart ~/ 60 + i).toString().padLeft(2, '0')}:00',
                    style: AppTextStyles.mono(size: 9, color: tokens.inkMuted),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double w = constraints.maxWidth;
              return SizedBox(
                height: totalH,
                child: Stack(
                  children: <Widget>[
                    for (int i = 0; i < hours; i++)
                      Positioned(
                        top: i * _tlHourH,
                        left: 0,
                        right: 0,
                        child: Container(height: 1, color: tokens.hairline),
                      ),
                    for (final _PlacedBlock p in placed)
                      _TimelineBlock(
                        tokens: tokens,
                        placed: p,
                        width: w / p.ncols - 4,
                        left: p.col / p.ncols * w,
                        tagName:
                            tagNames[p.block.tagId] ?? '专注',
                        isToday: data.isToday,
                        nowMinute: data.nowMinute,
                        isNext: p.block.id == nextId,
                        onTap: () => onEdit(p.block),
                      ),
                    if (showNow)
                      Positioned(
                        top: (data.nowMinute - _tlStart) / 60 * _tlHourH,
                        left: 0,
                        right: 0,
                        child: Container(height: 1.5, color: tokens.inkPrimary),
                      ),
                    if (data.plans.isEmpty)
                      Positioned.fill(
                        child: Center(
                          child: _TimelineEmpty(
                            tokens: tokens,
                            isToday: data.isToday,
                            weekday: data.weekday,
                            hasFree: data.frees.isNotEmpty,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TimelineBlock extends StatelessWidget {
  const _TimelineBlock({
    required this.tokens,
    required this.placed,
    required this.width,
    required this.left,
    required this.tagName,
    required this.isToday,
    required this.nowMinute,
    required this.isNext,
    required this.onTap,
  });

  final DesignTokens tokens;
  final _PlacedBlock placed;
  final double width;
  final double left;
  final String tagName;
  final bool isToday;
  final int nowMinute;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PlanBlock b = placed.block;
    final int start = b.startMinute ?? 0;
    final int end = start + b.durationMinutes;
    final double top = (start - _tlStart) / 60 * _tlHourH;
    final double height = (b.durationMinutes / 60 * _tlHourH).clamp(18, double.infinity);
    final bool past = isToday && nowMinute >= end;
    final bool now = isToday && nowMinute >= start && nowMinute < end;
    final bool showMeta = height >= 36;

    return Positioned(
      top: top,
      left: left,
      width: width,
      height: height,
      child: GestureDetector(
        key: ValueKey<String>('schedule-block-${placed.block.id}'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: past ? 0.55 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: now ? tokens.inkPrimary : tokens.hairline,
              width: now ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      tagName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ),
                  if (isNext)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: tokens.ctaBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '下一个',
                        style: AppTextStyles.sans(
                          size: 8,
                          color: tokens.ctaInk,
                        ),
                      ),
                    ),
                ],
              ),
              if (showMeta)
                Text(
                  '${_fmtTime(start)}–${_fmtTime(end)}',
                  style: AppTextStyles.mono(size: 9.5, color: tokens.inkMuted),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _TimelineEmpty extends StatelessWidget {
  const _TimelineEmpty({
    required this.tokens,
    required this.isToday,
    required this.weekday,
    required this.hasFree,
  });

  final DesignTokens tokens;
  final bool isToday;
  final int weekday;
  final bool hasFree;

  @override
  Widget build(BuildContext context) {
    final String title = isToday
        ? '今天还没有带时间的安排'
        : '周${_wdLabels[weekday - 1]}还没有带时间的安排';
    final String sub = hasFree ? '下方的自由专注可随时出发' : '点右下角 ＋ 添加一个条目';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: AppTextStyles.sans(
            size: 12.5,
            weight: FontWeight.w600,
            color: tokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          sub,
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
      ],
    );
  }
}

class _FreeSection extends StatelessWidget {
  const _FreeSection({
    required this.tokens,
    required this.data,
    required this.tagNames,
    required this.onToggleDone,
    required this.onEdit,
    required this.onEditGoal,
  });

  final DesignTokens tokens;
  final ScheduleDayData data;
  final Map<String, String> tagNames;
  final ValueChanged<PlanBlock> onToggleDone;
  final ValueChanged<PlanBlock> onEdit;
  final VoidCallback onEditGoal;

  @override
  Widget build(BuildContext context) {
    final String head = data.isToday
        ? '自由专注 · 今日目标'
        : '自由专注 · 周${_wdLabels[data.weekday - 1]}';
    final int hour = data.isToday ? data.nowMinute ~/ 60 : 9;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                head,
                style: AppTextStyles.sans(
                  size: 11,
                  letterSpacing: 0.4,
                  weight: FontWeight.w600,
                  color: tokens.inkMuted,
                ),
              ),
            ),
            GestureDetector(
              onTap: onEditGoal,
              behavior: HitTestBehavior.opaque,
              child: Text(
                '改目标',
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  color: tokens.inkSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _GoalCard(
          tokens: tokens,
          done: data.doneMinutes,
          goal: data.goalMinutes,
          hint: _goalHint(data.doneMinutes, data.goalMinutes, hour),
        ),
        const SizedBox(height: 14),
        if (data.frees.isEmpty)
          _FreeEmpty(tokens: tokens)
        else
          for (final PlanBlock b in data.frees)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FreeItem(
                tokens: tokens,
                block: b,
                tagName: tagNames[b.tagId] ?? '专注',
                onToggle: () => onToggleDone(b),
                onEdit: () => onEdit(b),
              ),
            ),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.tokens,
    required this.done,
    required this.goal,
    required this.hint,
  });

  final DesignTokens tokens;
  final int done;
  final int goal;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final double ratio = goal <= 0 ? 0 : (done / goal).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '今日目标',
                style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
              ),
              const Spacer(),
              Text(
                '$goal',
                style: AppTextStyles.mono(
                  size: 26,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 3, bottom: 3),
                child: Text(
                  '分',
                  style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: ColoredBox(color: tokens.bgElevated),
                  ),
                  FractionallySizedBox(
                    widthFactor: ratio,
                    heightFactor: 1,
                    child: ColoredBox(color: tokens.inkPrimary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '已专注 $done 分 · $hint',
            style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _FreeItem extends StatelessWidget {
  const _FreeItem({
    required this.tokens,
    required this.block,
    required this.tagName,
    required this.onToggle,
    required this.onEdit,
  });

  final DesignTokens tokens;
  final PlanBlock block;
  final String tagName;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final bool done = block.done;
    return GestureDetector(
      onTap: onEdit,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: <Widget>[
          GestureDetector(
            key: ValueKey<String>('schedule-free-check-${block.id}'),
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: done ? tokens.ctaBg : const Color(0x00000000),
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? tokens.ctaBg : tokens.hairline,
                  width: 1.5,
                ),
              ),
              child: done
                  ? Icon(LucideIcons.check, size: 13, color: tokens.ctaInk)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tagName,
              style: AppTextStyles.sans(
                size: 13,
                weight: FontWeight.w600,
                color: done ? tokens.inkMuted : tokens.inkPrimary,
              ),
            ),
          ),
          Text(
            _durLabel(block.durationMinutes),
            style: AppTextStyles.mono(size: 11.5, color: tokens.inkMuted),
          ),
        ],
      ),
      ),
    );
  }
}

class _FreeEmpty extends StatelessWidget {
  const _FreeEmpty({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '还没有自由条目',
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w600,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '不设时段，随手记下今天想专注的事',
            style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _UndoBanner extends StatefulWidget {
  const _UndoBanner({
    super.key,
    required this.tokens,
    required this.count,
    required this.onUndo,
    required this.onExpire,
  });

  final DesignTokens tokens;
  final int count;
  final VoidCallback onUndo;
  final VoidCallback onExpire;

  @override
  State<_UndoBanner> createState() => _UndoBannerState();
}

class _UndoBannerState extends State<_UndoBanner> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 4), widget.onExpire);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: widget.tokens.ctaBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              '已删除 ${widget.count} 个条目',
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: widget.tokens.ctaInk,
              ),
            ),
          ),
          GestureDetector(
            key: const ValueKey<String>('schedule-undo'),
            onTap: widget.onUndo,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                '撤销',
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: widget.tokens.ctaInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fab extends StatelessWidget {
  const _Fab({required this.tokens, required this.onTap});

  final DesignTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey<String>('schedule-add-fab'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: tokens.ctaBg,
          shape: BoxShape.circle,
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Icon(LucideIcons.plus, size: 24, color: tokens.ctaInk),
      ),
    );
  }
}