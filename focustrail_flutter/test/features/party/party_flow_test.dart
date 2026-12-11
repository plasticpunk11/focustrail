import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/party.dart';
import 'package:focustrail_flutter/shared/party/party_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/sqlite_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('创建房间：目标与人数可切换，切换即时反馈', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1600),
      locale: AppLocalePref.zh,
    );

    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const PartyCreateOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    expect(find.text('结伴徒步'), findsWidgets);
    expect(find.text('创建房间并邀请'), findsOneWidget);
    expect(find.text('武功山经典穿越'), findsWidgets);
    expect(find.text('所有人走同一条路线'), findsOneWidget);

    // 默认无目标：不显示目标值。
    expect(find.text('45 分钟'), findsNothing);

    // 切到专注时长 → 展示 45 分钟目标值。
    await tester.tap(find.text('专注时长'));
    await tester.pumpAndSettle();
    expect(find.text('45 分钟'), findsOneWidget);

    // 切到同行里程 → 展示 5 km 目标值。
    await tester.tap(find.text('同行里程'));
    await tester.pumpAndSettle();
    expect(find.text('5 km'), findsOneWidget);
    expect(find.text('45 分钟'), findsNothing);

    // 切回不设目标 → 目标值消失。
    await tester.tap(find.text('不设目标'));
    await tester.pumpAndSettle();
    expect(find.text('5 km'), findsNothing);

    // 人数切换 → 提示同步。
    expect(find.text('最多 4 人 · 还差 3 位好友'), findsOneWidget);
    await tester.tap(find.text('2 人'));
    await tester.pumpAndSettle();
    expect(find.text('最多 2 人 · 还差 1 位好友'), findsOneWidget);

    await tester.tap(find.byKey(const Key('party-create-close')));
    await tester.pumpAndSettle();
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('建房 → 等待厅 → 点一起出发进入倒计时', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1600),
      locale: AppLocalePref.zh,
    );

    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const PartyCreateOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('party-create-submit')));
    await tester.pumpAndSettle();

    // 等待厅：邀请码、成员墙（我 + 2 机器人 + 1 空位）、路线小结。
    expect(find.text('WUGONG'), findsOneWidget);
    expect(find.text('3 / 4 已准备'), findsOneWidget);
    expect(find.text('山行者（我）'), findsOneWidget);
    expect(find.text('阿岚'), findsOneWidget);
    expect(find.text('小野'), findsOneWidget);
    expect(find.text('等待好友'), findsOneWidget);
    expect(find.textContaining('可重走'), findsWidgets);
    expect(find.text('一起走同一条路线 · 可重走 · 允许中途加入'), findsOneWidget);
    expect(find.text('一起出发'), findsOneWidget);

    final PartyState created = harness.container.read(partyControllerProvider)!;
    expect(created.room.status, PartyStatus.waiting);
    expect(created.members, hasLength(3));

    // 点出发 → 3-2-1 倒计时开始（倒计时结束进入专注、结算由全链路测试覆盖）。
    await tester.tap(find.byKey(const Key('party-waiting-start')));
    await tester.pump();
    expect(find.text('队伍即将出发'), findsOneWidget);
    expect(
      harness.container.read(partyControllerProvider)!.room.status,
      PartyStatus.waiting,
    );

    // 关闭等待厅（销毁视图即取消倒计时定时器），避免遗留计时器。
    harness.container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('出发抽屉「邀请好友一起」入口可打开创建房间', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1600),
      locale: AppLocalePref.zh,
    );

    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    expect(find.text('邀请好友一起'), findsOneWidget);
    await tester.tap(find.byKey(const Key('departure-party-invite')));
    await tester.pumpAndSettle();

    expect(find.text('创建房间并邀请'), findsOneWidget);
    expect(
      harness.container
          .read(overlayControllerProvider)
          .contains<PartyCreateOverlay>(),
      isTrue,
    );

    harness.container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('从出发抽屉发起组队后进入等待厅，发起抽屉被清掉', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1600),
      locale: AppLocalePref.zh,
    );

    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('departure-party-invite')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('party-create-submit')));
    await tester.pumpAndSettle();
    expect(find.text('WUGONG'), findsOneWidget);

    // 发起抽屉（出发配置 / 创建房间）应被清掉，只保留等待厅。
    final AppOverlayState overlay = harness.container.read(
      overlayControllerProvider,
    );
    expect(overlay.contains<PartyWaitingOverlay>(), isTrue);
    expect(overlay.contains<DepartureConfigOverlay>(), isFalse);
    expect(overlay.contains<PartyCreateOverlay>(), isFalse);

    harness.container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('旅程页「结伴徒步」入口卡可打开创建房间', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1800),
      locale: AppLocalePref.zh,
    );

    final Finder banner = find.byKey(const Key('home-party-banner'));
    expect(banner, findsOneWidget);

    await tester.ensureVisible(banner);
    await tester.pumpAndSettle();
    await tester.tap(banner);
    await tester.pumpAndSettle();

    expect(find.text('创建房间并邀请'), findsOneWidget);
    expect(
      harness.container
          .read(overlayControllerProvider)
          .contains<PartyCreateOverlay>(),
      isTrue,
    );

    harness.container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
