import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/widgets/app_scrubber.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget build(int value) => MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 390,
        child: AppScrubber(
          min: 0,
          max: 120,
          step: 5,
          value: value,
          valueKey: const ValueKey<String>('scrubber-value'),
          onChanged: (_) {},
        ),
      ),
    ),
  );

  testWidgets('外部改 value：标尺与数值同步（受控）', (tester) async {
    await tester.pumpWidget(build(30));
    await tester.pumpAndSettle();
    expect(
      (tester.widget<Text>(
        find.byKey(const ValueKey<String>('scrubber-value')),
      )).data,
      '0:30',
    );

    // 外部写入（预设 / 撤销 / 快照恢复）：此前只改 value 标尺不动。
    await tester.pumpWidget(build(60));
    await tester.pumpAndSettle();

    expect(
      (tester.widget<Text>(
        find.byKey(const ValueKey<String>('scrubber-value')),
      )).data,
      '1:00',
    );
    final Scrollable scrollable = tester.widget<Scrollable>(
      find.descendant(
        of: find.byType(AppScrubber),
        matching: find.byType(Scrollable),
      ),
    );
    final ScrollPosition position = scrollable.controller!.position;
    // 60 min → index 12 → 12 * tickWidth(16)。
    expect(position.pixels, closeTo(12 * 16, 0.5));
  });
}
