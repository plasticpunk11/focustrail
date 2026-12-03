import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../data/providers.dart';
import '../../../domain/models/plan_block.dart';
import '../../../domain/models/user_settings.dart';

/// 课表瞬态状态：当前选中的星期（1=周一 … 7=周日）。
@immutable
class ScheduleFilter {
  const ScheduleFilter({required this.selectedWeekday});

  final int selectedWeekday;

  ScheduleFilter copyWith({int? selectedWeekday}) =>
      ScheduleFilter(selectedWeekday: selectedWeekday ?? this.selectedWeekday);

  @override
  bool operator ==(Object other) =>
      other is ScheduleFilter && other.selectedWeekday == selectedWeekday;

  @override
  int get hashCode => selectedWeekday.hashCode;
}

class ScheduleFilterController extends Notifier<ScheduleFilter> {
  @override
  ScheduleFilter build() {
    final DateTime now = ref.watch(clockProvider)();
    return ScheduleFilter(selectedWeekday: now.weekday);
  }

  void select(int weekday) => state = state.copyWith(selectedWeekday: weekday);
}

final NotifierProvider<ScheduleFilterController, ScheduleFilter>
scheduleFilterProvider =
    NotifierProvider<ScheduleFilterController, ScheduleFilter>(
      ScheduleFilterController.new,
    );

/// 每 20 秒推进一次「现在」，用于时间轴当前线与「下一个」自动刷新。
///
/// 测试可将其覆盖为空流，避免常驻定时器影响 `pumpAndSettle`。
final AutoDisposeStreamProvider<DateTime> scheduleTickProvider =
    StreamProvider.autoDispose<DateTime>((ref) {
      final DateTime Function() clock = ref.watch(clockProvider);
      return Stream<DateTime>.periodic(
        const Duration(seconds: 20),
        (int _) => clock(),
      );
    });

/// 某天的概览计数（周概览用）。
@immutable
class WeekDaySummary {
  const WeekDaySummary({
    required this.weekday,
    required this.planCount,
    required this.freeCount,
  });

  final int weekday;
  final int planCount;
  final int freeCount;

  bool get isEmpty => planCount == 0 && freeCount == 0;
}

/// 选中星期的派生数据（时间轴 + 自由区 + 目标卡）。
@immutable
class ScheduleDayData {
  const ScheduleDayData({
    required this.weekday,
    required this.isToday,
    required this.plans,
    required this.frees,
    required this.goalMinutes,
    required this.doneMinutes,
    required this.nowMinute,
  });

  final int weekday;
  final bool isToday;

  /// 计划条目（按开始时刻升序）。
  final List<PlanBlock> plans;

  /// 自由条目（按 createdAt 升序）。
  final List<PlanBlock> frees;

  final int goalMinutes;
  final int doneMinutes;

  /// 当前时刻（分钟，仅 isToday 有效；否则 -1）。
  final int nowMinute;
}

/// 周概览：7 天各计划/自由条数。
final AutoDisposeProvider<List<WeekDaySummary>>
scheduleWeekOverviewProvider =
    Provider.autoDispose<List<WeekDaySummary>>((ref) {
      final List<PlanBlock> blocks =
          ref.watch(planBlocksProvider).valueOrNull ?? const <PlanBlock>[];
      final List<WeekDaySummary> result = <WeekDaySummary>[];
      for (int d = 1; d <= 7; d++) {
        int planCount = 0;
        int freeCount = 0;
        for (final PlanBlock b in blocks) {
          if (b.weekday != d || !b.enabled) continue;
          if (b.isPlan) {
            planCount++;
          } else {
            freeCount++;
          }
        }
        result.add(
          WeekDaySummary(
            weekday: d,
            planCount: planCount,
            freeCount: freeCount,
          ),
        );
      }
      return result;
    });

/// 选中星期的派生数据。
final AutoDisposeProvider<ScheduleDayData> scheduleDayDataProvider =
    Provider.autoDispose<ScheduleDayData>((ref) {
      final int weekday = ref.watch(scheduleFilterProvider).selectedWeekday;
      final List<PlanBlock> blocks =
          ref.watch(planBlocksProvider).valueOrNull ?? const <PlanBlock>[];
      final UserSettings settings =
          ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
      final DateTime now =
          ref.watch(scheduleTickProvider).valueOrNull ??
          ref.watch(clockProvider)();
      final int todayMinutes = ref.watch(todayMinutesProvider);
      final bool isToday = weekday == now.weekday;

      final List<PlanBlock> plans = blocks
          .where((PlanBlock b) => b.weekday == weekday && b.enabled && b.isPlan)
          .toList(growable: false)
        ..sort(
          (PlanBlock a, PlanBlock b) =>
              (a.startMinute ?? 0).compareTo(b.startMinute ?? 0),
        );
      final List<PlanBlock> frees = blocks
          .where(
            (PlanBlock b) => b.weekday == weekday && b.enabled && !b.isPlan,
          )
          .toList(growable: false)
        ..sort((PlanBlock a, PlanBlock b) => a.createdAt.compareTo(b.createdAt));

      return ScheduleDayData(
        weekday: weekday,
        isToday: isToday,
        plans: plans,
        frees: frees,
        goalMinutes: settings.dailyGoalMinutes,
        doneMinutes: isToday ? todayMinutes : 0,
        nowMinute: isToday ? now.hour * 60 + now.minute : -1,
      );
    });
/// 编辑抽屉请求（null 表示关闭）。
@immutable
class ScheduleEditorRequest {
  const ScheduleEditorRequest({this.block, required this.initialWeekday});

  /// 待编辑条目；null 表示新建。
  final PlanBlock? block;
  final int initialWeekday;
}

final StateProvider<ScheduleEditorRequest?> scheduleEditorProvider =
    StateProvider<ScheduleEditorRequest?>((ref) => null);
/// 删除后可撤销的条目快照。
@immutable
class ScheduleUndo {
  const ScheduleUndo(this.blocks);
  final List<PlanBlock> blocks;
}

final StateProvider<ScheduleUndo?> scheduleUndoProvider =
    StateProvider<ScheduleUndo?>((ref) => null);