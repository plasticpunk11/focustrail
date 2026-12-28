import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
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
    final BorderRadius radius = BorderRadius.circular(999);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: 44,
          padding: const EdgeInsets.only(left: 14, right: 6),
          decoration: BoxDecoration(
            color: tokens.bgSurface.withValues(alpha: 0.9),
            borderRadius: radius,
            border: Border.all(color: tokens.hairline),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.12),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  button: true,
                  label: AppLocalizations.of(context).exploreSearchHint,
                  child: GestureDetector(
                    key: const Key('explore-search-capsule'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onOpen,
                    child: Row(
                      children: <Widget>[
                        AppIcon(
                          const KubaiDuotoneIcon(KubaiDuotoneIcons.search),
                          size: 16,
                          color: tokens.inkMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            query.isEmpty
                                ? AppLocalizations.of(context).exploreSearchHint
                                : query,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sans(
                              size: 12,
                              color: query.isEmpty
                                  ? tokens.inkMuted
                                  : tokens.inkPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: AppLocalizations.of(context).exploreFilter,
                child: GestureDetector(
                  key: const Key('explore-filter-capsule'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onFilter,
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        AppIcon(
                          const KubaiLineIcon(KubaiLineIcons.sliders),
                          size: 15,
                          color: tokens.inkPrimary,
                        ),
                        if (filterCount > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: tokens.inkPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
