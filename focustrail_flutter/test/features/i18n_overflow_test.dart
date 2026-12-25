import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focustrail_flutter/core/l10n/app_locale_pref.dart';

import '../helpers/app_harness.dart';

/// P5-5：ja 文案 + 字体放大下的溢出巡检。
///
/// 日文字形更宽、假名与汉字混排更容易撑破固定高度容器，故在 1.3× 与 2.0×
/// 两档放大下走一遍四个主 Tab：任何 RenderFlex/文本溢出都会作为未捕获异常
/// 让本用例失败（Flutter 测试框架把布局 overflow 记为错误）。
///
/// 不用 `pumpAndSettle`：cozyroom 场景有常驻动画，settle 永不收敛；改用固定
/// 帧推进，并在结束前卸载整棵树清掉场景定时器。
void main() {
  const List<String> tabs = <String>['home', 'explore', 'archive', 'journal'];

  const Map<String, AppLocalePref> locales = <String, AppLocalePref>{
    'ja': AppLocalePref.ja,
    'zh': AppLocalePref.zh,
  };

  for (final MapEntry<String, AppLocalePref> locale in locales.entries) {
    for (final double scale in <double>[1.3, 2.0]) {
      testWidgets('${locale.key} ×$scale 四 Tab 无溢出', (
        WidgetTester tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final AppHarness harness = await pumpSeededApp(
          tester,
          size: const Size(390, 844),
          locale: locale.value,
        );

        for (final String tab in tabs) {
          await tester.tap(find.byKey(ValueKey<String>('nav-tab-$tab')));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));
          expect(
            tester.takeException(),
            isNull,
            reason: '${locale.key} ${scale}x 在 Tab「$tab」出现布局异常',
          );
        }

        await tester.pumpWidget(const SizedBox.shrink());
        // drift 在关闭查询流时会排一个零延时 Timer；在用例内释放容器并推进
        // 一帧，避免 teardown 之后被判定「仍有 Timer 未清理」。
        harness.container.dispose();
        await tester.pump(const Duration(milliseconds: 10));
      }, timeout: const Timeout(Duration(seconds: 120)));
    }
  }
}
