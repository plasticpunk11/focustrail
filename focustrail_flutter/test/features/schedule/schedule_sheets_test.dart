import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/repositories/plan_item_repository.dart';
import 'package:focustrail_flutter/data/repositories/plan_occurrence_override_repository.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence_override.dart';
import 'package:focustrail_flutter/features/schedule/ui/widgets/schedule_block_tile.dart';
import 'package:focustrail_flutter/features/schedule/ui/widgets/schedule_filter_sheet.dart';
import 'package:focustrail_flutter/features/schedule/ui/widgets/schedule_tag_manager_sheet.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../helpers/app_harness.dart';

PlanItem _item(
  String id, {
  required String tagId,
  String? title,
  int? startMinute = 10 * 60,
  int duration = 60,
}) => PlanItem(
  id: id,
  title: title,
  tagId: tagId,
  startDate: '2026-12-08',
  startMinute: startMinute,
  durationMinutes: duration,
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
  testWidgets('筛选按标签过滤网格', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await PlanItemRepository(harness.db).upsertAll(<PlanItem>[
      _item('a', tagId: 'tag-work', title: '写周报'),
      _item('b', tagId: 'tag-study', title: '复习法文', startMinute: 11 * 60),
    ]);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    expect(_block('写周报'), findsOneWidget);
    expect(_block('复习法文'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('视图菜单'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('筛选与视图工具'));
    await tester.pumpAndSettle();
    expect(find.text('筛选与视图工具'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ScheduleFilterSheet),
        matching: find.text('学业备考'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(_block('写周报'), findsNothing);
    expect(_block('复习法文'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('视图菜单（已筛选）'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('筛选（已启用）'), findsOneWidget);
  });

  testWidgets('标签管理可改名', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await PlanItemRepository(
      harness.db,
    ).upsertAll(<PlanItem>[_item('a', tagId: 'tag-work', title: '写周报')]);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(find.bySemanticsLabel('视图菜单'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('筛选与视图工具'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('管理标签'));
    await tester.pumpAndSettle();
    expect(find.text('标签管理'), findsOneWidget);

    await tester.tap(
      find
          .byWidgetPredicate((w) => w is KubaiLineIcon && w.name == 'pencil')
          .first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(ScheduleTagManagerSheet),
            matching: find.byType(EditableText),
          )
          .first,
      '深度工作加',
    );
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(ScheduleTagManagerSheet),
        matching: find.text('保存'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ScheduleTagManagerSheet),
        matching: find.text('深度工作加'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('弹性待办排入空档', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await PlanItemRepository(harness.db).upsertAll(<PlanItem>[
      _item(
        'a',
        tagId: 'tag-read',
        title: '拉伸',
        startMinute: null,
        duration: 45,
      ),
    ]);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    expect(find.text('弹性待办'), findsNothing);
    await tester.tap(find.bySemanticsLabel('视图菜单'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('弹性待办'));
    await tester.pumpAndSettle();
    expect(find.text('弹性待办'), findsOneWidget);

    await tester.tap(find.text('排入空档').last);
    await tester.pumpAndSettle();

    final List<PlanOccurrenceOverride> overrides =
        await PlanOccurrenceOverrideRepository(harness.db).getAll();
    expect(overrides, hasLength(1));
    expect(overrides.single.startMinute, 10 * 60 + 30);
    expect(_block('拉伸'), findsOneWidget);
    await drainUndoTimers(tester);
  });
}
