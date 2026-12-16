import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/onboarding_host.dart';

class _HostHarness extends StatefulWidget {
  const _HostHarness({
    this.initialVisible = true,
    this.disableAnimations = false,
  });

  final bool initialVisible;
  final bool disableAnimations;

  @override
  State<_HostHarness> createState() => _HostHarnessState();
}

class _HostHarnessState extends State<_HostHarness> {
  late bool _visible = widget.initialVisible;
  bool _animateIn = false;

  void setVisible(bool value, {bool animateIn = false}) {
    setState(() {
      _visible = value;
      _animateIn = animateIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: widget.disableAnimations),
        child: OnboardingHost(
          visible: _visible,
          animateIn: _animateIn,
          child: const Text('onboarding-body'),
        ),
      ),
    );
  }
}

double _fadeOpacity(WidgetTester tester) {
  final FadeTransition fade = tester.widget<FadeTransition>(
    find.byType(FadeTransition),
  );
  return fade.opacity.value;
}

void main() {
  testWidgets('冷启动直接落位；完成 / 跳过时 240ms 淡出后卸载', (WidgetTester tester) async {
    await tester.pumpWidget(const _HostHarness());
    expect(find.text('onboarding-body'), findsOneWidget);
    expect(_fadeOpacity(tester), 1);

    final _HostHarnessState harness = tester.state<_HostHarnessState>(
      find.byType(_HostHarness),
    );
    harness.setVisible(false);
    await tester.pump();
    expect(find.text('onboarding-body'), findsOneWidget);
    expect(_fadeOpacity(tester), 1);

    await tester.pump(const Duration(milliseconds: 120));
    expect(_fadeOpacity(tester), inExclusiveRange(0, 1));
    expect(find.text('onboarding-body'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 121));
    await tester.pump();
    expect(find.text('onboarding-body'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('回放打开时同值淡入', (WidgetTester tester) async {
    await tester.pumpWidget(const _HostHarness(initialVisible: false));
    expect(find.text('onboarding-body'), findsNothing);

    final _HostHarnessState harness = tester.state<_HostHarnessState>(
      find.byType(_HostHarness),
    );
    harness.setVisible(true, animateIn: true);
    await tester.pump();
    expect(find.text('onboarding-body'), findsOneWidget);
    expect(_fadeOpacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 120));
    expect(_fadeOpacity(tester), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 121));
    await tester.pump();
    expect(_fadeOpacity(tester), 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('减弱动效：关闭直接卸载，回放直接落位', (WidgetTester tester) async {
    await tester.pumpWidget(const _HostHarness(disableAnimations: true));
    final _HostHarnessState harness = tester.state<_HostHarnessState>(
      find.byType(_HostHarness),
    );
    harness.setVisible(false);
    await tester.pump();
    expect(find.text('onboarding-body'), findsNothing);

    harness.setVisible(true, animateIn: true);
    await tester.pump();
    expect(find.text('onboarding-body'), findsOneWidget);
    expect(_fadeOpacity(tester), 1);
    expect(tester.takeException(), isNull);
  });
}
