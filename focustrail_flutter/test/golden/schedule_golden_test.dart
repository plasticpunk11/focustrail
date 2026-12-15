@Tags(<String>['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/repositories/plan_item_repository.dart';
import 'package:focustrail_flutter/data/repositories/plan_occurrence_override_repository.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/plan_item.dart';
import 'package:focustrail_flutter/domain/models/plan_occurrence_override.dart';
import 'package:focustrail_flutter/domain/models/recurrence_rule.dart';
import 'package:focustrail_flutter/features/schedule/ui/schedule_view.dart';
import 'package:focustrail_flutter/features/schedule/ui/widgets/schedule_block_tile.dart';
import 'package:focustrail_flutter/features/schedule/ui/widgets/schedule_editor_sheet.dart';
import 'package:focustrail_flutter/features/settings/controller/settings_controller.dart';

import '../helpers/app_harness.dart';

PlanItem _item(
  String id, {
  String tagId = 'tag-work',
  String? title,
  int? startMinute = 600,
  int duration = 60,
  RecurrenceRule recurrence = RecurrenceRule.once,
}) => PlanItem(
  id: id,
  title: title,
  tagId: tagId,
  startDate: '2026-12-08',
  startMinute: startMinute,
  durationMinutes: duration,
  recurrence: recurrence,
  createdAt: '2026-12-01T00:00:00.000Z',
);

Future<void> _seedDay(AppHarness harness) async {
  final PlanItemRepository items = PlanItemRepository(harness.db);
  await items.upsertAll(<PlanItem>[
    _item('a', startMinute: 9 * 60, duration: 60),
    _item(
      'b',
      tagId: 'tag-study',
      startMinute: 10 * 60,
      duration: 90,
      recurrence: const RecurrenceRule.workdays(),
    ),
    _item('c', tagId: 'tag-read', startMinute: 12 * 60 + 30, duration: 30),
    _item(
      'd',
      tagId: 'tag-write',
      startMinute: 15 * 60,
      duration: 45,
      recurrence: const RecurrenceRule.weekly(<int>[2, 4]),
    ),
    _item('e', tagId: 'tag-explore', startMinute: 18 * 60 + 30, duration: 60),
    _item('f', tagId: 'tag-read', startMinute: null, duration: 30),
  ]);
  await PlanOccurrenceOverrideRepository(harness.db).upsert(
    const PlanOccurrenceOverride(
      itemId: 'a',
      originalDate: '2026-12-08',
      completionOverride: true,
      completionChangedAt: '2026-12-08T01:00:00Z',
      updatedAt: '2026-12-08T01:00:00Z',
    ),
  );
}

Future<void> _openSchedule(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('nav-tab-schedule')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(_loadAppFonts);

  testWidgets('日程页日视图视觉基线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _seedDay(harness);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await expectLater(
      find.byType(ScheduleView),
      matchesGoldenFile('goldens/schedule_day_view.png'),
    );
  });

  testWidgets('拖动中的目标预览视觉基线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _seedDay(harness);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    final Finder block = find.ancestor(
      of: find.text('深度工作'),
      matching: find.byType(ScheduleBlockTile),
    );
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(block),
    );
    await tester.pump(const Duration(milliseconds: 320));
    await gesture.moveBy(const Offset(0, 16));
    await tester.pump();

    await expectLater(
      find.byType(ScheduleView),
      matchesGoldenFile('goldens/schedule_drag_preview.png'),
    );

    await gesture.up();
    // 松手会提交移动并 push 撤销记录（ScheduleUndoController 启动 5s
    // 自动过期 Timer）；推过过期点消费 Timer，避免挂起 Timer 断言。
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('三日视图集群卡视觉基线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _seedDay(harness);
    await PlanItemRepository(harness.db).upsertAll(<PlanItem>[
      _item(
        'g',
        tagId: 'tag-study',
        title: '复盘',
        startMinute: 10 * 60 + 30,
        duration: 60,
      ),
    ]);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(find.text('三日'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(ScheduleView),
      matchesGoldenFile('goldens/schedule_three_day.png'),
    );
  });

  testWidgets('撤销条视觉基线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _seedDay(harness);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    final Finder block = find.ancestor(
      of: find.text('深度工作'),
      matching: find.byType(ScheduleBlockTile),
    );
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(block),
    );
    await tester.pump(const Duration(milliseconds: 320));
    await gesture.moveBy(const Offset(0, 16));
    await tester.pump();
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));

    await expectLater(
      find.byType(ScheduleView),
      matchesGoldenFile('goldens/schedule_undo_bar.png'),
    );

    // 收尾：推过撤销条 5s 自动过期 Timer，避免挂起 Timer 断言。
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('周视图视觉基线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _seedDay(harness);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(find.text('周'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(ScheduleView),
      matchesGoldenFile('goldens/schedule_week_view.png'),
    );
  });

  testWidgets('深色模式日视图视觉基线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _seedDay(harness);
    await tester.pumpAndSettle();
    await harness.container
        .read(settingsActionsProvider)
        .setTheme(AppThemeMode.dark);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await expectLater(
      find.byType(ScheduleView),
      matchesGoldenFile('goldens/schedule_day_dark.png'),
    );
  });

  testWidgets('编辑器视觉基线', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _seedDay(harness);
    await tester.pumpAndSettle();
    await _openSchedule(tester);

    await tester.tap(find.byKey(const ValueKey<String>('schedule-create-fab')));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ScheduleEditorSheet),
      matchesGoldenFile('goldens/schedule_editor.png'),
    );
  });
}

Future<void> _loadAppFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('PlusJakartaSans', <String>[
    'assets/fonts/PlusJakartaSans-Variable.ttf',
  ]);
  await load('NotoSansSC', <String>['assets/fonts/NotoSansSC-Subset.ttf']);
  await load('PlayfairDisplay', <String>[
    'assets/fonts/PlayfairDisplay-Variable.ttf',
  ]);
  // P1-1：NotoSerifSC 只用全量版（子集码位被其完全包含）。
  await load('NotoSerifSC', <String>['assets/journal/fonts/NotoSerifSC.ttf']);
  await load('JetBrainsMono', <String>[
    'assets/fonts/JetBrainsMono-Variable.ttf',
  ]);
}
