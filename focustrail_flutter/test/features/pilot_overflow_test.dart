import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../helpers/app_harness.dart';

/// B5 试点屏 4 语言 × 1.3× / 2.0× 溢出巡检：首页、设置、专注会话 + 混音 Sheet。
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
      testWidgets('${locale.key} ×$scale 试点三屏无溢出', (WidgetTester tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final AppHarness harness = await pumpSeededApp(
          tester,
          size: const Size(390, 844),
          locale: locale.value,
        );
        await settle(tester);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 首页布局异常',
        );

        final OverlayController overlay = harness.container.read(
          overlayControllerProvider.notifier,
        );
        overlay.open(const SettingsOverlay());
        await settle(tester, 6);
        expect(
          tester.takeException(),
          isNull,
          reason: '${locale.key} ${scale}x 设置布局异常',
        );
        final Finder settingsScroll = find.byKey(const Key('settings-scroll'));
        if (settingsScroll.evaluate().isNotEmpty) {
          for (int i = 0; i < 4; i += 1) {
            await tester.drag(settingsScroll, const Offset(0, -500));
            await settle(tester, 2);
            expect(
              tester.takeException(),
              isNull,
              reason: '${locale.key} ${scale}x 设置滚动布局异常',
            );
          }
        }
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
        final Finder mixer = find.byKey(const Key('focus-mixer-toggle'));
        if (mixer.evaluate().isNotEmpty) {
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
      }, timeout: const Timeout(Duration(seconds: 120)));
    }
  }
}
