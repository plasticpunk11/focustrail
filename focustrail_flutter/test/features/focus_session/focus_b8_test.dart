import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';
import 'package:focustrail_flutter/core/theme/glass_tokens.dart';
import 'package:focustrail_flutter/core/theme/layout.dart';
import 'package:focustrail_flutter/core/theme/motion_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/core/widgets/app_pressable.dart';
import 'package:focustrail_flutter/core/widgets/app_switch.dart';
import 'package:focustrail_flutter/core/widgets/glass_surface.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/departure_config.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/features/focus_session/ui/departure_config_sheet.dart';
import 'package:focustrail_flutter/features/focus_session/ui/focus_session_view.dart';
import 'package:focustrail_flutter/features/focus_session/ui/roam_departure_config_sheet.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/departure/departure_wizard_controls.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_dialogs.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_hud.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_mixer.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_sheet.dart';
import 'package:focustrail_flutter/features/focus_session/ui/widgets/focus_session_top_strip.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

import '../../helpers/app_harness.dart';
import '../../support/roam_fixtures.dart';

const DepartureConfig _focusConfig = DepartureConfig(
  durationMinutes: 25,
  timerMode: TimerMode.countdown,
  tagId: 'tag-work',
  ambientSound: AmbientSoundType.none,
  ambientMix: AmbientMixLevels(),
  focusModeSync: true,
  demoSpeedMultiplier: 60,
);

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

