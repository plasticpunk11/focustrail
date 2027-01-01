import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/core/widgets/app_action_row.dart';
import 'package:focustrail_flutter/core/widgets/app_input.dart';
import 'package:focustrail_flutter/core/widgets/app_segmented_control.dart';
import 'package:focustrail_flutter/core/widgets/app_slider.dart';
import 'package:focustrail_flutter/core/widgets/app_switch.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shadcn_ui/shadcn_ui.dart';

Widget _harness(Widget child, {double width = 360}) {
  return ShadApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const <Locale>[Locale('zh'), Locale('en'), Locale('ja')],
    theme: AppShadTheme.light,
    darkTheme: AppShadTheme.dark,
    themeMode: mui.ThemeMode.light,
    home: DesignTokensScope(
      tokens: DesignTokens.light,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('B4 共享组件规格（design.md §3.6.2 / §3.6.3）', () {
    testWidgets('AppSwitch 视觉 52×32、热区 ≥44、点击切换', (tester) async {
      bool? next;
      await tester.pumpWidget(
        _harness(
          AppSwitch(
            label: '提醒',
            value: false,
            showLabel: false,
            onChanged: (bool v) => next = v,
          ),
        ),
      );
      await tester.pump();
      final Size outer = tester.getSize(find.byType(AppSwitch));
      final Size visual = tester.getSize(find.byType(ShadSwitch));
      expect(outer.height, greaterThanOrEqualTo(44));
      expect(outer.width, greaterThanOrEqualTo(44));
      expect(visual, const Size(52, 32));
      await tester.tap(find.byType(AppSwitch));
      await tester.pump();
      expect(next, isTrue);
    });

    testWidgets('AppSegmentedControl 高 ≥44、选中/未选使用语义色', (tester) async {
      String value = 'a';
      await tester.pumpWidget(
        _harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return AppSegmentedControl<String>(
                options: const <String, String>{'a': '日', 'b': '周'},
                value: value,
                onChanged: (String v) => setState(() => value = v),
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.getSize(find.byType(AppSegmentedControl<String>)).height,
        greaterThanOrEqualTo(44),
      );
      final DesignTokens tokens = DesignTokens.light;
      final Color selectedColor = DefaultTextStyle.of(
        tester.element(find.text('日')),
      ).style.color!;
      final Color unselectedColor = DefaultTextStyle.of(
        tester.element(find.text('周')),
      ).style.color!;
      expect(selectedColor, tokens.textPrimary);
      expect(unselectedColor, tokens.textMuted);
      await tester.tap(find.text('周'));
      await tester.pump();
      expect(value, 'b');
    });

    testWidgets('AppActionRow 高 ≥56、标题 body 15、副标题 caption 12', (tester) async {
      await tester.pumpWidget(
        _harness(AppActionRow(label: '外观', subtitle: '跟随系统', onTap: () {})),
      );
      await tester.pump();
      expect(
        tester.getSize(find.byType(AppActionRow)).height,
        greaterThanOrEqualTo(56),
      );
      final Text title = tester.widget<Text>(find.text('外观'));
      final Text subtitle = tester.widget<Text>(find.text('跟随系统'));
      expect(title.style?.fontSize, 15);
      expect(title.style?.fontFamily, AppFonts.sans);
      expect(subtitle.style?.fontSize, 12);
      expect(subtitle.style?.color, DesignTokens.light.textMuted);
    });

    testWidgets('AppInput 高 ≥48、placeholder 使用 text.muted', (tester) async {
      await tester.pumpWidget(_harness(const AppInput(placeholder: '搜索路线')));
      await tester.pump();
      expect(
        tester.getSize(find.byType(ShadInput)).height,
        greaterThanOrEqualTo(48),
      );
      final BuildContext context = tester.element(find.byType(AppInput));
      final ShadThemeData theme = ShadTheme.of(context);
      expect(
        theme.inputTheme.placeholderStyle?.color,
        DesignTokens.light.textMuted,
      );
      expect(
        theme.inputTheme.decoration?.border?.top?.color,
        DesignTokens.light.borderControl,
      );
    });

    testWidgets('AppSlider 热区 ≥44、点击空白区域按位置更新值', (tester) async {
      double? next;
      await tester.pumpWidget(
        _harness(
          AppSlider(value: 0, onChanged: (double v) => next = v),
          width: 200,
        ),
      );
      await tester.pump();
      expect(
        tester.getSize(find.byType(AppSlider)).height,
        greaterThanOrEqualTo(44),
      );
      final Rect rect = tester.getRect(find.byType(AppSlider));
      await tester.tapAt(Offset(rect.left + rect.width * 0.75, rect.center.dy));
      await tester.pump();
      expect(next, isNotNull);
      expect(next!, closeTo(0.75, 0.02));
    });
  });
}
