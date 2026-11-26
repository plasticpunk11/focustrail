import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/feedback/toast.dart';
import 'package:focustrail_flutter/app/overlay_controller.dart';
import 'package:focustrail_flutter/core/widgets/app_progress.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';
import 'package:focustrail_flutter/features/settlement/ui/settlement_view.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  FocusSession buildSession(String routeId) => FocusSession(
    id: 'settlement-session',
    trekId: 'settlement-trek',
    routeId: routeId,
    startedAt: '2026-11-22T09:00:00',
    endedAt: '2026-11-22T09:30:00',
    effectiveSeconds: 1500,
    metersEarned: 300,
    pauseSeconds: 0,
    distractSeconds: 0,
    distractCount: 0,
    convertRate: ConvertRate.rate200,
  );

  testWidgets('结算：标准控件迁移且 Toast 不随覆盖层关闭消失', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(tester);
    final SettlementResult result = SettlementResult(
      session: buildSession(harness.catalog.routes.first.id),
      route: harness.catalog.routes.first,
      prevWalkedMeters: 0,
      newWalkedMeters: 300,
      newlyHitMilestones: const [],
      newlyUnlockedEncounters: const [],
      newlyGeneratedJournals: const [],
      newlyCapturedPhotos: const [],
      justFinished: false,
      overflowMeters: 0,
    );
    final OverlayController overlay = harness.container.read(
      overlayControllerProvider.notifier,
    );
    overlay.open(SettlementOverlay(result: result));
    await tester.pumpAndSettle();

    expect(find.text('今日扎营休息 · 静心探索'), findsOneWidget);
    expect(find.text('回到首页'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SettlementView),
        matching: find.byType(AppProgress),
      ),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // 同一文案连点只保留一条；Toast 挂在根级 Sonner，关闭覆盖层后仍可见。
    final BuildContext context = tester.element(find.byType(SettlementView));
    showAppToast(context, message: '结算提示已出现');
    showAppToast(context, message: '结算提示已出现');
    await tester.pump();
    expect(find.text('结算提示已出现'), findsOneWidget);

    overlay.closeTop();
    await tester.pumpAndSettle();
    expect(find.byType(SettlementView), findsNothing);
    expect(find.text('结算提示已出现'), findsOneWidget);

    // 清理 ShadToast 自动隐藏计时器，避免测试结束时有挂起 Timer。
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
