import 'package:flutter/widgets.dart';

import '../../../../core/theme/text_styles.dart';

/// 成就页专属暖色板。
///
/// 刻意不复用全局 `DesignTokens`：成就页是「实体手帐」观感，
/// 深色模式下也保持浅色纸张（决策见 docs/achievement-passport-redesign-execution-plan.md §1）。
abstract final class PassportPalette {
  static const Color canvas = Color(0xFFF7F5F0);
  static const Color ink = Color(0xFF1F2924);
  static const Color inkSecondary = Color(0xFF55544D);
  static const Color inkMuted = Color(0xFF6A6459);
  static const Color accent = Color(0xFFC83E37);
  static const Color hairline = Color(0xFFD7D1C3);
  static const Color paperSurface = Color(0xFFFCFBF7);
  static const Color stickyYellow = Color(0xFFF8E27A);
  static const Color deepGreen = Color(0xFF395A4F);
  static const Color deepBlue = Color(0xFF2B4C65);
  static const Color ochre = Color(0xFFC79238);
  static const Color rust = Color(0xFF9E5B24);

  /// 纸页/卡片投影：`#1F2924` 18%。
  static const Color tornNoteShadow = Color(0x2E1F2924);

  /// 详情遮罩：`#181B18` 45%。
  static const Color scrim = Color(0x73181B18);

  /// 锁定文字。
  static const Color lockedInk = Color(0xFF6C6961);
}

/// 成就页纸张纹理（6 种，均不含深色变体）。
enum PassportPaperStyle {
  kraftDots,
  creamDots,
  mintDots,
  linenGrid,
  sageMatte,
  newsprint,
}

/// 成就页字体族：手写批注 / 文学宋体 / 数字与正文。
abstract final class PassportFonts {
  static const String literary = 'PlayfairDisplay';
  static const String handwriting = 'MaShanZheng';
  static const String sans = AppFonts.sans;
}

/// 纸张绘制参数：底色的点阵/网格/渐变按 CSS 真源换算成 Flutter 像素值。
class PassportPaperSpec {
  const PassportPaperSpec({
    required this.background,
    this.dotColor,
    this.dotRadius = 0,
    this.dotSpacing = 16,
    this.gridColor,
    this.gridSpacing = 0,
    this.gridWidth = 1,
    this.verticalGradient,
  });

  final Color background;
  final Color? dotColor;
  final double dotRadius;
  final double dotSpacing;
  final Color? gridColor;
  final double gridSpacing;
  final double gridWidth;

  /// 报纸纹叠加的竖向渐变（自上而下）。
  final List<Color>? verticalGradient;
}

PassportPaperSpec passportPaperSpec(PassportPaperStyle style) =>
    switch (style) {
      PassportPaperStyle.kraftDots => const PassportPaperSpec(
        background: Color(0xFFEFE5D4),
        dotColor: Color(0x407D6041),
        dotRadius: 1.15,
      ),
      PassportPaperStyle.creamDots => const PassportPaperSpec(
        background: Color(0xFFFAF6EE),
        dotColor: Color(0x47A69276),
        dotRadius: 1.15,
      ),
      PassportPaperStyle.mintDots => const PassportPaperSpec(
        background: Color(0xFFF1F6F2),
        dotColor: Color(0x47748A80),
        dotRadius: 1.15,
      ),
      PassportPaperStyle.linenGrid => const PassportPaperSpec(
        background: Color(0xFFFCFBF8),
        gridColor: Color(0x24A09B90),
        gridSpacing: 18,
      ),
      PassportPaperStyle.sageMatte => const PassportPaperSpec(
        background: Color(0xFFE6ECE7),
        gridColor: Color(0x17546C5F),
        gridSpacing: 24,
      ),
      PassportPaperStyle.newsprint => const PassportPaperSpec(
        background: Color(0xFFF6F3EC),
        dotColor: Color(0x14786E60),
        dotRadius: 0.8,
        dotSpacing: 10,
        verticalGradient: <Color>[Color(0x59FFFFFF), Color(0x40E8E0D2)],
      ),
    };
