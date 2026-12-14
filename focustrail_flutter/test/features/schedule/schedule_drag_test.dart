import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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

Future<void> _longPressDrag(
  WidgetTester tester,
  Finder target,
  Offset delta,
) async {
  final TestGesture gesture = await tester.startGesture(
    tester.getCenter(target),
  );
  await tester.pump(const Duration(milliseconds: 320));
  await gesture.moveBy(delta);
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('拖动单次日程块写入开始时间覆盖，并可撤销', (WidgetTester tester) async {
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

    expect(_block('写周报'), findsOneWidget);

    await _longPressDrag(tester, _block('写周报'), const Offset(0, 16));

    final PlanOccurrenceOverrideRepository overrides =
        PlanOccurrenceOverrideRepository(harness.db);
    List<PlanOccurrenceOverride> saved = await overrides.getAll();
    expect(saved.length, 1);
    expect(saved.first.originalDate, '2026-12-08');
    expect(saved.first.startMinute, 10 * 60 + 15);
    expect(saved.first.scheduledDate, isNull);

    expect(
      find.byKey(const ValueKey<String>('schedule-undo-bar')),
      findsOneWidget,
    );
    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();

    saved = await overrides.getAll();
    expect(saved, isEmpty);
    expect(
      find.byKey(const ValueKey<String>('schedule-undo-bar')),
      findsNothing,
    );
  });

  testWidgets('拖动重复条目弹出作用范围并可仅调整本次', (WidgetTester tester) async {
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

    await _longPressDrag(tester, _block('晨间阅读'), const Offset(0, 16));
    expect(find.text('这是一条重复安排'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('scope-single')));
    await tester.pumpAndSettle();

    final List<PlanOccurrenceOverride> saved =
        await PlanOccurrenceOverrideRepository(harness.db).getAll();
    expect(saved.length, 1);
    expect(saved.first.startMinute, 10 * 60 + 15);
    final List<PlanItem> items = await PlanItemRepository(harness.db).getAll();
    expect(items.single.startMinute, 10 * 60, reason: '系列本身不应被改动');
    await drainUndoTimers(tester);
  });

  testWidgets('拖动底边手柄改时长', (WidgetTester tester) async {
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

    final Rect block = tester.getRect(_block('写周报'));
    final TestGesture gesture = await tester.startGesture(
      Offset(block.center.dx, block.bottom - 7),
    );
    await gesture.moveBy(const Offset(0, 16));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    final List<PlanOccurrenceOverride> saved =
        await PlanOccurrenceOverrideRepository(harness.db).getAll();
    expect(saved.length, 1);
    expect(saved.first.durationMinutes, 75);
    expect(saved.first.startMinute, isNull, reason: '只改时长，不改开始时间');
    await drainUndoTimers(tester);
  });
}
