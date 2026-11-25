import 'package:flutter/material.dart';

import 'design_tokens.dart';

/// 打包进 assets 的字体族名（见 pubspec.yaml）。
abstract final class AppFonts {
  static const String sans = 'PlusJakartaSans';
  static const String sansCjk = 'NotoSansSC';
  static const String serif = 'PlayfairDisplay';
  static const String serifCjk = 'NotoSerifSC';
  static const String mono = 'JetBrainsMono';
}

/// 文本样式工厂。
///
/// 变量字体（Plus Jakarta Sans / Noto Sans SC / JetBrains Mono 等）的粗细通过
/// `fontVariations` 的 `wght` 轴表达；`fontWeight` 同时保留给排版与无障碍语义。
abstract final class AppTextStyles {
  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: AppFonts.sans,
      fontFamilyFallback: const <String>[AppFonts.sansCjk],
      fontSize: size,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// 编辑感衬线（标题、价格、引文）。
  static TextStyle editorial({
    double size = 20,
    FontWeight weight = FontWeight.w500,
    double height = 1.3,
    double? letterSpacing,
    Color? color,
    bool italic = false,
  }) {
    return TextStyle(
      fontFamily: AppFonts.serif,
      fontFamilyFallback: const <String>[AppFonts.serifCjk],
      fontSize: size,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// 等宽表格数字（计时、里程、统计）。
  static TextStyle mono({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    double height = 1.2,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: AppFonts.mono,
      fontSize: size,
      fontWeight: weight,
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }
}

abstract final class AppTheme {
  static final ThemeData light = _build(DesignTokens.light, Brightness.light);
  static final ThemeData dark = _build(DesignTokens.dark, Brightness.dark);

  static ThemeData _build(DesignTokens tokens, Brightness brightness) {
    final ColorScheme seedScheme = ColorScheme.fromSeed(
      seedColor: tokens.ctaBg,
      brightness: brightness,
    );
    final ColorScheme scheme = seedScheme.copyWith(
      primary: tokens.ctaBg,
      onPrimary: tokens.ctaInk,
      primaryContainer: tokens.bgElevated,
      onPrimaryContainer: tokens.inkPrimary,
      secondary: tokens.inkSecondary,
      onSecondary: tokens.bgSurface,
      surface: tokens.bgSurface,
      onSurface: tokens.inkPrimary,
      surfaceContainerHighest: tokens.bgElevated,
      outline: tokens.hairline,
      outlineVariant: tokens.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.bgCanvas,
      canvasColor: tokens.bgCanvas,
      dividerColor: tokens.hairline,
      textTheme: _textTheme(tokens),
      extensions: <ThemeExtension<dynamic>>[tokens],
      dividerTheme: DividerThemeData(
        color: tokens.hairline,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(color: tokens.inkSecondary, size: 20),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: tokens.bgElevated.withValues(alpha: 0.6),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tokens.inkPrimary,
        selectionColor: tokens.inkPrimary.withValues(alpha: 0.18),
        selectionHandleColor: tokens.inkPrimary,
      ),
    );
  }

  static TextTheme _textTheme(DesignTokens tokens) {
    return TextTheme(
      displayLarge: AppTextStyles.sans(
        size: 40,
        weight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -0.8,
        color: tokens.inkPrimary,
      ),
      displayMedium: AppTextStyles.sans(
        size: 34,
        weight: FontWeight.w700,
        height: 1.1,
        letterSpacing: -0.6,
        color: tokens.inkPrimary,
      ),
      displaySmall: AppTextStyles.sans(
        size: 28,
        weight: FontWeight.w600,
        height: 1.12,
        letterSpacing: -0.4,
        color: tokens.inkPrimary,
      ),
      headlineLarge: AppTextStyles.sans(
        size: 24,
        weight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.3,
        color: tokens.inkPrimary,
      ),
      headlineMedium: AppTextStyles.sans(
        size: 22,
        weight: FontWeight.w600,
        height: 1.22,
        letterSpacing: -0.2,
        color: tokens.inkPrimary,
      ),
      headlineSmall: AppTextStyles.sans(
        size: 20,
        weight: FontWeight.w600,
        height: 1.25,
        color: tokens.inkPrimary,
      ),
      titleLarge: AppTextStyles.sans(
        size: 18,
        weight: FontWeight.w600,
        height: 1.3,
        color: tokens.inkPrimary,
      ),
      titleMedium: AppTextStyles.sans(
        size: 16,
        weight: FontWeight.w600,
        height: 1.35,
        color: tokens.inkPrimary,
      ),
      titleSmall: AppTextStyles.sans(
        size: 14,
        weight: FontWeight.w600,
        height: 1.35,
        color: tokens.inkPrimary,
      ),
      bodyLarge: AppTextStyles.sans(
        size: 16,
        weight: FontWeight.w400,
        height: 1.5,
        color: tokens.inkPrimary,
      ),
      bodyMedium: AppTextStyles.sans(
        size: 14,
        weight: FontWeight.w400,
        height: 1.45,
        color: tokens.inkPrimary,
      ),
      bodySmall: AppTextStyles.sans(
        size: 12,
        weight: FontWeight.w400,
        height: 1.4,
        color: tokens.inkSecondary,
      ),
      labelLarge: AppTextStyles.sans(
        size: 14,
        weight: FontWeight.w600,
        height: 1.3,
        color: tokens.inkPrimary,
      ),
      labelMedium: AppTextStyles.sans(
        size: 12,
        weight: FontWeight.w500,
        height: 1.3,
        color: tokens.inkSecondary,
      ),
      labelSmall: AppTextStyles.sans(
        size: 11,
        weight: FontWeight.w500,
        height: 1.3,
        color: tokens.inkMuted,
      ),
    );
  }
}
