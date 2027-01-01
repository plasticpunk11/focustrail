import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';

/// 内容区小节标题：20/600 标题 + 右侧「全部」链接（B5 删除英文眉标）。
class HomeSectionHead extends StatelessWidget {
  const HomeSectionHead({super.key, required this.title, this.more});

  final String title;
  final String? more;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.s6,
        AppSpacing.page,
        AppSpacing.s1,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title(color: tokens.textPrimary),
              ),
            ),
          ),
          if (more != null) ...<Widget>[
            const SizedBox(width: AppSpacing.s2),
            Text(
              more!,
              style: AppTextStyles.label(size: 12, color: tokens.textSecondary),
            ),
            const SizedBox(width: AppSpacing.s1),
            AppIcon(
              const KubaiLineIcon(KubaiLineIcons.chevronRight),
              size: 14,
              color: tokens.textSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

/// 横滑轨道：统一左右留白与卡间距；空时占位。
class HomeRail extends StatelessWidget {
  const HomeRail({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox(height: 8);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.s3,
        AppSpacing.page,
        AppSpacing.s1,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppSpacing.s3),
            children[i],
          ],
        ],
      ),
    );
  }
}
