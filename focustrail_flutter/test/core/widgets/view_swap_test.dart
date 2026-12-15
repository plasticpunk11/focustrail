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
}
