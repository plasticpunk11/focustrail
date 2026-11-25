import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/app/providers_io.dart';
import 'package:focustrail_flutter/core/clock.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/data/database/app_database.dart';
import 'package:focustrail_flutter/data/seed/demo_seeder.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/user_settings.dart';
import 'package:focustrail_flutter/features/cabin/controller/cabin_controller.dart';
import 'package:focustrail_flutter/features/cabin/ui/cabin_view.dart';
import 'package:focustrail_flutter/features/cabin/ui/scene/cabin_layout.dart';

import '../../helpers/catalog_fixture.dart';
import '../../helpers/sqlite_native.dart';

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      final List<String> text = tester
          .widgetList<Text>(find.byType(Text))
          .map((Text widget) => widget.data)
          .whereType<String>()
          .toList();
      fail('等待条件超时；当前文本: $text');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<AppDatabase> _pumpCabin(
  WidgetTester tester, {
  DateTime? now,
  Size size = const Size(390, 1000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final DateTime clockNow = now ?? DateTime(2026, 11, 22, 10);
  final AppDatabase db = AppDatabase.memory();
  addTearDown(db.close);
  final TrailCatalog catalog = loadCatalogFromDisk();
  await DemoSeeder(
    db: db,
    catalog: catalog,
  ).seed(now: clockNow, hasSeenOnboarding: true);

  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      databaseProvider.overrideWithValue(db),
      catalogProvider.overrideWith((ref) async => catalog),
      clockProvider.overrideWithValue(() => clockNow),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const FocusTrailApp(),
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(
    find.descendant(of: find.byType(BottomNav), matching: find.text('基地')),
  );
  await tester.pump();
  await _pumpUntil(tester, () => find.text('陈列柜 · 收集品').evaluate().isNotEmpty);
  await tester.pump(const Duration(milliseconds: 200));
  return db;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(configureTestSqlite);

  group('CabinStats 数值映射（附录 C.7）', () {
    test('baseTier / fireLevel 分档', () {
      expect(CabinStats.baseTierFor(0), 1);
      expect(CabinStats.baseTierFor(1), 1);
      expect(CabinStats.baseTierFor(2), 2);
      expect(CabinStats.baseTierFor(5), 3);
      expect(CabinStats.baseTierFor(9), 3);

      expect(CabinStats.fireLevelFor(0), 1);
      expect(CabinStats.fireLevelFor(9), 1);
      expect(CabinStats.fireLevelFor(10), 2);
      expect(CabinStats.fireLevelFor(100), 3);
    });

    test('陈列柜 / 旗帜 / 明信片数量钳制', () {
      const CabinStats empty = CabinStats.empty();
      expect(empty.cabinetItems, 2);
      expect(empty.flagCount, 2);
      expect(empty.postcardCount, 1);

      expect(
        const CabinStats(
          journalCount: 1,
          photoCount: 2,
          souvenirCount: 6,
          encounterCount: 4,
          completedCount: 9,
          totalFocusSeconds: 10 * 3600,
          unlockedPropKeys: <CabinPropKey>{},
        ).cabinetItems,
        7,
      );
      expect(
        const CabinStats(
          journalCount: 1,
          photoCount: 2,
          souvenirCount: 99,
          encounterCount: 9,
          completedCount: 99,
          totalFocusSeconds: 0,
          unlockedPropKeys: <CabinPropKey>{},
        ).flagCount,
        5,
      );
      expect(
        const CabinStats(
          journalCount: 0,
          photoCount: 0,
          souvenirCount: 0,
          encounterCount: 9,
          completedCount: 0,
          totalFocusSeconds: 0,
          unlockedPropKeys: <CabinPropKey>{},
        ).postcardCount,
        4,
      );
    });

    test('徽标文案与昼夜判定', () {
      const CabinStats stats = CabinStats(
        journalCount: 3,
        photoCount: 4,
        souvenirCount: 2,
        encounterCount: 5,
        completedCount: 2,
        totalFocusSeconds: 3600,
        unlockedPropKeys: <CabinPropKey>{CabinPropKey.marmotFigurine},
      );
      expect(stats.badgeText(CabinBadge.journal), '3');
      expect(stats.badgeText(CabinBadge.souvenir), '2');
      expect(stats.badgeText(CabinBadge.photo), '4');
      expect(stats.badgeText(CabinBadge.footprint), '2');
      expect(stats.badgeText(CabinBadge.encounter), '5');
      expect(stats.badgeText(CabinBadge.none), isNull);
      expect(stats.countFor(CabinBadge.none), isNull);

      expect(isNightHour(17), isFalse);
      expect(isNightHour(18), isTrue);
      expect(isNightHour(5), isTrue);
      expect(isNightHour(6), isFalse);
    });
  });

  group('CabinLayout 命中测试', () {
    test('7 个对象内部点均命中自身', () {
      for (final CabinObjectSpec spec in CabinLayout.objects) {
        final Offset centroid =
            spec.hitPolygon.reduce((Offset a, Offset b) => a + b) /
            spec.hitPolygon.length.toDouble();
        expect(
          CabinLayout.hitTest(centroid),
          spec.id,
          reason: '${spec.id} 的中心应命中',
        );
      }
    });

    test('画布外与窗景空白处不命中', () {
      expect(CabinLayout.hitTest(const Offset(4, 4)), isNull);
      expect(CabinLayout.hitTest(const Offset(300, 330)), isNull);
    });

    test('等比适配保持逻辑画布宽高比', () {
      final ({double scale, Offset origin}) fit = CabinLayout.fit(
        const Size(390, 844),
      );
      expect(fit.scale, closeTo(390 / 430, 1e-9));
      expect(fit.origin.dx, closeTo(0, 1e-9));
      expect(fit.origin.dy, greaterThan(0));
    });
  });

  group('基地页面', () {
    testWidgets('HUD / 7 标签 / Dock / 动作映射', (WidgetTester tester) async {
      await _pumpCabin(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('山行者的基地'), findsOneWidget);
      expect(find.text('Lv.2 · 山间日光'), findsOneWidget);

      const List<String> labels = <String>[
        '书桌 · 日记本',
        '陈列柜 · 收集品',
        '照片墙 · 影集',
        '沙发 · 基地手账',
        '壁炉 · 成就',
        '地图桌 · 足迹',
        '明信片架 · 奇遇',
      ];
      for (final String label in labels) {
        expect(find.text(label), findsOneWidget, reason: label);
      }

      for (final CabinObjectId id in CabinObjectId.values) {
        expect(find.text(id.dockLabel), findsOneWidget, reason: id.dockLabel);
      }

      // Dock → 日记本覆盖层（Phase 7 真实内容）。
      await tester.tap(find.text('书桌·日记'));
      await tester.pump();
      await _pumpUntil(
        tester,
        () => find.text('山行日记 (3)').evaluate().isNotEmpty,
      );
      await tester.tap(find.byKey(const Key('fullscreen-back')));
      await tester.pump();
      await _pumpUntil(tester, () => find.text('山行日记 (3)').evaluate().isEmpty);

      // 标签 → 纪念品图鉴。
      await tester.tap(find.text('陈列柜 · 收集品'));
      await tester.pump();
      await _pumpUntil(
        tester,
        () => find.text('纪念品收藏册 (2/10)').evaluate().isNotEmpty,
      );
      await tester.tap(find.byKey(const Key('fullscreen-back')));
      await tester.pump();
      await _pumpUntil(
        tester,
        () => find.text('纪念品收藏册 (2/10)').evaluate().isEmpty,
      );

      // 其余物件的动作映射逐一核对（Phase 7：真实覆盖层标题）。
      const Map<String, String> remaining = <String, String>{
        '照片墙 · 影集': '照片墙 · 记忆定格',
        '沙发 · 基地手账': '沙发休整 · 基地档案',
        '壁炉 · 成就': '壁炉微光 · 历程印记',
        '明信片架 · 奇遇': '基地 · 明信片架',
      };
      for (final MapEntry<String, String> entry in remaining.entries) {
        await tester.tap(find.text(entry.key));
        await tester.pump();
        await _pumpUntil(
          tester,
          () => find.text(entry.value).evaluate().isNotEmpty,
        );
        await tester.tap(find.byKey(const Key('fullscreen-back')));
        await tester.pump();
        await _pumpUntil(
          tester,
          () => find.text(entry.value).evaluate().isEmpty,
        );
      }

      // 标签显隐开关。
      await tester.tap(find.text('标签'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('书桌 · 日记本'), findsNothing);
      await tester.tap(find.text('标签'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('书桌 · 日记本'), findsOneWidget);

      // 地图桌 → 档案 Tab（Phase 7 默认进入统计洞察）。
      await tester.tap(find.text('地图桌 · 足迹'));
      await tester.pump();
      await _pumpUntil(tester, () => find.text('统计洞察').evaluate().isNotEmpty);
    });

    testWidgets('本地时间 22 点显示星夜文案', (WidgetTester tester) async {
      await _pumpCabin(tester, now: DateTime(2026, 11, 22, 22));
      expect(find.text('Lv.2 · 星夜微光'), findsOneWidget);
    });

    testWidgets('低画质显示降级提示', (WidgetTester tester) async {
      await _pumpCabin(tester);
      // 通过设置 Provider 切到 low（与设置页共用同一字段）。
      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(CabinView)),
      );
      await container
          .read(focusStoreProvider)
          .updateSettings(
            (UserSettings s) =>
                s.copyWith(animationQuality: AnimationQuality.low),
          );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('低画质 · 已关闭粒子与闪烁'), findsOneWidget);
    });

    testWidgets('小屏 / 常规 / 平板横向均无溢出、标签不出界', (WidgetTester tester) async {
      const List<Size> sizes = <Size>[
        Size(320, 640),
        Size(390, 844),
        Size(1024, 768),
      ];
      for (final Size size in sizes) {
        await _pumpCabin(tester, size: size);
        expect(
          tester.takeException(),
          isNull,
          reason: '${size.width}×${size.height}',
        );
        expect(
          find.text('山行者的基地'),
          findsOneWidget,
          reason: '${size.width}×${size.height}',
        );
        for (final String label in <String>[
          '书桌 · 日记本',
          '壁炉 · 成就',
          '明信片架 · 奇遇',
        ]) {
          final Rect rect = tester.getRect(find.text(label));
          expect(rect.left, greaterThanOrEqualTo(0), reason: label);
          expect(
            rect.right,
            lessThanOrEqualTo(size.width + 0.5),
            reason: label,
          );
        }
      }
    });
  });
}
