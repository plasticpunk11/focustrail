@Tags(<String>['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/landmark.dart';
import 'package:focustrail_flutter/domain/models/route.dart' as models;
import 'package:focustrail_flutter/features/explore/globe/explore_map_shell.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';

/// A6 状态机 golden：探索页地球外壳 **flat 分支** 的壳层与控件基线。
///
/// 说明：`flutter test` 无 GPU，`FragmentProgram` 无法渲染，球体视觉不进 golden；
/// 这里只固定「平面态外壳 + 控件」这一状态机分支，地球分支视觉由 Web 同参截图回归覆盖。
/// 地图在无 GPU 测试里走 `TrailMap` 的离线示意图（无平台视图），结果确定可复现。
Future<void> _loadAppFonts() async {
  final FontLoader loader = FontLoader('PlusJakartaSans');
  loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Variable.ttf'));
  await loader.load();
}

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('zh', 'CN'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: DesignTokensScope(tokens: DesignTokens.light, child: child),
);

ExploreMapShell _shell() => ExploreMapShell(
  theme: AppThemeMode.light,
  routes: const <models.Route>[],
  landmarks: const <TrailLandmark>[],
  shortPlaceLabels: const <String, String>{},
  completedRouteIds: const <String>{},
  selectedRouteId: null,
  focusTarget: null,
  focusBounds: null,
  onSelectRoute: (_) {},
  onSelectPin: (_) {},
  onVisibleRoutesChange: (_) {},
  onSelectedRouteAnchor: (_) {},
  onMapBackgroundTap: () {},
  controlsHidden: false,
  onResetGlobal: () {},
  controlsInsets: EdgeInsets.zero,
  attributionBottomInset: 0,
  active: true,
  debugStartFlat: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadAppFonts);

  testWidgets('探索页地球外壳 · Storybook 平面态 golden（flat 分支 / 离线示意）', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(_shell()));
    await tester.pump();

    await expectLater(
      find.byType(ExploreMapShell),
      matchesGoldenFile('goldens/explore_globe_shell_flat.png'),
    );
  });
}
