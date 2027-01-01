import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/route.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 纸面标题块：breadcrumb / 路线名 / 英文名 / intro / 最佳季节。
/// 入场 opacity 0→1 + translateY 12→0（一次性；规格 §5.1）。
class RouteDetailTitleBlock extends StatelessWidget {
  const RouteDetailTitleBlock({
    super.key,
    required this.route,
    required this.tokens,
    required this.reveal,
  });

  final Route route;
  final DesignTokens tokens;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: reveal,
      builder: (BuildContext context, Widget? child) {
        return Opacity(
          opacity: reveal.value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - reveal.value)),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${route.region} · ${route.themes.join(' · ')}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            route.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.editorial(
              size: 28,
              weight: FontWeight.w600,
              height: 1.15,
              letterSpacing: -0.2,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            route.englishName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sans(
              size: 12,
              letterSpacing: 0.2,
              color: tokens.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            route.intro,
            style: AppTextStyles.sans(
              size: 14,
              height: 1.7,
              color: tokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AppIcon(
                  const KubaiDuotoneIcon(KubaiDuotoneIcons.calendar),
                  size: 12,
                  color: tokens.textMuted,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.exploreBestSeason(route.bestSeason),
                  style: AppTextStyles.sans(
                    size: 12,
                    height: 1.5,
                    color: tokens.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 机制说明：全页唯一一次完整表述核心机制（one fact, one wording）。
class RouteDetailPaceExplainer extends StatelessWidget {
  const RouteDetailPaceExplainer({super.key});

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: KubaiDuotoneIcon(
            KubaiDuotoneIcons.timer,
            size: 14,
            color: tokens.inkSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.explorePaceMain(kMetersPerFocusMinute),
                style: AppTextStyles.sans(
                  size: 12.5,
                  weight: FontWeight.w500,
                  height: 1.4,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.explorePaceSub,
                style: AppTextStyles.sans(
                  size: 12,
                  height: 1.4,
                  color: tokens.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
