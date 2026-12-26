import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/features/explore/ui/widgets/explore_bubble_overlay.dart';

void main() {
  test('选中气泡：屏幕外锚点隐藏', () {
    final ExploreBubbleLayout layout = resolveExploreBubbleLayout(
      anchor: const Offset(-40, 200),
      size: const Size(390, 844),
    );
    expect(layout.visible, isFalse);
  });

  test('选中气泡：锚点靠上时翻到下方，左右贴边收敛在安全边距内', () {
    final ExploreBubbleLayout topLeft = resolveExploreBubbleLayout(
      anchor: const Offset(10, 100),
      size: const Size(390, 844),
    );
    expect(topLeft.visible, isTrue);
    expect(topLeft.tailAbove, isTrue);
    expect(topLeft.left, 16);

    final ExploreBubbleLayout middle = resolveExploreBubbleLayout(
      anchor: const Offset(195, 400),
      size: const Size(390, 844),
    );
    expect(middle.tailAbove, isFalse);
    expect(middle.top, closeTo(400 - 58 - 16, 0.001));
    expect(middle.left, closeTo(195 - 236 / 2, 0.001));
  });
}
