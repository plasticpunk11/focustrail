import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/app/app.dart';
import 'package:focustrail_flutter/app/theme/app_theme.dart';
import 'package:focustrail_flutter/app/theme/design_tokens.dart';
import 'package:focustrail_flutter/dev/theme_preview_page.dart';

/// Phase 0 主题基线的回归测试（不再依赖应用入口）。
class _ThemeHarness extends ConsumerWidget {
  const _ThemeHarness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      home: const ThemePreviewPage(),
    );
  }
}

void main() {
  testWidgets('主题 Demo 默认深色，9 token 与三族字体可见', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: _ThemeHarness()));
    await tester.pump();

    expect(find.text('9 个设计 token'), findsOneWidget);
    expect(find.text('三族字体'), findsOneWidget);

    final BuildContext context = tester.element(find.byType(Scaffold));
    expect(DesignTokens.of(context).bgCanvas, DesignTokens.dark.bgCanvas);
    expect(Theme.of(context).brightness, Brightness.dark);

    final Text sans = tester.widget<Text>(find.text('在真实世界地图上徒步专注'));
    expect(sans.style?.fontFamily, AppFonts.sans);
    expect(sans.style?.fontFamilyFallback, contains(AppFonts.sansCjk));

    final Text serif = tester.widget<Text>(
      find.text('The quiet ridge before sunrise'),
    );
    expect(serif.style?.fontFamily, AppFonts.serif);
    expect(serif.style?.fontFamilyFallback, contains(AppFonts.serifCjk));

    final Text mono = tester.widget<Text>(find.text('48:32'));
    expect(mono.style?.fontFamily, AppFonts.mono);
    expect(
      mono.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  testWidgets('切换到浅色后 token 使用浅色主题', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: _ThemeHarness()));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold));
    expect(DesignTokens.of(context).bgCanvas, DesignTokens.light.bgCanvas);
    expect(Theme.of(context).brightness, Brightness.light);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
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
