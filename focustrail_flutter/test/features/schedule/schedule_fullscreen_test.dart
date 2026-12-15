import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/features/schedule/controller/schedule_view_controller.dart';
import 'package:focustrail_flutter/features/schedule/ui/widgets/schedule_week_strip.dart';

import '../../helpers/app_harness.dart';

Future<void> _openSchedule(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('nav-tab-schedule')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('全屏课表就地展开：不新建路由，底栏让位，返回先收起', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
    );
    await _openSchedule(tester);

    final ScheduleViewController controller = harness.container.read(
      scheduleViewProvider.notifier,
    );
    // 非日视图时不显示周条；全屏展开后固定显示周条。
    controller.setMode(ScheduleViewMode.week);
    await tester.pump();
    expect(find.byType(ScheduleWeekStrip), findsNothing);

    controller.setFullscreen(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const Key('schedule-collapse')), findsOneWidget);
    expect(find.byType(ScheduleWeekStrip), findsOneWidget);
    final BottomNav fullscreenNav = tester.widget<BottomNav>(
      find.byType(BottomNav),
    );
    expect(fullscreenNav.hidden, isTrue);

    // 系统返回：先收起展开，仍在日程页。
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(harness.container.read(scheduleViewProvider).fullscreen, isFalse);
    expect(find.byKey(const Key('schedule-collapse')), findsNothing);
    final BottomNav restoredNav = tester.widget<BottomNav>(
      find.byType(BottomNav),
    );
    expect(restoredNav.hidden, isFalse);
    expect(
      find.byKey(const ValueKey<String>('nav-tab-schedule')),
      findsOneWidget,
    );
    await drainUndoTimers(tester);
  });
}
