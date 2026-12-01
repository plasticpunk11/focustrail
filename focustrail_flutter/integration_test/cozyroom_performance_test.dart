import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/app/theme/app_shad_theme.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/features/cozyroom/scene/sprite_catalog.dart';
import 'package:focustrail_flutter/features/cozyroom/ui/cozy_room_base_view.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Android 真机性能探针：`flutter test integration_test/cozyroom_performance_test.dart
/// -d DEVICE_ID`。
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CozyRoom 首屏、idle、平移和缩放帧时序', (WidgetTester tester) async {
    final CozyRoomSpriteLoader loader = CozyRoomSpriteLoader();
    addTearDown(loader.dispose);
    final Stopwatch decodeWatch = Stopwatch()..start();
    await loader.load();
    decodeWatch.stop();
    debugPrint(
      '[cozyroom-perf] spriteDecodeMs=${decodeWatch.elapsedMilliseconds}',
    );

    await tester.pumpWidget(
      ProviderScope(
        child: ShadApp(
          theme: AppShadTheme.light,
          home: const DesignTokensScope(
            tokens: DesignTokens.light,
            child: MediaQuery(
              data: MediaQueryData(size: Size(390, 844)),
              child: CozyRoomBaseView(),
            ),
          ),
        ),
      ),
    );
    for (int i = 0; i < 50; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find
          .byKey(const ValueKey<String>('cozyroom-interactive-canvas'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(
      find.byKey(const ValueKey<String>('cozyroom-interactive-canvas')),
      findsOneWidget,
    );

    final List<double> frameMs = <double>[];
    void collect(List<FrameTiming> timings) {
      for (final FrameTiming timing in timings) {
        frameMs.add(timing.totalSpan.inMicroseconds / 1000.0);
      }
    }

    SchedulerBinding.instance.addTimingsCallback(collect);
    await Future<void>.delayed(const Duration(seconds: 2));
    await tester.pump();

    final Finder canvas = find.byKey(
      const ValueKey<String>('cozyroom-interactive-canvas'),
    );
    await tester.drag(canvas, const Offset(-90, 35));
    await tester.pump(const Duration(milliseconds: 500));

    final TestGesture left = await tester.startGesture(const Offset(140, 420));
    final TestGesture right = await tester.startGesture(const Offset(250, 420));
    await left.moveBy(const Offset(-25, 0));
    await right.moveBy(const Offset(25, 0));
    await tester.pump(const Duration(milliseconds: 500));
    await left.up();
    await right.up();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await tester.pump();
    SchedulerBinding.instance.removeTimingsCallback(collect);

    expect(frameMs, isNotEmpty);
    frameMs.sort();
    final double average =
        frameMs.reduce((double a, double b) => a + b) / frameMs.length;
    final double p95 = frameMs[(frameMs.length * 0.95).floor()];
    debugPrint(
      '[cozyroom-perf] frames=${frameMs.length} '
      'averageMs=${average.toStringAsFixed(2)} '
      'p95Ms=${p95.toStringAsFixed(2)} '
      'maxMs=${frameMs.last.toStringAsFixed(2)}',
    );
  });
}
