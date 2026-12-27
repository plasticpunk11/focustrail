import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/domain/models/social_keywords.dart';
import 'package:focustrail_flutter/domain/models/social_platform.dart';
import 'package:focustrail_flutter/domain/services/social_link_builder.dart';
import 'package:focustrail_flutter/features/explore/controller/social_keywords_provider.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/social_scenery_button.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/social_scenery_sheet.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/social/social_launcher.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/catalog_fixture.dart';

SocialKeywordsCatalog _loadKeywords() {
  final Map<String, dynamic> raw =
      jsonDecode(File('assets/data/social_keywords.json').readAsStringSync())
          as Map<String, dynamic>;
  return SocialKeywordsCatalog.fromJson(raw);
}

Widget _app(ProviderContainer container, Widget home) =>
    UncontrolledProviderScope(
      container: container,
      child: ShadApp(
        locale: const Locale('zh'),
        theme: AppShadTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => DesignTokensScope(
          tokens: DesignTokens.light,
          child: child ?? const SizedBox.shrink(),
        ),
        home: home,
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final SocialKeywordsCatalog keywords = _loadKeywords();
  final catalog = loadCatalogFromDisk();
  final SocialTarget cnRoute = SocialTarget.fromRoute(
    catalog.requireRoute('wugongshan-classic'),
    keywords: keywords.forRoute('wugongshan-classic'),
  );
  final SocialTarget jpRoute = SocialTarget.fromRoute(
    catalog.requireRoute('kumano-nakahechi'),
    keywords: keywords.forRoute('kumano-nakahechi'),
  );

  testWidgets('入口按钮打开面板，国内路线平台按地区排序', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        socialKeywordsCatalogProvider.overrideWith((Ref ref) async => keywords),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _app(
        container,
        Center(
          child: SizedBox(
            width: 350,
            child: SocialSceneryButton(
              key: const Key('open-scenery'),
              target: cnRoute,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-scenery')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('social-scenery-sheet')), findsOneWidget);
    expect(find.text('看看当地实景'), findsOneWidget);
    expect(find.text('小红书'), findsOneWidget);
    expect(find.text('抖音'), findsOneWidget);
    expect(find.text('哔哩哔哩'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('TikTok'), findsOneWidget);
    expect(find.text('YouTube'), findsOneWidget);
    expect(find.text('搜索“武功山 徒步”'), findsWidgets);
    expect(find.text('话题 #wugongshan'), findsOneWidget);

    final List<String> order = <String>[
      'xiaohongshu',
      'douyin',
      'bilibili',
      'instagram',
      'tiktok',
      'youtube',
    ];
    double lastY = -1;
    for (final String id in order) {
      final double y = tester
          .getTopLeft(find.byKey(Key('social-scenery-platform-$id')))
          .dy;
      expect(y, greaterThan(lastY), reason: '$id 顺序不对');
      lastY = y;
    }
  });

  testWidgets('海外路线：海外平台在前，日本路线用日文关键词', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        socialKeywordsCatalogProvider.overrideWith((Ref ref) async => keywords),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _app(
        container,
        Center(
          child: SizedBox(
            width: 350,
            child: SocialSceneryButton(
              key: const Key('open-scenery'),
              target: jpRoute,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-scenery')));
    await tester.pumpAndSettle();

    final List<String> order = <String>[
      'instagram',
      'tiktok',
      'youtube',
      'xiaohongshu',
      'douyin',
      'bilibili',
    ];
    double lastY = -1;
    for (final String id in order) {
      final double y = tester
          .getTopLeft(find.byKey(Key('social-scenery-platform-$id')))
          .dy;
      expect(y, greaterThan(lastY), reason: '$id 顺序不对');
      lastY = y;
    }
    expect(find.text('话题 #kumanokodo'), findsOneWidget);
    expect(find.text('搜索“熊野古道 中辺路”'), findsWidgets);
    expect(find.text('搜索“熊野古道 中边路”'), findsWidgets);
  });

  testWidgets('点击平台调用启动器并带上关键词', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final List<Uri> launched = <Uri>[];
    final SocialLauncher launcher = SocialLauncher(
      isWeb: false,
      devicePlatform: SocialDevicePlatform.android,
      canLaunch: (Uri uri) async => true,
      launch: (Uri uri) async {
        launched.add(uri);
        return true;
      },
    );
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _app(
        container,
        Builder(
          builder: (BuildContext context) => GestureDetector(
            key: const Key('open-sheet'),
            behavior: HitTestBehavior.opaque,
            onTap: () => SocialScenerySheet.show(
              context,
              target: cnRoute,
              launcher: launcher,
            ),
            child: const SizedBox(width: 390, height: 844),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-sheet')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('social-scenery-platform-xiaohongshu')),
    );
    await tester.pumpAndSettle();

    expect(launched, hasLength(1));
    expect(launched.single.scheme, 'xhsdiscover');
    expect(launched.single.queryParameters['keyword'], '武功山 徒步');
  });

  testWidgets('跳转失败时复制关键词并提示', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final List<MethodCall> platformCalls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          platformCalls.add(call);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final SocialLauncher launcher = SocialLauncher(
      isWeb: false,
      devicePlatform: SocialDevicePlatform.android,
      canLaunch: (Uri uri) async => false,
      launch: (Uri uri) async => false,
    );
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _app(
        container,
        Builder(
          builder: (BuildContext context) => GestureDetector(
            key: const Key('open-sheet'),
            behavior: HitTestBehavior.opaque,
            onTap: () => SocialScenerySheet.show(
              context,
              target: cnRoute,
              launcher: launcher,
            ),
            child: const SizedBox(width: 390, height: 844),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-sheet')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('social-scenery-platform-douyin')));
    await tester.pumpAndSettle();

    final MethodCall copyCall = platformCalls.firstWhere(
      (MethodCall call) => call.method == 'Clipboard.setData',
    );
    expect((copyCall.arguments as Map<Object?, Object?>)['text'], '武功山 徒步');
  });

  testWidgets('底部复制关键词按钮复制主搜索词', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final List<MethodCall> platformCalls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          platformCalls.add(call);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _app(
        container,
        Builder(
          builder: (BuildContext context) => GestureDetector(
            key: const Key('open-sheet'),
            behavior: HitTestBehavior.opaque,
            onTap: () => SocialScenerySheet.show(context, target: cnRoute),
            child: const SizedBox(width: 390, height: 844),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-sheet')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('social-scenery-copy')));
    await tester.pumpAndSettle();

    final MethodCall copyCall = platformCalls.firstWhere(
      (MethodCall call) => call.method == 'Clipboard.setData',
    );
    expect((copyCall.arguments as Map<Object?, Object?>)['text'], '武功山 徒步');
  });
}
