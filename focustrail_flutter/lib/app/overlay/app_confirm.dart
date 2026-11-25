import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/design_tokens.dart';
import '../../core/widgets/app_button.dart';

/// 统一确认框：shadcn alert dialog 变体的薄封装（迁移计划 §5.6 / S11）。
///
/// - 初始焦点在「取消」（安全默认）；危险操作语义明确，不仅靠红色表达。
/// - 返回 `true` 表示确认，`false`/`null` 表示取消。
Future<bool> showAppConfirm({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = '确认',
  String cancelLabel = '取消',
  bool destructive = false,
}) async {
  final DesignTokens tokens = context.tokens;
  final Object? result = await showShadDialog<bool>(
    context: context,
    variant: ShadDialogVariant.alert,
    barrierDismissible: true,
    builder: (BuildContext context) => ShadDialog.alert(
      title: Text(
        title,
        style: AppTextStyles.sans(
          size: 16,
          weight: FontWeight.w600,
          color: tokens.inkPrimary,
        ),
      ),
      description: Text(
        message,
        style: AppTextStyles.sans(size: 13, color: tokens.inkSecondary),
      ),
      actions: <Widget>[
        AppButton(
          label: cancelLabel,
          variant: AppButtonVariant.outline,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: confirmLabel,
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
