import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/domain/models/plan_block.dart';

import '../../helpers/app_harness.dart';

Future<void> _insertPlan(AppDatabase db, PlanBlock b) async {
  await db
      .into(db.planBlocks)
      .insert(
        PlanBlocksCompanion.insert(
          id: b.id,
          weekday: b.weekday,
          durationMinutes: b.durationMinutes,
          createdAt: b.createdAt,
          kind: Value<String>(b.kind.wire),
          startMinute: Value<int?>(b.startMinute),
          tagId: Value<String?>(b.tagId),
          groupId: Value<String?>(b.groupId),
          enabled: Value<bool>(b.enabled),
          done: Value<bool>(b.done),
        ),
      );
}

void main() {
  testWidgets('编辑抽屉：通过 FAB 新建自由条目落库', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 2600),
    );
    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-课表')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('schedule-add-fab')));
    await tester.pumpAndSettle();

    // 切到「自由目标」再保存。
    await tester.tap(find.text('自由目标'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('schedule-editor-save')),
    );
    await tester.pumpAndSettle();

    final List<PlanBlockRow> rows = await harness.db
        .select(harness.db.planBlocks)
        .get();
    expect(rows, hasLength(1));
    expect(rows.first.kind, 'free');
    expect(rows.first.startMinute, isNull);
    expect(rows.first.weekday, harness.now.weekday);
  });

  testWidgets('编辑抽屉：打开已有计划条目并删除', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 2600),
    );
    final int today = harness.now.weekday;
    await _insertPlan(
      harness.db,
      PlanBlock(
        id: 'p1',
        kind: PlanBlockKind.plan,
        weekday: today,
        startMinute: 540,
        durationMinutes: 90,
        tagId: 'tag-work',
        createdAt: '2026-11-22T08:00:00.000Z',
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-课表')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('schedule-block-p1')));
    await tester.pumpAndSettle();
    expect(find.text('编辑专注条目'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('schedule-editor-delete')),
    );
    await tester.pumpAndSettle();
    // 消费撤销条的自动消失定时器（4 秒）。
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final List<PlanBlockRow> rows = await harness.db
        .select(harness.db.planBlocks)
        .get();
    expect(rows, isEmpty);
  });
}