import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/semantic_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/core/widgets/app_button.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shadcn_ui/shadcn_ui.dart';

double _channel(int value) {
  final double c = value / 255;
  return c <= 0.03928
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _contrast(Color a, Color b) {
  double lum(Color c) {
    final int argb = c.toARGB32();
    return 0.2126 * _channel((argb >> 16) & 0xFF) +
        0.7152 * _channel((argb >> 8) & 0xFF) +
        0.0722 * _channel(argb & 0xFF);
  }

  final double la = lum(a);
  final double lb = lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Widget _harness({
  required DesignTokens tokens,
  required Widget child,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  final bool dark = tokens.isDark;
  return ShadApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const <Locale>[Locale('zh'), Locale('en'), Locale('ja')],
    theme: AppShadTheme.light,
    darkTheme: AppShadTheme.dark,
    themeMode: dark ? mui.ThemeMode.dark : mui.ThemeMode.light,
    home: DesignTokensScope(
      tokens: tokens,
      child: MediaQuery(
        data: MediaQueryData(textScaler: textScaler),
        child: Center(child: child),
      ),
    ),
  );
}

void main() {
  group('B0 A1：AppButton 前景色按 variant 取语义 token', () {
    for (final (String name, DesignTokens tokens) in <(String, DesignTokens)>[
      ('light', DesignTokens.light),
      ('dark', DesignTokens.dark),
    ]) {
      final AppSemanticTokens sem = tokens.semantic;

      testWidgets('$name primary 标签使用 text.onCta 且对比度 ≥4.5', (tester) async {
        await tester.pumpWidget(
          _harness(
            tokens: tokens,
            child: AppButton(label: '开始专注', onPressed: () {}),
          ),
        );
        await tester.pumpAndSettle();
        final Text label = tester.widget<Text>(find.text('开始专注'));
        expect(label.style?.color, sem.textOnCta);
        expect(label.style?.fontFamily, AppFonts.sans);
        expect(
          _contrast(label.style!.color!, sem.actionPrimary),
          greaterThanOrEqualTo(4.5),
        );
      });

      testWidgets('$name destructive 标签使用 text.onDestructive 且对比度 ≥4.5', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(
            tokens: tokens,
            child: AppButton(
              label: '删除条目',
              variant: AppButtonVariant.destructive,
              onPressed: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final Text label = tester.widget<Text>(find.text('删除条目'));
        expect(label.style?.color, sem.textOnDestructive);
        expect(
          _contrast(label.style!.color!, sem.actionDestructive),
          greaterThanOrEqualTo(4.5),
        );
      });

      testWidgets('$name outline 标签使用 text.primary', (tester) async {
        await tester.pumpWidget(
          _harness(
            tokens: tokens,
            child: AppButton(
              label: '取消',
              variant: AppButtonVariant.outline,
              onPressed: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final Text label = tester.widget<Text>(find.text('取消'));
        expect(label.style?.color, sem.textPrimary);
      });
    }

    testWidgets('显式 labelColor 仍可覆盖', (tester) async {
      await tester.pumpWidget(
        _harness(
          tokens: DesignTokens.light,
          child: AppButton(
            label: '覆盖',
            labelColor: const Color(0xFF00FF00),
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Text label = tester.widget<Text>(find.text('覆盖'));
      expect(label.style?.color, const Color(0xFF00FF00));
    });
  });

  group('B4：触控尺寸 / 文本缩放 / 不缩小字号', () {
    testWidgets('默认最小高度 48dp、最小宽度按语言', (tester) async {
      await tester.pumpWidget(
        _harness(
          tokens: DesignTokens.light,
          child: AppButton(label: '开始专注', onPressed: () {}),
        ),
      );
      await tester.pumpAndSettle();
      final Size size = tester.getSize(find.byType(AppButton));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(AppTextStyles.minButtonWidth));
    });

    testWidgets('200% 字号下换行增高，不使用 FittedBox 缩小', (tester) async {
      await tester.pumpWidget(
        _harness(
          tokens: DesignTokens.light,
          textScaler: const TextScaler.linear(2.0),
          child: SizedBox(
            width: 180,
            child: AppButton(label: '开始一段专注旅程', expand: true, onPressed: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byType(AppButton),
          matching: find.byType(FittedBox),
        ),
        findsNothing,
      );
      final Size size = tester.getSize(find.byType(AppButton));
      expect(size.height, greaterThan(48));
    });

    testWidgets('busy 时展示 spinner 并保留语义', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        _harness(
          tokens: DesignTokens.light,
          child: AppButton(
            label: '保存',
            isBusy: true,
            onPressed: () => taps += 1,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('保存'), findsNothing);
      await tester.tap(find.byType(AppButton));
      await tester.pump();
      expect(taps, 0);
    });
  });
}
