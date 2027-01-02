import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 探索页常驻搜索/筛选胶囊浮层。
class ExploreSearchCapsule extends StatelessWidget {
  const ExploreSearchCapsule({
    super.key,
    required this.tokens,
    required this.query,
    required this.filterCount,
    required this.onOpen,
    required this.onFilter,
  });

  final DesignTokens tokens;
  final String query;
  final int filterCount;
  final VoidCallback onOpen;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final BorderRadius radius = BorderRadius.circular(AppRadii.pill);
    // 1.1（第一性原理 P09）：原 `BackdropFilter(blur 14)` 叠在每帧变化的 3D
    // 上，合成层每帧都要回读 backdrop 做一次模糊。容器本身已是高不透明
    // 实色，模糊对最终像素几乎无贡献，直接去掉。
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 14, right: 2),
      decoration: BoxDecoration(
        color: tokens.surfaceDefault.withValues(alpha: 0.94),
        borderRadius: radius,
        border: Border.all(color: tokens.borderHairline),
        boxShadow: AppShadows.md(tokens),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: AppPressable(
              key: const Key('explore-search-capsule'),
              onTap: onOpen,
              semanticsLabel: l10n.exploreSearchHint,
              excludeChildSemantics: true,
              pressedColor: tokens.statePressed,
              pressedScale: 1,
              child: SizedBox(
                height: 44,
                child: Row(
                  children: <Widget>[
                    AppIcon(
                      const KubaiDuotoneIcon(KubaiDuotoneIcons.search),
                      size: 18,
                      color: tokens.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        query.isEmpty ? l10n.exploreSearchHint : query,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(
                          size: 14,
                          color: query.isEmpty
                              ? tokens.textMuted
                              : tokens.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppPressable(
            key: const Key('explore-filter-capsule'),
            onTap: onFilter,
            semanticsLabel: filterCount > 0
                ? l10n.exploreFilterWithCount(filterCount)
                : l10n.exploreFilter,
            excludeChildSemantics: true,
            pressedColor: tokens.statePressed,
            pressedScale: 1,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  AppIcon(
                    const KubaiLineIcon(KubaiLineIcons.sliders),
                    size: 18,
                    color: tokens.textPrimary,
                  ),
                  if (filterCount > 0)
                    Positioned(
                      top: 11,
                      right: 11,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: tokens.actionPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
