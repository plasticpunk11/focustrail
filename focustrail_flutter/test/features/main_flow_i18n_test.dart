import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/overlay/overlay_controller.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/focus_session.dart';
import 'package:focustrail_flutter/domain/models/settlement_result.dart';
import 'package:focustrail_flutter/features/focus_session/ui/departure_config_sheet.dart';
import 'package:focustrail_flutter/features/settlement/ui/settlement_view.dart';

import '../helpers/app_harness.dart';

/// P6-6：四语言主链路回归（探索 → 路线 → 专注 → 结算 → 存档 → 日程）。
///
/// 验收目标是「无溢出、无截断、无缺字」（DoD 4），业务闭环已由
/// `explore_flow_test` / `focus_flow_test` 覆盖，此处不重复交互细节，
/// 而是按环节逐一渲染页面，用 `takeException()` 捕获任何布局 / 文本异常。
///
/// 不用 `pumpAndSettle`：CozyRoom / 地图有常驻动画，settle 不收敛；
/// 沿用 P5-5 `i18n_overflow_test` 的固定帧推进模式。
void main() {
  const Map<String, AppLocalePref> locales = <String, AppLocalePref>{
    'zh': AppLocalePref.zh,
    'en': AppLocalePref.en,
    'ja': AppLocalePref.ja,
    'zh_Hant': AppLocalePref.zhHant,
  };

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 120));
  }

  for (final MapEntry<String, AppLocalePref> locale in locales.entries) {
    testWidgets('${locale.key} 主链路六环节无溢出/异常', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final AppHarness harness = await pumpSeededApp(
        tester,
        locale: locale.value,
        size: const Size(390, 844),
      );
      final OverlayController overlay = harness.container.read(
        overlayControllerProvider.notifier,
      );
      final String routeId = harness.catalog.routes.first.id;

      Future<void> assertClean(String step) async {
        await settle(tester);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} 在环节「$step」出现布局异常',
        );
      }

      // 1. 探索（首页 → 探索 Tab → 搜索面板）。
      await tester.tap(find.byKey(const ValueKey<String>('nav-tab-explore')));
      await assertClean('探索');
      expect(
        find.byKey(const ValueKey<String>('explore-search-capsule')),
        findsOneWidget,
      );

      // 2. 路线详情（直达路线详情覆盖层）。
      overlay.open(DepartureConfigOverlay(routeId: routeId));
      await assertClean('路线/出发配置');
      expect(find.byKey(const ValueKey<String>('departure-next')), findsOneWidget);

      // 3. 专注（直接打开专注态覆盖层）。
      overlay.closeAll();
      await settle(tester);
      overlay.open(
        FocusSessionOverlay(
          routeId: routeId,
          config: DepartureConfig(
            durationMinutes: 1,
            timerMode: TimerMode.countdown,
            tagId: 'tag-work',
            ambientSound: AmbientSoundType.none,
            ambientMix: AmbientMixLevels(),
            focusModeSync: true,
            demoSpeedMultiplier: 60,
          ),
        ),
      );
      await assertClean('专注');
      overlay.closeAll();
      await settle(tester);

      // 4. 结算（标准结算结果）。
      final FocusSession session = FocusSession(
        id: 'i18n-settle-session',
        trekId: 'i18n-settle-trek',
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
      overlay.open(
        SettlementOverlay(
          result: SettlementResult(
            session: session,
            route: harness.catalog.routes.first,
            prevWalkedMeters: 0,
            newWalkedMeters: 300,
            newlyHitMilestones: const [],
            newlyUnlockedEncounters: const [],
            newlyGeneratedJournals: const [],
            newlyCapturedPhotos: const [],
            justFinished: false,
            overflowMeters: 0,
          ),
        ),
      );
      await assertClean('结算');
      expect(find.byType(SettlementView), findsWidgets);
      overlay.closeAll();
      await settle(tester);

      // 5. 存档。
      await tester.tap(find.byKey(const ValueKey<String>('nav-tab-archive')));
      await assertClean('存档');

      // 6. 日程。
      await tester.tap(find.byKey(const ValueKey<String>('nav-tab-schedule')));
      await assertClean('日程');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    }, timeout: const Timeout(Duration(seconds: 120)));
  }
}
