import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_pressable.dart';

/// 内容区小节标题：20/600 标题 + 右侧「全部」入口（≥44dp 热区）。
class HomeSectionHead extends StatelessWidget {
  const HomeSectionHead({
    super.key,
    required this.title,
    this.more,
    this.onMore,
  });

  final String title;
  final String? more;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final String? moreLabel = more;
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
          if (moreLabel != null) ...<Widget>[
            const SizedBox(width: AppSpacing.s2),
            if (onMore != null)
              AppPressable(
                onTap: onMore!,
                semanticsLabel: '$moreLabel · $title',
                excludeChildSemantics: true,
                pressedScale: 0.96,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 44,
                    minWidth: 44,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          moreLabel,
                          style: AppTextStyles.label(
                            size: 12,
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s1),
                        AppIcon(
                          const KubaiLineIcon(KubaiLineIcons.chevronRight),
                          size: 14,
                          color: tokens.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    moreLabel,
                    style: AppTextStyles.label(
                      size: 12,
                      color: tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s1),
                  AppIcon(
                    const KubaiLineIcon(KubaiLineIcons.chevronRight),
                    size: 14,
                    color: tokens.textSecondary,
                  ),
                ],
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
