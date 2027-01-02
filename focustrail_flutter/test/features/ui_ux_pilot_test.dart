import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/glass_tokens.dart';
import 'package:focustrail_flutter/core/theme/motion_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/core/widgets/app_segmented_control.dart';
import 'package:focustrail_flutter/core/widgets/app_switch.dart';
import 'package:focustrail_flutter/core/widgets/glass_surface.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_mixer.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_sheet.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_top_strip.dart';
import 'package:focustrail_flutter/features/home/ui/home_view.dart';
import 'package:focustrail_flutter/features/home/ui/widgets/home_card_parts.dart';
import 'package:focustrail_flutter/features/settings/ui/settings_view.dart';
import 'package:focustrail_flutter/features/settings/ui/widgets/settings_controls.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../helpers/app_harness.dart';

const DepartureConfig _focusConfig = DepartureConfig(
  durationMinutes: 25,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: 60,
);

Future<void> _pumpFocus(WidgetTester tester, AppHarness harness) async {
  harness.container
      .read(overlayControllerProvider.notifier)
      .open(
        const FocusSessionOverlay(
          routeId: 'wugongshan-classic',
          config: _focusConfig,
        ),
      );
  for (int i = 0; i < 20; i += 1) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.byType(FocusSessionView).evaluate().isNotEmpty) break;
  }
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _finishPilot(WidgetTester tester, AppHarness harness) async {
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

void main() {
  testWidgets('B5 首页：无 <11px 文本、今日卡 24/800、白框摄影在位', (
    WidgetTester tester,
  ) async {
    await pumpSeededApp(tester, size: const Size(390, 1400));

    expect(find.byType(HomeView), findsOneWidget);
    _expectNoTinyText(tester, find.byType(HomeView), '首页');

    final Finder bar = find.byKey(const Key('home-today-bar'));
    final Finder todayNumber = find.descendant(
      of: bar,
      matching: find.byWidgetPredicate(
        (Widget w) =>
            w is Text &&
            w.style?.fontSize == 24 &&
            w.style?.fontWeight == FontWeight.w800 &&
            w.style?.fontFamily == AppFonts.numeric,
      ),
    );
    expect(todayNumber, findsOneWidget);
    expect(find.byType(HomePhotoFrame), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B5 设置：共享分段/开关、步进 44、无小字与英文眉标', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 2200),
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const SettingsOverlay());
    await tester.pumpAndSettle();

    expect(find.byType(SettingsView), findsOneWidget);
    _expectNoTinyText(tester, find.byType(SettingsView), '设置');

    expect(find.byType(AppSegmentedControl<int>), findsOneWidget);
    expect(find.byType(AppSwitch), findsNWidgets(4));
    expect(
      tester.getSize(find.byType(AppSegmentedControl<int>)).height,
      greaterThanOrEqualTo(44),
    );
    for (final String key in <String>[
      'settings-goal-decrement',
      'settings-goal-increment',
    ]) {
      final Size size = tester.getSize(find.byKey(Key(key)));
      expect(size.width, greaterThanOrEqualTo(44), reason: key);
      expect(size.height, greaterThanOrEqualTo(44), reason: key);
    }
    for (final Element element in find.byType(AppSwitch).evaluate()) {
      final Size size = tester.getSize(find.byWidget(element.widget));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    }
    final Finder themeCard = find.byType(SettingsThemeCard).first;
    expect(tester.getSize(themeCard).height, greaterThanOrEqualTo(44));

    expect(find.text('偏好与账户'), findsNothing);
    expect(find.text('FOCUS'), findsNothing);
    expect(find.text('按自己的节奏积累'), findsNothing);
    expect(find.text('超过此时长记为分心'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B5 专注：2 层玻璃、计时卡 64/800、暂停卡与混音 Sheet', (
    WidgetTester tester,
  ) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
    );
    await _pumpFocus(tester, harness);

    expect(find.byType(FocusSessionView), findsOneWidget);
    final List<GlassSurface> glass = tester
        .widgetList<GlassSurface>(
          find.descendant(
            of: find.byType(FocusSessionView),
            matching: find.byType(GlassSurface),
          ),
        )
        .toList();
    expect(glass, hasLength(2));
    expect(glass.map((GlassSurface g) => g.variant).toSet(), <GlassVariant>{
      GlassVariant.regular,
      GlassVariant.thick,
    });
    expect(
      find.descendant(
        of: find.byType(FocusSessionTopStatusStrip),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(FocusSessionControlDock),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );

    final Finder timerCard = find.byType(FocusSessionTimerCard);
    expect(timerCard, findsOneWidget);
    final Text timer = tester.widget<Text>(
      find.descendant(of: timerCard, matching: find.text('25:00')),
    );
    expect(timer.style?.fontSize, 64);
    expect(timer.style?.fontWeight, FontWeight.w800);
    expect(timer.style?.fontFamily, AppFonts.numeric);
    expect(
      timer.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    expect(
      tester.getSize(find.byKey(const Key('focus-end'))).height,
      greaterThanOrEqualTo(48),
    );

    _expectNoTinyText(tester, find.byType(FocusSessionView), '专注');

    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('已暂停行进'), findsOneWidget);
    expect(find.byKey(const Key('focus-toggle-pause')), findsOneWidget);
    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('已暂停行进'), findsNothing);

    await tester.tap(find.byKey(const Key('focus-mixer-toggle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('focus-mixer-sheet')), findsOneWidget);
    expect(find.byType(FocusSessionMixRow), findsNWidgets(9));
    expect(
      tester.getSize(find.byType(FocusSessionMixRow).first).height,
      greaterThanOrEqualTo(44),
    );
    _expectNoTinyText(tester, find.byType(FocusSessionView), '专注混音');
    await tester.tap(find.byKey(const Key('mixer-done')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('focus-mixer-sheet')), findsNothing);

    await _finishPilot(tester, harness);
  });

  testWidgets('B5 减弱动效：暂停卡/计时卡退化为 120ms 淡入', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
    );
    await _pumpFocus(tester, harness);
    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    final AnimatedOpacity opacity = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(FocusSessionTimerCard),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(opacity.duration, MotionTokens.reducedFade);

    await _finishPilot(tester, harness);
  });
}
