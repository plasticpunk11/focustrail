import 'package:flutter/widgets.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/design_tokens.dart';
import 'app_separator.dart';

/// 分组标题：设置页等分组容器的统一标题排版。
///
/// 可被 Semantics 识别为 header，深浅主题与大字体下不断裂。
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.showDivider = true,
  });

  final String title;
  final Widget? trailing;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          if (showDivider) const SizedBox(height: 8),
          if (showDivider) const AppSeparator(),
        ],
      ),
    );
  }
}
