import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/tab_branch_container.dart';

/// 记录各页面 initState 次数：用于确认切 Tab 不会重建分支。
final Map<int, int> _builds = <int, int>{};

class _Page extends StatefulWidget {
  const _Page(this.index);

  final int index;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  @override
  void initState() {
    super.initState();
    _builds.update(widget.index, (int value) => value + 1, ifAbsent: () => 1);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Center(
        child: Text(
          'page-${widget.index}',
          key: ValueKey<String>('page-${widget.index}'),
        ),
      ),
    );
  }
}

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
        data: MediaQueryData(
          size: const Size(390, 844),
          disableAnimations: widget.disableAnimations,
        ),
        child: SizedBox(
          width: 390,
          height: 844,
          child: TabBranchContainer(
            currentIndex: _index,
            children: const <Widget>[_Page(0), _Page(1), _Page(2)],
          ),
        ),
      ),
    );
  }
}

Future<_HarnessState> _pumpHarness(
  WidgetTester tester, {
  bool disableAnimations = false,
}) async {
  _builds.clear();
  await tester.pumpWidget(_Harness(disableAnimations: disableAnimations));
  await tester.pumpAndSettle();
  return tester.state<_HarnessState>(find.byType(_Harness));
}

double _opacityOf(WidgetTester tester, int index) {
  final Finder fade = find.ancestor(
    of: find.byKey(ValueKey<String>('page-$index')),
    matching: find.byType(FadeTransition),
  );
  return tester.widget<FadeTransition>(fade.first).opacity.value;
}

void main() {
  testWidgets('切 Tab 揭示式淡出：新页立即不透明就位，旧页 180ms 上层淡出且不位移', (
    WidgetTester tester,
  ) async {
    final _HarnessState harness = await _pumpHarness(tester);
    expect(find.byKey(const ValueKey<String>('page-1')), findsNothing);

    harness.select(1);
    await tester.pump();

    // 新页第一帧就在场且已不透明；旧页作为上层残影仍完全覆盖。
    expect(find.byKey(const ValueKey<String>('page-0')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('page-1')), findsOneWidget);
    expect(_opacityOf(tester, 1), 1);
    expect(_opacityOf(tester, 0), 1);
    final double startDx = tester
        .getTopLeft(find.byKey(const ValueKey<String>('page-1')))
        .dx;
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('page-0'))).dx,
      startDx,
    );

    await tester.pump(const Duration(milliseconds: 90));
    final double oldOpacity = _opacityOf(tester, 0);
    expect(oldOpacity, inExclusiveRange(0, 1));
    expect(_opacityOf(tester, 1), 1);
    // 合成不透明度恒为 1：新页置底不透明，旧页只在上层淡出。
    final double composite = 1 - (1 - oldOpacity) * (1 - _opacityOf(tester, 1));
    expect(composite, 1);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('page-1'))).dx,
      startDx,
    );

    // 180ms 内旧页残影还在；之后退出绘制。
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byKey(const ValueKey<String>('page-0')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('page-0')), findsNothing);
    expect(_opacityOf(tester, 1), 1);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('page-1'))).dx,
      startDx,
      reason: 'Tab 是同级跳转，内容不做横向位移',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('向左切同样不位移', (WidgetTester tester) async {
    final _HarnessState harness = await _pumpHarness(tester);
    harness.select(2);
    await tester.pumpAndSettle();

    harness.select(0);
    await tester.pump();
    final double startDx = tester
        .getTopLeft(find.byKey(const ValueKey<String>('page-0')))
        .dx;
    await tester.pump(const Duration(milliseconds: 80));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('page-0'))).dx,
      startDx,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('page-0'))).dx,
      startDx,
    );
  });

  testWidgets('快速连续切换以最后一次为准且不叠加', (WidgetTester tester) async {
    final _HarnessState harness = await _pumpHarness(tester);

    harness.select(1);
    await tester.pump(const Duration(milliseconds: 70));
    harness.select(2);
    await tester.pump(const Duration(milliseconds: 70));
    harness.select(0);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('page-0')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('page-1')), findsNothing);
    expect(find.byKey(const ValueKey<String>('page-2')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('分支只构建一次：来回切换不丢状态', (WidgetTester tester) async {
    final _HarnessState harness = await _pumpHarness(tester);
    expect(_builds[0], 1);

    harness.select(1);
    await tester.pumpAndSettle();
    harness.select(0);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('page-0')), findsOneWidget);
    expect(_builds[0], 1, reason: '返回原 Tab 不应重建页面');
    expect(_builds[1], 1);
  });

  testWidgets('减弱动效时 120ms 淡出、新页立即不透明且不位移', (WidgetTester tester) async {
    final _HarnessState harness = await _pumpHarness(
      tester,
      disableAnimations: true,
    );

    harness.select(1);
    await tester.pump();

    expect(_opacityOf(tester, 1), 1);
    expect(find.byKey(const ValueKey<String>('page-0')), findsOneWidget);
    final double left = tester
        .getTopLeft(find.byKey(const ValueKey<String>('page-1')))
        .dx;
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('page-0')), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('page-1'))).dx,
      left,
    );
    expect(tester.takeException(), isNull);
  });
}
