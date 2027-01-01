import 'package:flutter/widgets.dart';

import 'design_tokens.dart';

/// 语义色 token（`docs/design.md` §3.3.1，B4 落地）。
///
/// 9 个 legacy [DesignTokens] 与 web CSS 保持 1:1 不变；页面与共享组件只读
/// 这里按角色命名的语义色。light / dark 同源派生，不出现 `lightXxx` 分支。
@immutable
class AppSemanticTokens {
  const AppSemanticTokens({
    required this.surfaceCanvas,
    required this.surfaceDefault,
    required this.surfaceRaised,
    required this.surfaceScrim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textOnCta,
    required this.textOnDestructive,
    required this.textOnMedia,
    required this.textDisabled,
    required this.actionPrimary,
    required this.actionPrimaryInk,
    required this.actionDestructive,
    required this.actionDestructiveInk,
    required this.statusSuccess,
    required this.statusWarning,
    required this.statusDanger,
    required this.statusSuccessSoft,
    required this.statusWarningSoft,
    required this.statusDangerSoft,
    required this.borderHairline,
    required this.borderControl,
    required this.borderFocus,
    required this.statePressed,
    required this.stateSelected,
    required this.overlayBadge,
    required this.photoFrame,
    required this.photoScrim,
  });

  /// 由当前主题的 legacy token 派生语义 token（light / dark 两套）。
  static AppSemanticTokens fromDesignTokens(DesignTokens t) =>
      t.isDark ? dark : light;

  static const Color _lightMuted = Color(0xFF66666E);
  static const Color _darkMuted = Color(0xFF8E8E96);
  static const Color _lightDestructive = Color(0xFFC42B32);
  static const Color _darkDestructive = Color(0xFFE5484D);
  static const Color _onMedia = Color(0xFFF5F5F3);
  static const Color _lightOnDestructive = Color(0xFFF8F8F6);
  static const Color _darkOnDestructive = Color(0xFF0A0A0B);
  static const Color _photoFrame = Color(0xFFF5F5F3);
  static const Color _photoScrim = Color(0xFF000000);

