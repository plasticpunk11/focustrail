import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_spinner.dart';

/// 展示行：圆角图标块 + 标题/副标题 + 右侧 trailing。
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.tokens,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final DesignTokens tokens;
  final Widget icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 66),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: <Widget>[
            SettingsRowIcon(tokens: tokens, icon: icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.sans(
                      size: 14,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: AppTextStyles.sans(
                        size: 12,
                        height: 1.4,
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// 可点击行：展示 + 点击反馈 + 键盘回车。
class SettingsActionRow extends StatefulWidget {
  const SettingsActionRow({
    super.key,
    required this.tokens,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingLabel,
    this.busy = false,
    this.destructive = false,
    this.onTap,
  });

  final DesignTokens tokens;
  final Widget icon;
  final String title;
  final String? subtitle;
  final String? trailingLabel;
  final bool busy;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  State<SettingsActionRow> createState() => _SettingsActionRowState();
}

class _SettingsActionRowState extends State<SettingsActionRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = widget.tokens;
    final Color titleColor = widget.destructive
        ? const Color(0xFFC42B32)
        : tokens.inkPrimary;
    final bool actionable = widget.onTap != null;

    final Widget content = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      color: _pressed && actionable ? tokens.hairline : const Color(0x00000000),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: <Widget>[
              SettingsRowIcon(tokens: tokens, icon: widget.icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      widget.title,
                      style: AppTextStyles.sans(
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    if (widget.subtitle != null) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        widget.subtitle!,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          height: 1.4,
                          color: tokens.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.busy)
                const AppSpinner(size: 14)
              else if (widget.trailingLabel != null)
                Text(
                  widget.trailingLabel!,
                  style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
                ),
            ],
          ),
        ),
      ),
    );

    if (!actionable) {
      return Semantics(enabled: false, child: content);
    }
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: content,
      ),
    );
  }
}

class SettingsRowIcon extends StatelessWidget {
  const SettingsRowIcon({super.key, required this.tokens, required this.icon});

  final DesignTokens tokens;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: tokens.bgElevated,
        borderRadius: BorderRadius.circular(11),
      ),
      child: AppIcon(icon, size: 18, color: tokens.inkPrimary),
    );
  }
}

/// 子区块：行内下方带内边距的控件（如分段、主题卡）。
class SettingsSubBlock extends StatelessWidget {
  const SettingsSubBlock({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: child,
    );
  }
}
