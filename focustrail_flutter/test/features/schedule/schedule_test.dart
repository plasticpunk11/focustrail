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

const List<String> _wd = <String>['一', '二', '三', '四', '五', '六', '日'];

void main() {
  testWidgets('课表页：时间轴 / 周概览 / 自由区 / 空态 渲染', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 2600),
    );
    final int today = harness.now.weekday;
    final int other = today == 1 ? 2 : 1;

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
    await _insertPlan(
      harness.db,
      PlanBlock(
        id: 'f1',
        kind: PlanBlockKind.free,
        weekday: today,
        durationMinutes: 45,
        tagId: 'tag-work',
        createdAt: '2026-11-22T08:10:00.000Z',
      ),
    );
    await _insertPlan(
      harness.db,
      PlanBlock(
        id: 'p2',
        kind: PlanBlockKind.plan,
        weekday: other,
        startMinute: 600,
        durationMinutes: 60,
        tagId: 'tag-work',
        createdAt: '2026-11-22T08:20:00.000Z',
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-课表')));
    await tester.pumpAndSettle();

    expect(find.text('专注课表'), findsOneWidget);
    expect(find.text('09:00–10:30'), findsOneWidget, reason: '今日时间轴计划块');
    expect(find.text('45m'), findsOneWidget, reason: '自由条目时长');
    expect(find.text('1计·1自'), findsOneWidget, reason: '今日周概览计数');

    await tester.tap(find.text(_wd[other - 1]));
    await tester.pumpAndSettle();

    expect(find.text('10:00–11:00'), findsOneWidget, reason: '切换后他日计划块');
    expect(find.text('还没有自由条目'), findsOneWidget, reason: '他日自由区空态');
  });

  testWidgets('课表页：勾选自由条目 done 落库', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 2600),
    );
    final int today = harness.now.weekday;
    await _insertPlan(
      harness.db,
      PlanBlock(
        id: 'f1',
        kind: PlanBlockKind.free,
        weekday: today,
        durationMinutes: 30,
        tagId: 'tag-work',
        createdAt: '2026-11-22T08:00:00.000Z',
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('nav-tab-课表')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('schedule-free-check-f1')),
    );
    await tester.pumpAndSettle();

    final PlanBlockRow row = await (harness.db.select(
      harness.db.planBlocks,
    )..where((t) => t.id.equals('f1'))).getSingle();
    expect(row.done, isTrue);
  });
}