import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/app/overlay_controller.dart';
import 'package:focustrail_flutter/app/providers_io.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/widgets/app_input.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/repositories/settings_repository.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/active_focus_snapshot.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/shared/map/trail_map.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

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

DepartureConfig _countdownConfig() => const DepartureConfig(
  durationMinutes: 25,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  convertRate: ConvertRate.rate100,
  ambientSound: AmbientSoundType.none,
  ambientMix: AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: 1,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  testWidgets('出发配置：标签 CRUD / 换算档位持久化 / 新建与删除', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final DateTime now = DateTime(2026, 11, 21, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(tester, () => find.text('出发配置').evaluate().isEmpty);
    await tester.pumpAndSettle();

    container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    expect(find.text('出发配置'), findsOneWidget);
    expect(find.text('深度工作'), findsOneWidget);

    await tester.tap(find.text('慢速'));
    await tester.pump();
    expect(
      (await SettingsRepository(db).get()).convertRate,
      ConvertRate.rate50,
    );

    await tester.tap(find.text('新建标签'));
    await tester.pump();
    await tester.enterText(find.byType(AppInput), '论文修改');
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();

    expect(find.text('论文修改'), findsOneWidget);
    expect(await db.select(db.focusTags).get(), hasLength(6));

    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();
    expect(await db.select(db.focusTags).get(), hasLength(5));

    await tester.tap(find.byKey(const Key('fullscreen-back')));
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('时长滑块：键盘方向键增减与边界值钳制', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final DateTime now = DateTime(2026, 11, 21, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(tester, () => find.text('出发配置').evaluate().isEmpty);

    container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('倒计时（目标冲刺）'));
    await tester.pump();
    expect(find.text('25 分钟'), findsOneWidget);

    final Finder slider = find.byKey(const Key('departure-duration-slider'));
    expect(slider, findsOneWidget);

    // 键盘：步长 = (240 - 5) / 47 = 5 分钟。
    // ShadSlider 的 Focus 节点在其内部（AppSlider 之上没有 Focus 祖先），
    // 因此取其下方子元素的 context 再 Focus.of.requestFocus。
    final BuildContext sliderContext = tester.element(
      find
          .descendant(
            of: slider,
            matching: find.byWidgetPredicate(
              (Widget w) => w is ValueListenableBuilder<double>,
            ),
          )
          .first,
    );
    Focus.of(sliderContext).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(find.text('30 分钟'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(find.text('20 分钟'), findsOneWidget);

    // 边界值：轨道 tap 最右 / 最左，钳制在 [5, 240]。
    // ShadSlider 的 pan 手势只绑定在 thumb 上，轨道仅响应 tap 定位，
    // 因此拖动用例从 thumb 位置起手（对齐真实交互路径）。
    final RenderBox sliderBox = tester.renderObject<RenderBox>(slider);
    final Size sliderSize = sliderBox.size;
    final Offset leftMid = sliderBox.localToGlobal(
      Offset(0, sliderSize.height / 2),
    );
    final Offset rightMid = sliderBox.localToGlobal(
      Offset(sliderSize.width - 1, sliderSize.height / 2),
    );

    await tester.tapAt(rightMid);
    await tester.pump();
    expect(find.text('240 分钟'), findsOneWidget);

    await tester.tapAt(leftMid);
    await tester.pump();
    expect(find.text('5 分钟'), findsOneWidget);

    // 从 thumb 起手拖到最右：pan 连续更新并钳制上界。
    // 注：PanGestureRecognizer 在首个越过 slop 的 move 上仅完成 arena
    // 裁决并回调 onPanStart；onPanUpdate 需要后续 move 事件，因此这里
    // 分两步移动，对齐真实拖动的连续事件流。
    final Offset thumbStart = sliderBox.localToGlobal(
      Offset(1, sliderSize.height / 2),
    );
    final TestGesture gesture = await tester.startGesture(thumbStart);
    await gesture.moveBy(const Offset(50, 0));
    await gesture.moveBy(const Offset(550, 0));
    await gesture.up();
    await tester.pump();
    expect(find.text('240 分钟'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fullscreen-back')));
    await tester.pumpAndSettle();
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('60x 全流程：出发 → 专注 → 结束 → 结算并落库', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    DateTime now = DateTime(2026, 11, 21, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(
      tester,
      () => find.textContaining('把专注时长换算成里程').evaluate().isNotEmpty,
    );

    container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('60×'));
    await tester.tap(find.text('正计时（自由心流）'));
    await tester.pump();
    expect(find.textContaining('从 00:00 开始自由向上计时'), findsOneWidget);

    await tester.tap(find.text('出发'));
    await tester.pump();
    expect(find.text('准备踏上山路'), findsOneWidget);

    for (int i = 0; i < 3; i += 1) {
      await tester.pump(const Duration(milliseconds: 700));
    }
    await _pumpUntil(
      tester,
      () => find.byType(FocusSessionView).evaluate().isNotEmpty,
    );

    expect(find.text('结束专注'), findsOneWidget);
    expect(find.textContaining('自由正计时'), findsOneWidget);
    final TrailMap focusMap = tester.widget<TrailMap>(find.byType(TrailMap));
    expect(focusMap.mode, TrailMapMode.focus);
    expect(focusMap.walkedMeters, greaterThanOrEqualTo(0));

    for (int i = 0; i < 4; i += 1) {
      now = now.add(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(find.text('01:00'), findsOneWidget);

    await tester.tap(find.text('结束专注'));
    await tester.pump();
    expect(find.text('确认结算'), findsOneWidget);

    await tester.tap(find.text('确认结算'));
    await _pumpUntil(tester, () => find.text('本次行进').evaluate().isNotEmpty);
    await tester.pumpAndSettle();

    expect(find.text('本次行进'), findsOneWidget);
    expect(find.text('+100 m'), findsWidgets);

    final List<FocusSessionRow> sessions = await db
        .select(db.focusSessions)
        .get();
    expect(sessions, hasLength(17));
    final FocusSessionRow live = sessions.firstWhere(
      (FocusSessionRow s) =>
          s.id.startsWith('sess-') && !s.id.startsWith('sess-demo-'),
    );
    expect(live.effectiveSeconds, 60);
    expect(live.timerMode, TimerMode.countup.wire);

    final List<TrekRow> treks = await db.select(db.treks).get();
    final TrekRow active = treks.firstWhere(
      (TrekRow t) => t.routeId == 'wugongshan-classic' && t.status == 'active',
    );
    expect(active.walkedMeters, 9900);
    expect(active.focusSecondsTotal, 5940);

    container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('倒计时达成目标：提示继续 / 扎营结算', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    DateTime now = DateTime(2026, 11, 21, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(
      tester,
      () => find.textContaining('把专注时长换算成里程').evaluate().isNotEmpty,
    );

    container
        .read(overlayControllerProvider.notifier)
        .open(
          const FocusSessionOverlay(
            routeId: 'wugongshan-classic',
            config: DepartureConfig(
              durationMinutes: 1,
              timerMode: TimerMode.countdown,
              tagId: 'tag-work',
              convertRate: ConvertRate.rate100,
              ambientSound: AmbientSoundType.none,
              ambientMix: AmbientMixLevels(),
              focusModeSync: true,
              demoSpeedMultiplier: 60,
            ),
          ),
        );
    await _pumpUntil(
      tester,
      () => find.byType(FocusSessionView).evaluate().isNotEmpty,
    );

    for (int i = 0; i < 4; i += 1) {
      now = now.add(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 250));
    }

    expect(find.text('已达成 1 分钟目标！'), findsOneWidget);
    await tester.tap(find.text('扎营并结算'));
    await _pumpUntil(tester, () => find.text('本次行进').evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.text('本次行进'), findsOneWidget);

    container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });
  testWidgets('首页快照卡 → 恢复计时（进度与暂停时长保留）', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final DateTime now = DateTime(2026, 11, 21, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await container
        .read(focusStoreProvider)
        .saveSnapshot(
          ActiveFocusSnapshot(
            routeId: 'wugongshan-classic',
            config: _countdownConfig(),
            sessionStartedAtIso: now
                .subtract(const Duration(minutes: 10))
                .toUtc()
                .toIso8601String(),
            effectiveSeconds: 600,
            pauseSeconds: 65,
            distractSeconds: 30,
            distractCount: 1,
            savedAtMs: now.millisecondsSinceEpoch,
          ),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(
      tester,
      () => find.textContaining('检测到未结算专注').evaluate().isNotEmpty,
    );
    expect(find.textContaining('已记录 10 分钟'), findsOneWidget);

    await tester.tap(find.text('恢复计时'));
    await _pumpUntil(
      tester,
      () => find.byType(FocusSessionView).evaluate().isNotEmpty,
    );

    expect(find.text('15:00'), findsOneWidget);
    expect(find.textContaining('目标 25 分钟'), findsOneWidget);

    container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });
  testWidgets('切后台 > 宽限：不补计、暂停并记录分心', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    DateTime now = DateTime(2026, 11, 21, 10);
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    final TrailCatalog catalog = loadCatalogFromDisk();
    await DemoSeeder(
      db: db,
      catalog: catalog,
    ).seed(now: now, hasSeenOnboarding: true);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        databaseProvider.overrideWithValue(db),
        catalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => now),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FocusTrailApp(),
      ),
    );
    await _pumpUntil(
      tester,
      () => find.textContaining('把专注时长换算成里程').evaluate().isNotEmpty,
    );

    container
        .read(overlayControllerProvider.notifier)
        .open(
          const FocusSessionOverlay(
            routeId: 'wugongshan-classic',
            config: DepartureConfig(
              durationMinutes: 240,
              timerMode: TimerMode.countup,
              tagId: 'tag-work',
              convertRate: ConvertRate.rate100,
              ambientSound: AmbientSoundType.none,
              ambientMix: AmbientMixLevels(),
              focusModeSync: true,
              demoSpeedMultiplier: 60,
            ),
          ),
        );
    await _pumpUntil(
      tester,
      () => find.byType(FocusSessionView).evaluate().isNotEmpty,
    );

    now = now.add(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('00:15'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();

    now = now.add(const Duration(seconds: 40));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text('已暂停行进'), findsOneWidget);
    expect(find.textContaining('刚刚离开页面 40 秒，已温和暂停'), findsOneWidget);
    expect(find.text('00:15'), findsOneWidget);

    container.read(overlayControllerProvider.notifier).closeAll();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump(const Duration(milliseconds: 10));
  });
}
