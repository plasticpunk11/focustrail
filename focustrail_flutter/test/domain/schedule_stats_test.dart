import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence_override.dart';
import 'package:focustrail_flutter/domain/services/schedule_stats.dart';

PlanOccurrence occurrence(
  String id, {
  int duration = 45,
  bool completed = false,
  bool skipped = false,
}) => PlanOccurrence(
  item: PlanItem(
    id: id,
    startDate: '2026-12-08',
    startMinute: 600,
    durationMinutes: duration,
    createdAt: '2026-12-01T00:00:00.000Z',
  ),
  originalDate: DateTime(2026, 12, 8),
  date: DateTime(2026, 12, 8),
  override: completed || skipped
      ? PlanOccurrenceOverride(
          itemId: id,
          originalDate: '2026-12-08',
          completionOverride: completed ? true : null,
          skippedAt: skipped ? '2026-12-08T02:00:00Z' : null,
          updatedAt: '2026-12-08T02:00:00Z',
        )
      : null,
);

void main() {
  test('完成率与已排时长统计，跳过不计', () {
    final SchedulePeriodStats stats = computePeriodStats(<PlanOccurrence>[
      occurrence('a', completed: true),
      occurrence('b', duration: 30),
      occurrence('c', duration: 60, skipped: true),
    ]);
    expect(stats.total, 2);
    expect(stats.completed, 1);
    expect(stats.scheduledMinutes, 75);
    expect(stats.ratio, 0.5);
  });

  test('空集合不会除零', () {
    final SchedulePeriodStats stats = computePeriodStats(
      const <PlanOccurrence>[],
    );
    expect(stats.isEmpty, isTrue);
    expect(stats.ratio, 0);
  });
}
