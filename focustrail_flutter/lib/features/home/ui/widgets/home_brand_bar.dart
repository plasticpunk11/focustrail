import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon_button.dart';

/// 首页顶部品牌栏：FocusTrail. 字标 + 结伴徒步入口（可选）+ 设置入口。
///
/// 结伴徒步从首屏卡片收进顶栏，放在设置左侧；[onOpenParty] 为 null 时不渲染。
class HomeBrandBar extends StatelessWidget {
  const HomeBrandBar({
    super.key,
    required this.tokens,
    required this.openSettingsLabel,
    required this.onOpenSettings,
    this.partyLabel,
    this.onOpenParty,
  });

  final DesignTokens tokens;
  final String openSettingsLabel;
  final VoidCallback onOpenSettings;

  /// 结伴徒步入口的无障碍标签；与 [onOpenParty] 同时非空才显示。
  final String? partyLabel;
  final VoidCallback? onOpenParty;

  @override
  Widget build(BuildContext context) {
    final bool showParty = partyLabel != null && onOpenParty != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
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
          if (showParty) ...<Widget>[
            AppIconButton(
              key: const Key('home-party-entry'),
              icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.usersRound),
              label: partyLabel!,
              size: 18,
              variant: AppIconButtonVariant.outline,
              onPressed: onOpenParty,
            ),
            const SizedBox(width: AppSpacing.s2),
          ],
          AppIconButton(
            key: const Key('home-settings-entry'),
            icon: const KubaiLineIcon(KubaiLineIcons.settings),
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
