import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/overlay_stage.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/shared/overlay/overlay_controller.dart';

/// 覆盖层舞台的 widget 测试：只验证帧状态机与转场数学，不依赖真实页面。
class _StageHarness extends StatefulWidget {
  const _StageHarness({
    this.reduceMotion = false,
    this.textDirection = TextDirection.ltr,
    this.drillProgress,
    this.presentedEmpty,
  });

  final bool reduceMotion;
  final TextDirection textDirection;
  final ValueNotifier<double>? drillProgress;
  final ValueNotifier<bool>? presentedEmpty;

  @override
  State<_StageHarness> createState() => _StageHarnessState();
}

class _StageHarnessState extends State<_StageHarness> {
  List<AppOverlay> layers = const <AppOverlay>[];
  AppOverlay? dismissed;

  void setLayers(List<AppOverlay> next) {
    setState(() => layers = next);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.textDirection,
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: widget.reduceMotion,
        ),
        child: OverlayStage(
          layers: layers,
          drillProgress: widget.drillProgress,
          presentedEmpty: widget.presentedEmpty,
          semanticLabelBuilder: (BuildContext context, AppOverlay overlay) =>
              'label-${overlay.runtimeType}',
          onDismissOverlay: (AppOverlay overlay) => dismissed = overlay,
          layerBuilder: (BuildContext context, AppOverlay overlay) =>
              _FakeLayer(overlay: overlay),
        ),
      ),
    );
  }
}

class _FocusHarness extends StatefulWidget {
  const _FocusHarness();

  @override
  State<_FocusHarness> createState() => _FocusHarnessState();
}

class _FocusHarnessState extends State<_FocusHarness> {
  final FocusNode trigger = FocusNode();
  List<AppOverlay> layers = const <AppOverlay>[];

  void setLayers(List<AppOverlay> next) {
    setState(() => layers = next);
  }

  @override
  void dispose() {
    trigger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 0,
              top: 0,
              width: 80,
              height: 40,
              child: Focus(focusNode: trigger, child: const SizedBox.expand()),
            ),
            Positioned.fill(
              child: OverlayStage(
                layers: layers,
                semanticLabelBuilder:
                    (BuildContext context, AppOverlay overlay) =>
                        '标题-${overlay.runtimeType}',
                layerBuilder: (BuildContext context, AppOverlay overlay) =>
                    _FakeLayer(overlay: overlay),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FakeLayer extends StatelessWidget {
  const _FakeLayer({required this.overlay});

  final AppOverlay overlay;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: ValueKey<String>('layer-${overlay.runtimeType}'),
      color: const Color(0xFFFFFFFF),
    );
  }
}

Key _layerKey(Type type) => ValueKey<String>('layer-$type');

Future<_StageHarnessState> _pumpStage(
  WidgetTester tester, {
  bool reduceMotion = false,
  TextDirection textDirection = TextDirection.ltr,
  ValueNotifier<double>? drillProgress,
  ValueNotifier<bool>? presentedEmpty,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _StageHarness(
      reduceMotion: reduceMotion,
      textDirection: textDirection,
      drillProgress: drillProgress,
      presentedEmpty: presentedEmpty,
    ),
  );
  await tester.pump();
  return tester.state<_StageHarnessState>(find.byType(_StageHarness));
}

/// 舞台的 drill 语法按平台分叉：默认用例跑 iOS/Cupertino 分支。
void _stageTest(
  String description,
  Future<void> Function(WidgetTester tester) body, {
  TargetPlatform platform = TargetPlatform.iOS,
}) {
  testWidgets(description, (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = platform;
    try {
      await body(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

FractionalTranslation _slideOf(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(FractionalTranslation),
  );
  return tester.widget<FractionalTranslation>(finder.first);
}

double _opacityOf(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(Opacity),
  );
  return tester.widget<Opacity>(finder.first).opacity;
}

bool _ignoring(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(IgnorePointer),
  );
  return tester.widget<IgnorePointer>(finder.first).ignoring;
}

bool _semanticsExcluded(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(ExcludeSemantics),
  );
  return tester.widget<ExcludeSemantics>(finder.first).excluding;
}

bool _focusExcluded(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(ExcludeFocus),
  );
  return tester.widget<ExcludeFocus>(finder.first).excluding;
}

bool _tickerEnabled(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(TickerMode),
  );
  return tester.widget<TickerMode>(finder.first).enabled;
}