bool _focusInside(Finder scope) {
  final BuildContext? context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  final Iterable<Element> targets = scope.evaluate();
  if (targets.isEmpty) return false;
  final Element target = targets.first;
  if (context == target) return true;
  bool found = false;
  context.visitAncestorElements((Element element) {
    if (element == target) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

void main() {
  testWidgets('B8 出发配置：玻璃 Sheet、44dp 热区与语义字阶', (WidgetTester tester) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    expect(find.byType(DepartureConfigSheet), findsOneWidget);
    final GlassSurface glass = tester.widget<GlassSurface>(
      find.descendant(
        of: find.byType(DepartureConfigSheet),
        matching: find.byType(GlassSurface),
      ),
    );
    expect(glass.variant, GlassVariant.thick);
    expect(
      glass.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    );
    _expectNoTinyText(tester, find.byType(DepartureConfigSheet), '出发配置');

    final Size closeSize = tester.getSize(
      find.byKey(const Key('departure-close')),
    );
    expect(closeSize.width, greaterThanOrEqualTo(44));
    expect(closeSize.height, greaterThanOrEqualTo(44));
    expect(
      tester.getSize(find.byKey(const Key('departure-party-invite'))).height,
      greaterThanOrEqualTo(44),
    );
    final Text durationLabel = tester.widget<Text>(
      find.byKey(const Key('departure-duration-label')),
    );
    expect(durationLabel.style?.fontFamily, AppFonts.numeric);

    await tester.tap(find.byKey(const Key('departure-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('departure-launch')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('departure-launch'))).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byKey(const Key('departure-back'))).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byKey(const Key('departure-toggle-add-tag'))).height,
      greaterThanOrEqualTo(44),
    );

    await tester.tap(find.byKey(const Key('departure-toggle-add-tag')));
    await tester.pump();
    expect(
      tester.getSize(find.byKey(const Key('departure-add-tag'))).height,
      greaterThanOrEqualTo(44),
    );
    await tester.enterText(
      find.byKey(const Key('departure-new-tag-input')),
      '论文修改',
    );
    await tester.tap(find.byKey(const Key('departure-add-tag')));
    await tester.pumpAndSettle();
    final Finder delete = find.byWidgetPredicate(
      (Widget widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith(
            'departure-tag-delete-',
          ),
    );
    expect(delete, findsOneWidget);
    final Size deleteSize = tester.getSize(delete);
    expect(deleteSize.width, greaterThanOrEqualTo(44));
    expect(deleteSize.height, greaterThanOrEqualTo(44));
    final Finder chip = find
        .ancestor(of: find.text('论文修改'), matching: find.byType(AppPressable))
        .first;
    expect(tester.getSize(chip).height, greaterThanOrEqualTo(44));

    await tester.tap(find.byKey(const Key('departure-toggle-dev')));
    await tester.pumpAndSettle();
    expect(find.byType(AppSwitch), findsOneWidget);
    final Size switchSize = tester.getSize(find.byType(AppSwitch));
    expect(switchSize.width, greaterThanOrEqualTo(44));
    expect(switchSize.height, greaterThanOrEqualTo(44));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B8 专注会话：模态安全默认、Esc / 返回键只关模态、底层 inert', (
    WidgetTester tester,
  ) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
    );
    await _pumpFocus(tester, harness);
    expect(find.byType(FocusSessionView), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-end')));
    await tester.pump();
    expect(find.byType(FocusSessionEndConfirmDialog), findsOneWidget);
    final Finder cancel = find.widgetWithText(AppButton, '继续专注');
    final Finder confirm = find.byKey(const Key('focus-settle-confirm'));
    expect(cancel, findsOneWidget);
    expect(_focusInside(cancel), isTrue, reason: '结束确认初始焦点应在取消按钮');
    expect(tester.getSize(cancel).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(confirm).height, greaterThanOrEqualTo(48));

    final Iterable<ExcludeFocus> sceneFocus = tester.widgetList<ExcludeFocus>(
      find.ancestor(
        of: find.byType(FocusSessionTopStatusStrip),
        matching: find.byType(ExcludeFocus),
      ),
    );
    expect(sceneFocus.any((ExcludeFocus e) => e.excluding), isTrue);
    final Iterable<ExcludeSemantics> sceneSemantics = tester
        .widgetList<ExcludeSemantics>(
          find.ancestor(
            of: find.byType(FocusSessionTopStatusStrip),
            matching: find.byType(ExcludeSemantics),
          ),
        );
    expect(sceneSemantics.any((ExcludeSemantics e) => e.excluding), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(FocusSessionEndConfirmDialog), findsNothing);
    expect(find.byType(FocusSessionView), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-end')));
    await tester.pump();
    expect(find.byType(FocusSessionEndConfirmDialog), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(FocusSessionEndConfirmDialog), findsNothing);
    expect(find.byType(FocusSessionView), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-more-toggle')));
    await tester.pump();
    expect(find.byType(FocusSessionMoreMenu), findsOneWidget);
    final Finder backToFocus = find.widgetWithText(AppButton, '返回专注');
    expect(_focusInside(backToFocus), isTrue, reason: '放弃抽屉初始焦点应在返回专注');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(FocusSessionMoreMenu), findsNothing);
    expect(find.byType(FocusSessionView), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-mixer-toggle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('focus-mixer-sheet')), findsOneWidget);
    expect(
      _focusInside(find.byType(FocusSessionMixerPopover)),
      isTrue,
      reason: '混音 Sheet 打开后焦点应进入 Sheet',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('focus-mixer-sheet')), findsNothing);
    expect(find.byType(FocusSessionView), findsOneWidget);

    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(FocusSessionPauseCard), findsOneWidget);
    final Iterable<ExcludeFocus> dockFocus = tester.widgetList<ExcludeFocus>(
      find.descendant(
        of: find.byType(FocusSessionControlDock),
        matching: find.byType(ExcludeFocus),
      ),
    );
    expect(dockFocus.any((ExcludeFocus e) => e.excluding), isTrue);
    final Finder resume = find.descendant(
      of: find.byType(FocusSessionPauseCard),
      matching: find.byType(AppButton),
    );
    expect(_focusInside(resume), isTrue, reason: '暂停后焦点应落在继续按钮');

    await _finish(tester, harness);
  });

  testWidgets('B8 专注会话：solid 回退（暂停遮罩 / 玻璃无 BackdropFilter）与减弱动效', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
      overrides: <Override>[reduceTransparencyProvider.overrideWithValue(true)],
    );
    await _pumpFocus(tester, harness);

    final List<GlassSurface> glass = tester
        .widgetList<GlassSurface>(
          find.descendant(
            of: find.byType(FocusSessionView),
            matching: find.byType(GlassSurface),
          ),
        )
        .toList();
    expect(glass, hasLength(2));
    expect(
      find.descendant(
        of: find.byType(FocusSessionView),
        matching: find.byType(BackdropFilter),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final Finder mask = find.byType(FocusSessionPauseMask);
    expect(mask, findsOneWidget);
    expect(
      find.descendant(of: mask, matching: find.byType(BackdropFilter)),
      findsNothing,
    );
    expect(
      find.descendant(of: mask, matching: find.byType(ColoredBox)),
      findsOneWidget,
    );

    final TweenAnimationBuilder<double> pauseAnimation = tester
        .widget<TweenAnimationBuilder<double>>(
          find.descendant(
            of: find.byType(FocusSessionPauseCard),
            matching: find.byType(TweenAnimationBuilder<double>),
          ),
        );
    expect(pauseAnimation.duration, MotionTokens.reducedFade);

    await _finish(tester, harness);
  });

  testWidgets('B8 专注会话：暂停 / 恢复轻震、确认结束中震', (WidgetTester tester) async {
    final List<MethodCall> calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 844),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
    );
    await _pumpFocus(tester, harness);
    calls.clear();

    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    expect(
      calls.where(
        (MethodCall c) =>
            c.method == 'HapticFeedback.vibrate' &&
            c.arguments == 'HapticFeedbackType.lightImpact',
      ),
      hasLength(1),
    );

    await tester.tap(find.byKey(const Key('focus-toggle-pause')));
    await tester.pump();
    expect(
      calls.where(
        (MethodCall c) =>
            c.method == 'HapticFeedback.vibrate' &&
            c.arguments == 'HapticFeedbackType.lightImpact',
      ),
      hasLength(2),
    );

    await tester.tap(find.byKey(const Key('focus-end')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('focus-settle-confirm')));
    await tester.pump();
    expect(
      calls.where(
        (MethodCall c) =>
            c.method == 'HapticFeedback.vibrate' &&
            c.arguments == 'HapticFeedbackType.mediumImpact',
      ),
      isNotEmpty,
    );

    await _finish(tester, harness);
  });

  testWidgets('B8 减弱动效：出发向导圆点直接终态', (WidgetTester tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(const DepartureConfigOverlay(routeId: 'wugongshan-classic'));
    await tester.pumpAndSettle();

    final Iterable<AnimatedContainer> dots = tester
        .widgetList<AnimatedContainer>(
          find.descendant(
            of: find.byType(DepartureWizardDots),
            matching: find.byType(AnimatedContainer),
          ),
        );
    expect(dots, isNotEmpty);
    for (final AnimatedContainer dot in dots) {
      expect(dot.duration, Duration.zero);
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('B8 漫游出发配置：玻璃 Sheet、44dp 热区、无 <11px', (
    WidgetTester tester,
  ) async {
    final AppHarness harness = await pumpSeededApp(
      tester,
      size: const Size(390, 1000),
      now: DateTime(2026, 12, 8, 10, 30),
      locale: AppLocalePref.zh,
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => _realRoamCatalog()),
      ],
    );
    harness.container
        .read(overlayControllerProvider.notifier)
        .open(
          const RoamDepartureConfigOverlay(
            placeId: 'paris',
            initialDurationMinutes: 30,
            initialTimerMode: TimerMode.countdown,
            initialPomoPeriod: 25,
          ),
        );
    await tester.pumpAndSettle();

    expect(find.byType(RoamDepartureConfigSheet), findsOneWidget);
    final GlassSurface glass = tester.widget<GlassSurface>(
      find.descendant(
        of: find.byType(RoamDepartureConfigSheet),
        matching: find.byType(GlassSurface),
      ),
    );
    expect(glass.variant, GlassVariant.thick);
    _expectNoTinyText(tester, find.byType(RoamDepartureConfigSheet), '漫游出发配置');
    final Size closeSize = tester.getSize(
      find.byKey(const Key('roam-departure-close')),
    );
    expect(closeSize.width, greaterThanOrEqualTo(44));
    expect(closeSize.height, greaterThanOrEqualTo(44));
    expect(find.textContaining('终点'), findsNothing);
    expect(find.textContaining('下一站'), findsNothing);

    await tester.tap(find.byKey(const Key('departure-next')));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(const Key('departure-launch'))).height,
      greaterThanOrEqualTo(48),
    );
    expect(find.text('专注事务标签'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  test('B8 专注会话源码无旧 token / 硬编码色值 / 裸字号 / 小字', () {
    final List<File> files = Directory('lib/features/focus_session/ui')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    final RegExp legacyTokens = RegExp(
      r'tokens\.(bgCanvas|bgSurface|bgElevated|inkPrimary|inkSecondary|inkMuted|hairline)\b',
    );
    final RegExp hardcodedColor = RegExp(r'Color\(0x');
    final RegExp rawFontSize = RegExp(r'fontSize\s*:');
    final RegExp tinySize = RegExp(r'size:\s*(9|10|10\.5|11|11\.5)\b');
    final RegExp legacyFont = RegExp(r'AppTextStyles\.(sans|mono)\(');
    for (final File file in files) {
      final String source = file.readAsStringSync();
      expect(legacyTokens.hasMatch(source), isFalse, reason: file.path);
      expect(hardcodedColor.hasMatch(source), isFalse, reason: file.path);
      expect(rawFontSize.hasMatch(source), isFalse, reason: file.path);
      expect(tinySize.hasMatch(source), isFalse, reason: file.path);
      expect(legacyFont.hasMatch(source), isFalse, reason: file.path);
      if (file.path.endsWith('focus_session_hud.dart')) continue;
      expect(
        source.contains('BackdropFilter'),
        isFalse,
        reason: '仅暂停去饱和遮罩允许直接 BackdropFilter：${file.path}',
      );
    }
  });
}
