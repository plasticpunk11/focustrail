import 'dart:ui' show Brightness, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/navigation_tab.dart';
import 'package:focustrail_flutter/app/theme/design_tokens.dart';
import 'package:focustrail_flutter/app/theme/design_tokens_scope.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';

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
  );
  await tester.pumpAndSettle();
  return currentIndex;
}

Finder _tabKey(String label) => find.byKey(ValueKey<String>('nav-tab-$label'));

Finder _indicatorKey(String label) =>
    find.byKey(ValueKey<String>('nav-indicator-$label'));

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
  for (final double width in <double>[430, 390, 375, 320]) {
    for (final double dpr in <double>[1, 2, 3]) {
      testWidgets('${width.toInt()}dp / DPR ${dpr.toInt()} 选中圆圈与图标对齐', (
        WidgetTester tester,
      ) async {
        await _pumpNav(
          tester,
          size: Size(width, 844),
          devicePixelRatio: dpr,
          initialIndex: AppTab.explore.index,
        );

        final Offset indicatorCenter = tester.getCenter(
          _indicatorKey(AppTab.explore.label),
        );
        final Offset iconCenter = tester.getCenter(
          _iconKey(AppTab.explore.label),
        );
        expect(indicatorCenter.dx, closeTo(iconCenter.dx, 0.5));
        expect(indicatorCenter.dy, closeTo(iconCenter.dy, 0.5));

        final Rect indicatorRect = tester.getRect(
          _indicatorKey(AppTab.explore.label),
        );
        final Rect labelRect = tester.getRect(_labelKey(AppTab.explore.label));
        expect(labelRect.left, greaterThanOrEqualTo(indicatorRect.right));
        expect(labelRect.center.dy, closeTo(indicatorCenter.dy, 0.5));

        final List<double> slotCenters = <double>[
          for (final AppTab tab in AppTab.values)
            tester.getCenter(_tabKey(tab.label)).dx,
        ];
        final double slotGap = slotCenters[1] - slotCenters[0];
        for (int index = 1; index < slotCenters.length - 1; index++) {
          expect(
            slotCenters[index + 1] - slotCenters[index],
            closeTo(slotGap, 0.01),
          );
        }

        final Size hitSize = tester.getSize(
          find.descendant(
            of: _tabKey(AppTab.explore.label),
            matching: find.byType(GestureDetector),
          ),
        );
        expect(hitSize.height, greaterThanOrEqualTo(48));
        expect(hitSize.width, greaterThanOrEqualTo(48));

        for (final AppTab tab in AppTab.values) {
          final AnimatedOpacity label = tester.widget<AnimatedOpacity>(
            _labelKey(tab.label),
          );
          expect(
            label.opacity,
            tab == AppTab.explore ? 1 : 0,
            reason: '只有选中项显示文字',
          );
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Tab 切换存在中间帧，文字在图标右侧淡入', (WidgetTester tester) async {
    final ValueNotifier<int> currentIndex = await _pumpNav(tester);
    final Offset before = tester.getCenter(_iconKey(AppTab.explore.label));
    expect(_labelFade(tester, AppTab.explore.label).opacity.value, 0);

    await tester.tap(_tabKey(AppTab.explore.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final Offset during = tester.getCenter(_iconKey(AppTab.explore.label));
    final double duringLabelOpacity = _labelFade(
      tester,
      AppTab.explore.label,
    ).opacity.value;
    expect(during.dx, lessThan(before.dx - 1));
    expect(duringLabelOpacity, inExclusiveRange(0, 1));
    expect(
      _labelFade(tester, AppTab.home.label).opacity.value,
      inExclusiveRange(0, 1),
    );

    await tester.pumpAndSettle();
    final Offset after = tester.getCenter(_iconKey(AppTab.explore.label));
    expect(during.dx, greaterThan(after.dx + 0.5));
    expect(currentIndex.value, AppTab.explore.index);
    expect(_labelFade(tester, AppTab.explore.label).opacity.value, 1);
    expect(_labelFade(tester, AppTab.home.label).opacity.value, 0);

    final Rect indicatorRect = tester.getRect(
      _indicatorKey(AppTab.explore.label),
    );
    final Rect labelRect = tester.getRect(_labelKey(AppTab.explore.label));
    expect(labelRect.left, greaterThanOrEqualTo(indicatorRect.right));
  });

  testWidgets('快速连续切换后只有最终 Tab 可见', (WidgetTester tester) async {
    final ValueNotifier<int> currentIndex = await _pumpNav(tester);

    currentIndex.value = AppTab.archive.index;
    await tester.pump();
    currentIndex.value = AppTab.cabin.index;
    await tester.pump();
    await tester.pumpAndSettle();

    for (final AppTab tab in AppTab.values) {
      expect(
        tester.widget<AnimatedOpacity>(_labelKey(tab.label)).opacity,
        tab == AppTab.cabin ? 1 : 0,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('重复点击当前 Tab 不产生位移动画', (WidgetTester tester) async {
    await _pumpNav(tester, initialIndex: AppTab.explore.index);
    final Offset before = tester.getCenter(_iconKey(AppTab.explore.label));

    await tester.tap(_tabKey(AppTab.explore.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final Offset after = tester.getCenter(_iconKey(AppTab.explore.label));
    expect(after.dx, closeTo(before.dx, 0.5));
    expect(after.dy, closeTo(before.dy, 0.5));
    expect(_labelFade(tester, AppTab.explore.label).opacity.value, 1);
  });

  testWidgets('减弱动效时立即呈现最终选中状态', (WidgetTester tester) async {
    await _pumpNav(tester, disableAnimations: true);

    await tester.tap(_tabKey(AppTab.explore.label));
    await tester.pump();

    final Offset iconCenter = tester.getCenter(_iconKey(AppTab.explore.label));
    final Offset indicatorCenter = tester.getCenter(
      _indicatorKey(AppTab.explore.label),
    );
    expect(iconCenter.dx, closeTo(indicatorCenter.dx, 0.5));
    expect(iconCenter.dy, closeTo(indicatorCenter.dy, 0.5));
    expect(_labelFade(tester, AppTab.explore.label).opacity.value, 1);
    expect(
      tester.widget<AnimatedOpacity>(_labelKey(AppTab.explore.label)).duration,
      Duration.zero,
    );
  });

  testWidgets('大文本与 320dp 窄屏不溢出', (WidgetTester tester) async {
    await _pumpNav(
      tester,
      size: const Size(320, 640),
      textScale: 2,
      initialIndex: AppTab.cabin.index,
    );

    final Rect slotRect = tester.getRect(_tabKey(AppTab.cabin.label));
    final Rect labelRect = tester.getRect(_labelKey(AppTab.cabin.label));
    expect(labelRect.left, greaterThanOrEqualTo(slotRect.left));
    expect(labelRect.right, lessThanOrEqualTo(slotRect.right));
    expect(tester.takeException(), isNull);
  });

  testWidgets('隐藏导航不可见且不接收点击', (WidgetTester tester) async {
    await _pumpNav(tester, hidden: true);

    final IgnorePointer ignorePointer = tester.widget<IgnorePointer>(
      find.descendant(
        of: find.byType(BottomNav),
        matching: find.byType(IgnorePointer),
      ),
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

  testWidgets('深浅主题使用 ctaBg，图标保持线性风格', (WidgetTester tester) async {
    for (final Brightness brightness in Brightness.values) {
      await _pumpNav(
        tester,
        brightness: brightness,
        initialIndex: AppTab.home.index,
      );

      final AnimatedContainer indicator = tester.widget<AnimatedContainer>(
        _indicatorKey(AppTab.home.label),
      );
      final BoxDecoration decoration = indicator.decoration! as BoxDecoration;
      final DesignTokens tokens = brightness == Brightness.dark
          ? DesignTokens.dark
          : DesignTokens.light;
      expect(decoration.color, tokens.ctaBg);
      expect(decoration.shape, BoxShape.circle);
      expect(
        tester.widget<Icon>(_iconKey(AppTab.home.label)).icon,
        AppTab.home.icon,
      );
    }
  });

  testWidgets('导航语义暴露按钮与选中状态', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    try {
      await _pumpNav(tester, initialIndex: AppTab.archive.index);

      final SemanticsNode selected = tester.getSemantics(
        _tabKey(AppTab.archive.label),
      );
      expect(selected.flagsCollection.isButton, isTrue);
      expect(selected.flagsCollection.isSelected, Tristate.isTrue);
      expect(selected.label, AppTab.archive.label);

      final SemanticsNode unselected = tester.getSemantics(
        _tabKey(AppTab.home.label),
      );
      expect(unselected.flagsCollection.isButton, isTrue);
      expect(unselected.flagsCollection.isSelected, Tristate.isFalse);
    } finally {
      handle.dispose();
    }
  });
}
