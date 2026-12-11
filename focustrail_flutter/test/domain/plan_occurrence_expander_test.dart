import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence_override.dart';
import 'package:focustrail_flutter/domain/models/recurrence_rule.dart';
import 'package:focustrail_flutter/domain/services/plan_occurrence_expander.dart';

PlanItem item({
  String id = 'i1',
  String startDate = '2026-12-08',
  int? startMinute = 1200,
  int duration = 45,
  RecurrenceRule recurrence = RecurrenceRule.once,
  bool enabled = true,
}) => PlanItem(
  id: id,
  startDate: startDate,
  startMinute: startMinute,
  durationMinutes: duration,
  recurrence: recurrence,
  enabled: enabled,
  createdAt: '2026-12-01T00:00:00.000Z',
);

PlanOccurrenceOverride override({
  String itemId = 'i1',
  required String originalDate,
  String? scheduledDate,
  String? skippedAt,
  String? deletedAt,
  bool? completionOverride,
  int? startMinute,
}) => PlanOccurrenceOverride(
  itemId: itemId,
  originalDate: originalDate,
  scheduledDate: scheduledDate,
  skippedAt: skippedAt,
  deletedAt: deletedAt,
  completionOverride: completionOverride,
  startMinute: startMinute,
  updatedAt: '2026-12-08T01:00:00.000Z',
);

