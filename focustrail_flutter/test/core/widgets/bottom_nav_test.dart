import 'dart:ui' show Brightness, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/navigation/app_tab.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/layout.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:kubai_icons/kubai_icons.dart';

Future<ValueNotifier<int>> _pumpNav(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double devicePixelRatio = 1,
  int initialIndex = 0,
  bool hidden = false,
  bool disableAnimations = false,
  double textScale = 1,
  Brightness brightness = Brightness.dark,
}) async {
  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = Size(
    size.width * devicePixelRatio,
    size.height * devicePixelRatio,
  );
  addTearDown(tester.view.reset);

  final ValueNotifier<int> currentIndex = ValueNotifier<int>(initialIndex);
  addTearDown(currentIndex.dispose);

  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Localizations(
        locale: const Locale('zh'),
        delegates: AppLocalizations.localizationsDelegates,
        child: DesignTokensScope(
          tokens: brightness == Brightness.dark
              ? DesignTokens.dark
              : DesignTokens.light,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              disableAnimations: disableAnimations,
              textScaler: TextScaler.linear(textScale),
            ),
            child: ColoredBox(
              color:
                  (brightness == Brightness.dark
                          ? DesignTokens.dark
                          : DesignTokens.light)
                      .bgCanvas,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ValueListenableBuilder<int>(
                  valueListenable: currentIndex,
                  builder: (BuildContext context, int index, Widget? child) {
                    return BottomNav(
                      currentIndex: index,
                      hidden: hidden,
                      onSelect: (int value) => currentIndex.value = value,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return currentIndex;
}

Finder _tabKey(String label) => find.byKey(ValueKey<String>('nav-tab-$label'));

Finder _iconKey(String label) =>
    find.byKey(ValueKey<String>('nav-icon-$label'));

Finder _labelKey(String label) =>
    find.byKey(ValueKey<String>('nav-label-$label'));

FadeTransition _labelFade(WidgetTester tester, String label) {
  return tester.widget<FadeTransition>(
    find.descendant(
      of: _labelKey(label),
      matching: find.byType(FadeTransition),
    ),
  );
}

void main() {
  test('AppTab 底栏图标使用 Line 语义映射', () {
    expect(AppTab.home.icon, KubaiLineIcons.compass);
    expect(AppTab.explore.icon, KubaiLineIcons.telescope);
    expect(AppTab.schedule.icon, KubaiLineIcons.calendarDays);
    expect(AppTab.journal.icon, KubaiLineIcons.notebookPen);
    expect(AppTab.archive.icon, KubaiLineIcons.route);
  });

  final List<({double width, double dpr})> alignmentCases =
      <({double width, double dpr})>[
        for (final double width in <double>[430, 390, 375, 320])
          (width: width, dpr: 1),
        (width: 390, dpr: 2),
        (width: 390, dpr: 3),
      ];
  for (final ({double width, double dpr}) entry in alignmentCases) {
    testWidgets(
      '${entry.width.toInt()}dp / DPR ${entry.dpr.toInt()} 选中项 1.4 权重加宽且槽位对齐',
      (WidgetTester tester) async {
        await _pumpNav(
          tester,
          size: Size(entry.width, 844),
          devicePixelRatio: entry.dpr,
          initialIndex: AppTab.explore.index,
        );

        final Rect slotRect = tester.getRect(_tabKey(AppTab.explore.id));
        final Rect iconRect = tester.getRect(_iconKey(AppTab.explore.id));
        final Rect labelRect = tester.getRect(_labelKey(AppTab.explore.id));
        expect(iconRect.center.dy, closeTo(slotRect.center.dy, 0.5));
        final Rect trayRect = tester.getRect(
          find
              .ancestor(
                of: _tabKey(AppTab.explore.id),
                matching: find.byType(ClipRRect),
              )
              .first,
        );
        expect(slotRect.center.dy, closeTo(trayRect.center.dy, 0.5));
        expect(labelRect.left, greaterThanOrEqualTo(slotRect.left));
        expect(labelRect.right, lessThanOrEqualTo(slotRect.right + 0.5));
        expect(labelRect.center.dy, closeTo(slotRect.center.dy, 0.5));

        final double activeWidth = tester
            .getSize(_tabKey(AppTab.explore.id))
            .width;
        final double inactiveWidth = tester
            .getSize(_tabKey(AppTab.home.id))
            .width;
        // 非严格等宽是有意设计（对齐 design-demo flex-grow 1.4）：
        // 选中项与未选中项的宽度比应收敛到 1.4，其余槽位保持等宽。
        expect(activeWidth / inactiveWidth, closeTo(1.4, 0.05));

        final List<double> slotCenters = <double>[
          for (final AppTab tab in AppTab.values)
            tester.getCenter(_tabKey(tab.id)).dx,
        ];
        for (int index = 1; index < slotCenters.length; index++) {
          expect(slotCenters[index], greaterThan(slotCenters[index - 1]));
        }

        final Size hitSize = tester.getSize(_tabKey(AppTab.explore.id));
        expect(hitSize.height, greaterThanOrEqualTo(48));
        expect(hitSize.width, greaterThanOrEqualTo(48));

        for (final AppTab tab in AppTab.values) {
          expect(
            _labelFade(tester, tab.id).opacity.value,
            tab == AppTab.explore ? 1 : 0,
            reason: '只有选中项显示文字',
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Tab 切换存在中间帧，文字在图标右侧淡入', (WidgetTester tester) async {
    final ValueNotifier<int> currentIndex = await _pumpNav(tester);
    final Offset before = tester.getCenter(_iconKey(AppTab.explore.id));
    expect(_labelFade(tester, AppTab.explore.id).opacity.value, 0);

    await tester.tap(_tabKey(AppTab.explore.id));
    await tester.pump();
    // 180ms 的胶囊在 100ms 时已接近终点；取 50ms 才能稳定采到中间帧。
    await tester.pump(const Duration(milliseconds: 50));

    final Offset during = tester.getCenter(_iconKey(AppTab.explore.id));
    final double duringLabelOpacity = _labelFade(
      tester,
      AppTab.explore.id,
    ).opacity.value;
    expect(during.dx, lessThan(before.dx - 1));
    expect(duringLabelOpacity, inExclusiveRange(0, 1));
    expect(
      _labelFade(tester, AppTab.home.id).opacity.value,
      inExclusiveRange(0, 1),
    );

    await tester.pumpAndSettle();
    final Offset after = tester.getCenter(_iconKey(AppTab.explore.id));
    expect((during.dx - after.dx).abs(), greaterThan(0.5));
    expect(currentIndex.value, AppTab.explore.index);
    expect(_labelFade(tester, AppTab.explore.id).opacity.value, 1);
    expect(_labelFade(tester, AppTab.home.id).opacity.value, 0);

    final Rect slotRect = tester.getRect(_tabKey(AppTab.explore.id));
    final Rect labelRect = tester.getRect(_labelKey(AppTab.explore.id));
    expect(labelRect.left, greaterThanOrEqualTo(slotRect.left));
    expect(labelRect.right, lessThanOrEqualTo(slotRect.right + 0.5));
  });

  testWidgets('切换中途再点别的 Tab：胶囊从当前位置继续，不回跳', (WidgetTester tester) async {
    final ValueNotifier<int> currentIndex = await _pumpNav(tester);
    final Finder pill = find.byKey(const ValueKey<String>('nav-selected-pill'));

    currentIndex.value = AppTab.archive.index;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    final Rect mid = tester.getRect(pill);

    // 半路改去 journal：第一帧必须接在当前位置上。
    currentIndex.value = AppTab.journal.index;
    await tester.pump();
    final Rect afterRetarget = tester.getRect(pill);
    expect(afterRetarget.center.dx, closeTo(mid.center.dx, 1.5));
    expect(afterRetarget.width, closeTo(mid.width, 1.5));

    await tester.pumpAndSettle();
    final Rect settled = tester.getRect(pill);
    expect(
      settled.center.dx,
      closeTo(tester.getCenter(_tabKey(AppTab.journal.id)).dx, 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('快速连续切换后只有最终 Tab 可见', (WidgetTester tester) async {
    final ValueNotifier<int> currentIndex = await _pumpNav(tester);

    currentIndex.value = AppTab.archive.index;
    await tester.pump();
    currentIndex.value = AppTab.journal.index;
    await tester.pump();
    await tester.pumpAndSettle();

    for (final AppTab tab in AppTab.values) {
      expect(
        _labelFade(tester, tab.id).opacity.value,
        tab == AppTab.journal ? 1 : 0,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('重复点击当前 Tab 不产生位移动画', (WidgetTester tester) async {
    await _pumpNav(tester, initialIndex: AppTab.explore.index);
    final Offset before = tester.getCenter(_iconKey(AppTab.explore.id));

    await tester.tap(_tabKey(AppTab.explore.id));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final Offset after = tester.getCenter(_iconKey(AppTab.explore.id));
    expect(after.dx, closeTo(before.dx, 0.5));
    expect(after.dy, closeTo(before.dy, 0.5));
    expect(_labelFade(tester, AppTab.explore.id).opacity.value, 1);
  });

  testWidgets('减弱动效时立即呈现最终选中状态', (WidgetTester tester) async {
    await _pumpNav(tester, disableAnimations: true);

    await tester.tap(_tabKey(AppTab.explore.id));
    await tester.pump();

    final Rect slotRect = tester.getRect(_tabKey(AppTab.explore.id));
    final Rect iconRect = tester.getRect(_iconKey(AppTab.explore.id));
    expect(slotRect.center.dy, closeTo(iconRect.center.dy, 0.5));
    expect(_labelFade(tester, AppTab.explore.id).opacity.value, 1);
    expect(
      tester.widget<AnimatedOpacity>(_labelKey(AppTab.explore.id)).duration,
      Duration.zero,
    );
  });

  testWidgets('大文本与 320dp 窄屏不溢出', (WidgetTester tester) async {
    await _pumpNav(
      tester,
      size: const Size(320, 640),
      textScale: 2,
      initialIndex: AppTab.journal.index,
    );

    final Rect slotRect = tester.getRect(_tabKey(AppTab.journal.id));
    final Rect labelRect = tester.getRect(_labelKey(AppTab.journal.id));
    expect(labelRect.left, greaterThanOrEqualTo(slotRect.left));
    expect(labelRect.right, lessThanOrEqualTo(slotRect.right + 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('隐藏导航不可见且不接收点击', (WidgetTester tester) async {
    await _pumpNav(tester, hidden: true);

    final IgnorePointer ignorePointer = tester.widget<IgnorePointer>(
      find
          .ancestor(
            of: find.byKey(const ValueKey<String>('nav-glass-tray')),
            matching: find.byType(IgnorePointer),
          )
          .first,
    );
    expect(ignorePointer.ignoring, isTrue);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find
                .descendant(
                  of: find.byType(BottomNav),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity,
      0,
    );
  });

  testWidgets('深浅主题下选中底随 token 切换，底栏图标为纯线 + 选中墨点', (WidgetTester tester) async {
    for (final Brightness brightness in Brightness.values) {
      await _pumpNav(
        tester,
        brightness: brightness,
        initialIndex: AppTab.home.index,
      );

      final Finder pillFinder = find.byKey(
        const ValueKey<String>('nav-selected-pill'),
      );
      final DecoratedBox pill = tester.widget<DecoratedBox>(
        find.descendant(of: pillFinder, matching: find.byType(DecoratedBox)),
      );
      final BoxDecoration decoration = pill.decoration as BoxDecoration;
      final DesignTokens tokens = brightness == Brightness.dark
          ? DesignTokens.dark
          : DesignTokens.light;
      expect(decoration.color, tokens.semantic.stateSelected);
      expect(decoration.borderRadius, BorderRadius.circular(AppRadii.pill));

      // 胶囊是唯一的选中底：静止时必须精确盖住当前槽位。
      final Rect pillRect = tester.getRect(pillFinder);
      final Rect slotRect = tester.getRect(_tabKey(AppTab.home.id));
      expect(pillRect.left, closeTo(slotRect.left, 0.5));
      expect(pillRect.width, closeTo(slotRect.width, 0.5));

      final KubaiLineIcon activeIcon = tester.widget<KubaiLineIcon>(
        _iconKey(AppTab.home.id),
      );
      expect(activeIcon.icon, AppTab.home.icon);
      expect(activeIcon.size, 24);
      expect(activeIcon.strokeWidth, 2.25);
      expect(activeIcon.color, tokens.semantic.textPrimary);

      final KubaiLineIcon inactiveIcon = tester.widget<KubaiLineIcon>(
        _iconKey(AppTab.explore.id),
      );
      expect(inactiveIcon.icon, AppTab.explore.icon);
      expect(inactiveIcon.strokeWidth, 2.0);

      expect(
        tester
            .widget<Opacity>(
              find.byKey(const ValueKey<String>('nav-active-dot-home')),
            )
            .opacity,
        1,
      );
      expect(
        tester
            .widget<Opacity>(
              find.byKey(const ValueKey<String>('nav-active-dot-explore')),
            )
            .opacity,
        0,
      );
    }
  });

  testWidgets('导航语义暴露按钮与选中状态', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    try {
      await _pumpNav(tester, initialIndex: AppTab.archive.index);

      final SemanticsNode selected = tester.getSemantics(
        _tabKey(AppTab.archive.id),
      );
      expect(selected.flagsCollection.isButton, isTrue);
      expect(selected.flagsCollection.isSelected, Tristate.isTrue);
      expect(selected.label, '足迹');

      final SemanticsNode unselected = tester.getSemantics(
        _tabKey(AppTab.home.id),
      );
      expect(unselected.flagsCollection.isButton, isTrue);
      expect(unselected.flagsCollection.isSelected, Tristate.isFalse);
    } finally {
      handle.dispose();
    }
  });
}
