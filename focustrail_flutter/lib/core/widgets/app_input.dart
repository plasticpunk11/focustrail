import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准单行/多行输入：shadcn ShadInput / ShadTextarea 的薄封装。
///
/// 统一 placeholder 文案样式（来自 AppTextStyles）与 Semantics label；
/// 项目默认值只在此处出现，feature 不直接使用 raw ShadInput。
class AppInput extends StatelessWidget {
  const AppInput({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.label,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? placeholder;
  final String? label;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool obscureText;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final Widget field = Semantics(
      label: label ?? placeholder,
      textField: true,
      enabled: enabled,
      child: maxLines > 1
          ? ShadTextarea(
              controller: controller,
              focusNode: focusNode,
              placeholder: placeholder == null ? null : Text(placeholder!),
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              enabled: enabled,
              maxLength: maxLength,
              autofocus: autofocus,
            )
          : ShadInput(
              controller: controller,
              focusNode: focusNode,
              placeholder: placeholder == null ? null : Text(placeholder!),
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              enabled: enabled,
              obscureText: obscureText,
              maxLength: maxLength,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              inputFormatters: inputFormatters,
              autofocus: autofocus,
            ),
    );
    return field;
  }
}
