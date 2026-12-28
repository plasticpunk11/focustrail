import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:focustrail_flutter/core/widgets/app_segmented_control.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget _wrap(Widget child, DesignTokens tokens) => Directionality(
  textDirection: TextDirection.ltr,
  child: Localizations(
    locale: const Locale('zh'),
    delegates: AppLocalizations.localizationsDelegates,
    child: DesignTokensScope(tokens: tokens, child: child),
  ),
);

void main() {
  group('AppIcon 参数规范中心', () {
    testWidgets('Line 线宽与背景色按视觉尺寸和主题 token 派生', (WidgetTester tester) async {
      for (final (double size, double stroke) in <(double, double)>[
        (14, 2.25),
        (18, 2.0),
        (24, 1.75),
      ]) {
        for (final DesignTokens tokens in <DesignTokens>[
          DesignTokens.light,
          DesignTokens.dark,
        ]) {
          await tester.pumpWidget(
            _wrap(
              AppIcon(
                const KubaiLineIcon(KubaiLineIcons.home),
                size: size,
                color: tokens.inkSecondary,
              ),
              tokens,
            ),
          );
          final KubaiLineIcon icon = tester.widget<KubaiLineIcon>(
            find.byType(KubaiLineIcon),
          );
          expect(icon.size, size);
          expect(icon.strokeWidth, stroke);
          expect(icon.color, tokens.inkSecondary);
          expect(
            icon.background,
            tokens.isDark ? tokens.bgCanvas : tokens.bgSurface,
          );
          expect(icon.variant, KubaiLineVariant.outline);
        }
      }
    });

    testWidgets('Line 保留调用点交互与状态参数', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const AppIcon(
            KubaiLineIcon(
              KubaiLineIcons.rotateCcw,
              active: true,
              trigger: 3,
              interactive: false,
              semanticLabel: '回放',
            ),
            size: 13,
          ),
          DesignTokens.light,
        ),
      );
      final KubaiLineIcon icon = tester.widget<KubaiLineIcon>(
        find.byType(KubaiLineIcon),
      );
      expect(icon.size, 13);
      expect(icon.active, isTrue);
      expect(icon.trigger, 3);
      expect(icon.interactive, isFalse);
      expect(icon.semanticLabel, '回放');
    });

    testWidgets('Two-tone 使用 token 派生墨色与浅灰主体', (WidgetTester tester) async {
      for (final DesignTokens tokens in <DesignTokens>[
        DesignTokens.light,
        DesignTokens.dark,
      ]) {
        await tester.pumpWidget(
          _wrap(
            const AppIcon(
              KubaiDuotoneIcon(KubaiDuotoneIcons.compass),
              size: 24,
            ),
            tokens,
          ),
        );
        final KubaiDuotoneIcon icon = tester.widget<KubaiDuotoneIcon>(
          find.byType(KubaiDuotoneIcon),
        );
        expect(icon.color, tokens.inkPrimary);
        expect(icon.lightColor, tokens.bgElevated);
        expect(icon.size, 24);
      }
    });

    testWidgets('Two-tone 显式 lightColor 不被规范中心覆盖', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          AppIcon(
            KubaiDuotoneIcon(
              KubaiDuotoneIcons.home,
              lightColor: DesignTokens.light.bgSurface,
            ),
            size: 20,
          ),
          DesignTokens.light,
        ),
      );
      final KubaiDuotoneIcon icon = tester.widget<KubaiDuotoneIcon>(
        find.byType(KubaiDuotoneIcon),
      );
      expect(icon.lightColor, DesignTokens.light.bgSurface);
    });

    testWidgets('分段控件选中项使用 solidTint 变体', (WidgetTester tester) async {
      await tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: _wrap(
            AppSegmentedControl<String>(
              options: const <String, String>{'a': 'A', 'b': 'B'},
              icons: const <String, Widget>{
                'a': KubaiLineIcon(KubaiLineIcons.settings),
                'b': KubaiLineIcon(KubaiLineIcons.filter),
              },
              value: 'a',
              onChanged: (_) {},
            ),
            DesignTokens.light,
          ),
        ),
      );
      final List<KubaiLineIcon> icons = tester
          .widgetList<KubaiLineIcon>(find.byType(KubaiLineIcon))
          .toList();
      expect(icons, hasLength(2));
      expect(icons[0].variant, KubaiLineVariant.solidTint);
      expect(icons[1].variant, KubaiLineVariant.outline);
      expect(icons[0].strokeWidth, 2.25);
    });
  });
}
