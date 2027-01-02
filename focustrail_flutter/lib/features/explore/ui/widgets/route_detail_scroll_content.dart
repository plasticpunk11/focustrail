import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/map/trail_map.dart';
import 'route_detail_data.dart';
import 'route_detail_disclaimer.dart';
import 'route_detail_map_card.dart';
import 'route_detail_metrics.dart';
import 'route_detail_milestones.dart';
import 'route_detail_profile_strip.dart';
import 'route_detail_progress_cards.dart';
import 'route_detail_title.dart';

/// 路线详情滚动内容：标题、指标、个人进度、地图、里程碑与行前提示。
///
/// 纯展示区块；开始/解锁/里程碑定位等动作由页面 State 注入。
class RouteDetailScrollContent extends StatelessWidget {
  const RouteDetailScrollContent({
    super.key,
    required this.route,
    required this.catalog,
    required this.settings,
    required this.tokens,
    required this.titleReveal,
    required this.data,
    required this.isTop,
    required this.focusTarget,
    required this.mapCardKey,
    required this.bottomInset,
    required this.onUnlock,
    required this.onMilestoneTap,
  });

  final Route route;
  final TrailCatalog catalog;
  final UserSettings settings;
  final DesignTokens tokens;
  final Animation<double> titleReveal;
  final RouteDetailData data;
  final bool isTop;
  final MapFocusTarget? focusTarget;
  final GlobalKey mapCardKey;
  final double bottomInset;
  final VoidCallback onUnlock;
  final ValueChanged<Milestone> onMilestoneTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double textScale = MediaQuery.textScalerOf(context).scale(1);
    final double ctaAllowance = 96 + (textScale - 1).clamp(0.0, 1.0) * 48;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageWide,
        AppSpacing.s5,
        AppSpacing.pageWide,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          RouteDetailTitleBlock(
            route: route,
            tokens: tokens,
            reveal: titleReveal,
          ),
          const SizedBox(height: AppSpacing.s5),
          RouteDetailMetricsRow(
            route: route,
            tokens: tokens,
            maxEle: data.maxEle,
          ),
          const SizedBox(height: AppSpacing.s3),
          const RouteDetailPaceExplainer(),
          if (data.existingTrek != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s5),
            if (data.isCompleted)
              RouteDetailAchievementCard(
                trek: data.existingTrek!,
                tokens: tokens,
              )
            else
              RouteDetailProgressCard(
                route: route,
                trek: data.existingTrek!,
                walkedMeters: data.walkedMeters,
                progressPct: data.progressPct,
                tokens: tokens,
              ),
          ],
          const SizedBox(height: AppSpacing.s7),
          RouteDetailSectionHeader(
            title: l10n.exploreTrailPreview,
            tokens: tokens,
          ),
          const SizedBox(height: AppSpacing.s3),
          RouteDetailMapCard(
            key: mapCardKey,
            route: route,
            catalog: catalog,
            settings: settings,
            walkedMeters: data.walkedMeters,
            unlocked: data.unlocked,
            isTop: isTop,
            focusTarget: focusTarget,
            onUnlock: onUnlock,
          ),
          if (data.unlocked) ...<Widget>[
            const SizedBox(height: AppSpacing.s2),
            RouteDetailProfileStrip(
              route: route,
              walkedMeters: data.walkedMeters,
              maxEle: data.maxEle,
              tokens: tokens,
            ),
          ],
          const SizedBox(height: AppSpacing.s7),
          RouteDetailSectionHeader(
            title: l10n.exploreMilestonesCount(route.milestones.length),
            tokens: tokens,
          ),
          const SizedBox(height: AppSpacing.s3),
          RouteDetailMilestoneTimeline(
            route: route,
            walkedMeters: data.walkedMeters,
            tokens: tokens,
            onTap: onMilestoneTap,
          ),
          const SizedBox(height: AppSpacing.s7),
          RouteDetailDisclaimer(
            route: route,
            tokens: tokens,
            maxEle: data.maxEle,
          ),
          if (data.credit != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s5),
            const AppSeparator(),
            const SizedBox(height: AppSpacing.s3),
            Text(
              l10n.exploreCoverCredit(data.credit!.displaySummary),
              style: AppTextStyles.caption(color: tokens.textMuted),
            ),
          ],
          SizedBox(height: ctaAllowance + bottomInset),
        ],
      ),
    );
  }
}
