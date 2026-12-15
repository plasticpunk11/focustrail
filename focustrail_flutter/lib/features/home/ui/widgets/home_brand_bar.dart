import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';

/// 首页顶部品牌栏：FocusTrail. 字标 + 设置入口。
class HomeBrandBar extends StatelessWidget {
  const HomeBrandBar({
    super.key,
    required this.tokens,
    required this.openSettingsLabel,
    required this.onOpenSettings,
  });

  final DesignTokens tokens;
  final String openSettingsLabel;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: <Widget>[
          // 大字号下品牌字随可用宽度等比缩小，避免 Row 横向溢出。
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'FocusTrail.',
                maxLines: 1,
                style: AppTextStyles.editorial(
                  size: 20,
                  weight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
          ),
          AppIconButton(
            key: const Key('home-settings-entry'),
            icon: LucideIcons.settings,
            label: openSettingsLabel,
            size: 18,
            variant: AppIconButtonVariant.outline,
            onPressed: onOpenSettings,
          ),
        ],
      ),
    );
  }
}
