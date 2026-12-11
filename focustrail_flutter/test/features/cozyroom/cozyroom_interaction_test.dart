import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/data/store/web_memory_cozy_room_store.dart';
import 'package:focustrail_flutter/domain/models/cozy_furniture.dart';
import 'package:focustrail_flutter/domain/models/cozy_profile.dart';
import 'package:focustrail_flutter/domain/services/cozy_room_store.dart';
import 'package:focustrail_flutter/features/cabin/controller/base_overview_controller.dart';
import 'package:focustrail_flutter/features/cozyroom/controller/cozy_room_controller.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/iso_room_canvas.dart';
import 'package:focustrail_flutter/features/cozyroom/ui/cozy_room_base_view.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('HUD 装修、家具列表、朝向和相机操作可用', (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final CozyRoomController controller = CozyRoomController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_baseApp(controller));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(
      find.byKey(const ValueKey<String>('cozyroom-hud-menu')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('cozyroom-hud-build')),
      findsNothing,
    );
    await tester.tap(find.byKey(const ValueKey<String>('base-open-immersive')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey<String>('cozyroom-hud-build')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey<String>('cozyroom-hud-build')));
    await tester.pump();
    expect(controller.isBuildMode, isTrue);
    await tester.tap(find.byKey(const ValueKey<String>('base-build-done')));
    await tester.pump();
    expect(controller.isBuildMode, isFalse);
    await tester.tap(find.byKey(const ValueKey<String>('cozyroom-hud-menu')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('cozyroom-menu-furniture')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        const ValueKey<String>('cozyroom-furniture-list-wardrobe_main'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.selectedFurnitureId, 'wardrobe_main');
    await tester.tap(
      find.byKey(const ValueKey<String>('cozyroom-flip-furniture')),
    );
    await tester.pump();
    expect(controller.furniture.first.orientation, 0);
    await tester.tap(find.byKey(const ValueKey<String>('base-build-done')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('base-open-immersive')));
    await tester.pump();
    final int reset = controller.cameraResetSignal;
    await tester.tap(
      find.byKey(const ValueKey<String>('cozyroom-hud-compass')),
    );
    await tester.pump();
    expect(controller.cameraResetSignal, reset + 1);
    expect(
      tester
          .getBottomLeft(
            find.byKey(const ValueKey<String>('cozyroom-hud-build')),
          )
          .dy,
      lessThanOrEqualTo(
        844 -
            BottomNav.reservedHeight(
              tester.element(
                find.byKey(const ValueKey<String>('cozyroom-hud-build')),
              ),
            ),
      ),
    );
  });

  test('替换 store 后场景订阅新数据源', () async {
    final WebMemoryCozyRoomStore first = WebMemoryCozyRoomStore();
    final WebMemoryCozyRoomStore second = WebMemoryCozyRoomStore();
    final CozyRoomController controller = CozyRoomController(store: first);
    addTearDown(controller.dispose);
    await first.ensureSeeded();
    await second.claimDailyBonus(today: '2026-11-28');

    controller.attachStore(second);
    await Future<void>.delayed(Duration.zero);
    expect(controller.profile.coins, 2600);
    expect(controller.profile.lastDailyBonusDate, '2026-11-28');
  });

  test('家具移动失败反馈与内存规则一致', () {
    final CozyRoomController controller = CozyRoomController();
    addTearDown(controller.dispose);
    controller.toggleBuildMode();
    controller.selectFurniture('wardrobe_main');
    controller.moveSelected(-1, 0);
    expect(controller.feedbackLabel, '只能移动到房间网格内');
    controller.moveSelected(3, 0);
    expect(controller.feedbackLabel, '这里已有家具，请换一个位置');
    controller.moveSelected(2, 2);
    expect(controller.furniture.first.gx, 2);
    expect(controller.furniture.first.gy, 2);
  });

  testWidgets('场景在 inactive、后台和销毁时停止持续 ticker', (WidgetTester tester) async {
    final CozyRoomController controller = CozyRoomController();
    addTearDown(controller.dispose);
    Widget scene({required bool active}) => Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 390,
        height: 844,
        child: CozyRoomSceneView(controller: controller, active: active),
      ),
    );

    await tester.pumpWidget(scene(active: true));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpWidget(scene(active: false));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(scene(active: true));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('替换 controller 后释放旧监听并在销毁时释放新监听', (WidgetTester tester) async {
    final CozyRoomController first = CozyRoomController();
    final CozyRoomController second = CozyRoomController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    Widget scene(CozyRoomController controller) => Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 390,
        height: 844,
        child: CozyRoomSceneView(controller: controller, reduceMotion: true),
      ),
    );

    await tester.pumpWidget(scene(first));
    await tester.pump();
    // ignore: invalid_use_of_protected_member
    expect(first.hasListeners, isTrue);

    await tester.pumpWidget(scene(second));
    await tester.pump();
    // ignore: invalid_use_of_protected_member
    expect(first.hasListeners, isFalse);
    // ignore: invalid_use_of_protected_member
    expect(second.hasListeners, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    // ignore: invalid_use_of_protected_member
    expect(second.hasListeners, isFalse);
  });

  testWidgets('HUD 支持 ActivateIntent 打开快捷菜单', (WidgetTester tester) async {
    final CozyRoomController controller = CozyRoomController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_baseApp(controller));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    final Finder menu = find.byKey(const ValueKey<String>('cozyroom-hud-menu'));
    final Finder focus = find.descendant(
      of: menu,
      matching: find.byWidgetPredicate(
        (Widget widget) => widget is Focus && widget.focusNode != null,
      ),
    );
    expect(focus, findsWidgets);
    tester.widget<Focus>(focus.first).focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('cozyroom-menu-wardrobe')),
      findsOneWidget,
    );
  });

  test('仓库写入失败时不覆盖为成功反馈', () async {
    final CozyRoomController controller = CozyRoomController(
      store: _FailingStore(),
    );
    addTearDown(controller.dispose);
    controller.toggleBuildMode();
    controller.selectFurniture('wardrobe_main');

    await controller.flipSelected();
    expect(controller.feedbackLabel, '操作失败，请重试');
    await controller.moveSelected(2, 2);
    expect(controller.feedbackLabel, '操作失败，请重试');
    await controller.resetLayout();
    expect(controller.feedbackLabel, '操作失败，请重试');

    controller.toggleBuildMode();
    final CozyFurnitureItem lamp = controller.furniture.singleWhere(
      (CozyFurnitureItem item) => item.type == CozyFurnitureType.lamp,
    );
    controller.tapFurniture(lamp);
    await Future<void>.delayed(Duration.zero);
    expect(controller.feedbackLabel, '操作失败，请重试');
  });

  testWidgets('减少动画时场景不启动持续 idle ticker', (WidgetTester tester) async {
    final CozyRoomController controller = CozyRoomController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_baseApp(controller));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.binding.transientCallbackCount, isZero);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}

Widget _baseApp(CozyRoomController controller) {
  return ProviderScope(
    overrides: <Override>[
      baseOverviewProvider.overrideWithValue(const BaseOverview.empty()),
      // 场景内的日记/家具流走 store；测试用内存实现，避免真实 AppDatabase
      // 打开时触发 path_provider 插件缺失。
      cozyRoomStoreProvider.overrideWithValue(
        WebMemoryCozyRoomStore(clock: () => DateTime(2026, 11, 28, 10)),
      ),
    ],
    child: ShadApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[
        Locale('zh'),
        Locale('en'),
        Locale('ja'),
      ],
      home: CozyRoomBaseView(controller: controller, reduceMotion: true),
    ),
  );
}

class _FailingStore implements CozyRoomStore {
  @override
  Stream<CozyProfile> watchProfile() => const Stream<CozyProfile>.empty();

  @override
  Stream<List<CozyFurnitureItem>> watchFurniture() =>
      const Stream<List<CozyFurnitureItem>>.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('写入失败');
}
