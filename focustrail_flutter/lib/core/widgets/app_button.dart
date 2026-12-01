import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'app_spinner.dart';

/// 标准按钮 variant：对应 shadcn Button 的语义变体。
enum AppButtonVariant { primary, outline, ghost, destructive, link }

/// FocusTrail 标准按钮：shadcn ShadButton 的薄封装。
///
/// 只处理项目默认值（48dp 主 CTA、loading 防重复、expand）与语义，
/// 不复制 shadcn 绘制实现。feature 不直接使用 raw ShadButton。
/// 字体与配色由 AppShadTheme（P2）统一注入 ShadTheme。
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = false,
    this.isBusy = false,
    this.height = 48,
    this.semanticsLabel,
    this.autofocus = false,
    this.labelColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final Widget? icon;
  final bool expand;
  final bool isBusy;
  final double height;
  final String? semanticsLabel;
  final bool autofocus;

  /// 可选：覆盖按钮文字颜色（如深色主按钮上需要白色文字）。
  /// 为 null 时沿用主题 `textTheme.p` 的颜色。
  final Color? labelColor;

  bool get _enabled => onPressed != null && !isBusy;

  @override
  Widget build(BuildContext context) {
    final ShadThemeData theme = ShadTheme.of(context);
    final Widget content = Semantics(
      button: true,
      enabled: _enabled,
      label: semanticsLabel ?? label,
      child: isBusy
          ? const AppSpinner(size: 18)
          : Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[icon!, const SizedBox(width: 8)],
                Text(
                  label,
                  style: labelColor == null
                      ? theme.textTheme.p
                      : theme.textTheme.p.copyWith(color: labelColor),
                ),
              ],
            ),
    );

    final VoidCallback? action = _enabled ? onPressed : null;
    final double? width = expand ? double.infinity : null;
    final Widget button = switch (variant) {
      AppButtonVariant.primary => ShadButton(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.outline => ShadButton.outline(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.ghost => ShadButton.ghost(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.destructive => ShadButton.destructive(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.link => ShadButton.link(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
    };

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: button,
    );
  }
}