double _minOpacityOf(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(Opacity),
  );
  double value = 1;
  for (final Opacity widget in tester.widgetList<Opacity>(finder)) {
    if (widget.opacity < value) value = widget.opacity;
  }
  return value;
}

double _lowerOffsetOf(WidgetTester tester, Type type) {
  final Finder finder = find.ancestor(
    of: find.byKey(_layerKey(type)),
    matching: find.byType(Transform),
  );
  final Transform transform = tester.widget<Transform>(finder.first);
  return transform.transform.storage[12];
}

double _scrimOpacity(WidgetTester tester) {
  final Finder scrim = find.byWidgetPredicate(
    (Widget w) => w is ColoredBox && w.color == DesignTokens.scrim,
  );
  final Opacity opacity = tester.widget<Opacity>(
    find.ancestor(of: scrim, matching: find.byType(Opacity)).first,
  );
  return opacity.opacity;
}

void main() {
  _stageTest('drill 入场：320ms 从右侧推入到位，首帧即可交互', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    expect(find.byType(OverlayStage), findsOneWidget);

    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();

    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsOneWidget);
    expect(_slideOf(tester, RouteDetailOverlay).translation.dx, 1);
    expect(_ignoring(tester, RouteDetailOverlay), isFalse);
    expect(_semanticsExcluded(tester, RouteDetailOverlay), isFalse);

    await tester.pump(const Duration(milliseconds: 80));
    final double mid = _slideOf(tester, RouteDetailOverlay).translation.dx;
    expect(mid, inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 240));
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      closeTo(0, 1e-6),
    );
    await tester.pump();
    expect(_tickerEnabled(tester, RouteDetailOverlay), isTrue);
    expect(tester.takeException(), isNull);
  });

  _stageTest('panel 入场：320ms 自底升起', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const DepartureConfigOverlay(routeId: 'a')]);
    await tester.pump();
    expect(_slideOf(tester, DepartureConfigOverlay).translation.dy, 1);
    await tester.pump(const Duration(milliseconds: 160));
    expect(
      _slideOf(tester, DepartureConfigOverlay).translation.dy,
      inExclusiveRange(0, 1),
    );
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(
      _slideOf(tester, DepartureConfigOverlay).translation.dy,
      closeTo(0, 1e-6),
    );
  });

  _stageTest('同帧替换：面板被全屏 drill 新层覆盖时静止到覆盖者到位后卸载', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const DepartureConfigOverlay(routeId: 'a')]);
    await tester.pumpAndSettle();
    expect(_slideOf(tester, DepartureConfigOverlay).translation.dy, 0);

    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    // 被覆盖：仍然在树上、不可交互，且不播退场。
    expect(find.byKey(_layerKey(DepartureConfigOverlay)), findsOneWidget);
    expect(_ignoring(tester, DepartureConfigOverlay), isTrue);
    expect(_semanticsExcluded(tester, DepartureConfigOverlay), isTrue);
    expect(_focusExcluded(tester, DepartureConfigOverlay), isTrue);
    expect(_tickerEnabled(tester, DepartureConfigOverlay), isFalse);

    await tester.pump(const Duration(milliseconds: 100));
    expect(_slideOf(tester, DepartureConfigOverlay).translation.dy, 0);

    // 覆盖者 320ms 到位后，被覆盖帧在 completed 回调里卸载。
    await tester.pump(const Duration(milliseconds: 223));
    await tester.pump();
    expect(find.byKey(_layerKey(DepartureConfigOverlay)), findsNothing);
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      closeTo(0, 1e-6),
    );
  });

  _stageTest('覆盖者中途退场：被覆盖帧同轮移除，不在退场时重新露出', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pumpAndSettle();

    // 同帧替换：Settings 进入，RouteDetail 从逻辑栈消失（被全屏新层覆盖）。
    harness.setLayers(<AppOverlay>[const SettingsOverlay()]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsOneWidget);
    expect(find.byKey(_layerKey(SettingsOverlay)), findsOneWidget);
    expect(_ignoring(tester, RouteDetailOverlay), isTrue);

    // 覆盖者还没到位就关闭：被覆盖帧必须同轮移除。
    harness.setLayers(const <AppOverlay>[]);
    await tester.pump();
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsNothing);
    expect(find.byKey(_layerKey(SettingsOverlay)), findsOneWidget);
    expect(_ignoring(tester, SettingsOverlay), isTrue);

    await tester.pump(const Duration(milliseconds: 261));
    await tester.pump();
    expect(find.byKey(_layerKey(SettingsOverlay)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  _stageTest('退场中再开同一层：复用同一帧，从当前位置继续', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    const RouteDetailOverlay detail = RouteDetailOverlay(routeId: 'a');
    harness.setLayers(<AppOverlay>[detail]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    harness.setLayers(const <AppOverlay>[]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final double beforeReopen = _slideOf(
      tester,
      RouteDetailOverlay,
    ).translation.dx;

    harness.setLayers(<AppOverlay>[detail]);
    await tester.pump();
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsOneWidget);
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      closeTo(beforeReopen, 1e-6),
      reason: '复活从当前值向前，不回弹到 1',
    );
    expect(_ignoring(tester, RouteDetailOverlay), isFalse);

    await tester.pump(const Duration(milliseconds: 80));
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      lessThan(beforeReopen),
    );
    await tester.pumpAndSettle();
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      closeTo(0, 1e-6),
    );
    expect(tester.takeException(), isNull);
  });

  _stageTest('同 runtimeType 的载荷替换：原位替换、不播动画', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pumpAndSettle();

    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'b')]);
    await tester.pump();
    final _FakeLayer layer = tester.widget<_FakeLayer>(
      find.byWidgetPredicate((Widget w) => w is _FakeLayer),
    );
    expect((layer.overlay as RouteDetailOverlay).routeId, 'b');
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      closeTo(0, 1e-6),
      reason: '原位替换不播入场',
    );
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  _stageTest('呈现栈顶：下层不可点且停表，关闭上层后立即恢复', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pumpAndSettle();

    harness.setLayers(<AppOverlay>[
      const RouteDetailOverlay(routeId: 'a'),
      const StoreOverlay(),
    ]);
    await tester.pumpAndSettle();

    expect(_ignoring(tester, RouteDetailOverlay), isTrue);
    expect(_semanticsExcluded(tester, RouteDetailOverlay), isTrue);
    expect(_focusExcluded(tester, RouteDetailOverlay), isTrue);
    expect(_tickerEnabled(tester, RouteDetailOverlay), isFalse);
    expect(_ignoring(tester, StoreOverlay), isFalse);
    expect(_tickerEnabled(tester, StoreOverlay), isTrue);

    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    // Store 退场首帧即不可交互；下层 RouteDetail 立即恢复。
    expect(_ignoring(tester, StoreOverlay), isTrue);
    expect(_semanticsExcluded(tester, StoreOverlay), isTrue);
    expect(_focusExcluded(tester, StoreOverlay), isTrue);
    expect(_ignoring(tester, RouteDetailOverlay), isFalse);
    expect(_semanticsExcluded(tester, RouteDetailOverlay), isFalse);
    expect(_tickerEnabled(tester, RouteDetailOverlay), isTrue);

    await tester.pump(const Duration(milliseconds: 261));
    await tester.pump();
    expect(find.byKey(_layerKey(StoreOverlay)), findsNothing);
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsOneWidget);
  });

  _stageTest('closeAll：多层同轮退场且无残留', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[
      const RouteDetailOverlay(routeId: 'a'),
      const StoreOverlay(),
    ]);
    await tester.pumpAndSettle();

    harness.setLayers(const <AppOverlay>[]);
    await tester.pump();
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsOneWidget);
    expect(find.byKey(_layerKey(StoreOverlay)), findsOneWidget);
    expect(_ignoring(tester, StoreOverlay), isTrue);

    // 舞台常驻：逻辑栈为空时仍挂在树上，退场帧仍在。
    expect(find.byType(OverlayStage), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 261));
    await tester.pump();
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsNothing);
    expect(find.byKey(_layerKey(StoreOverlay)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  _stageTest('减弱动效：无位移、只淡入，drill 120ms / panel 150ms', (
    WidgetTester tester,
  ) async {
    final _StageHarnessState harness = await _pumpStage(
      tester,
      reduceMotion: true,
    );
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    expect(
      find.ancestor(
        of: find.byKey(_layerKey(RouteDetailOverlay)),
        matching: find.byType(FractionalTranslation),
      ),
      findsNothing,
      reason: '减弱动效不做位移',
    );
    expect(_opacityOf(tester, RouteDetailOverlay), 0);

    await tester.pump(const Duration(milliseconds: 60));
    expect(_opacityOf(tester, RouteDetailOverlay), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(_opacityOf(tester, RouteDetailOverlay), 1);

    // 面板：150ms 淡入。
    harness.setLayers(<AppOverlay>[
      const RouteDetailOverlay(routeId: 'a'),
      const DepartureConfigOverlay(routeId: 'a'),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(_opacityOf(tester, DepartureConfigOverlay), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 30));
    await tester.pump();
    expect(_opacityOf(tester, DepartureConfigOverlay), 1);
    expect(tester.takeException(), isNull);
  });

  _stageTest('下钻视差：推入 Store 时下层平移 −30%，返回回到 0', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pumpAndSettle();
    expect(_lowerOffsetOf(tester, RouteDetailOverlay), closeTo(0, 1e-6));

    harness.setLayers(<AppOverlay>[
      const RouteDetailOverlay(routeId: 'a'),
      const StoreOverlay(),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    final double mid = _lowerOffsetOf(tester, RouteDetailOverlay);
    expect(mid, lessThan(0));
    expect(mid, greaterThan(-0.30 * 390));

    await tester.pumpAndSettle();
    expect(
      _lowerOffsetOf(tester, RouteDetailOverlay),
      closeTo(-0.30 * 390, 1e-3),
    );

    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));
    expect(
      _lowerOffsetOf(tester, RouteDetailOverlay),
      inExclusiveRange(-0.30 * 390, 0),
    );
    await tester.pump(const Duration(milliseconds: 140));
    await tester.pump();
    expect(_lowerOffsetOf(tester, RouteDetailOverlay), closeTo(0, 1e-3));
    expect(tester.takeException(), isNull);
  });

  _stageTest('Android FadeForwards：0.25 位移 + 淡入，下层 −0.25 淡出，450ms', (
    WidgetTester tester,
  ) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    expect(_slideOf(tester, RouteDetailOverlay).translation.dx, 0.25);
    expect(_minOpacityOf(tester, RouteDetailOverlay), 0);

    await tester.pump(const Duration(milliseconds: 112));
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      inExclusiveRange(0, 0.25),
    );
    expect(_minOpacityOf(tester, RouteDetailOverlay), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 339));
    await tester.pump();
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      closeTo(0, 1e-6),
    );
    expect(_minOpacityOf(tester, RouteDetailOverlay), closeTo(1, 1e-6));

    await tester.pumpAndSettle();
    harness.setLayers(<AppOverlay>[
      const RouteDetailOverlay(routeId: 'a'),
      const StoreOverlay(),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 225));
    expect(_minOpacityOf(tester, RouteDetailOverlay), closeTo(0, 1e-3));
    expect(_lowerOffsetOf(tester, RouteDetailOverlay), lessThan(0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }, platform: TargetPlatform.android);

  _stageTest('RTL：下钻新层从左侧进入、下层视差镜像', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(
      tester,
      textDirection: TextDirection.rtl,
    );
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    expect(_slideOf(tester, RouteDetailOverlay).translation.dx, -1);
    await tester.pumpAndSettle();

    harness.setLayers(<AppOverlay>[
      const RouteDetailOverlay(routeId: 'a'),
      const StoreOverlay(),
    ]);
    await tester.pumpAndSettle();
    expect(
      _lowerOffsetOf(tester, RouteDetailOverlay),
      closeTo(0.30 * 390, 1e-3),
    );
    expect(tester.takeException(), isNull);
  });

  _stageTest('面板遮罩：200ms 淡入且不随面板位移；退场 180ms 淡出；点击关闭', (
    WidgetTester tester,
  ) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    const DepartureConfigOverlay panel = DepartureConfigOverlay(routeId: 'a');
    harness.setLayers(<AppOverlay>[panel]);
    await tester.pump();
    expect(_scrimOpacity(tester), 0);
    expect(
      tester.getTopLeft(find.byKey(_layerKey(DepartureConfigOverlay))).dy,
      greaterThan(0),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(_scrimOpacity(tester), inExclusiveRange(0, 1));
    expect(
      tester.getTopLeft(find.byKey(_layerKey(DepartureConfigOverlay))).dy,
      greaterThan(0),
    );
    await tester.tapAt(const Offset(12, 12));
    expect(harness.dismissed, same(panel));
    expect(
      tester
          .getTopLeft(
            find.byWidgetPredicate(
              (Widget w) => w is ColoredBox && w.color == DesignTokens.scrim,
            ),
          )
          .dy,
      0,
      reason: '遮罩拆出面板容器，不随 translateY 位移',
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(_scrimOpacity(tester), closeTo(1, 1e-6));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    expect(
      _slideOf(tester, DepartureConfigOverlay).translation.dy,
      closeTo(0, 1e-6),
    );

    harness.setLayers(const <AppOverlay>[]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_scrimOpacity(tester), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 80));
    expect(_scrimOpacity(tester), closeTo(0, 1e-6));
    expect(find.byKey(_layerKey(DepartureConfigOverlay)), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 41));
    await tester.pump();
    expect(find.byKey(_layerKey(DepartureConfigOverlay)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  _stageTest('呈现态通知：drillProgress 随进出，presentedEmpty 保持到退场帧卸载', (
    WidgetTester tester,
  ) async {
    final ValueNotifier<double> drill = ValueNotifier<double>(0);
    final ValueNotifier<bool> empty = ValueNotifier<bool>(true);
    addTearDown(() {
      drill.dispose();
      empty.dispose();
    });
    final _StageHarnessState harness = await _pumpStage(
      tester,
      drillProgress: drill,
      presentedEmpty: empty,
    );
    expect(empty.value, isTrue);
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    await tester.pump();
    expect(empty.value, isFalse);
    await tester.pump(const Duration(milliseconds: 160));
    expect(drill.value, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump();
    expect(drill.value, closeTo(1, 1e-6));

    harness.setLayers(const <AppOverlay>[]);
    await tester.pump();
    expect(empty.value, isFalse, reason: '退场帧仍在舞台上');
    await tester.pump(const Duration(milliseconds: 130));
    expect(drill.value, inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 131));
    await tester.pump();
    expect(empty.value, isTrue);
    expect(drill.value, closeTo(0, 1e-6));
    expect(tester.takeException(), isNull);
  });

  _stageTest('iOS 左边缘右滑返回：跟手、未达阈值回弹、超过阈值关闭', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    const RouteDetailOverlay detail = RouteDetailOverlay(routeId: 'a');
    harness.setLayers(<AppOverlay>[detail]);
    await tester.pumpAndSettle();

    final Finder edge = find.byKey(const ValueKey<String>('overlay-edge-back'));
    expect(edge, findsOneWidget);

    // 短距离拖动：进度跟手（转场随手指右移），松手未达阈值回弹。
    final TestGesture shortDrag = await tester.startGesture(
      const Offset(8, 400),
    );
    await shortDrag.moveBy(const Offset(40, 0));
    await tester.pump();
    final double draggedDx = _slideOf(
      tester,
      RouteDetailOverlay,
    ).translation.dx;
    expect(draggedDx, inExclusiveRange(0, 1));
    await shortDrag.up();
    await tester.pumpAndSettle();
    expect(harness.dismissed, isNull);
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      closeTo(0, 1e-6),
    );

    // 超过 1/3 行程：松手触发关闭（宿主关闭该层）。
    final TestGesture longDrag = await tester.startGesture(
      const Offset(8, 400),
    );
    await longDrag.moveBy(const Offset(200, 0));
    await tester.pump();
    expect(
      _slideOf(tester, RouteDetailOverlay).translation.dx,
      greaterThan(draggedDx),
    );
    await longDrag.up();
    await tester.pump();
    expect(harness.dismissed, same(detail));
    expect(tester.takeException(), isNull);
  });

  _stageTest('Android 不启用 iOS 边缘右滑（交给系统返回键）', (WidgetTester tester) async {
    final _StageHarnessState harness = await _pumpStage(tester);
    harness.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('overlay-edge-back')),
      findsNothing,
    );
  }, platform: TargetPlatform.android);

  _stageTest('新层标 scopesRoute / namesRoute；关闭后焦点回到触发元素', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final SemanticsHandle semantics = tester.ensureSemantics();

    await tester.pumpWidget(const _FocusHarness());
    final _FocusHarnessState state = tester.state<_FocusHarnessState>(
      find.byType(_FocusHarness),
    );
    state.trigger.requestFocus();
    await tester.pump();
    expect(state.trigger.hasPrimaryFocus, isTrue);

    state.setLayers(<AppOverlay>[const RouteDetailOverlay(routeId: 'a')]);
    await tester.pump();
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is Semantics &&
            w.properties.label == '标题-RouteDetailOverlay' &&
            w.properties.scopesRoute == true &&
            w.properties.namesRoute == true,
      ),
      findsOneWidget,
    );
    await tester.pumpAndSettle();

    state.setLayers(const <AppOverlay>[]);
    await tester.pump();
    expect(state.trigger.hasPrimaryFocus, isTrue);
    await tester.pump(const Duration(milliseconds: 261));
    await tester.pump();
    expect(find.byKey(_layerKey(RouteDetailOverlay)), findsNothing);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });
}
