import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpPressable(
    WidgetTester tester, {
    required VoidCallback onTap,
    bool enabled = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppPressable(
              onTap: onTap,
              enabled: enabled,
              semanticsLabel: 'target',
              child: const SizedBox(width: 80, height: 40),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('点击与 Enter / 小键盘 Enter / Space 都触发 onTap', (tester) async {
    int taps = 0;
    await pumpPressable(tester, onTap: () => taps += 1);

    await tester.tap(find.byType(AppPressable));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.numpadEnter,
      LogicalKeyboardKey.space,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
    }

    expect(taps, 4);
  });

  testWidgets('disabled 时不响应点击与键盘', (tester) async {
    int taps = 0;
    await pumpPressable(tester, onTap: () => taps += 1, enabled: false);

    await tester.tap(find.byType(AppPressable), warnIfMissed: false);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(taps, 0);
  });
}
