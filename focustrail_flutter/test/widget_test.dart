import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/text_styles.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart' as mui;
import 'package:shadcn_ui/shadcn_ui.dart';

import 'support/theme_mode_controller.dart';
import 'support/theme_preview_page.dart';

/// 主题基线回归测试（P11 起不再依赖 Material Harness）。
class _ThemeHarness extends ConsumerWidget {
  const _ThemeHarness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppThemeMode mode = ref.watch(themeModeProvider);
    final bool dark = mode == AppThemeMode.dark;
    return ShadApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[
        Locale('zh'),
        Locale('en'),
        Locale('ja'),
      ],
      debugShowCheckedModeBanner: false,
      theme: AppShadTheme.light,
      darkTheme: AppShadTheme.dark,
      themeMode: dark ? mui.ThemeMode.dark : mui.ThemeMode.light,
      home: DesignTokensScope(
        tokens: dark ? DesignTokens.dark : DesignTokens.light,
        child: const ThemePreviewPage(),
      ),
    );
  }
}

void main() {
  testWidgets('主题 Demo 默认浅色，9 token 与三族字体可见', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: _ThemeHarness()));
    await tester.pump();

    expect(find.text('9 个设计 token'), findsOneWidget);
    expect(find.text('三族字体'), findsOneWidget);

    final BuildContext context = tester.element(find.byType(ThemePreviewPage));
    // 重设计后默认浅色（明亮黑白），见 UserSettings.defaults / ThemeModeController。
    expect(DesignTokens.of(context).bgCanvas, DesignTokens.light.bgCanvas);
    expect(DesignTokens.of(context).isDark, isFalse);

    final Text sans = tester.widget<Text>(find.text('在真实世界地图上徒步专注'));
    expect(sans.style?.fontFamily, AppFonts.sans);
    expect(sans.style?.fontFamilyFallback, contains(AppFonts.sansSc));

    final Text serif = tester.widget<Text>(
      find.text('The quiet ridge before sunrise'),
    );
    expect(serif.style?.fontFamily, AppFonts.serif);
    expect(serif.style?.fontFamilyFallback, contains(AppFonts.serifSc));

    final Text numeric = tester.widget<Text>(find.text('48:32'));
    expect(numeric.style?.fontFamily, AppFonts.numeric);
    expect(
      numeric.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );

    final Text mono = tester.widget<Text>(find.text('FOCUSTRAIL · mono 技术元信息'));
    expect(mono.style?.fontFamily, AppFonts.mono);
    expect(
      mono.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  testWidgets('切换到深色后 token 使用深色主题', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: _ThemeHarness()));
    await tester.pump();

    // 默认浅色，按钮 label 为「切换到深色」；点击后进入深色并验证 token。
    await tester.tap(find.bySemanticsLabel('切换到深色'));
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(ThemePreviewPage));
    expect(DesignTokens.of(context).bgCanvas, DesignTokens.dark.bgCanvas);
    expect(DesignTokens.of(context).isDark, isTrue);
  });

  testWidgets('内容宽度不超过 430dp', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: _ThemeHarness()));
    await tester.pump();

    final Rect scrollRect = tester.getRect(find.byType(SingleChildScrollView));
    expect(scrollRect.width, lessThanOrEqualTo(430));
  });
}
