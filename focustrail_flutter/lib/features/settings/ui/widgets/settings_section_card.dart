import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';

/// 分组：标题 + 右侧 mono meta + 卡片内容。
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.label,
    required this.meta,
    required this.child,
    required this.tokens,
  });

  final String label;
  final String meta;
  final Widget child;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      label,
                      style: AppTextStyles.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ),
                ),
                Text(
                  meta,
                  style: AppTextStyles.mono(
                    size: 10,
                    letterSpacing: 1.2,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// 卡片容器：圆角 + 描边；子项之间自动插入分隔线。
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
        rows.add(Container(height: 1, color: tokens.hairline));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: danger
              ? const Color(0xFFC42B32).withValues(alpha: 0.22)
              : tokens.hairline,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }
}