  static const AppSemanticTokens light = AppSemanticTokens(
    surfaceCanvas: Color(0xFFF6F6F4),
    surfaceDefault: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFECECE8),
    surfaceScrim: Color(0x52000000),
    textPrimary: Color(0xFF111112),
    textSecondary: Color(0xFF5C5C62),
    textMuted: _lightMuted,
    textOnCta: Color(0xFFF8F8F6),
    textOnDestructive: _lightOnDestructive,
    textOnMedia: _onMedia,
    textDisabled: Color.fromRGBO(102, 102, 110, 0.40),
    actionPrimary: Color(0xFF141416),
    actionPrimaryInk: Color(0xFFF8F8F6),
    actionDestructive: _lightDestructive,
    actionDestructiveInk: _lightOnDestructive,
    statusSuccess: Color(0xFF3F6B52),
    statusWarning: Color(0xFF806037),
    statusDanger: Color(0xFF9B463D),
    statusSuccessSoft: Color(0xFFE8EDEA),
    statusWarningSoft: Color(0xFFF0ECE7),
    statusDangerSoft: Color(0xFFF3E9E8),
    borderHairline: Color.fromRGBO(17, 17, 18, 0.10),
    borderControl: _lightMuted,
    borderFocus: Color(0xFF111112),
    statePressed: Color(0xFFF0F0F1),
    stateSelected: Color(0xFFECECE8),
    overlayBadge: _lightDestructive,
    photoFrame: Color(0xFFFFFFFF),
    photoScrim: _photoScrim,
  );

  static const AppSemanticTokens dark = AppSemanticTokens(
    surfaceCanvas: Color(0xFF0A0A0B),
    surfaceDefault: Color(0xFF131315),
    surfaceRaised: Color(0xFF1C1C20),
    surfaceScrim: Color(0x9E000000),
    textPrimary: Color(0xFFF5F5F3),
    textSecondary: Color(0xFFA1A1A8),
    textMuted: _darkMuted,
    textOnCta: Color(0xFF0A0A0B),
    textOnDestructive: _darkOnDestructive,
    textOnMedia: _onMedia,
    textDisabled: Color.fromRGBO(142, 142, 150, 0.40),
    actionPrimary: Color(0xFFF5F5F3),
    actionPrimaryInk: Color(0xFF0A0A0B),
    actionDestructive: _darkDestructive,
    actionDestructiveInk: _darkOnDestructive,
    statusSuccess: Color(0xFF9BC7A9),
    statusWarning: Color(0xFFD6B783),
    statusDanger: Color(0xFFE0A198),
    statusSuccessSoft: Color(0xFF232927),
    statusWarningSoft: Color(0xFF2A2722),
    statusDangerSoft: Color(0xFF2C2425),
    borderHairline: Color.fromRGBO(255, 255, 255, 0.10),
    borderControl: _darkMuted,
    borderFocus: Color(0xFFF5F5F3),
    statePressed: Color(0xFF252527),
    stateSelected: Color(0xFF1C1C20),
    overlayBadge: _darkDestructive,
    photoFrame: _photoFrame,
    photoScrim: _photoScrim,
  );

  final Color surfaceCanvas;
  final Color surfaceDefault;
  final Color surfaceRaised;
  final Color surfaceScrim;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textOnCta;
  final Color textOnDestructive;
  final Color textOnMedia;
  final Color textDisabled;
  final Color actionPrimary;
  final Color actionPrimaryInk;
  final Color actionDestructive;
  final Color actionDestructiveInk;
  final Color statusSuccess;
  final Color statusWarning;
  final Color statusDanger;
  final Color statusSuccessSoft;
  final Color statusWarningSoft;
  final Color statusDangerSoft;
  final Color borderHairline;
  final Color borderControl;
  final Color borderFocus;
  final Color statePressed;
  final Color stateSelected;
  final Color overlayBadge;

  /// 内容摄影暖白画框（§3.7.2）：light `#FFFFFF`，dark 保持 `#F5F5F3`。
  final Color photoFrame;

  /// 照片文字保护遮罩基色（§3.3.1）：配 44 / 66 / 84% 渐变，底部 ≥65%。
  final Color photoScrim;

  static AppSemanticTokens of(BuildContext context) =>
      fromDesignTokens(DesignTokens.of(context));

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSemanticTokens &&
          surfaceCanvas == other.surfaceCanvas &&
          surfaceDefault == other.surfaceDefault &&
          surfaceRaised == other.surfaceRaised &&
          surfaceScrim == other.surfaceScrim &&
          textPrimary == other.textPrimary &&
          textSecondary == other.textSecondary &&
          textMuted == other.textMuted &&
          textOnCta == other.textOnCta &&
          textOnDestructive == other.textOnDestructive &&
          textOnMedia == other.textOnMedia &&
          textDisabled == other.textDisabled &&
          actionPrimary == other.actionPrimary &&
          actionPrimaryInk == other.actionPrimaryInk &&
          actionDestructive == other.actionDestructive &&
          actionDestructiveInk == other.actionDestructiveInk &&
          statusSuccess == other.statusSuccess &&
          statusWarning == other.statusWarning &&
          statusDanger == other.statusDanger &&
          statusSuccessSoft == other.statusSuccessSoft &&
          statusWarningSoft == other.statusWarningSoft &&
          statusDangerSoft == other.statusDangerSoft &&
          borderHairline == other.borderHairline &&
          borderControl == other.borderControl &&
          borderFocus == other.borderFocus &&
          statePressed == other.statePressed &&
          stateSelected == other.stateSelected &&
          overlayBadge == other.overlayBadge &&
          photoFrame == other.photoFrame &&
          photoScrim == other.photoScrim;

  @override
  int get hashCode => Object.hashAll(<Object>[
    surfaceCanvas,
    surfaceDefault,
    surfaceRaised,
    surfaceScrim,
    textPrimary,
    textSecondary,
    textMuted,
    textOnCta,
    textOnDestructive,
    textOnMedia,
    textDisabled,
    actionPrimary,
    actionPrimaryInk,
    actionDestructive,
    actionDestructiveInk,
    statusSuccess,
    statusWarning,
    statusDanger,
    statusSuccessSoft,
    statusWarningSoft,
    statusDangerSoft,
    borderHairline,
    borderControl,
    borderFocus,
    statePressed,
    stateSelected,
    overlayBadge,
    photoFrame,
    photoScrim,
  ]);
}

/// 语义 token 读取入口：`context.tokens.semantic.textMuted` 或 `context.tokens.textMuted`。
extension DesignTokensSemantics on DesignTokens {
  AppSemanticTokens get semantic => AppSemanticTokens.fromDesignTokens(this);

  Color get surfaceCanvas => semantic.surfaceCanvas;
  Color get surfaceDefault => semantic.surfaceDefault;
  Color get surfaceRaised => semantic.surfaceRaised;
  Color get surfaceScrim => semantic.surfaceScrim;
  Color get textPrimary => semantic.textPrimary;
  Color get textSecondary => semantic.textSecondary;
  Color get textMuted => semantic.textMuted;
  Color get textOnCta => semantic.textOnCta;
  Color get textOnDestructive => semantic.textOnDestructive;
  Color get textOnMedia => semantic.textOnMedia;
  Color get textDisabled => semantic.textDisabled;
  Color get actionPrimary => semantic.actionPrimary;
  Color get actionPrimaryInk => semantic.actionPrimaryInk;
  Color get actionDestructive => semantic.actionDestructive;
  Color get actionDestructiveInk => semantic.actionDestructiveInk;
  Color get statusSuccess => semantic.statusSuccess;
  Color get statusWarning => semantic.statusWarning;
  Color get statusDanger => semantic.statusDanger;
  Color get statusSuccessSoft => semantic.statusSuccessSoft;
  Color get statusWarningSoft => semantic.statusWarningSoft;
  Color get statusDangerSoft => semantic.statusDangerSoft;
  Color get borderHairline => semantic.borderHairline;
  Color get borderControl => semantic.borderControl;
  Color get borderFocus => semantic.borderFocus;
  Color get statePressed => semantic.statePressed;
  Color get stateSelected => semantic.stateSelected;
  Color get overlayBadge => semantic.overlayBadge;
  Color get photoFrame => semantic.photoFrame;
  Color get photoScrim => semantic.photoScrim;
}
