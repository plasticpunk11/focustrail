import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence_override.dart';
import 'package:focustrail_flutter/domain/models/recurrence_rule.dart';
import 'package:focustrail_flutter/domain/services/plan_item_split.dart';

PlanItem _daily() => const PlanItem(
  id: 'a',
  title: '写周报',
  tagId: 'tag-work',
  startDate: '2026-12-01',
  startMinute: 9 * 60,
  durationMinutes: 60,
  recurrence: RecurrenceRule.daily(),
  createdAt: '2026-12-01T00:00:00Z',
);

PlanOccurrenceOverride _override(
  String itemId,
  String date, {
  bool? completed,
  String? scheduledDate,
  int? startMinute,
}) => PlanOccurrenceOverride(
  itemId: itemId,
  originalDate: date,
  scheduledDate: scheduledDate,
  startMinute: startMinute,
  completionOverride: completed,
  updatedAt: '2026-12-01T00:00:00Z',
);

void main() {
  test('拆分点之后生成新系列，旧系列截断到前一天', () {
    final PlanItemSplit? split = splitPlanItemAt(
      item: _daily(),
      splitDate: DateTime(2026, 12, 8),
      newItemId: 'b',
      stamp: 'stamp',
      startMinute: 10 * 60,
      durationMinutes: 45,
    );

    expect(split, isNotNull);
    expect(split!.updatedOld.id, 'a');
    expect(split.updatedOld.recurrence.endDate, '2026-12-07');
    expect(split.updatedOld.startMinute, 9 * 60);
    expect(split.newItem.id, 'b');
    expect(split.newItem.startDate, '2026-12-08');
    expect(split.newItem.startMinute, 10 * 60);
    expect(split.newItem.durationMinutes, 45);
    expect(split.newItem.title, '写周报');
    expect(split.newItem.tagId, 'tag-work');
    expect(split.newItem.recurrence.frequency, RecurrenceFrequency.daily);
    expect(split.upsertOverrides, isEmpty);
    expect(split.deleteOverrideIds, isEmpty);
  });

  test('拆分日之前的覆盖留在旧系列，之后迁移到新系列', () {
    final PlanItemSplit? split = splitPlanItemAt(
      item: _daily(),
      splitDate: DateTime(2026, 12, 8),
      newItemId: 'b',
      stamp: 'stamp',
      overrides: <PlanOccurrenceOverride>[
        _override('a', '2026-12-07', completed: true),
        _override('a', '2026-12-08', completed: true),
        _override('a', '2026-12-09'),
      ],
    );

    expect(split, isNotNull);
    expect(split!.deleteOverrideIds, <String>['a@2026-12-08', 'a@2026-12-09']);
    expect(split.upsertOverrides.length, 2);
    expect(
      split.upsertOverrides.map((PlanOccurrenceOverride o) => o.itemId).toSet(),
      <String>{'b'},
    );
    final PlanOccurrenceOverride moved = split.upsertOverrides.first;
    expect(moved.originalDate, '2026-12-08');
    expect(moved.completionOverride, isTrue);
  });

  test('拆分实例改期时写入 scheduledDate，后续覆盖不带改期', () {
    final PlanItemSplit? split = splitPlanItemAt(
      item: _daily(),
      splitDate: DateTime(2026, 12, 8),
      newItemId: 'b',
      stamp: 'stamp',
      startMinute: 11 * 60,
      scheduledDate: DateTime(2026, 12, 10),
      overrides: <PlanOccurrenceOverride>[
        _override('a', '2026-12-08'),
        _override('a', '2026-12-09'),
      ],
    );

    expect(split, isNotNull);
    final PlanOccurrenceOverride splitInstance = split!.upsertOverrides.first;
    expect(splitInstance.originalDate, '2026-12-08');
    expect(splitInstance.scheduledDate, '2026-12-10');
    expect(splitInstance.startMinute, 11 * 60);
    final PlanOccurrenceOverride later = split.upsertOverrides.last;
    expect(later.originalDate, '2026-12-09');
    expect(later.scheduledDate, isNull);
    expect(later.startMinute, isNull);
  });

  test('拆分点不晚于系列首日时返回 null', () {
    expect(
      splitPlanItemAt(
        item: _daily(),
        splitDate: DateTime(2026, 12, 1),
        newItemId: 'b',
        stamp: 'stamp',
      ),
      isNull,
    );
  });

  test('每周系列保留星期集合', () {
    final PlanItem weekly = _daily().copyWith(
      recurrence: const RecurrenceRule.weekly(<int>[1, 3]),
    );
    final PlanItemSplit? split = splitPlanItemAt(
      item: weekly,
      splitDate: DateTime(2026, 12, 9),
      newItemId: 'b',
      stamp: 'stamp',
    );

    expect(split, isNotNull);
    expect(split!.newItem.recurrence.weekdays, <int>[1, 3]);
    expect(split.newItem.startDate, '2026-12-09');
  });

  test('系列级改动只清理时间类覆盖，保留完成与跳过', () {
    final OverrideCleanup cleanup = cleanSeriesOverrides(
      overrides: <PlanOccurrenceOverride>[
        _override(
          'a',
          '2026-12-08',
          startMinute: 600,
          scheduledDate: '2026-12-09',
          completed: true,
        ),
        _override('a', '2026-12-10', startMinute: 620),
      ],
      itemId: 'a',
      stamp: 'stamp',
    );

    expect(cleanup.upserts.length, 1);
    expect(cleanup.upserts.first.originalDate, '2026-12-08');
    expect(cleanup.upserts.first.startMinute, isNull);
    expect(cleanup.upserts.first.scheduledDate, isNull);
    expect(cleanup.upserts.first.completionOverride, isTrue);
    expect(cleanup.deletes, <String>['a@2026-12-10']);
  });
}
