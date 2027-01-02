import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/explore_search_panel.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/roam_place_sheet.dart';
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

/// B9 探索 a：搜索面板 / 筛选抽屉 / 路线详情 / 漫游地点卡 4 语言 × 1.3× / 2.0× 溢出巡检。
void main() {
  const Map<String, AppLocalePref> locales = <String, AppLocalePref>{
    'zh': AppLocalePref.zh,
    'en': AppLocalePref.en,
    'ja': AppLocalePref.ja,
    'zh_Hant': AppLocalePref.zhHant,
  };

  Future<void> settle(WidgetTester tester, [int frames = 4]) async {
    for (int i = 0; i < frames; i += 1) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  for (final MapEntry<String, AppLocalePref> locale in locales.entries) {
    for (final double scale in <double>[1.3, 2.0]) {
      testWidgets('${locale.key} ×$scale B9 探索 a 各面布局无溢出', (
        WidgetTester tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final AppHarness harness = await pumpSeededApp(
          tester,
          size: const Size(390, 844),
          now: DateTime(2026, 12, 8, 10, 30),
          locale: locale.value,
          overrides: <Override>[
            roamCatalogProvider.overrideWith(
              (Ref ref) async => _realRoamCatalog(),
            ),
          ],
        );
        await settle(tester);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
        await _pumpUntil(
          tester,
          () => find
              .byKey(const Key('explore-search-capsule'))
              .evaluate()
              .isNotEmpty,
        );
        await settle(tester, 4);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 探索页布局异常',
        );

        await tester.tap(find.byKey(const Key('explore-search-capsule')));
        await settle(tester, 6);
        expect(find.byType(ExploreSearchPanel), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 搜索面板布局异常',
        );

        final Finder searchScroll = find.byType(CustomScrollView).first;
        await tester.drag(searchScroll, const Offset(0, -320));
        await settle(tester, 2);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 搜索面板滚动布局异常',
        );
        await tester.drag(searchScroll, const Offset(0, 320));
        await settle(tester, 2);

        await tester.enterText(
          find.byKey(const Key('explore-search')),
          'zzzzzz',
        );
        await settle(tester, 3);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 搜索空态布局异常',
        );
        await tester.tap(find.byKey(const Key('explore-search-clear')));
        await settle(tester, 3);
        expect(tester.takeException(), isNull);

        final Finder filterButton = find.byKey(
          const Key('explore-filter-button'),
        );
        await tester.ensureVisible(filterButton);
        await tester.pumpAndSettle();
        await tester.tap(filterButton);
        await settle(tester, 5);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 筛选抽屉布局异常',
        );
        final Finder primary = find.byType(AppButton).last;
        await tester.ensureVisible(primary);
        await tester.pumpAndSettle();
        await tester.tap(primary);
        await settle(tester, 4);
        expect(tester.takeException(), isNull);

        final Finder row = find.byKey(
          const Key('route-row-wugongshan-classic'),
        );
        if (row.evaluate().isNotEmpty) {
          await tester.ensureVisible(row);
          await tester.pumpAndSettle();
          await tester.tap(row);
          await settle(tester, 4);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 选中路线后布局异常',
          );
        }

        final OverlayController overlay = harness.container.read(
          overlayControllerProvider.notifier,
        );
        overlay.open(const RouteDetailOverlay(routeId: 'wugongshan-classic'));
        await settle(tester, 6);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 路线详情首屏布局异常',
        );
        final Finder detailScroll = find.byKey(
          const Key('route-detail-scroll'),
        );
        for (int i = 0; i < 4; i += 1) {
          await tester.drag(detailScroll, const Offset(0, -500));
          await settle(tester, 2);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 路线详情第 ${i + 1} 屏布局异常',
          );
        }
        overlay.closeAll();
        await settle(tester, 4);

        overlay.open(const RouteDetailOverlay(routeId: '__missing__'));
        await settle(tester, 4);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 路线不可用空态布局异常',
        );
        overlay.closeAll();
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('explore-search-capsule')).hitTestable(),
          findsOneWidget,
          reason: '关闭路线详情后搜索胶囊应可点击',
        );

        await tester.tap(find.byKey(const Key('explore-search-capsule')));
        await settle(tester, 5);
        final Finder roamCard = find.byKey(const Key('roam-place-card-paris'));
        if (roamCard.evaluate().isNotEmpty) {
          await tester.ensureVisible(roamCard);
          await tester.pumpAndSettle();
          await tester.tap(roamCard);
          await settle(tester, 5);
          expect(find.byType(RoamPlaceSheet), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 漫游地点抽屉布局异常',
          );
          await tester.tap(find.byKey(const Key('roam-place-close')));
          await settle(tester, 4);
          expect(tester.takeException(), isNull);
        }

        await tester.pumpWidget(const SizedBox.shrink());
        harness.container.dispose();
        await tester.pump(const Duration(milliseconds: 10));
      }, timeout: const Timeout(Duration(seconds: 180)));
    }
  }
}