void main() {
  const PlanOccurrenceExpander expander = PlanOccurrenceExpander();
  final DateTime weekStart = DateTime(2026, 12, 7);
  final DateTime weekEnd = DateTime(2026, 12, 14);

  List<FocusSession> settleSessions(String occurrenceId, int seconds) =>
      <FocusSession>[
        FocusSession(
          id: 'session-$occurrenceId',
          trekId: 'trek',
          routeId: 'route',
          startedAt: '2026-12-08T09:00:00.000Z',
          endedAt: '2026-12-08T09:45:00.000Z',
          effectiveSeconds: seconds.toDouble(),
          metersEarned: 0,
          pauseSeconds: 0,
          distractSeconds: 0,
          distractCount: 0,
          convertRate: ConvertRate.rate100,
          planOccurrenceId: occurrenceId,
        ),
      ];

  List<PlanOccurrence> expand(
    List<PlanItem> items, [
    List<PlanOccurrenceOverride> overrides = const <PlanOccurrenceOverride>[],
    DateTime? start,
    DateTime? end,
  ]) => expander.expand(
    items: items,
    overrides: overrides,
    start: start ?? weekStart,
    end: end ?? weekEnd,
  );

  test('一次性安排只在 startDate 出现，不会在下周复活', () {
    final List<PlanOccurrence> thisWeek = expand(<PlanItem>[item()]);
    final List<PlanOccurrence> nextWeek = expand(
      <PlanItem>[item()],
      const <PlanOccurrenceOverride>[],
      DateTime(2026, 12, 14),
      DateTime(2026, 12, 21),
    );

    expect(thisWeek, hasLength(1));
    expect(thisWeek.single.date, DateTime(2026, 12, 8));
    expect(nextWeek, isEmpty);
  });

  test('每天 / 工作日 / 每周多选', () {
    final List<PlanOccurrence> daily = expand(
      <PlanItem>[
        item(
          startDate: '2026-12-07',
          recurrence: const RecurrenceRule.daily(),
        ),
      ],
      const <PlanOccurrenceOverride>[],
      DateTime(2026, 12, 7),
      DateTime(2026, 12, 11),
    );
    expect(daily.map((PlanOccurrence o) => o.originalDateKey), <String>[
      '2026-12-07',
      '2026-12-08',
      '2026-12-09',
      '2026-12-10',
    ]);

    final List<PlanOccurrence> workdays = expand(<PlanItem>[
      item(
        startDate: '2026-12-07',
        recurrence: const RecurrenceRule.workdays(),
      ),
    ]);
    expect(workdays.map((PlanOccurrence o) => o.originalDate.weekday), <int>[
      1,
      2,
      3,
      4,
      5,
    ]);

    final List<PlanOccurrence> weekly = expand(<PlanItem>[
      item(
        startDate: '2026-12-07',
        recurrence: const RecurrenceRule.weekly(<int>[1, 3, 5]),
      ),
    ]);
    expect(weekly.map((PlanOccurrence o) => o.originalDate.weekday), <int>[
      1,
      3,
      5,
    ]);
  });

  test('开始与结束日期都含端点', () {
    final List<PlanOccurrence> result = expand(
      <PlanItem>[
        item(
          startDate: '2026-12-08',
          recurrence: const RecurrenceRule.daily(endDate: '2026-12-10'),
        ),
      ],
      const <PlanOccurrenceOverride>[],
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 22),
    );
    expect(result.map((PlanOccurrence o) => o.originalDateKey), <String>[
      '2026-12-08',
      '2026-12-09',
      '2026-12-10',
    ]);
  });

  test('每月重复：当月没有该日则不出现（2 月无 31 日）', () {
    final List<PlanOccurrence> result = expand(
      <PlanItem>[
        item(
          startDate: '2026-01-31',
          recurrence: const RecurrenceRule.monthly(),
        ),
      ],
      const <PlanOccurrenceOverride>[],
      DateTime(2026, 1, 1),
      DateTime(2026, 4, 1),
    );
    expect(result.map((PlanOccurrence o) => o.originalDateKey), <String>[
      '2026-01-31',
      '2026-03-31',
    ]);
  });

  test('跳过只影响本次，实例保留 skipped 状态', () {
    final List<PlanOccurrence> result = expand(
      <PlanItem>[
        item(
          startDate: '2026-12-07',
          recurrence: const RecurrenceRule.weekly(<int>[2]),
        ),
      ],
      <PlanOccurrenceOverride>[
        override(originalDate: '2026-12-08', skippedAt: '2026-12-08T02:00:00Z'),
      ],
      DateTime(2026, 12, 7),
      DateTime(2026, 12, 22),
    );
    expect(result, hasLength(2));
    expect(result[0].isSkipped, isTrue);
    expect(result[1].isSkipped, isFalse);
    expect(result[0].occurrenceId, 'i1@2026-12-08');
  });

  test('改期到窗口外不出现，改入窗口的出现', () {
    final List<PlanOccurrence> moved = expand(
      <PlanItem>[
        item(
          recurrence: const RecurrenceRule.daily(endDate: '2026-12-13'),
        ),
      ],
      <PlanOccurrenceOverride>[
        override(originalDate: '2026-12-08', scheduledDate: '2026-12-20'),
      ],
      DateTime(2026, 12, 7),
      DateTime(2026, 12, 14),
    );
    expect(
      moved.where((PlanOccurrence o) => o.originalDateKey == '2026-12-08'),
      isEmpty,
    );

    final List<PlanOccurrence> movedIn = expand(
      <PlanItem>[
        item(
          startDate: '2026-11-30',
          recurrence: const RecurrenceRule.daily(endDate: '2026-12-01'),
        ),
      ],
      <PlanOccurrenceOverride>[
        override(originalDate: '2026-11-30', scheduledDate: '2026-12-11'),
      ],
    );
    expect(movedIn, hasLength(1));
    expect(movedIn.single.date, DateTime(2026, 12, 11));
  });

  test('已删除的单次例外不再出现', () {
    final List<PlanOccurrence> result = expand(
      <PlanItem>[item()],
      <PlanOccurrenceOverride>[
        override(originalDate: '2026-12-08', deletedAt: '2026-12-08T02:00:00Z'),
      ],
    );
    expect(result, isEmpty);
  });

  test('完成态优先级：手动取消不会被实际专注翻转', () {
    const PlanOccurrenceExpander local = PlanOccurrenceExpander();
    final DateTime day = DateTime(2026, 12, 8);
    final List<PlanOccurrence> result = local.expand(
      items: <PlanItem>[item()],
      overrides: <PlanOccurrenceOverride>[
        override(originalDate: '2026-12-08', completionOverride: false),
      ],
      start: day,
      end: DateTime(2026, 12, 9),
      sessions: settleSessions('i1@2026-12-08', 3600),
    );
    expect(result.single.status, PlanOccurrenceStatus.pending);
  });

  test('实际专注达标自动完成，不足为部分完成', () {
    final DateTime day = DateTime(2026, 12, 8);
    final PlanOccurrence partial = expander
        .expand(
          items: <PlanItem>[item()],
          overrides: const <PlanOccurrenceOverride>[],
          start: day,
          end: DateTime(2026, 12, 9),
          sessions: settleSessions('i1@2026-12-08', 600),
        )
        .single;
    expect(partial.status, PlanOccurrenceStatus.partial);

    final PlanOccurrence completed = expander
        .expand(
          items: <PlanItem>[item()],
          overrides: const <PlanOccurrenceOverride>[],
          start: day,
          end: DateTime(2026, 12, 9),
          sessions: settleSessions('i1@2026-12-08', 2700),
        )
        .single;
    expect(completed.status, PlanOccurrenceStatus.completed);
  });

  test('单次时间覆盖优先于系列值', () {
    final List<PlanOccurrence> result = expand(
      <PlanItem>[item()],
      <PlanOccurrenceOverride>[
        override(originalDate: '2026-12-08', startMinute: 1300),
      ],
    );
    expect(result.single.startMinute, 1300);
    expect(result.single.durationMinutes, 45);
    expect(result.single.reminderMinutesBefore, 0);
  });

  test('弹性待办没有开始时间，排序在定时项之后', () {
    final List<PlanOccurrence> result = expand(<PlanItem>[
      item(id: 'free', startMinute: null),
      item(id: 'late', startMinute: 1200),
      item(id: 'early', startMinute: 600),
    ]);
    expect(result.map((PlanOccurrence o) => o.itemId), <String>[
      'early',
      'late',
      'free',
    ]);
  });
}
