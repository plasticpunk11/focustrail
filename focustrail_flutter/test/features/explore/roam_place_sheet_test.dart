import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/data/providers.dart';
import 'package:focustrail_flutter/domain/models/enums.dart';
import 'package:focustrail_flutter/domain/models/roam_catalog.dart';
import 'package:focustrail_flutter/domain/models/roam_graph.dart';
import 'package:focustrail_flutter/domain/models/roam_place.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/roam_place_sheet.dart';
import 'package:focustrail_flutter/l10n/generated/app_localizations.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../support/roam_fixtures.dart';

RoamCatalog _realCatalog() {
  final List<RoamPlace> places = loadRoamPlacesFromDisk();
  return RoamCatalog(
    places: places,
    graphs: <String, RoamGraph>{
      for (final RoamPlace place in places)
        place.id: loadRoamGraphFromDisk(place),
    },
  );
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

  testWidgets('地点卡：简介/标签/最佳时段/时长与计时模式/开始漫游', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final RoamCatalog catalog = _realCatalog();
    final RoamPlace paris = catalog.placeById('paris')!;
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => catalog),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _app(
        container,
        Builder(
          builder: (BuildContext context) => GestureDetector(
            key: const Key('open-roam-sheet'),
            behavior: HitTestBehavior.opaque,
            onTap: () => RoamPlaceSheet.show(context, place: paris),
            child: const SizedBox(width: 390, height: 844),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-roam-sheet')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('roam-place-sheet-name')), findsOneWidget);
    expect(find.text('巴黎'), findsWidgets);
    expect(find.text('Paris · 玛黑区 · 塞纳河左岸'), findsOneWidget);
    expect(find.textContaining('沿着玛黑区'), findsOneWidget);
    expect(find.text('咖啡'), findsOneWidget);
    expect(find.text('书店'), findsOneWidget);
    expect(find.text('最佳时段：清晨或傍晚'), findsOneWidget);
    expect(find.text('15 分钟'), findsOneWidget);
    expect(find.text('目标里程约 1.8 km'), findsOneWidget);
    expect(find.byKey(const Key('roam-duration-scrubber')), findsOneWidget);

    // 正计时：90 分钟上限，目标里程 10.8 km。
    await tester.tap(find.text('正计时'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roam-countup-cap')), findsOneWidget);
    expect(find.text('90 分钟'), findsOneWidget);
    expect(find.text('目标里程约 10.8 km'), findsOneWidget);
    expect(find.byKey(const Key('roam-duration-scrubber')), findsNothing);

    // 番茄：10–60 分钟，默认 25 分钟 → 3.0 km。
    await tester.tap(find.text('番茄'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roam-pomo-scrubber')), findsOneWidget);
    expect(find.text('25 分钟'), findsOneWidget);
    expect(find.text('目标里程约 3.0 km'), findsOneWidget);

    // 倒计时：拖动标尺 3 格（15 → 30 分钟）。
    await tester.tap(find.text('倒计时'));
    await tester.pumpAndSettle();
    final Offset rulerStart =
        tester.getTopLeft(find.byKey(const Key('roam-duration-ruler'))) +
        const Offset(60, 30);
    await tester.dragFrom(rulerStart, const Offset(-48, 0));
    await tester.pumpAndSettle();
    expect(find.text('30 分钟'), findsOneWidget);
    expect(find.text('目标里程约 3.6 km'), findsOneWidget);

    // 开始漫游：关闭地点卡并打开漫游出发配置（携带所选时长/模式）。
    await tester.tap(find.byKey(const Key('roam-place-start')));
    await tester.pumpAndSettle();
    final AppOverlay? top = container.read(overlayControllerProvider).top;
    expect(top, isA<RoamDepartureConfigOverlay>());
    final RoamDepartureConfigOverlay overlay =
        top! as RoamDepartureConfigOverlay;
    expect(overlay.placeId, 'paris');
    expect(overlay.initialDurationMinutes, 30);
    expect(overlay.initialTimerMode, TimerMode.countdown);
  });

  testWidgets('地点卡：关闭按钮关闭抽屉且不打开出发配置', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final RoamCatalog catalog = _realCatalog();
    final RoamPlace kyoto = catalog.placeById('kyoto')!;
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        roamCatalogProvider.overrideWith((Ref ref) async => catalog),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _app(
        container,
        Builder(
          builder: (BuildContext context) => GestureDetector(
            key: const Key('open-roam-sheet'),
            behavior: HitTestBehavior.opaque,
            onTap: () => RoamPlaceSheet.show(context, place: kyoto),
            child: const SizedBox(width: 390, height: 844),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open-roam-sheet')));
    await tester.pumpAndSettle();
    expect(find.text('京都'), findsWidgets);
    expect(find.text('Kyoto · 祇园 · 东山'), findsOneWidget);

    await tester.tap(find.byKey(const Key('roam-place-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('roam-place-sheet-name')), findsNothing);
    expect(container.read(overlayControllerProvider).isEmpty, isTrue);
  });
}
