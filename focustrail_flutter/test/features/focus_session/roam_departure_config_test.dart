import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../support/roam_fixtures.dart';

RoamCatalog _realCatalog() {
  final List<RoamPlace> places = loadRoamPlacesFromDisk();
  return RoamCatalog(
    places: places,
    graphs: <String, RoamGraph>{
      for (final RoamPlace place in places)
        place.id: loadRoamGraphFromDisk(place),
    },
  );
}

List<Override> _roamOverrides() => <Override>[
  roamCatalogProvider.overrideWith((Ref ref) async => _realCatalog()),
];

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待条件超时');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('漫游出发配置：地点摘要/计时模式/时长/标签 → 漫游会话入口', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      overrides: _roamOverrides(),
    );
    final ProviderContainer container = harness.container;

    container
        .read(overlayControllerProvider.notifier)
        .open(
          const RoamDepartureConfigOverlay(
            placeId: 'paris',
            initialDurationMinutes: 30,
            initialTimerMode: TimerMode.countdown,
            initialPomoPeriod: 25,
          ),
        );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('roam-departure-place-name')), findsOneWidget);
    expect(find.text('巴黎'), findsWidgets);
    expect(find.text('无目的地 · 沿真实街道漫游'), findsOneWidget);
    expect(find.text('30 分钟'), findsOneWidget);
    expect(find.text('目标里程约 3.6 km'), findsOneWidget);
    // 去掉路线进度/终点语义。
    expect(find.textContaining('下一站'), findsNothing);
    expect(find.textContaining('终点'), findsNothing);
    expect(find.byKey(const Key('departure-party-invite')), findsNothing);

    // 正计时：上限 90 分钟 → 10.8 km。
    await tester.tap(find.text('正计时'));
    await tester.pumpAndSettle();
    expect(find.text('正计时 · 上限 90 分钟'), findsWidgets);
    expect(find.text('目标里程约 10.8 km'), findsOneWidget);

    // 番茄：10–60 分钟，默认 25 分钟 → 3.0 km。
    await tester.tap(find.text('番茄'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('roam-departure-pomo-scrubber')),
      findsOneWidget,
    );
    expect(find.text('25 分钟 / 轮'), findsOneWidget);
    expect(find.text('目标里程约 3.0 km'), findsOneWidget);

    // 回到倒计时 30 分钟。
    await tester.tap(find.text('倒计时'));
    await tester.pumpAndSettle();
    expect(find.text('30 分钟'), findsOneWidget);

    // 第 2 步：复用现有标签/防分心区块。
    await tester.tap(find.byKey(const Key('departure-next')));
    await tester.pumpAndSettle();
    expect(find.text('专注事务标签'), findsOneWidget);
    expect(find.byKey(const Key('departure-launch')), findsOneWidget);

    await tester.tap(find.byKey(const Key('departure-launch')));
    await _pumpUntil(
      tester,
      () => container.read(overlayControllerProvider).top is RoamSessionOverlay,
    );
    // 等 task 覆盖层入场动画结束（周期计时器在跑，不能用 pumpAndSettle）。
    await tester.pump(const Duration(milliseconds: 700));

    final AppOverlay? top = container.read(overlayControllerProvider).top;
    expect(top, isA<RoamSessionOverlay>());
    final RoamSessionOverlay overlay = top! as RoamSessionOverlay;
    expect(overlay.spec.placeId, 'paris');
    expect(overlay.spec.routeId, startsWith('roam:paris:'));
    expect(overlay.spec.route.id, overlay.spec.routeId);
    expect(overlay.spec.route.milestones, isEmpty);
    expect(overlay.spec.config.timerMode, TimerMode.countdown);
    expect(overlay.spec.config.durationMinutes, 30);
    expect(overlay.spec.targetMeters, closeTo(3600, 1e-6));
    expect(overlay.spec.encounters, isNotEmpty);

    // M3 漫游专注页：地点名 + 漫游中 + 已漫游里程；无终点/进度/剩余里程。
    expect(find.byType(FocusSessionView), findsOneWidget);
    expect(find.text('巴黎'), findsWidgets);
    expect(find.text('漫游中'), findsWidgets);
    expect(find.byKey(const Key('roam-walked-distance')), findsOneWidget);
    expect(find.textContaining('下一站'), findsNothing);
    expect(find.textContaining('终点'), findsNothing);
    expect(find.textContaining('剩余'), findsNothing);

    await tester.tap(find.byKey(const Key('focus-end')));
    await tester.pump();
    expect(find.text('结束这次漫游？'), findsOneWidget);
    await tester.tap(find.byKey(const Key('focus-settle-confirm')));
    await _pumpUntil(
      tester,
      () => container.read(overlayControllerProvider).top is RoamSettleOverlay,
    );
    await tester.pump();
    expect(find.byKey(const Key('roam-settle-title')), findsOneWidget);
    expect(find.byKey(const Key('roam-settle-place-name')), findsOneWidget);

    await tester.tap(find.byKey(const Key('roam-settle-back-home')));
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('漫游出发配置：正计时出发按 90 分钟上限生成目标里程', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      overrides: _roamOverrides(),
    );
    final ProviderContainer container = harness.container;

    container
        .read(overlayControllerProvider.notifier)
        .open(
          const RoamDepartureConfigOverlay(
            placeId: 'kyoto',
            initialTimerMode: TimerMode.countup,
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('正计时 · 上限 90 分钟'), findsWidgets);

    await tester.tap(find.byKey(const Key('departure-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('departure-launch')));
    await _pumpUntil(
      tester,
      () => container.read(overlayControllerProvider).top is RoamSessionOverlay,
    );
    await tester.pump(const Duration(milliseconds: 700));

    final RoamSessionOverlay overlay =
        container.read(overlayControllerProvider).top! as RoamSessionOverlay;
    expect(overlay.spec.placeId, 'kyoto');
    expect(overlay.spec.config.timerMode, TimerMode.countup);
    expect(overlay.spec.config.durationMinutes, 90);
    expect(overlay.spec.targetMeters, closeTo(10800, 1e-6));
    expect(find.byType(FocusSessionView), findsOneWidget);
    expect(find.textContaining('正计时 · 上限 90 分钟'), findsWidgets);

    container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
