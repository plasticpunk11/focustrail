import '../models/plan_occurrence.dart';

/// 一个周期（日 / 三日 / 周）的完成统计。
class SchedulePeriodStats {
  const SchedulePeriodStats({
    required this.total,
    required this.completed,
    required this.scheduledMinutes,
  });

  /// 参与统计的条目数（跳过不计）。
  final int total;
  final int completed;

  /// 已排时长（跳过不计）。
  final int scheduledMinutes;

  double get ratio => total == 0 ? 0 : completed / total;

  bool get isEmpty => total == 0;
}

SchedulePeriodStats computePeriodStats(List<PlanOccurrence> occurrences) {
  int total = 0;
  int completed = 0;
  int scheduledMinutes = 0;
  for (final PlanOccurrence occurrence in occurrences) {
    if (occurrence.isSkipped) continue;
    total += 1;
    if (occurrence.isCompleted) completed += 1;
    scheduledMinutes += occurrence.durationMinutes;
  }
  return SchedulePeriodStats(
    total: total,
    completed: completed,
    scheduledMinutes: scheduledMinutes,
  );
}
