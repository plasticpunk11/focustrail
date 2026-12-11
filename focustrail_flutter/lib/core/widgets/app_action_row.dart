import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../theme/text_styles.dart';

/// 设置/列表中的可点击行：整行单一焦点、统一热区与按压反馈。
///
/// 危险操作用 [destructive] 标记（不仅靠红色表达，还带 Semantics 提示）。
/// 不使用 Material InkWell；按压反馈用 AnimatedContainer 背景色，
/// 键盘 Enter/Space 由 Focus 统一处理（迁移计划 §5.5 / §6）。
class AppActionRow extends StatefulWidget {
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
  final IconData? leadingIcon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool enabled;

  @override
  State<AppActionRow> createState() => _AppActionRowState();
}

class _AppActionRowState extends State<AppActionRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    // 危险色与主题成功/危险 token 对齐（§5.2），不硬编码第二套色板。
    final Color textColor = widget.destructive
        ? const Color(0xFFC42B32)
        : tokens.inkPrimary;
    final bool actionable = widget.enabled && widget.onTap != null;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String semanticsLabel = widget.destructive
        ? l10n.commonDangerousAction(widget.label)
        : widget.label;

    Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Row(
          children: <Widget>[
            if (widget.leadingIcon != null) ...<Widget>[
              Icon(widget.leadingIcon, size: 20, color: tokens.inkSecondary),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.label,
                    style: AppTextStyles.sans(size: 14, color: textColor),
                  ),
                  if (widget.subtitle != null)
                    Text(
                      widget.subtitle!,
                      style: AppTextStyles.sans(
                        size: 12,
                        color: tokens.inkMuted,
                      ),
                    ),
                ],
              ),
            ),
            ?widget.trailing,
            if (actionable && widget.trailing == null)
              Icon(LucideIcons.chevronRight, size: 18, color: tokens.inkMuted),
          ],
        ),
      ),
    );

    // 按压反馈只改背景色，不改变布局边界；AnimatedContainer 走 UI 线程。
    row = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      color: _pressed && actionable ? tokens.hairline : const Color(0x00000000),
      child: row,
    );

    if (!actionable) {
      return Semantics(enabled: false, label: semanticsLabel, child: row);
    }

    return Semantics(
      button: true,
      enabled: true,
      label: semanticsLabel,
      child: Focus(
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onTap!();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: row,
        ),
      ),
    );
  }
}
