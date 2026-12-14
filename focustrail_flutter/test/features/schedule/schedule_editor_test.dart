import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/services/pending_schedule_departure.dart';
import 'package:focustrail_flutter/data/repositories/plan_item_repository.dart';
import 'package:focustrail_flutter/data/repositories/plan_occurrence_override_repository.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence_override.dart';
import 'package:focustrail_flutter/domain/models/recurrence_rule.dart';
import 'package:focustrail_flutter/features/schedule/ui/widgets/schedule_block_tile.dart';

import '../../helpers/app_harness.dart';

PlanItem _item(
  String id, {
  String? title,
  int startMinute = 10 * 60,
  int duration = 60,
  RecurrenceRule recurrence = RecurrenceRule.once,
}) => PlanItem(
  id: id,
  title: title,
  tagId: 'tag-work',
  startDate: '2026-12-08',
  startMinute: startMinute,
  durationMinutes: duration,
  recurrence: recurrence,
  createdAt: '2026-12-01T00:00:00.000Z',
);

Finder _block(String title) => find.ancestor(
  of: find.text(title),
  matching: find.byType(ScheduleBlockTile),
);

Future<void> _openSchedule(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('nav-tab-schedule')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('FAB 新建安排写入条目', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(find.byKey(const ValueKey<String>('schedule-create-fab')));
    await tester.pumpAndSettle();
    expect(find.text('新建日程'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, '写周报');
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final List<PlanItem> items = await PlanItemRepository(harness.db).getAll();
    expect(items.length, 1);
    expect(items.single.title, '写周报');
    expect(items.single.startDate, '2026-12-08');
    expect(items.single.startMinute, 10 * 60 + 30);
    expect(items.single.durationMinutes, 60);
    await drainUndoTimers(tester);
  });

  testWidgets('编辑开始时间写回条目', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await PlanItemRepository(
      harness.db,
    ).upsertAll(<PlanItem>[_item('a', title: '写周报')]);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(_block('写周报'));
    await tester.pumpAndSettle();
    expect(find.text('编辑日程'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('editor-time-later')));
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final List<PlanItem> items = await PlanItemRepository(harness.db).getAll();
    expect(items.single.startMinute, 10 * 60 + 15);
    final List<PlanOccurrenceOverride> overrides =
        await PlanOccurrenceOverrideRepository(harness.db).getAll();
    expect(overrides, isEmpty, reason: '单次条目直接写系列字段');
    await drainUndoTimers(tester);
  });

  testWidgets('速记识别条一键应用日期与时长', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(find.byKey(const ValueKey<String>('schedule-create-fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText).first,
      '明天 14:30 周会 45 分钟',
    );
    await tester.pumpAndSettle();
    expect(find.text('识别：明天 · 14:30 · 45 分钟'), findsOneWidget);

    await tester.tap(find.text('应用'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final List<PlanItem> items = await PlanItemRepository(harness.db).getAll();
    expect(items.single.title, '周会');
    expect(items.single.startDate, '2026-12-09');
    expect(items.single.startMinute, 14 * 60 + 30);
    expect(items.single.durationMinutes, 45);
    await drainUndoTimers(tester);
  });

  testWidgets('编辑态专注写入出发预填', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await PlanItemRepository(
      harness.db,
    ).upsertAll(<PlanItem>[_item('a', title: '写周报')]);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(_block('写周报'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('专注').last);
    await tester.pumpAndSettle();

    final PendingScheduleDeparture? pending = harness.container.read(
      pendingScheduleDepartureProvider,
    );
    expect(pending, isNotNull);
    expect(pending!.planOccurrenceId, 'a@2026-12-08');
    expect(pending.durationMinutes, 60);
    expect(pending.tagId, 'tag-work');
  });

  testWidgets('重复条目删除本次写入 deletedAt', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await PlanItemRepository(harness.db).upsertAll(<PlanItem>[
      _item('a', title: '晨间阅读', recurrence: const RecurrenceRule.daily()),
    ]);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(_block('晨间阅读'));
    await tester.pumpAndSettle();
    expect(find.text('编辑日程'), findsOneWidget);

    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(find.text('这是一条重复安排'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('scope-single')));
    await tester.pumpAndSettle();

    final List<PlanOccurrenceOverride> overrides =
        await PlanOccurrenceOverrideRepository(harness.db).getAll();
    expect(overrides.length, 1);
    expect(overrides.single.deletedAt, isNotNull);
    final List<PlanItem> items = await PlanItemRepository(harness.db).getAll();
    expect(items.length, 1, reason: '系列本身保留');
    await drainUndoTimers(tester);
  });
}
