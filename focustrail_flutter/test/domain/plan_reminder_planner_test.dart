import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_reminder_request.dart';
import 'package:focustrail_flutter/domain/models/recurrence_rule.dart';
import 'package:focustrail_flutter/domain/services/plan_reminder_planner.dart';

String _dk(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

PlanItem _plan({
  required String id,
  required String startDate,
  required int start,
  int dur = 45,
  RecurrenceRule recurrence = RecurrenceRule.once,
  bool enabled = true,
}) => PlanItem(
  id: id,
  startDate: startDate,
  startMinute: start,
  durationMinutes: dur,
  tagId: 'tag-work',
  recurrence: recurrence,
  enabled: enabled,
  createdAt: '2026-11-22T08:00:00.000Z',
);

PlanItem _free({required String id, required String startDate}) => PlanItem(
  id: id,
  startDate: startDate,
  durationMinutes: 30,
  createdAt: '2026-11-22T08:00:00.000Z',
);

/// 文案回调测试替身：tag/分钟原样拼进 title/body，验证注入链路。
({String title, String body}) _copy(String tag, int minutes) =>
    (title: 'T:$tag', body: 'B:$tag/$minutes');

void main() {
  final DateTime now = DateTime(2026, 11, 22, 10);
  final String today = _dk(now);

  test('为未来的定时条目生成提醒，忽略弹性待办', () {
    final List<PlanReminderRequest> requests = const PlanReminderPlanner()
        .build(
          items: <PlanItem>[
            _plan(id: 'p1', startDate: today, start: now.hour * 60 + 60),
            _free(id: 'f1', startDate: today),
          ],
          enabled: true,
          now: now,
          startedByItem: const <String, String>{},
          inFocus: false,
          tagNameOf: (String? id) => '代码开发',
          copyOf: _copy,
        );
    expect(requests, hasLength(1));
    expect(requests.first.itemId, 'p1');
    expect(requests.first.occurrenceId, 'p1@$today');
    expect(requests.first.triggerAt.isAfter(now), isTrue);
    expect(requests.first.tagId, 'tag-work');
    expect(requests.first.title, 'T:代码开发');
    expect(requests.first.body, 'B:代码开发/45');
  });

  test('当天已出发的条目当天不再排提醒', () {
    final List<PlanReminderRequest> requests = const PlanReminderPlanner()
        .build(
          items: <PlanItem>[
            _plan(id: 'p1', startDate: today, start: now.hour * 60 + 60),
          ],
          enabled: true,
          now: now,
          startedByItem: <String, String>{'p1': today},
          inFocus: false,
          tagNameOf: (String? id) => '专注',
          copyOf: _copy,
        );
    expect(requests, isEmpty);
  });

  test('开关关闭或专注中不排任何提醒', () {
    final List<PlanItem> items = <PlanItem>[
      _plan(id: 'p1', startDate: today, start: now.hour * 60 + 60),
    ];
    expect(
      const PlanReminderPlanner().build(
        items: items,
        enabled: false,
        now: now,
        startedByItem: const <String, String>{},
        inFocus: false,
        tagNameOf: (String? id) => '专注',
        copyOf: _copy,
      ),
      isEmpty,
    );
    // 专注中不再整体取消：无法预知结束时刻（countup）时照常提醒，
    // 而不是静默丢弃（A3-schedule-02）。
    expect(
      const PlanReminderPlanner().build(
        items: items,
        enabled: true,
        now: now,
        startedByItem: const <String, String>{},
        inFocus: true,
        tagNameOf: (String? id) => '专注',
        copyOf: _copy,
      ),
      hasLength(1),
    );
  });

  test('跨两周的每日规则生成不止一条，id 稳定且不同', () {
    final List<PlanReminderRequest> requests =
        const PlanReminderPlanner(days: 14).build(
          items: <PlanItem>[
            _plan(
              id: 'p2',
              startDate: today,
              start: now.hour * 60 + 60,
              recurrence: const RecurrenceRule.daily(),
            ),
          ],
          enabled: true,
          now: now,
          startedByItem: const <String, String>{},
          inFocus: false,
          tagNameOf: (String? id) => '专注',
          copyOf: _copy,
        );
    expect(requests.length, greaterThanOrEqualTo(2));
    expect(requests.first.id, isNot(requests[1].id), reason: '不同日期应有不同通知 id');
  });

  test('真实专注达到计划时长后不再为该实例排提醒', () {
    final PlanItem plan = _plan(
      id: 'p1',
      startDate: today,
      start: now.hour * 60 + 60,
    );
    final FocusSession session = FocusSession(
      id: 's1',
      trekId: 't1',
      routeId: 'r1',
      startedAt: now.toIso8601String(),
      endedAt: now.add(const Duration(minutes: 45)).toIso8601String(),
      effectiveSeconds: 45 * 60,
      metersEarned: 4500,
      pauseSeconds: 0,
      distractSeconds: 0,
      distractCount: 0,
      convertRate: ConvertRate.rate100,
      planOccurrenceId: 'p1@$today',
    );

    final List<PlanReminderRequest> requests = const PlanReminderPlanner()
        .build(
          items: <PlanItem>[plan],
          sessions: <FocusSession>[session],
          enabled: true,
          now: now,
          startedByItem: const <String, String>{},
          inFocus: false,
          tagNameOf: (String? id) => '专注',
          copyOf: _copy,
        );

    expect(requests, isEmpty);
  });
}
