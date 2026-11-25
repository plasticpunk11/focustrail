import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/design_tokens.dart';

/// 基地三件套共用的表单外观（对齐 Web 的 44px 输入框与 12px 圆角）。
const Color modalErrorColor = Color(0xFFF59E0B);

/// Web `toLocaleDateString('zh-CN', {year, month: 'short', day})` 的等价物。
String modalDateLabel(String iso) {
  final DateTime? date = DateTime.tryParse(iso)?.toLocal();
  if (date == null) return iso.length >= 10 ? iso.substring(0, 10) : iso;
  return '${date.year}年${date.month}月${date.day}日';
}

class ModalCard extends StatelessWidget {
  const ModalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tokens.hairline),
      ),
      child: child,
    );
  }
}

class ModalFieldLabel extends StatelessWidget {
  const ModalFieldLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Text(
      text,
      style: AppTextStyles.sans(
        size: 12,
        weight: FontWeight.w500,
        color: tokens.inkMuted,
      ),
    );
  }
}

class ModalTextField extends StatelessWidget {
  const ModalTextField({
    super.key,
    required this.controller,
    this.hint,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? hint;
  final int? maxLength;
  final int maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        inputFormatters: maxLength == null
            ? null
            : <TextInputFormatter>[LengthLimitingTextInputFormatter(maxLength)],
        style: AppTextStyles.sans(
          size: 14,
          height: 1.5,
          color: tokens.inkPrimary,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          counterText: '',
          hintText: hint,
          hintStyle: AppTextStyles.sans(size: 13, color: tokens.inkMuted),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class ModalDropdown<T> extends StatelessWidget {
  const ModalDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.compact = false,
  });

  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  /// 心境 / 天气使用更小的字号（对齐 Web `text-xs`）。
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: tokens.inkMuted,
          ),
          dropdownColor: tokens.bgSurface,
          borderRadius: BorderRadius.circular(12),
          style: AppTextStyles.sans(
            size: compact ? 12 : 14,
            color: tokens.inkPrimary,
          ),
          items: <DropdownMenuItem<T>>[
            for (final (T value, String label) in items)
              DropdownMenuItem<T>(
                value: value,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.sans(
                    size: compact ? 12 : 14,
                    color: tokens.inkPrimary,
                  ),
                ),
              ),
          ],
          onChanged: (T? next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}

class ModalPillButton extends StatelessWidget {
  const ModalPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = true,
    this.enabled = true,
    this.expanded = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool filled;
  final bool enabled;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final Widget content = Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: filled ? tokens.ctaBg : tokens.bgSurface,
        borderRadius: BorderRadius.circular(999),
        border: filled ? null : Border.all(color: tokens.hairline),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(
              icon,
              size: 14,
              color: filled ? tokens.ctaInk : tokens.inkPrimary,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppTextStyles.sans(
              size: 12,
              weight: FontWeight.w500,
              color: filled ? tokens.ctaInk : tokens.inkPrimary,
            ),
          ),
        ],
      ),
    );
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: expanded
            ? SizedBox(width: double.infinity, child: content)
            : content,
      ),
    );
  }
}

class ModalPrimaryAction extends StatelessWidget {
  const ModalPrimaryAction({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.minHeight = 46,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.ctaBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: AppTextStyles.sans(
              size: 14,
              weight: FontWeight.w500,
              color: tokens.ctaInk,
            ),
          ),
        ),
      ),
    );
  }
}

class ModalSectionTitle extends StatelessWidget {
  const ModalSectionTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Text(
      text,
      style: AppTextStyles.sans(
        size: 12,
        weight: FontWeight.w500,
        letterSpacing: 0.4,
        color: tokens.inkMuted,
      ),
    );
  }
}
