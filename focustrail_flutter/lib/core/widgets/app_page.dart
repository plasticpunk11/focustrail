import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../theme/layout.dart';
import '../theme/text_styles.dart';
import 'app_spinner.dart';

/// 普通页面容器：统一滚动、padding 与 loading/error/empty 插槽。
///
/// 对应迁移计划 §5.4：无 Material Scaffold/AppBar，安全区由外层
/// AppScaffold / FullscreenPage 处理；本组件只负责正文几何与状态切换。
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.child,
    this.loading = false,
    this.errorMessage,
    this.emptyMessage,
    this.onRetry,
    this.padding = const EdgeInsets.all(16),
    this.maxWidth = kAppMaxWidth,
    this.scrollable = true,
    this.scrollKey,
  });

  final Widget child;
  final bool loading;
  final String? errorMessage;
  final String? emptyMessage;
  final VoidCallback? onRetry;
  final EdgeInsetsGeometry padding;
  final double maxWidth;
  final bool scrollable;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    Widget content = switch ((loading, errorMessage, emptyMessage)) {
      (true, _, _) => const Center(child: AppSpinner(size: 24)),
      (_, final String? error, _) when error != null => _StatusView(
        message: error,
        actionLabel: onRetry == null
            ? null
            : AppLocalizations.of(context).commonRetry,
        onAction: onRetry,
        tokens: tokens,
      ),
      (_, _, final String? empty) when empty != null => _StatusView(
        message: empty,
        tokens: tokens,
      ),
      _ => child,
    };

    content = Padding(padding: padding, child: content);
    content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: content,
    );
    if (scrollable) {
      return SingleChildScrollView(
        key: scrollKey,
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.sizeOf(context).height,
          ),
          child: content,
        ),
      );
    }
    return content;
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({
    required this.message,
    required this.tokens,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final DesignTokens tokens;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: message,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onAction,
                child: Text(
                  actionLabel!,
                  style: AppTextStyles.sans(size: 14, color: tokens.inkPrimary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
