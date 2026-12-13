import 'package:flutter/widgets.dart';

import '../../../core/theme/design_tokens.dart';

/// 引导页色板：暖白纸张 + 单线墨色。
///
/// 数值与原型 `design-demo/onboarding-journal.html` 一一对应；纸张色由
/// [DesignTokens] 的 canvas 与 warning 少量混合得到，深色随主题切换。
/// 引导页只借用 token 的明暗与强调色，不新建一套全局主题。
@immutable
class OnbPalette {
  const OnbPalette({
    required this.isDark,
    required this.paper,
    required this.paperDeep,
    required this.paperDeepest,
    required this.surface,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.hairline,
    required this.hairlineSoft,
    required this.accent,
    required this.accentSoft,
    required this.halo,
    required this.moss,
    required this.onPhoto,
  });

  static const OnbPalette light = OnbPalette(
    isDark: false,
    paper: Color(0xFFFAF7EF),
    paperDeep: Color(0xFFF3EDE1),
    paperDeepest: Color(0xFFEBE4D5),
    surface: Color(0xFFFFFDF8),
    ink: Color(0xFF211E19),
    inkSecondary: Color(0xFF5D564B),
    inkMuted: Color(0xFF7B7365),
    hairline: Color(0x1F211E19),
    hairlineSoft: Color(0x12211E19),
    accent: Color(0xFF8A6438),
    accentSoft: Color(0x1C8A6438),
    halo: Color(0x3DB08048),
    moss: Color(0xFF5E6B52),
    onPhoto: Color(0xFFFBF8F1),
  );

  static const OnbPalette dark = OnbPalette(
    isDark: true,
    paper: Color(0xFF191816),
    paperDeep: Color(0xFF211E1A),
    paperDeepest: Color(0xFF2A2620),
    surface: Color(0xFF252119),
    ink: Color(0xFFF5F5F3),
    inkSecondary: Color(0xFFB4ADA2),
    inkMuted: Color(0xFF8E8779),
    hairline: Color(0x1FFFFFFF),
    hairlineSoft: Color(0x12FFFFFF),
    accent: Color(0xFFD6B783),
    accentSoft: Color(0x1FD6B783),
    halo: Color(0x2ED6B783),
    moss: Color(0xFF9BC7A9),
    onPhoto: Color(0xFFFBF8F1),
  );

  /// 色板与主题同源：由 [DesignTokens.isDark] 决定取哪一套。
  static OnbPalette of(BuildContext context) =>
      DesignTokens.of(context).isDark ? dark : light;

  final bool isDark;
  final Color paper;
  final Color paperDeep;
  final Color paperDeepest;
  final Color surface;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color hairline;
  final Color hairlineSoft;
  final Color accent;
  final Color accentSoft;

  /// 「已切出」光晕：低饱和琥珀，只出现在宽限页。
  final Color halo;

  /// 苔绿：专注中指示灯与通知开关。
  final Color moss;

  /// 照片上的文字与轨迹线（照片本身偏暗，固定用米白）。
  final Color onPhoto;

  static const List<BoxShadow> _lightCard = <BoxShadow>[
    BoxShadow(color: Color(0x0D211E19), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x12211E19), blurRadius: 34, offset: Offset(0, 14)),
  ];
  static const List<BoxShadow> _darkCard = <BoxShadow>[
    BoxShadow(color: Color(0x4D000000), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x47000000), blurRadius: 38, offset: Offset(0, 16)),
  ];
  static const List<BoxShadow> _lightSmall = <BoxShadow>[
    BoxShadow(color: Color(0x0A211E19), blurRadius: 1, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0D211E19), blurRadius: 18, offset: Offset(0, 8)),
  ];
  static const List<BoxShadow> _darkSmall = <BoxShadow>[
    BoxShadow(color: Color(0x40000000), blurRadius: 1, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x3D000000), blurRadius: 18, offset: Offset(0, 8)),
  ];

  /// 卡片阴影只有两级：主卡与浮起的小件。
  List<BoxShadow> get cardShadow => isDark ? _darkCard : _lightCard;
  List<BoxShadow> get smallShadow => isDark ? _darkSmall : _lightSmall;
}

/// 引导页动效常量：四类主动效（落纸 / 显影 / 生长 / 呼吸）与印章按压。
abstract final class OnbMotion {
  /// 落纸：整页切换与卡片落位。
  static const Duration settle = Duration(milliseconds: 460);
  static const Curve settleCurve = Cubic(0.22, 0.9, 0.28, 1);

  /// 柔出：生长、显影这类长动效。
  static const Curve softCurve = Cubic(0.16, 1, 0.3, 1);

  /// 呼吸：旅者点与光晕。
  static const Duration breathe = Duration(milliseconds: 2400);

  /// 生长：轨迹线、刻度、数字。
  static const Duration grow = Duration(milliseconds: 1600);

  /// 显影：照片从模糊到清晰。
  static const Duration develop = Duration(milliseconds: 1200);

  /// 印章：按下。
  static const Duration press = Duration(milliseconds: 420);
  static const Curve pressCurve = Cubic(0.2, 1.2, 0.4, 1);
}
