import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/core/widgets/app_pressable.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/features/explore/ui/route_detail_sheet.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/explore_bubble_overlay.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/explore_search_panel.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/roam_place_sheet.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/roam_places_section.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../support/roam_fixtures.dart';

RoamCatalog _realRoamCatalog() {
  final List<RoamPlace> places = loadRoamPlacesFromDisk();
  return RoamCatalog(
    places: places,
    graphs: <String, RoamGraph>{
      for (final RoamPlace place in places)
        place.id: loadRoamGraphFromDisk(place),
    },
  );
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final DateTime deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('等待条件超时');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _finish(WidgetTester tester, AppHarness harness) async {
  harness.container.read(overlayControllerProvider.notifier).closeAll();
  await tester.pump(const Duration(milliseconds: 20));
  await tester.pumpWidget(const SizedBox.shrink());
  harness.container.dispose();
  await tester.pump(const Duration(milliseconds: 10));
}

void _expectNoTinyText(WidgetTester tester, Finder scope, String screen) {
  final Iterable<Text> texts = tester.widgetList<Text>(
    find.descendant(of: scope, matching: find.byType(Text)),
  );
  for (final Text text in texts) {
    final double? size = text.style?.fontSize;
    if (size != null) {
      expect(
        size,
        greaterThanOrEqualTo(11),
        reason: '$screen 出现 <11px 文本：${text.data}',
      );
    }
  }
}

Future<AppHarness> _pumpExplore(
  WidgetTester tester, {
  Size size = const Size(390, 1000),
}) async {
  final AppHarness harness = await pumpSeededApp(
    tester,
    size: size,
    now: DateTime(2026, 12, 8, 10, 30),
    locale: AppLocalePref.zh,
    overrides: <Override>[
      roamCatalogProvider.overrideWith((Ref ref) async => _realRoamCatalog()),
    ],
  );
  await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
  await _pumpUntil(
    tester,
    () => find.byKey(const Key('explore-search-capsule')).evaluate().isNotEmpty,
  );
  await tester.pumpAndSettle();
  return harness;
}

void main() {
  testWidgets('B9 搜索：胶囊 / 面板 44dp、空态重置、筛选抽屉与返回关闭', (WidgetTester tester) async {
    final AppHarness harness = await _pumpExplore(tester);

    final Size filterSize = tester.getSize(
      find.byKey(const Key('explore-filter-capsule')),
    );
    expect(filterSize.width, greaterThanOrEqualTo(44));
    expect(filterSize.height, greaterThanOrEqualTo(44));
    expect(
      tester.getSize(find.byKey(const Key('explore-search-capsule'))).height,
      greaterThanOrEqualTo(44),
    );

    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreSearchPanel), findsOneWidget);
    _expectNoTinyText(tester, find.byType(ExploreSearchPanel), '探索搜索面板');

    final Finder preset = find
        .byWidgetPredicate(
          (Widget widget) =>
              widget.key is ValueKey<String> &&
              (widget.key! as ValueKey<String>).value.startsWith(
                'explore-preset-',
              ),
        )
        .first;
    expect(tester.getSize(preset).height, greaterThanOrEqualTo(44));

    await tester.enterText(find.byKey(const Key('explore-search')), '富士');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('route-row-fuji-yoshida')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('explore-search-clear'))).width,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.byKey(const Key('explore-search-cancel'))).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.byKey(const Key('route-row-fuji-yoshida'))).height,
      greaterThanOrEqualTo(72),
    );

    await tester.enterText(find.byKey(const Key('explore-search')), 'zzzzzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('explore-empty-state')), findsOneWidget);
    expect(find.text('没有找到路线'), findsOneWidget);
    expect(find.text('没有符合条件的路线，试试调整筛选或搜索词。'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('explore-empty-reset'))).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byKey(const Key('explore-empty-reset')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('explore-empty-state')), findsNothing);
    expect(
      find.byKey(const Key('route-row-wugongshan-classic')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('explore-filter-button')));
    await tester.pumpAndSettle();
    expect(find.text('筛选与图例'), findsOneWidget);
    final Finder china = find
        .ancestor(of: find.text('中国境内'), matching: find.byType(AppPressable))
        .first;
    expect(tester.getSize(china).height, greaterThanOrEqualTo(44));
    final Finder reset = find.widgetWithText(AppButton, '重置');
    expect(tester.getSize(reset).height, greaterThanOrEqualTo(44));
    await tester.tap(find.text('中国境内'));
    await tester.pump();
    expect(
      tester.getSize(find.byType(AppButton).last).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byType(AppButton).last);
    await tester.pumpAndSettle();
    expect(find.text('筛选 (1)'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ExploreSearchPanel), findsNothing);
    expect(find.byKey(const Key('explore-search-capsule')), findsOneWidget);

    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreSearchPanel), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ExploreSearchPanel), findsNothing);
    expect(find.byKey(const Key('explore-search-capsule')), findsOneWidget);

    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 180)));

  testWidgets('B9 路线详情：语义字阶、44dp 返回 / 48dp 出发、不可用空态', (
    WidgetTester tester,
  ) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
    );
    final OverlayController overlay = harness.container.read(
      overlayControllerProvider.notifier,
    );
    overlay.open(const RouteDetailOverlay(routeId: 'wugongshan-classic'));
    await _pumpUntil(
      tester,
      () => find.byKey(const Key('route-detail-start')).evaluate().isNotEmpty,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RouteDetailSheet), findsOneWidget);
    _expectNoTinyText(tester, find.byType(RouteDetailSheet), '路线详情');
    expect(
      tester.getSize(find.byKey(const Key('route-detail-back'))).width,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.byKey(const Key('route-detail-start'))).height,
      greaterThanOrEqualTo(48),
    );
    await tester.drag(
      find.byKey(const Key('route-detail-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('route-detail-scroll')),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('route-detail-back')));
    await tester.pumpAndSettle();
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);

    overlay.open(const RouteDetailOverlay(routeId: '__missing__'));
    await tester.pumpAndSettle();
    expect(find.text('这条路线暂时不可用'), findsOneWidget);
    expect(find.textContaining('未找到路线 __missing__'), findsOneWidget);
    await tester.tap(find.byKey(const Key('route-detail-back')));
    await tester.pumpAndSettle();
    expect(harness.container.read(overlayControllerProvider).isEmpty, isTrue);

    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 180)));

  testWidgets('B9 漫游地点卡与地点抽屉：无小字、44dp 关闭 / 48dp 开始', (
    WidgetTester tester,
  ) async {
    final AppHarness harness = await _pumpExplore(tester);
    await tester.tap(find.byKey(const Key('explore-search-capsule')));
    await tester.pumpAndSettle();
    expect(find.byType(RoamPlacesSection), findsOneWidget);
    _expectNoTinyText(tester, find.byType(RoamPlacesSection), '漫游地点分区');
    expect(find.byKey(const Key('roam-place-card-paris')), findsOneWidget);
    await tester.tap(find.byKey(const Key('roam-place-card-paris')));
    await tester.pumpAndSettle();
    expect(find.byType(RoamPlaceSheet), findsOneWidget);
    _expectNoTinyText(tester, find.byType(RoamPlaceSheet), '漫游地点抽屉');
    expect(
      tester.getSize(find.byKey(const Key('roam-place-close'))).width,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getSize(find.byKey(const Key('roam-place-start'))).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byKey(const Key('roam-place-close')));
    await tester.pumpAndSettle();
    expect(find.byType(RoamPlaceSheet), findsNothing);
    await _finish(tester, harness);
  }, timeout: const Timeout(Duration(seconds: 180)));

  test('B9 气泡按实际高度避让（200% 内容增高）', () {
    final ExploreBubbleLayout layout = resolveExploreBubbleLayout(
      anchor: const Offset(195, 400),
      size: const Size(390, 844),
      bubbleWidth: 236,
      bubbleHeight: 140,
    );
    expect(layout.visible, isTrue);
    expect(layout.tailAbove, isFalse);
    expect(layout.top, closeTo(400 - 140 - 16, 0.001));
    final ExploreBubbleLayout below = resolveExploreBubbleLayout(
      anchor: const Offset(195, 120),
      size: const Size(390, 844),
      bubbleWidth: 236,
      bubbleHeight: 140,
      tailAbove: true,
    );
    expect(below.tailAbove, isTrue);
    expect(below.top, closeTo(120 + 18, 0.001));
  });

  test('B9 探索 UI 源码卫生：无硬编码色 / 旧 token / <11px / 缩放钳制', () {
    final List<File> files = <File>[
      ...Directory('lib/features/explore/ui')
          .listSync(recursive: true)
          .whereType<File>()
          .where((File file) => file.path.endsWith('.dart')),
      File('lib/shared/map/map_pin_card.dart'),
    ];
    for (final File file in files) {
      final String source = file
          .readAsStringSync()
          .split('\n')
          .where((String line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      final String path = file.path.replaceAll('\\', '/');
      expect(source.contains('Color(0x'), isFalse, reason: '$path 含硬编码色值');
      expect(
        source.contains('tokens.inkMuted'),
        isFalse,
        reason: '$path 仍使用 legacy inkMuted',
      );
      expect(
        source.contains('AppTextStyles.sans'),
        isFalse,
        reason: '$path 仍使用 sans 兼容工厂',
      );
      expect(
        source.contains('AppTextStyles.mono'),
        isFalse,
        reason: '$path 仍使用 mono 兼容工厂',
      );
      expect(
        source.contains('fontSize:'),
        isFalse,
        reason: '$path 含裸 fontSize',
      );
      expect(
        source.contains('BackdropFilter'),
        isFalse,
        reason: '$path 含 BackdropFilter',
      );
      expect(
        source.contains('withClampedTextScaling'),
        isFalse,
        reason: '$path 仍钳制文本缩放',
      );
      expect(
        source.contains('maxScaleFactor'),
        isFalse,
        reason: '$path 仍钳制文本缩放',
      );
    }
    final String shellWidgets = File(
      'lib/features/explore/globe/explore_map_shell_widgets.dart',
    ).readAsStringSync();
    expect(shellWidgets.contains('maxScaleFactor'), isFalse);
  });
}
