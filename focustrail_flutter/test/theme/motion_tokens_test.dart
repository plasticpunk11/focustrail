import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/motion_tokens.dart';
import 'package:focustrail_flutter/core/widgets/app_pressable.dart';

void main() {
  group('MotionTokens 定值（design.md §3.8.2）', () {
    test('核心时长与 design.md 一致', () {
      expect(MotionTokens.press.inMilliseconds, 100);
      expect(MotionTokens.release.inMilliseconds, 220);
      expect(MotionTokens.segment.inMilliseconds, 160);
      expect(MotionTokens.toggle.inMilliseconds, 180);
      expect(MotionTokens.valueRoll.inMilliseconds, 180);
      expect(MotionTokens.tabOut.inMilliseconds, 180);
      expect(MotionTokens.tabContent.inMilliseconds, 180);
      expect(MotionTokens.capsule.inMilliseconds, 220);
      expect(MotionTokens.viewOut.inMilliseconds, 100);
      expect(MotionTokens.viewIn.inMilliseconds, 160);
      expect(MotionTokens.sheetIn.inMilliseconds, 320);
      expect(MotionTokens.sheetOut.inMilliseconds, 220);
      expect(MotionTokens.pagePush.inMilliseconds, 320);
      expect(MotionTokens.pagePop.inMilliseconds, 260);
      expect(MotionTokens.settle.inMilliseconds, 460);
      expect(MotionTokens.develop.inMilliseconds, 1200);
      expect(MotionTokens.grow.inMilliseconds, 1600);
      expect(MotionTokens.breathe.inMilliseconds, 2400);
      expect(MotionTokens.stickerSparkle.inMilliseconds, 800);
      expect(MotionTokens.stickerBreathe.inMilliseconds, 2400);
      expect(MotionTokens.stamp.inMilliseconds, 420);
      expect(MotionTokens.flip.inMilliseconds, 500);
      expect(MotionTokens.mapCamera.inMilliseconds, 550);
      expect(MotionTokens.mapFocus.inMilliseconds, 750);
      expect(MotionTokens.reducedFade.inMilliseconds, 120);
      expect(MotionTokens.reducedFadeSlow.inMilliseconds, 150);
    });

    test('曲线存在且为预期类型', () {
      expect(MotionTokens.easeOutStrong, isA<Cubic>());
      expect(MotionTokens.easeInOutStrong, isA<Cubic>());
      expect(MotionTokens.easeDrawer, isA<Cubic>());
      expect(MotionTokens.easePress, isA<Cubic>());
      expect(MotionTokens.easeSpring, isA<Cubic>());
      expect(MotionTokens.easeSettle, isA<Cubic>());
      expect(MotionTokens.easeStamp, isA<Cubic>());
    });
  });

  testWidgets('disableAnimations 时 adaptive 退化为 reducedFade', (tester) async {
    late Duration normal;
    late Duration reduced;
    late bool reducedFlag;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (BuildContext context) {
            normal = MotionTokens.adaptive(context, MotionTokens.sheetIn);
            reduced = MotionTokens.adaptive(
              context,
              MotionTokens.sheetIn,
              reduced: MotionTokens.reducedFadeSlow,
            );
            reducedFlag = MotionTokens.reducedMotionOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(reducedFlag, isTrue);
    expect(normal, MotionTokens.reducedFade);
    expect(reduced, MotionTokens.reducedFadeSlow);
  });

  testWidgets('正常动效下 adaptive 返回原时长', (tester) async {
    late Duration normal;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(),
        child: Builder(
          builder: (BuildContext context) {
            normal = MotionTokens.adaptive(context, MotionTokens.sheetIn);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(normal, MotionTokens.sheetIn);
  });

  testWidgets('AppPressable 使用 MotionTokens.press 且减弱动效时为 0', (tester) async {
    Future<Duration?> pumpScale({required bool disableAnimations}) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: AppPressable(
                onTap: () {},
                child: const SizedBox(width: 80, height: 40),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final AnimatedScale scale = tester.widget<AnimatedScale>(
        find.byType(AnimatedScale),
      );
      return scale.duration;
    }

    expect(await pumpScale(disableAnimations: false), MotionTokens.release);
    expect(await pumpScale(disableAnimations: true), Duration.zero);
  });
}
