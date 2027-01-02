import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/core/feedback/toast.dart';
import 'package:focustrail_flutter/core/navigation/app_tab.dart';
import 'package:focustrail_flutter/core/overlay/app_confirm.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/glass_tokens.dart';
import 'package:focustrail_flutter/core/theme/layout.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/core/widgets/app_sheet.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/core/widgets/glass_surface.dart';
import 'package:focustrail_flutter/features/home/ui/home_view.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../helpers/app_harness.dart';

Future<void> _pumpNav(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
  bool reduceTransparency = false,
  bool highContrast = false,
  int badgeCount = 0,
  bool hidden = false,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  final DesignTokens tokens = brightness == Brightness.dark
      ? DesignTokens.dark
      : DesignTokens.light;
  Widget tree = Directionality(
    textDirection: TextDirection.ltr,
    child: Localizations(
      locale: const Locale('zh'),
      delegates: AppLocalizations.localizationsDelegates,
      child: DesignTokensScope(
        tokens: tokens,
        child: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            highContrast: highContrast,
            textScaler: TextScaler.linear(textScale),
          ),
          child: ColoredBox(
            color: tokens.semantic.surfaceCanvas,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: BottomNav(
                currentIndex: AppTab.home.index,
                hidden: hidden,
                journalClaimableCount: badgeCount,
                onSelect: (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (reduceTransparency) {
    tree = GlassQualityScope(reduceTransparency: true, child: tree);
  }
  await tester.pumpWidget(tree);
  await tester.pumpAndSettle();
}

Future<void> _unmountApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  group('B6 BottomNav 玻璃与 token', () {
    testWidgets('light / dark 均使用 glass.regular + 单一 BackdropFilter，暗色不复用浅色', (
      WidgetTester tester,
    ) async {
      for (final Brightness brightness in Brightness.values) {
        await _pumpNav(tester, brightness: brightness);
        final DesignTokens tokens = brightness == Brightness.dark
            ? DesignTokens.dark
            : DesignTokens.light;
        final GlassSpec spec = GlassTokens.spec(GlassVariant.regular, tokens);
        final Finder glass = find.byKey(
          const ValueKey<String>('nav-glass-tray'),
        );
        expect(glass, findsOneWidget);
        expect(
          tester.widget<GlassSurface>(glass).variant,
          GlassVariant.regular,
        );
        expect(
          find.descendant(of: glass, matching: find.byType(BackdropFilter)),
          findsOneWidget,
        );
        final Container surface = tester.widget<Container>(
          find.descendant(of: glass, matching: find.byType(Container)).first,
        );
        final BoxDecoration decoration = surface.decoration! as BoxDecoration;
        expect(decoration.color, spec.fill);
        expect(decoration.borderRadius, BorderRadius.circular(AppRadii.pill));
        expect(decoration.boxShadow, isNotNull);

        final KubaiLineIcon icon = tester.widget<KubaiLineIcon>(
          find.byKey(const ValueKey<String>('nav-icon-home')),
        );
        expect(icon.color, tokens.semantic.textPrimary);
        final Text label = tester.widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey<String>('nav-label-home')),
            matching: find.byType(Text),
          ),
        );
        expect(label.style?.color, tokens.semantic.textPrimary);
        expect(label.style?.fontSize, 14);
        expect(label.style?.fontWeight, FontWeight.w600);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('减弱透明度 / 高对比走 solid 回退：无 BackdropFilter、surface.default', (
      WidgetTester tester,
    ) async {
      for (final ({bool reduce, bool highContrast}) mode
          in <({bool reduce, bool highContrast})>[
            (reduce: true, highContrast: false),
            (reduce: false, highContrast: true),
          ]) {
        await _pumpNav(
          tester,
          brightness: Brightness.dark,
          reduceTransparency: mode.reduce,
          highContrast: mode.highContrast,
        );
        final Finder glass = find.byKey(
          const ValueKey<String>('nav-glass-tray'),
        );
        expect(
          find.descendant(of: glass, matching: find.byType(BackdropFilter)),
          findsNothing,
        );
        final Container surface = tester.widget<Container>(
          find.descendant(of: glass, matching: find.byType(Container)).first,
        );
        final BoxDecoration decoration = surface.decoration! as BoxDecoration;
        expect(decoration.color, DesignTokens.dark.semantic.surfaceDefault);
        final Size size = tester.getSize(glass);
        expect(size.height, 70);
      }
    });

    testWidgets('根级 reduceTransparencyProvider 让壳层底栏走 solid 回退', (
      WidgetTester tester,
    ) async {
      await pumpSeededApp(
        tester,
        size: const Size(390, 844),
        overrides: <Override>[
          reduceTransparencyProvider.overrideWithValue(true),
        ],
      );
      expect(
        find.descendant(
          of: find.byType(BottomNav),
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(BottomNav),
          matching: find.byType(GlassSurface),
        ),
        findsOneWidget,
      );
      await _unmountApp(tester);
    });

    testWidgets('角标 11px overlay.badge、数量并入语义标签', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      try {
        await _pumpNav(tester, badgeCount: 3, brightness: Brightness.dark);
        const DesignTokens tokens = DesignTokens.dark;
        final Finder badge = find.byKey(
          const ValueKey<String>('journal-claimable-badge'),
        );
        expect(badge, findsOneWidget);
        final Container box = tester.widget<Container>(badge);
        final BoxDecoration decoration = box.decoration! as BoxDecoration;
        expect(decoration.color, tokens.semantic.overlayBadge);
        expect(box.constraints?.minWidth, greaterThanOrEqualTo(16));
        expect(box.constraints?.minHeight, greaterThanOrEqualTo(16));
        final Text text = tester.widget<Text>(
          find.descendant(of: badge, matching: find.byType(Text)),
        );
        expect(text.style?.fontSize, 11);
        expect(text.style?.color, tokens.semantic.actionDestructiveInk);

        final SemanticsNode node = tester.getSemantics(
          find.byKey(ValueKey<String>('nav-tab-${AppTab.journal.id}')),
        );
        expect(node.label, contains('旅记'));
        expect(node.label, contains('待揭 3'));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('标签文本缩放按 E6 钳制在 1.3×', (WidgetTester tester) async {
      await _pumpNav(tester, textScale: 2);
      final BuildContext context = tester.element(
        find.byKey(ValueKey<String>('nav-label-${AppTab.home.id}')),
      );
      expect(MediaQuery.textScalerOf(context).scale(14), closeTo(18.2, 0.01));
      expect(tester.takeException(), isNull);
    });

    testWidgets('hidden 时不可点击、不可聚焦且语义排除', (WidgetTester tester) async {
      await _pumpNav(tester, hidden: true);
      expect(
        find.descendant(
          of: find.byType(BottomNav),
          matching: find.byWidgetPredicate(
            (Widget w) => w is ExcludeFocus && w.excluding,
          ),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(BottomNav),
          matching: find.byWidgetPredicate(
            (Widget w) => w is ExcludeSemantics && w.excluding,
          ),
        ),
        findsWidgets,
      );
      expect(
        tester
            .widget<IgnorePointer>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey<String>('nav-glass-tray')),
                    matching: find.byType(IgnorePointer),
                  )
                  .first,
            )
            .ignoring,
        isTrue,
      );
    });
  });

  group('B6 Sheet / Confirm / Toast', () {
    testWidgets('AppSheet：glass.thick 顶部表面 + grabber 36×4 + 回退无模糊', (
      WidgetTester tester,
    ) async {
      await pumpSeededApp(tester, size: const Size(390, 844));
      final BuildContext context = tester.element(find.byType(HomeView));
      unawaited(
        showAppSheet<void>(
          context,
          builder: (BuildContext sheetContext) => const Text('sheet-body'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('sheet-body'), findsOneWidget);
      final Finder surface = find.byKey(
        const ValueKey<String>('app-sheet-surface'),
      );
      expect(surface, findsOneWidget);
      final GlassSurface glass = tester.widget<GlassSurface>(surface);
      expect(glass.variant, GlassVariant.thick);
      expect(
        glass.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      );
      expect(
        find.descendant(of: surface, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      final Size grabber = tester.getSize(
        find.byKey(const ValueKey<String>('app-sheet-grabber')),
      );
      expect(grabber, const Size(36, 4));
      final Size sheetSize = tester.getSize(surface);
      expect(sheetSize.width, 390);
      expect(sheetSize.height, lessThanOrEqualTo(844 * 0.9 + 0.5));

      Navigator.of(context, rootNavigator: true).pop();
      await tester.pumpAndSettle();
      await _unmountApp(tester);
    });

    testWidgets('AppSheet 在减弱透明度下走 solid 回退', (WidgetTester tester) async {
      await pumpSeededApp(
        tester,
        size: const Size(390, 844),
        overrides: <Override>[
          reduceTransparencyProvider.overrideWithValue(true),
        ],
      );
      final BuildContext context = tester.element(find.byType(HomeView));
      unawaited(
        showAppSheet<void>(
          context,
          builder: (BuildContext sheetContext) => const Text('sheet-solid'),
        ),
      );
      await tester.pumpAndSettle();
      final Finder surface = find.byKey(
        const ValueKey<String>('app-sheet-surface'),
      );
      expect(
        find.descendant(of: surface, matching: find.byType(BackdropFilter)),
        findsNothing,
      );
      final Container box = tester.widget<Container>(
        find.descendant(of: surface, matching: find.byType(Container)).first,
      );
      final BoxDecoration decoration = box.decoration! as BoxDecoration;
      expect(decoration.color, DesignTokens.light.semantic.surfaceDefault);
      Navigator.of(context, rootNavigator: true).pop();
      await tester.pumpAndSettle();
      await _unmountApp(tester);
    });

    testWidgets('AppConfirm：surface.default / radius 24 / 初始焦点取消 / 返回结果', (
      WidgetTester tester,
    ) async {
      await pumpSeededApp(tester, size: const Size(390, 844));
      final BuildContext context = tester.element(find.byType(HomeView));
      const DesignTokens tokens = DesignTokens.light;

      Future<bool> open() => showAppConfirm(
        context: context,
        title: '删除条目',
        message: '删除后无法恢复。',
        confirmLabel: '删除',
        destructive: true,
      );

      Future<bool> first = open();
      await tester.pumpAndSettle();
      final ShadDialog dialog = tester.widget<ShadDialog>(
        find.byType(ShadDialog),
      );
      expect(dialog.backgroundColor, tokens.semantic.surfaceDefault);
      expect(dialog.radius, BorderRadius.circular(AppRadii.lg));
      expect(dialog.shadows, AppShadows.md(tokens));
      final AppButton confirm = tester.widget<AppButton>(
        find.widgetWithText(AppButton, '删除'),
      );
      expect(confirm.variant, AppButtonVariant.destructive);
      final AppButton cancel = tester.widget<AppButton>(
        find.widgetWithText(AppButton, '取消'),
      );
      final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(focused!.findAncestorWidgetOfExactType<AppButton>(), same(cancel));
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(await first, isFalse);

      first = open();
      await tester.pumpAndSettle();
      await tester.tap(find.text('删除'));
      await tester.pumpAndSettle();
      expect(await first, isTrue);
      await _unmountApp(tester);
    });

    testWidgets('Toast：glass.thick / 最大宽 360 / liveRegion / 去重 / 自动消失', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      try {
        await pumpSeededApp(tester, size: const Size(390, 844));
        final BuildContext context = tester.element(find.byType(HomeView));
        showAppToast(context, title: '提示', message: '已保存到旅记');
        showAppToast(context, title: '提示', message: '已保存到旅记');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('已保存到旅记'), findsOneWidget);

        final Finder surface = find.byKey(
          const ValueKey<String>('app-toast-surface'),
        );
        expect(surface, findsOneWidget);
        final GlassSurface glass = tester.widget<GlassSurface>(surface);
        expect(glass.variant, GlassVariant.thick);
        expect(glass.borderRadius, BorderRadius.circular(AppRadii.sm));
        expect(tester.getSize(surface).width, lessThanOrEqualTo(360));
        final SemanticsNode node = tester.getSemantics(find.text('已保存到旅记'));
        expect(node.flagsCollection.isLiveRegion, isTrue);

        // 2.8s 自动消失 + 120ms 淡出。
        await tester.pump(const Duration(milliseconds: 2700));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('已保存到旅记'), findsNothing);

        // destructive：danger 图标 + 文字。
        showAppToast(context, message: '保存失败', destructive: true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('保存失败'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (Widget w) =>
                w is KubaiLineIcon && w.icon == KubaiLineIcons.triangleAlert,
          ),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('保存失败'), findsNothing);
        await _unmountApp(tester);
      } finally {
        handle.dispose();
      }
    });
  });
}
