import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../theme/text_styles.dart';
import 'app_pressable.dart';

/// 设置/列表中的可点击行：整行单一焦点、统一热区与按压反馈。
///
/// 危险操作用 [destructive] 标记（不仅靠红色表达，还带 Semantics 提示）。
/// 不使用 Material InkWell；按压反馈用 AnimatedContainer 背景色，
/// 键盘 Enter/Space 由 Focus 统一处理（迁移计划 §5.5 / §6）。
class AppActionRow extends StatelessWidget {
  const AppActionRow({
    super.key,
    required this.label,
    this.subtitle,
    this.leadingIcon,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.enabled = true,
  });

  final String label;
  final String? subtitle;
  final Widget? leadingIcon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    // 危险色统一走主题 token（浅色 0xFF9B463D / 深色 0xFFE0A198）。
    final Color textColor = destructive ? tokens.danger : tokens.inkPrimary;
    final bool actionable = enabled && onTap != null;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String semanticsLabel = destructive
        ? l10n.commonDangerousAction(label)
        : label;

    final Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Row(
          children: <Widget>[
            if (leadingIcon != null) ...<Widget>[
              AppIcon(leadingIcon!, size: 20, color: tokens.inkSecondary),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: AppTextStyles.sans(size: 14, color: textColor),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
            ?trailing,
            if (actionable && trailing == null)
              KubaiLineIcon(
                KubaiLineIcons.chevronRight,
                size: 18,
                color: tokens.inkMuted,
              ),
          ],
        ),
      ),
    );

    // 按压反馈只改背景色，不改变布局边界（由 AppPressable 统一处理）。
    return AppPressable(
      onTap: onTap,
      enabled: enabled,
      semanticsLabel: semanticsLabel,
      pressedScale: 1,
      pressedColor: tokens.hairline,
      child: row,
    );
  }
}
