import 'package:flutter/widgets.dart';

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
