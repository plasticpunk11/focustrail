import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/view_swap.dart';

class _Harness extends StatefulWidget {
  const _Harness({this.disableAnimations = false});

  final bool disableAnimations;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  int _index = 0;

  void select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: widget.disableAnimations),
        child: Center(
          child: ViewSwap(child: Text('v$_index', key: ValueKey<int>(_index))),
        ),
      ),
    );
  }
}

class _DirectionalHarness extends StatefulWidget {
  const _DirectionalHarness({this.disableAnimations = false});

  final bool disableAnimations;

  @override
  State<_DirectionalHarness> createState() => _DirectionalHarnessState();
}

class _DirectionalHarnessState extends State<_DirectionalHarness> {
  int _index = 0;
  int _direction = 1;

  void select(int index) {
    setState(() {
      _direction = index - _index;
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: widget.disableAnimations),
        child: Center(
          child: SizedBox(
            width: 240,
            height: 120,
            child: DirectionalViewSwap(
              direction: _direction,
              child: SizedBox.expand(
                key: ValueKey<int>(_index),
                child: Text('d$_index'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

double _dxOf(WidgetTester tester, String text) {
  final Transform transform = tester.widget<Transform>(
    find.ancestor(of: find.text(text), matching: find.byType(Transform)).first,
  );
  return transform.transform.storage[12];
}

double _opacityOf(WidgetTester tester, String text) {
  final Opacity opacity = tester.widget<Opacity>(
    find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
  );
  return opacity.opacity;
}

void main() {
  testWidgets('旧内容先退、新内容淡入，不阻塞下一帧', (WidgetTester tester) async {
    await tester.pumpWidget(const _Harness());
    final _HarnessState harness = tester.state<_HarnessState>(
      find.byType(_Harness),
    );

    harness.select(1);
    await tester.pump();
    expect(find.text('v1'), findsOneWidget);
    expect(find.text('v0'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 50));
    final FadeTransition fade = tester.widget<FadeTransition>(
      find
          .ancestor(of: find.text('v1'), matching: find.byType(FadeTransition))
          .first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(find.text('v1'), findsOneWidget);
    expect(find.text('v0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('减弱动效时立即切换，不做位移', (WidgetTester tester) async {
    await tester.pumpWidget(const _Harness(disableAnimations: true));
    final _HarnessState harness = tester.state<_HarnessState>(
      find.byType(_Harness),
    );

    harness.select(1);
    await tester.pump();
    expect(find.text('v0'), findsNothing);
    expect(find.text('v1'), findsOneWidget);
    final Offset settled = tester.getTopLeft(find.text('v1'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.getTopLeft(find.text('v1')), settled);
  });

  testWidgets('方向化切换：新内容从 +12dp 进入，旧内容向 -4dp 退出', (WidgetTester tester) async {
    await tester.pumpWidget(const _DirectionalHarness());
    final _DirectionalHarnessState harness = tester
        .state<_DirectionalHarnessState>(find.byType(_DirectionalHarness));
    harness.select(1);
    await tester.pump();
    expect(_dxOf(tester, 'd1'), closeTo(12, 1e-6));
    expect(_opacityOf(tester, 'd1'), 0);
    expect(_dxOf(tester, 'd0'), closeTo(0, 1e-6));
    expect(_opacityOf(tester, 'd0'), 1);

    await tester.pump(const Duration(milliseconds: 50));
    expect(_dxOf(tester, 'd1'), inExclusiveRange(0, 12));
    expect(_opacityOf(tester, 'd1'), inExclusiveRange(0, 1));
    expect(_dxOf(tester, 'd0'), inExclusiveRange(-4, 0));

    await tester.pump(const Duration(milliseconds: 55));
    expect(find.text('d0'), findsNothing);
    expect(find.text('d1'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(_dxOf(tester, 'd1'), closeTo(0, 1e-6));
    expect(_opacityOf(tester, 'd1'), closeTo(1, 1e-6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('方向化切换：最多保留两层，第 3 次切换丢弃最旧', (WidgetTester tester) async {
    await tester.pumpWidget(const _DirectionalHarness());
    final _DirectionalHarnessState harness = tester
        .state<_DirectionalHarnessState>(find.byType(_DirectionalHarness));
    harness.select(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    harness.select(0);
    await tester.pump();
    expect(find.text('d1'), findsOneWidget);
    expect(find.text('d0'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    harness.select(1);
    await tester.pump();
    expect(find.text('d1'), findsOneWidget);
    expect(find.text('d0'), findsOneWidget);
    expect(find.byType(Text), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('方向化切换：减弱动效只做 100ms 淡入、无位移', (WidgetTester tester) async {
    await tester.pumpWidget(const _DirectionalHarness(disableAnimations: true));
    final _DirectionalHarnessState harness = tester
        .state<_DirectionalHarnessState>(find.byType(_DirectionalHarness));
    harness.select(1);
    await tester.pump();
    expect(find.text('d0'), findsNothing);
    expect(_opacityOf(tester, 'd1'), 0);
    expect(_dxOf(tester, 'd1'), 0);
    final FractionalTranslation slide = tester.widget<FractionalTranslation>(
      find
          .ancestor(
            of: find.text('d1'),
            matching: find.byType(FractionalTranslation),
          )
          .first,
    );
    expect(slide.translation, Offset.zero);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_opacityOf(tester, 'd1'), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(_opacityOf(tester, 'd1'), closeTo(1, 1e-6));
    expect(tester.takeException(), isNull);
  });
}
