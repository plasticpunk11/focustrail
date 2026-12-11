import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence_override.dart';
import 'package:focustrail_flutter/domain/services/occurrence_packing.dart';

PlanOccurrence occurrence(
  int startMinute,
  int durationMinutes, {
  String id = 'i',
  bool completed = false,
}) => PlanOccurrence(
  item: PlanItem(
    id: '$id-$startMinute',
    startDate: '2026-12-08',
    startMinute: startMinute,
    durationMinutes: durationMinutes,
    createdAt: '2026-12-01T00:00:00.000Z',
  ),
  originalDate: DateTime(2026, 12, 8),
  date: DateTime(2026, 12, 8),
  override: completed
      ? PlanOccurrenceOverride(
          itemId: '$id-$startMinute',
          originalDate: '2026-12-08',
          completionOverride: true,
          updatedAt: '2026-12-08T02:00:00Z',
        )
      : null,
);

void main() {
  test('两两重叠拆成两列', () {
    final List<PackedOccurrence> packed = packTimedOccurrences(
      <PlanOccurrence>[occurrence(600, 60), occurrence(630, 60)],
    );
    expect(packed.map((PackedOccurrence p) => p.column), <int>[0, 1]);
    expect(packed.every((PackedOccurrence p) => p.columnCount == 2), isTrue);
  });

  test('链式重叠同簇共享列数', () {
    final List<PackedOccurrence> packed = packTimedOccurrences(
      <PlanOccurrence>[
        occurrence(600, 120),
        occurrence(660, 120),
        occurrence(720, 120),
      ],
    );
    // 10:00–12:00 / 11:00–13:00 / 12:00–14:00：第三个块可复用已结束的第一列。
    expect(packed.map((PackedOccurrence p) => p.columnCount), <int>[2, 2, 2]);
    expect(packed.map((PackedOccurrence p) => p.column), <int>[0, 1, 0]);
  });

  test('不重叠的相邻块各自独占整宽', () {
    final List<PackedOccurrence> packed = packTimedOccurrences(
      <PlanOccurrence>[occurrence(600, 60), occurrence(660, 60)],
    );
    expect(packed.map((PackedOccurrence p) => p.columnCount), <int>[1, 1]);
  });

  test('同起点不同时长各占一列', () {
    final List<PackedOccurrence> packed = packTimedOccurrences(
      <PlanOccurrence>[occurrence(600, 120), occurrence(600, 30)],
    );
    expect(packed.map((PackedOccurrence p) => p.column), <int>[0, 1]);
  });

  test('集群主条目优先未完成项', () {
    final List<OverlapCluster> clusters = clusterTimedOccurrences(
      <PlanOccurrence>[
        occurrence(600, 60, id: 'done', completed: true),
        occurrence(610, 60, id: 'todo'),
      ],
    );
    expect(clusters.single.count, 2);
    expect(clusters.single.primary.isCompleted, isFalse);
  });

  test('空闲档期合并且吸附 15 分钟', () {
    final List<FreeSlot> slots = findAvailableSlots(
      dayOccurrences: <PlanOccurrence>[
        occurrence(10 * 60, 60),
        occurrence(13 * 60, 30),
      ],
      desiredDurationMinutes: 60,
    );
    expect(slots.first.startMinute, 8 * 60);
    expect(slots.first.endMinute, 10 * 60);
    expect(
      slots.any(
        (FreeSlot slot) =>
            slot.startMinute >= 11 * 60 && slot.endMinute <= 13 * 60,
      ),
      isTrue,
    );
  });

  test('今天从当前时间向上取整开始寻找', () {
    final List<FreeSlot> slots = findAvailableSlots(
      dayOccurrences: const <PlanOccurrence>[],
      desiredDurationMinutes: 30,
      now: DateTime(2026, 12, 8, 9, 7),
    );
    expect(slots.first.startMinute, 9 * 60 + 15);
  });

  test('无可用空档时返回空列表', () {
    final List<FreeSlot> slots = findAvailableSlots(
      dayOccurrences: <PlanOccurrence>[occurrence(8 * 60, 15 * 60)],
      desiredDurationMinutes: 30,
    );
    expect(slots, isEmpty);
  });

  test('snapMinute 吸附到最近的 15 分钟', () {
    expect(snapMinute(607), 600);
    expect(snapMinute(608), 615);
    expect(snapMinute(-5), 0);
    expect(snapMinute(2000), 1440);
  });
}
