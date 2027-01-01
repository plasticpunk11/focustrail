import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';

/// 分组：12/600 分组标题 + 卡片内容（B5 试点，删除英文眉标）。
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.label,
    required this.child,
    required this.tokens,
  });

  final String label;
  final Widget child;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, AppSpacing.s2),
            child: Semantics(
              header: true,
              child: Text(
                label,
                style: AppTextStyles.label(size: 12, color: tokens.textMuted),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// 卡片容器：16 圆角 + hairline + `shadow.sm`；子项之间自动插入分隔线。
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.children,
    required this.tokens,
    this.danger = false,
  });

  final List<Widget> children;
  final DesignTokens tokens;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < children.length; i += 1) {
      rows.add(children[i]);
      if (i != children.length - 1) {
        rows.add(Container(height: 1, color: tokens.borderHairline));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(
          color: danger
              ? tokens.actionDestructive.withValues(alpha: 0.22)
              : tokens.borderHairline,
        ),
        boxShadow: AppShadows.sm(tokens),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}
