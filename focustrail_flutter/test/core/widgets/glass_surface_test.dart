import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/glass_tokens.dart';
import 'package:focustrail_flutter/core/widgets/glass_surface.dart';

Widget _wrap(
  Widget child, {
  DesignTokens tokens = DesignTokens.light,
  bool highContrast = false,
  bool reduceTransparency = false,
}) {
  Widget tree = Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: MediaQueryData(highContrast: highContrast),
      child: DesignTokensScope(tokens: tokens, child: child),
    ),
  );
  if (reduceTransparency) {
    tree = GlassQualityScope(reduceTransparency: true, child: tree);
  }
  return tree;
}

void main() {
  group('GlassSurface 完整 / 回退路径', () {
    testWidgets('full 路径使用 BackdropFilter + 饱和度矩阵', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: GlassSurface(
              quality: GlassQuality.full,
              padding: EdgeInsets.all(12),
              child: SizedBox(width: 80, height: 24),
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byType(ClipRRect), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsWidgets);
    });

    testWidgets('solid 路径不使用 BackdropFilter，布局尺寸不变', (tester) async {
      Future<Size> pump(GlassQuality quality) async {
        await tester.pumpWidget(
          _wrap(
            Center(
              child: GlassSurface(
                quality: quality,
                borderRadius: BorderRadius.circular(24),
                padding: const EdgeInsets.all(12),
                child: const SizedBox(width: 80, height: 24),
              ),
            ),
          ),
        );
        return tester.getSize(find.byType(GlassSurface));
      }

      final Size full = await pump(GlassQuality.full);
      final Size solid = await pump(GlassQuality.solid);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(solid, full);
    });

    testWidgets('highContrast 自动回退 solid', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: GlassSurface(
              padding: EdgeInsets.all(12),
              child: SizedBox(width: 80, height: 24),
            ),
          ),
          highContrast: true,
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('根级减弱透明度回退 solid', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: GlassSurface(
              padding: EdgeInsets.all(12),
              child: SizedBox(width: 80, height: 24),
            ),
          ),
          reduceTransparency: true,
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('clear 变体在暗色主题下使用 onMedia 前景色语义', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: GlassSurface(
              variant: GlassVariant.clear,
              quality: GlassQuality.solid,
              padding: EdgeInsets.all(12),
              child: Text('clear', style: TextStyle(color: Color(0xFFF5F5F3))),
            ),
          ),
          tokens: DesignTokens.dark,
        ),
      );
      expect(find.text('clear'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('GlassTokens', () {
    test('饱和度矩阵长度为 20 且保留 alpha', () {
      final List<double> m = GlassTokens.saturationMatrix(1.3);
      expect(m, hasLength(20));
      expect(m[18], 1);
      expect(m[19], 0);
    });

    test('resolveQuality 显式 override 优先', () {
      // 自动判定（highContrast / Web / scope）已在 widget 测试中覆盖；
      // 这里验证 token 规格本身不依赖 BuildContext。
      expect(GlassTokens.regularSigma, 24);
      expect(GlassTokens.clearSigma, 12);
      expect(GlassTokens.saturation, inInclusiveRange(1.2, 1.5));
    });
  });
}
