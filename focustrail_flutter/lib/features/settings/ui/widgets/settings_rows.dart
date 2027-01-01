import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/app_spinner.dart';

/// 展示行：36 圆角图标块 + 标题/副标题 + 右侧 trailing（最小高 56）。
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
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final bool stacked = textScale > 1.3 && trailing != null;
    final Widget leading = Row(
      children: <Widget>[
        SettingsRowIcon(tokens: tokens, icon: icon),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTextStyles.label(color: tokens.textPrimary),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTextStyles.caption(color: tokens.textMuted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  leading,
                  const SizedBox(height: AppSpacing.s3),
                  Align(alignment: Alignment.centerRight, child: trailing!),
                ],
              )
            : Row(
                children: <Widget>[
                  Expanded(child: leading),
                  if (trailing != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.s2),
                    trailing!,
                  ],
                ],
              ),
      ),
    );
  }
}

/// 可点击行：展示 + 点击反馈 + 键盘回车。
class SettingsActionRow extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final Color titleColor = destructive
        ? tokens.statusDanger
        : tokens.textPrimary;
    final bool actionable = onTap != null && !busy;
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final bool stacked = textScale > 1.3 && !busy && trailingLabel != null;

    final Widget leading = Row(
      children: <Widget>[
        SettingsRowIcon(tokens: tokens, icon: icon),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: AppTextStyles.label(color: titleColor)),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTextStyles.caption(color: tokens.textMuted),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    final Widget? label = trailingLabel == null
        ? null
        : Text(
            trailingLabel!,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(color: tokens.textSecondary),
          );

    final Widget content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  leading,
                  const SizedBox(height: AppSpacing.s2),
                  Align(alignment: Alignment.centerRight, child: label),
                ],
              )
            : Row(
                children: <Widget>[
                  Expanded(child: leading),
                  if (busy)
                    const Padding(
                      padding: EdgeInsets.only(left: AppSpacing.s2),
                      child: AppSpinner(size: 16),
                    )
                  else if (label != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.s2),
                    Flexible(child: label),
                  ],
                ],
              ),
      ),
    );

    return AppPressable(
      onTap: actionable ? onTap : null,
      enabled: actionable,
      pressedScale: 1,
      pressedColor: tokens.statePressed,
      child: content,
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
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: AppIcon(icon, size: 18, color: tokens.textPrimary),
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
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s4,
      ),
      child: child,
    );
  }
}
