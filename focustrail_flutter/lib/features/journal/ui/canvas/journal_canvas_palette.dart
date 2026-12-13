import 'dart:ui';

import 'package:flutter/painting.dart' show HSLColor;

import '../../../../domain/models/journal_models.dart';

/// 旅记画布黑白灰明亮 token（D4：源 wandernote 彩色装饰统一重映射为黑白灰；
/// 纸张质感层级、照片内容色彩、手写字体保留）。
abstract final class JournalCanvasPalette {
  /// `#RRGGBB` / `#AARRGGBB` 字符串 → Color（模板生成的颜色字符串统一入口）。
  static Color parseHex(String hex) {
    final String body = hex.replaceFirst('#', '').trim();
    final int value = int.parse(body.length == 6 ? 'FF$body' : body, radix: 16);
    return Color(value);
  }

  static bool isDarkPaper(JournalPaperStyle style) =>
      style == JournalPaperStyle.darkFilm ||
      style == JournalPaperStyle.cyanotypeStar;

  static Color inkPrimary(JournalPaperStyle style) =>
      isDarkPaper(style) ? const Color(0xFFF2EFE8) : const Color(0xFF1E201D);

  static Color inkSecondary(JournalPaperStyle style) =>
      isDarkPaper(style) ? const Color(0xFFB7B5AD) : const Color(0xFF6A6962);

  /// 源为朱红 #C83E37，D4 重映射：亮纸用黑、暗房纸用暖灰。
  static Color inkAccent(JournalPaperStyle style) =>
      isDarkPaper(style) ? const Color(0xFFB8B4A8) : const Color(0xFF1C1D1B);

  static Color ruleLine(JournalPaperStyle style) =>
      isDarkPaper(style) ? const Color(0x2EF2EFE8) : const Color(0x241E201D);

  /// 装饰色运行时重映射：饱和度压至近灰、明度收敛（模板生成的彩色字符串统一走此口）。
  static Color remapDecorative(Color c) {
    final HSLColor hsl = HSLColor.fromColor(c);
    return hsl
        .withSaturation(hsl.saturation * 0.08)
        .withLightness(hsl.lightness.clamp(0.16, 0.86))
        .toColor();
  }

  /// 胶带（纹理图案保留、底色灰化）。
  static Color tapeBase(JournalTapeStyle style) => switch (style) {
    JournalTapeStyle.yellowDots => const Color(0xF0DCD6C8),
    JournalTapeStyle.blueStripes => const Color(0xF0CFD3D4),
    JournalTapeStyle.sageKraft => const Color(0xF0C9CCC6),
    JournalTapeStyle.crimsonGingham => const Color(0xF0D8CFC9),
  };

  /// 便签底（tone 灰化）。
  static Color stickyBg(JournalStickyTone tone) => switch (tone) {
    JournalStickyTone.yellow => const Color(0xFFF1EFE0),
    JournalStickyTone.mint => const Color(0xFFE8EAE7),
    JournalStickyTone.cream => const Color(0xFFF4F1E8),
  };
}

/// 纸底参数（index.css:26-103 逐条直译，配色经黑白灰重映射）。
class JournalPaperSpec {
  const JournalPaperSpec({
    required this.background,
    this.dotRadius = 0,
    this.dotSpacing = 0,
    this.dotColor = const Color(0x00000000),
    this.gridSpacing = 0,
    this.gridColor = const Color(0x00000000),
    this.starRadius = 0,
    this.starSpacing = 0,
    this.starOffset = Offset.zero,
    this.starColor = const Color(0x00000000),
    this.verticalGradient,
    this.lightBlob1,
    this.lightBlob2,
    this.letterLineHeight = 0,
    this.letterLineColor = const Color(0x00000000),
  });

  final Color background;
  final double dotRadius;
  final double dotSpacing;
  final Color dotColor;
  final double gridSpacing;
  final Color gridColor;
  final double starRadius;
  final double starSpacing;
  final Offset starOffset;
  final Color starColor;
  final List<Color>? verticalGradient;
  final (Offset, double, Color)? lightBlob1;
  final (Offset, double, Color)? lightBlob2;
  final double letterLineHeight;
  final Color letterLineColor;
}

/// 10 纸底参数表（源 CSS 渐变参数逐条照抄，仅色相灰化）。
JournalPaperSpec journalPaperSpec(JournalPaperStyle style) {
  switch (style) {
    case JournalPaperStyle.mintDots:
      return const JournalPaperSpec(
        background: Color(0xFFF2F2F0),
        dotRadius: 1.15,
        dotSpacing: 16,
        dotColor: Color(0x477A7A76),
      );
    case JournalPaperStyle.creamDots:
      return const JournalPaperSpec(
        background: Color(0xFFF6F4EE),
        dotRadius: 1.15,
        dotSpacing: 16,
        dotColor: Color(0x47A0917A),
      );
    case JournalPaperStyle.kraftDots:
      return const JournalPaperSpec(
        background: Color(0xFFEEEAE2),
        dotRadius: 1.15,
        dotSpacing: 16,
        dotColor: Color(0x4070716C),
      );
    case JournalPaperStyle.linenGrid:
      return const JournalPaperSpec(
        background: Color(0xFFFCFBF8),
        gridSpacing: 18,
        gridColor: Color(0x24A09B90),
      );
    case JournalPaperStyle.darkFilm:
      return const JournalPaperSpec(
        background: Color(0xFF212423),
        dotRadius: 1,
        dotSpacing: 20,
        dotColor: Color(0x0FFFFFFF),
        verticalGradient: <Color>[Color(0x06FFFFFF), Color(0x2E000000)],
      );
    case JournalPaperStyle.sageMatte:
      return const JournalPaperSpec(
        background: Color(0xFFE9EAE7),
        gridSpacing: 24,
        gridColor: Color(0x17545450),
      );
    case JournalPaperStyle.newsprint:
      return const JournalPaperSpec(
        background: Color(0xFFF5F3EE),
        dotRadius: 0.8,
        dotSpacing: 10,
        dotColor: Color(0x14787470),
        verticalGradient: <Color>[Color(0x59FFFFFF), Color(0x40E4DFD5)],
      );
    case JournalPaperStyle.parchmentMap:
      return const JournalPaperSpec(
        background: Color(0xFFECE7DB),
        gridSpacing: 36,
        gridColor: Color(0x1C8A7C66),
        lightBlob1: (Offset(0.2, 0.25), 0.55, Color(0x1FA8744A)),
        lightBlob2: (Offset(0.82, 0.78), 0.50, Color(0x1A915E44)),
      );
    case JournalPaperStyle.cyanotypeStar:
      return const JournalPaperSpec(
        background: Color(0xFF2A2D31),
        dotRadius: 1,
        dotSpacing: 28,
        dotColor: Color(0x47E8E8E6),
        starRadius: 1.3,
        starSpacing: 64,
        starOffset: Offset(14, 18),
        starColor: Color(0x38C9B489),
        verticalGradient: <Color>[Color(0x40191B1E), Color(0x66101113)],
      );
    case JournalPaperStyle.sakuraLetter:
      return const JournalPaperSpec(
        background: Color(0xFFF5F0EF),
        dotRadius: 1.2,
        dotSpacing: 24,
        dotColor: Color(0x29C09892),
        letterLineHeight: 28,
        letterLineColor: Color(0x29D08686),
      );
  }
}
