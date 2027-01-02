import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../theme/layout.dart';
import '../theme/motion_tokens.dart';
import '../theme/text_styles.dart';
import '../widgets/app_button.dart';

/// 统一确认框：shadcn alert dialog 变体的薄封装（`docs/design.md` §3.6 / §3.9.3）。
///
/// - 模态 Dialog：`radius.lg` 24、`surface.default`、遮罩 `surface.scrim`；
/// - 标题 `title`、说明 `body`；按钮 outline + primary / destructive（A1 已修前景）；
/// - 初始焦点在「取消」（安全默认）；危险操作语义明确，不仅靠红色表达；
/// - 返回键 / 点击遮罩取消；`disableAnimations` 下只淡入不缩放。
/// - 返回 `true` 表示确认，`false`/`null` 表示取消。
Future<bool> showAppConfirm({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final String confirmText = confirmLabel ?? l10n.commonConfirm;
  final String cancelText = cancelLabel ?? l10n.commonCancel;
  final DesignTokens tokens = context.tokens;
  final sem = tokens.semantic;
  final bool reduceMotion = MotionTokens.reducedMotionOf(context);
  final Object? result = await showShadDialog<bool>(
    context: context,
    variant: ShadDialogVariant.alert,
    barrierDismissible: true,
    barrierColor: sem.surfaceScrim,
    barrierLabel: cancelText,
    animateIn: [
      FadeEffect(
        duration: reduceMotion ? MotionTokens.reducedFade : MotionTokens.viewIn,
        curve: MotionTokens.linear,
      ),
      if (!reduceMotion)
        const ScaleEffect(
          begin: Offset(0.96, 0.96),
          end: Offset(1, 1),
          duration: MotionTokens.viewIn,
          curve: MotionTokens.easeOutStrong,
        ),
    ],
    animateOut: [
      const FadeEffect(
        begin: 1,
        end: 0,
        duration: MotionTokens.lightOut,
        curve: MotionTokens.linear,
      ),
      if (!reduceMotion)
        const ScaleEffect(
          begin: Offset(1, 1),
          end: Offset(0.98, 0.98),
          duration: MotionTokens.lightOut,
          curve: MotionTokens.easeOutStrong,
        ),
    ],
    builder: (BuildContext context) => ShadDialog.alert(
      backgroundColor: sem.surfaceDefault,
      radius: BorderRadius.circular(AppRadii.lg),
      border: Border.all(color: sem.borderHairline, width: AppBorders.hairline),
      shadows: AppShadows.md(tokens),
      padding: const EdgeInsets.all(AppSpacing.s6),
      gap: AppSpacing.s4,
      title: Text(title, style: AppTextStyles.title(color: sem.textPrimary)),
      description: Text(
        message,
        style: AppTextStyles.body(color: sem.textSecondary),
      ),
      actions: <Widget>[
        AppButton(
          label: cancelText,
          variant: AppButtonVariant.outline,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: confirmText,
          variant: destructive
              ? AppButtonVariant.destructive
              : AppButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return result == true;
}
