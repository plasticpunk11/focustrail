import 'dart:async';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/router.dart';
import 'package:focustrail_flutter/core/widgets/app_pressable.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/catalog.dart';
import 'package:focustrail_flutter/domain/models/focus_tag.dart';
import 'package:focustrail_flutter/domain/models/landmark.dart';
import 'package:focustrail_flutter/domain/models/narrative.dart';
import 'package:focustrail_flutter/domain/models/route.dart';
import 'package:focustrail_flutter/domain/models/trek.dart';
import 'package:focustrail_flutter/features/home/ui/home_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/catalog_fixture.dart';

TrailCatalog _emptyCatalog() => TrailCatalog(
  routes: const <Route>[],
  focusTags: const <FocusTag>[],
  narratives: const <String, List<NarrativeSegment>>{},
  landmarks: const <TrailLandmark>[],
  regionPresets: const <MapRegionPreset>[],
  routeShortPlaceLabels: const <String, String>{},
);

void main() {
  testWidgets('B7 首页主 CTA：进行中旅程 → 继续旅程并打开出发配置', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
    );

    final Finder cta = find.byKey(const Key('home-primary-cta'));
    expect(cta, findsOneWidget);
    expect(
      find.descendant(of: cta, matching: find.text('继续旅程')),
      findsOneWidget,
    );
    expect(find.text('开始一段旅程'), findsNothing);
    expect(tester.getSize(cta).height, greaterThanOrEqualTo(48));
    expect(
      find.descendant(
        of: find.byType(HomeView),
        matching: find.byType(BackdropFilter),
      ),
      findsNothing,
      reason: '首页内容卡片不使用毛玻璃，玻璃只留给全局壳层/浮层',
    );

    await tester.tap(cta);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final AppOverlay? top = harness.container
        .read(overlayControllerProvider)
        .top;
    expect(top, isA<DepartureConfigOverlay>());
    expect((top! as DepartureConfigOverlay).routeId, 'wugongshan-classic');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B7 首页无进行中旅程：开始一段旅程 → 去探索', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      overrides: <Override>[
        treksProvider.overrideWith(
          (ref) => Stream<List<Trek>>.value(const <Trek>[]),
        ),
      ],
    );

    final Finder cta = find.byKey(const Key('home-primary-cta'));
    expect(cta, findsOneWidget);
    expect(
      find.descendant(of: cta, matching: find.text('开始一段旅程')),
      findsOneWidget,
    );

    await tester.tap(cta);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      harness.container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/explore',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B7 首页分区「全部」可点击且热区 ≥44dp', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1400),
    );

    final Finder more = find.text('全部').first;
    expect(more, findsOneWidget);
    final Finder pressable = find.ancestor(
      of: more,
      matching: find.byType(AppPressable),
    );
    expect(pressable, findsOneWidget);
    expect(tester.getSize(pressable).height, greaterThanOrEqualTo(44));
    expect(tester.getSize(pressable).width, greaterThanOrEqualTo(44));

    await tester.tap(more);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      harness.container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/explore',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B7 首页加载态：显示骨架，加载完成后进入内容', (WidgetTester tester) async {
    final Completer<TrailCatalog> catalogCompleter = Completer<TrailCatalog>();
    await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      overrides: <Override>[
        catalogProvider.overrideWith((ref) => catalogCompleter.future),
      ],
    );

    expect(find.byKey(const Key('home-loading-skeleton')), findsOneWidget);
    expect(find.byKey(const Key('home-primary-cta')), findsNothing);

    catalogCompleter.complete(loadCatalogFromDisk());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-loading-skeleton')), findsNothing);
    expect(find.byKey(const Key('home-primary-cta')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B7 首页错误态：说明原因并可重试恢复', (WidgetTester tester) async {
    int attempts = 0;
    await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      overrides: <Override>[
        catalogProvider.overrideWith((ref) async {
          attempts += 1;
          if (attempts == 1) {
            throw StateError('catalog offline');
          }
          return loadCatalogFromDisk();
        }),
      ],
    );

    expect(find.byKey(const Key('home-error-state')), findsOneWidget);
    expect(find.text('首页暂时没能加载'), findsOneWidget);
    expect(find.text('路线或旅程数据读取失败，请稍后重试。'), findsOneWidget);
    expect(find.byKey(const Key('home-primary-cta')), findsNothing);

    await tester.tap(find.byKey(const Key('home-retry')));
    await tester.pumpAndSettle();

    expect(attempts, greaterThanOrEqualTo(2));
    expect(find.byKey(const Key('home-error-state')), findsNothing);
    expect(find.byKey(const Key('home-primary-cta')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B7 首页空态：路线库为空时引导去探索', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      overrides: <Override>[
        catalogProvider.overrideWith((ref) async => _emptyCatalog()),
      ],
    );

    expect(find.byKey(const Key('home-empty-state')), findsOneWidget);
    expect(find.text('还没有可探索的路线'), findsOneWidget);
    expect(find.byKey(const Key('home-primary-cta')), findsNothing);

    await tester.tap(find.byKey(const Key('home-empty-cta')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      harness.container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/explore',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B7 首页错误态 200% 文本缩放无溢出', (WidgetTester tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      overrides: <Override>[
        catalogProvider.overrideWith((ref) async {
          throw StateError('catalog offline');
        }),
      ],
    );

    expect(find.byKey(const Key('home-error-state')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
