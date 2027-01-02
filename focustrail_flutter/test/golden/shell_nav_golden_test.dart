@Tags(<String>['golden'])
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/navigation/app_tab.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/widgets/bottom_nav.dart';
import 'package:focustrail_flutter/core/widgets/glass_surface.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';

Future<void> _loadAppFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Allo', <String>['assets/fonts/AlloVariable.ttf']);
  await load('NotoSansSC', <String>['assets/fonts/NotoSansSC-Subset.ttf']);
}

Widget _navHarness({required DesignTokens tokens}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Localizations(
      locale: const Locale('zh'),
      delegates: AppLocalizations.localizationsDelegates,
      child: DesignTokensScope(
        tokens: tokens,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(430, 150)),
          child: RepaintBoundary(
            key: const ValueKey<String>('shell-nav-golden-root'),
            child: SizedBox(
              width: 430,
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          Color(0xFFE9EEF2),
                          Color(0xFFF5E6D8),
                          Color(0xFFDCE8DF),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: BottomNav(
                      currentIndex: AppTab.home.index,
                      journalClaimableCount: 3,
                      onSelect: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadAppFonts);

  for (final bool dark in <bool>[false, true]) {
    final String mode = dark ? 'dark' : 'light';
    testWidgets('B6 底栏玻璃 golden · $mode', (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(430, 150);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _navHarness(tokens: dark ? DesignTokens.dark : DesignTokens.light),
      );
      await tester.pumpAndSettle();
      expect(find.byType(GlassSurface), findsOneWidget);
      await expectLater(
        find.byKey(const ValueKey<String>('shell-nav-golden-root')),
        matchesGoldenFile('goldens/shell_nav_$mode.png'),
      );
    });
  }
}
