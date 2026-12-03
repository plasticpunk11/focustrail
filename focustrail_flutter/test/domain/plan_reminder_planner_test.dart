import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/plan_block.dart';
import 'package:focustrail_flutter/domain/models/plan_reminder_request.dart';
import 'package:focustrail_flutter/domain/services/plan_reminder_planner.dart';

PlanBlock _plan({
  required String id,
  required int weekday,
  required int start,
  int dur = 45,
  bool enabled = true,
}) => PlanBlock(
  id: id,
  kind: PlanBlockKind.plan,
  weekday: weekday,
  startMinute: start,
  durationMinutes: dur,
  tagId: 'tag-work',
  createdAt: '2026-11-22T08:00:00.000Z',
  enabled: enabled,
);

PlanBlock _free({required String id, required int weekday}) => PlanBlock(
  id: id,
  kind: PlanBlockKind.free,
  weekday: weekday,
  durationMinutes: 30,
  createdAt: '2026-11-22T08:00:00.000Z',
);

String _dk(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  final DateTime now = DateTime(2026, 11, 22, 10);
  final int weekday = now.weekday;

  test('为未来 7 天的计划条目生成提醒，忽略自由条目', () {
    final List<PlanReminderRequest> requests = const PlanReminderPlanner().build(
      blocks: <PlanBlock>[
        _plan(id: 'p1', weekday: weekday, start: now.hour * 60 + 60),
        _free(id: 'f1', weekday: weekday),
      ],
      enabled: true,
      now: now,
      startedByBlock: const <String, String>{},
      inFocus: false,
      tagNameOf: (String? id) => '代码开发',
    );
    expect(requests, hasLength(1));
    expect(requests.first.blockId, 'p1');
    expect(requests.first.triggerAt.isAfter(now), isTrue);
    expect(requests.first.tagId, 'tag-work');
    expect(requests.first.title.contains('代码开发'), isTrue);
  });

  test('当天已出发的条目当天不再排提醒', () {
    final List<PlanReminderRequest> requests = const PlanReminderPlanner().build(
      blocks: <PlanBlock>[
        _plan(id: 'p1', weekday: weekday, start: now.hour * 60 + 60),
      ],
      enabled: true,
      now: now,
      startedByBlock: <String, String>{'p1': _dk(now)},
      inFocus: false,
      tagNameOf: (String? id) => '专注',
    );
    expect(requests, isEmpty);
  });

  test('开关关闭或专注中不排任何提醒', () {
    final List<PlanBlock> blocks = <PlanBlock>[
      _plan(id: 'p1', weekday: weekday, start: now.hour * 60 + 60),
    ];
    expect(
      const PlanReminderPlanner().build(
        blocks: blocks,
        enabled: false,
        now: now,
        startedByBlock: const <String, String>{},
        inFocus: false,
        tagNameOf: (String? id) => '专注',
      ),
      isEmpty,
    );
    expect(
      const PlanReminderPlanner().build(
        blocks: blocks,
        enabled: true,
        now: now,
        startedByBlock: const <String, String>{},
        inFocus: true,
        tagNameOf: (String? id) => '专注',
      ),
      isEmpty,
    );
  });

  test('跨越两周时按周重复生成', () {
    final List<PlanReminderRequest> requests = const PlanReminderPlanner(
      days: 14,
    ).build(
      blocks: <PlanBlock>[
        _plan(id: 'p2', weekday: weekday, start: now.hour * 60 + 60),
      ],
      enabled: true,
      now: now,
      startedByBlock: const <String, String>{},
      inFocus: false,
      tagNameOf: (String? id) => '专注',
    );
    expect(requests.length, greaterThanOrEqualTo(2));
    expect(
      requests.first.id,
      isNot(requests[1].id),
      reason: '不同日期应有不同通知 id',
    );
  });
}