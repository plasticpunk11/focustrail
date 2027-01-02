import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../theme/layout.dart';
import '../theme/text_styles.dart';
import 'app_icon_button.dart';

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
    final sem = tokens.semantic;

    return ColoredBox(
      color: backgroundColor ?? sem.surfaceCanvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: <Widget>[
                  AppIconButton(
                    key: const Key('fullscreen-back'),
                    icon: const KubaiLineIcon(KubaiLineIcons.arrowLeft),
                    label: AppLocalizations.of(context).commonBack,
                    size: 20,
                    onPressed:
                        onClose ?? () => Navigator.of(context).maybePop(),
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
                            color: sem.textPrimary,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 11,
                              color: sem.textMuted,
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
                  constraints: const BoxConstraints(maxWidth: kAppMaxWidth),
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
