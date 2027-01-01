import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrail_flutter/core/theme/design_tokens.dart';
import 'package:focustrail_flutter/core/theme/glass_tokens.dart';
import 'package:focustrail_flutter/core/theme/semantic_tokens.dart';

double _channel(int value) {
  final double c = value / 255;
  return c <= 0.03928
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _luminance(Color color) {
  final int argb = color.toARGB32();
  return 0.2126 * _channel((argb >> 16) & 0xFF) +
      0.7152 * _channel((argb >> 8) & 0xFF) +
      0.0722 * _channel(argb & 0xFF);
}

double contrast(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  final double lighter = math.max(la, lb);
  final double darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

void main() {
  const AppSemanticTokens light = AppSemanticTokens.light;
  const AppSemanticTokens dark = AppSemanticTokens.dark;

  group('§3.3.2 文字 on 表面', () {
    for (final (String name, AppSemanticTokens sem)
        in <(String, AppSemanticTokens)>[('light', light), ('dark', dark)]) {
      final List<(String, Color)> surfaces = <(String, Color)>[
        ('surface.canvas', sem.surfaceCanvas),
        ('surface.default', sem.surfaceDefault),
        ('surface.raised', sem.surfaceRaised),
      ];
      final List<(String, Color)> texts = <(String, Color)>[
        ('text.primary', sem.textPrimary),
        ('text.secondary', sem.textSecondary),
        ('text.muted', sem.textMuted),
        ('status.success', sem.statusSuccess),
        ('status.warning', sem.statusWarning),
        ('status.danger', sem.statusDanger),
      ];
      for (final (String surfaceName, Color surface) in surfaces) {
        for (final (String textName, Color text) in texts) {
          test('$name $textName on $surfaceName ≥ 4.5', () {
            expect(
              contrast(text, surface),
              greaterThanOrEqualTo(4.5),
              reason: '$textName on $surfaceName',
            );
          });
        }
      }
    }
  });

  group('§3.3.2 按钮 / 状态浅底 / 叠层', () {
    for (final (String name, AppSemanticTokens sem)
        in <(String, AppSemanticTokens)>[('light', light), ('dark', dark)]) {
      test('$name 主按钮 / 危险按钮前景 ≥ 4.5', () {
        expect(
          contrast(sem.textOnCta, sem.actionPrimary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(sem.textOnDestructive, sem.actionDestructive),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(sem.textOnDestructive, sem.overlayBadge),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('$name status on statusSoft ≥ 4.5', () {
        expect(
          contrast(sem.statusSuccess, sem.statusSuccessSoft),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(sem.statusWarning, sem.statusWarningSoft),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(sem.statusDanger, sem.statusDangerSoft),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('$name text.muted on state.pressed ≥ 4.5', () {
        expect(
          contrast(sem.textMuted, sem.statePressed),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('$name 非文本：focus.ring / border.control ≥ 3', () {
        expect(
          contrast(sem.borderFocus, sem.surfaceDefault),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrast(sem.borderControl, sem.surfaceDefault),
          greaterThanOrEqualTo(3),
        );
      });
    }

    test('text.onMedia on 65% 黑遮罩（最坏亮照片）≥ 4.5', () {
      final Color masked = over(
        const Color.fromRGBO(0, 0, 0, 0.65),
        const Color(0xFFFFFFFF),
      );
      expect(contrast(light.textOnMedia, masked), greaterThanOrEqualTo(4.5));
    });
  });

  group('§3.5.3 玻璃最坏背景对比度', () {
    const Color black = Color(0xFF000000);
    const Color white = Color(0xFFFFFFFF);

    test('glass.regular light + text.primary（黑 / 白背景）', () {
      final GlassSpec spec = GlassTokens.spec(
        GlassVariant.regular,
        DesignTokens.light,
      );
      expect(
        contrast(light.textPrimary, over(spec.fill, black)),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(light.textPrimary, over(spec.fill, white)),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('glass.regular dark + text.primary（白 / 黑背景）', () {
      final GlassSpec spec = GlassTokens.spec(
        GlassVariant.regular,
        DesignTokens.dark,
      );
      expect(
        contrast(dark.textPrimary, over(spec.fill, white)),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(dark.textPrimary, over(spec.fill, black)),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('glass.thick light + primary / secondary / muted（黑背景）', () {
      final GlassSpec spec = GlassTokens.spec(
        GlassVariant.thick,
        DesignTokens.light,
      );
      final Color bg = over(spec.fill, black);
      expect(contrast(light.textPrimary, bg), greaterThanOrEqualTo(4.5));
      expect(contrast(light.textSecondary, bg), greaterThanOrEqualTo(4.5));
      expect(contrast(light.textMuted, bg), greaterThanOrEqualTo(4.5));
    });

    test('glass.thick dark + primary / secondary / muted（白背景）', () {
      final GlassSpec spec = GlassTokens.spec(
        GlassVariant.thick,
        DesignTokens.dark,
      );
      final Color bg = over(spec.fill, white);
      expect(contrast(dark.textPrimary, bg), greaterThanOrEqualTo(4.5));
      expect(contrast(dark.textSecondary, bg), greaterThanOrEqualTo(4.5));
      expect(contrast(dark.textMuted, bg), greaterThanOrEqualTo(4.5));
    });

    test('glass.clear + text.onMedia（35% 黑遮罩 over 白 / 黑背景）', () {
      final GlassSpec spec = GlassTokens.spec(
        GlassVariant.clear,
        DesignTokens.light,
      );
      final Color brightBg = over(
        spec.fill,
        over(GlassTokens.mediaScrim, white),
      );
      final Color darkBg = over(spec.fill, black);
      expect(contrast(light.textOnMedia, brightBg), greaterThanOrEqualTo(4.5));
      expect(contrast(light.textOnMedia, darkBg), greaterThanOrEqualTo(4.5));
    });

    test('token 数值与 design.md §3.5.1 一致', () {
      final GlassSpec regular = GlassTokens.spec(
        GlassVariant.regular,
        DesignTokens.light,
      );
      final GlassSpec thick = GlassTokens.spec(
        GlassVariant.thick,
        DesignTokens.dark,
      );
      final GlassSpec clear = GlassTokens.spec(
        GlassVariant.clear,
        DesignTokens.dark,
      );
      expect(regular.blurSigma, 24);
      expect(thick.blurSigma, 24);
      expect(clear.blurSigma, 12);
      expect(regular.fill.a, closeTo(0.72, 0.01));
      expect(thick.fill.a, closeTo(0.94, 0.01));
      expect(clear.fill.a, closeTo(0.44, 0.01));
      expect(regular.fallback, light.surfaceDefault);
      expect(clear.fallback, const Color(0xFF0A0A0B));
    });
  });

  group('legacy inkMuted 契约与 A2 回归', () {
    test('DesignTokens 9 项中 inkMuted 值保持不变（web CSS 契约）', () {
      expect(DesignTokens.light.inkMuted, const Color(0xFF6E6E76));
      expect(DesignTokens.dark.inkMuted, const Color(0xFF6E6E76));
    });

    test('legacy inkMuted 不达标、语义 text.muted 达标', () {
      expect(
        contrast(DesignTokens.light.inkMuted, DesignTokens.light.bgElevated),
        lessThan(4.5),
      );
      expect(
        contrast(DesignTokens.dark.inkMuted, DesignTokens.dark.bgSurface),
        lessThan(4.5),
      );
      expect(
        contrast(light.textMuted, light.surfaceRaised),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(dark.textMuted, dark.surfaceRaised),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('Passport 修正后 inkMuted / lockedInk 达标', () {
      // 与 PassportPalette 常量一致（E1 固定浅色纸）。
      const Color canvas = Color(0xFFF7F5F0);
      const Color paper = Color(0xFFFCFBF7);
      const Color inkMuted = Color(0xFF6A6459);
      const Color lockedInk = Color(0xFF6C6961);
      expect(contrast(inkMuted, canvas), greaterThanOrEqualTo(4.5));
      expect(contrast(inkMuted, paper), greaterThanOrEqualTo(4.5));
      expect(contrast(lockedInk, canvas), greaterThanOrEqualTo(4.5));
      expect(contrast(lockedInk, paper), greaterThanOrEqualTo(4.5));
    });
  });

  group('AppSemanticTokens 与 design.md 值一致', () {
    test('light / dark 关键新 token', () {
      expect(light.textMuted, const Color(0xFF66666E));
      expect(dark.textMuted, const Color(0xFF8E8E96));
      expect(light.actionDestructive, const Color(0xFFC42B32));
      expect(dark.actionDestructive, const Color(0xFFE5484D));
      expect(light.textOnDestructive, const Color(0xFFF8F8F6));
      expect(dark.textOnDestructive, const Color(0xFF0A0A0B));
      expect(light.borderControl, light.textMuted);
      expect(dark.borderControl, dark.textMuted);
      expect(light.statusSuccess, DesignTokens.light.success);
      expect(dark.statusWarning, DesignTokens.dark.warning);
      expect(light.statusDanger, DesignTokens.light.danger);
      expect(light.surfaceCanvas, DesignTokens.light.bgCanvas);
      expect(dark.surfaceDefault, DesignTokens.dark.bgSurface);
      expect(light.photoFrame, const Color(0xFFFFFFFF));
      expect(dark.photoFrame, const Color(0xFFF5F5F3));
      expect(light.photoScrim, const Color(0xFF000000));
      expect(dark.photoScrim, const Color(0xFF000000));
    });
  });
}
