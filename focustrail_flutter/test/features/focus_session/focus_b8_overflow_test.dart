import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/features/focus_session/ui/departure_config_sheet.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/features/focus_session/ui/roam_departure_config_sheet.dart';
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

/// B8 专注会话：出发配置 / 漫游出发配置 / 专注模态 4 语言 × 1.3× / 2.0× 溢出巡检。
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
      testWidgets('${locale.key} ×$scale B8 专注会话各面布局无溢出', (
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

        final OverlayController overlay = harness.container.read(
          overlayControllerProvider.notifier,
        );

        overlay.open(
          const DepartureConfigOverlay(routeId: 'wugongshan-classic'),
        );
        await settle(tester, 6);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 出发配置第 1 步布局异常',
        );
        final Finder next = find.byKey(const Key('departure-next'));
        if (next.evaluate().isNotEmpty) {
          await tester.tap(next);
          await settle(tester, 4);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 出发配置第 2 步布局异常',
          );
          final Finder devToggle = find.byKey(
            const Key('departure-toggle-dev'),
          );
          if (devToggle.evaluate().isNotEmpty) {
            await tester.tap(devToggle);
            await settle(tester, 4);
            expect(
              tester.takeException(),
              isNull,
              reason: '${locale.key} ${scale}x 出发配置开发者区布局异常',
            );
          }
        }
        expect(find.byType(DepartureConfigSheet), findsOneWidget);
        overlay.closeAll();
        await settle(tester, 4);

        overlay.open(
          const RoamDepartureConfigOverlay(
            placeId: 'paris',
            initialDurationMinutes: 30,
            initialTimerMode: TimerMode.countdown,
            initialPomoPeriod: 25,
          ),
        );
        await settle(tester, 6);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 漫游出发配置第 1 步布局异常',
        );
        final Finder roamNext = find.byKey(const Key('departure-next'));
        if (roamNext.evaluate().isNotEmpty) {
          await tester.tap(roamNext);
          await settle(tester, 4);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 漫游出发配置第 2 步布局异常',
          );
        }
        expect(find.byType(RoamDepartureConfigSheet), findsOneWidget);
        overlay.closeAll();
        await settle(tester, 4);

        overlay.open(
          const FocusSessionOverlay(
            routeId: 'wugongshan-classic',
            config: DepartureConfig(
              durationMinutes: 25,
              timerMode: TimerMode.countdown,
              tagId: 'tag-work',
              ambientSound: AmbientSoundType.none,
              ambientMix: AmbientMixLevels(),
              focusModeSync: true,
              demoSpeedMultiplier: 60,
            ),
          ),
        );
        for (int i = 0; i < 20; i += 1) {
          await tester.pump(const Duration(milliseconds: 100));
          if (find.byType(FocusSessionView).evaluate().isNotEmpty) break;
        }
        await settle(tester, 4);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 专注布局异常',
        );
        final Finder end = find.byKey(const Key('focus-end'));
        if (end.evaluate().isNotEmpty) {
          await tester.tap(end);
          await settle(tester, 3);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 结束确认布局异常',
          );
        }
        final Finder more = find.byKey(const Key('focus-more-toggle'));
        if (more.evaluate().isNotEmpty) {
          await tester.tapAt(const Offset(5, 5));
          await settle(tester, 2);
          await tester.tap(more);
          await settle(tester, 3);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 放弃抽屉布局异常',
          );
        }
        final Finder mixer = find.byKey(const Key('focus-mixer-toggle'));
        if (mixer.evaluate().isNotEmpty) {
          await tester.tapAt(const Offset(5, 5));
          await settle(tester, 2);
          await tester.tap(mixer);
          await settle(tester, 4);
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 混音 Sheet 布局异常',
          );
        }

        overlay.closeAll();
        await settle(tester, 2);
        await tester.pumpWidget(const SizedBox.shrink());
        harness.container.dispose();
        await tester.pump(const Duration(milliseconds: 10));
      }, timeout: const Timeout(Duration(seconds: 180)));
    }
  }
}
