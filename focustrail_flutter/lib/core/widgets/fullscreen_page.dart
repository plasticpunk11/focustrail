import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/design_tokens.dart';

/// 全屏覆盖层骨架：返回头 + 430dp 正文约束 + 安全区。
///
/// 对应 Web 覆盖层的 `fixed inset-0 z-50 max-w-[430px]`（迁移计划 §3 规则 8）。
class FullscreenPage extends StatelessWidget {
  const FullscreenPage({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.trailing,
    this.subtitle,
    this.backgroundColor,
    this.bottomBar,
  });

  final String title;
  final Widget child;

  /// 为空时使用 `Navigator.maybePop`；覆盖层场景通常传入关闭回调。
  final VoidCallback? onClose;
  final Widget? trailing;
  final String? subtitle;
  final Color? backgroundColor;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;

    return ColoredBox(
      color: backgroundColor ?? tokens.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 56,
              child: Row(
                children: <Widget>[
                  Semantics(
                    button: true,
                    label: '返回',
                    child: InkResponse(
                      onTap: onClose ?? () => Navigator.of(context).maybePop(),
                      radius: 24,
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(Icons.arrow_back_ios_new, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.sans(
                            size: 16,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 11,
                              color: tokens.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?trailing,
                  const SizedBox(width: 8),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: child,
                ),
              ),
            ),
            if (bottomBar != null) SafeArea(top: false, child: bottomBar!),
          ],
        ),
      ),
    );
  }
}
