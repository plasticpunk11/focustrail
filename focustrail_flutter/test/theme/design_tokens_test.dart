import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DesignTokens 与 index.css 对齐', () {
    test('浅色主题 9 个变量数值一致', () {
      expect(DesignTokens.light.bgCanvas, const Color(0xFFF6F6F4));
      expect(DesignTokens.light.bgSurface, const Color(0xFFFFFFFF));
      expect(DesignTokens.light.bgElevated, const Color(0xFFECECE8));
      expect(DesignTokens.light.inkPrimary, const Color(0xFF111112));
      expect(DesignTokens.light.inkSecondary, const Color(0xFF5C5C62));
      expect(DesignTokens.light.inkMuted, const Color(0xFF6E6E76));
      expect(
        DesignTokens.light.hairline,
        const Color.fromRGBO(17, 17, 18, 0.1),
      );
      expect(DesignTokens.light.ctaBg, const Color(0xFF141416));
      expect(DesignTokens.light.ctaInk, const Color(0xFFF8F8F6));
    });

    test('深色主题 9 个变量数值一致', () {
      expect(DesignTokens.dark.bgCanvas, const Color(0xFF0A0A0B));
      expect(DesignTokens.dark.bgSurface, const Color(0xFF131315));
      expect(DesignTokens.dark.bgElevated, const Color(0xFF1C1C20));
      expect(DesignTokens.dark.inkPrimary, const Color(0xFFF5F5F3));
      expect(DesignTokens.dark.inkSecondary, const Color(0xFFA1A1A8));
      expect(DesignTokens.dark.inkMuted, const Color(0xFF6E6E76));
      expect(
        DesignTokens.dark.hairline,
        const Color.fromRGBO(255, 255, 255, 0.1),
      );
      expect(DesignTokens.dark.ctaBg, const Color(0xFFF5F5F3));
      expect(DesignTokens.dark.ctaInk, const Color(0xFF0A0A0B));
    });

    test('token 名称与顺序固定为 9 项', () {
      expect(DesignTokens.tokenOrder, hasLength(9));
      expect(DesignTokens.light.byName.keys.toList(), DesignTokens.tokenOrder);
      expect(DesignTokens.dark.byName.keys.toList(), DesignTokens.tokenOrder);
    });

    test('hairline 为 10% alpha', () {
      expect(DesignTokens.light.hairline.a, closeTo(0.1, 0.01));
      expect(DesignTokens.dark.hairline.a, closeTo(0.1, 0.01));
    });
  });
}
