import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/services/track_geometry.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 沿途里程碑时间线：轨迹插值海拔前缀 + 已达/下一站状态。
class RouteDetailMilestoneTimeline extends StatelessWidget {
  const RouteDetailMilestoneTimeline({
    super.key,
    required this.route,
    required this.walkedMeters,
    required this.tokens,
    required this.onTap,
  });

  final Route route;
  final double walkedMeters;
  final DesignTokens tokens;
  final ValueChanged<Milestone> onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 海拔前缀由轨迹插值统一计算，note 文案不再内嵌海拔（四语数据已清理）。
    final CumulativeTrack track = buildCumulativeTrack(
      route.coordinates,
      route.distanceKm,
    );
    int nextIndex = -1;
    for (int i = 0; i < route.milestones.length; i += 1) {
      if (walkedMeters < route.milestones[i].km * 1000 - 1) {
        nextIndex = i;
        break;
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 27,
            top: 30,
            bottom: 30,
            child: Container(width: 1, color: tokens.borderHairline),
          ),
          Column(
            children: <Widget>[
              for (int i = 0; i < route.milestones.length; i += 1)
                RouteDetailMilestoneRow(
                  milestone: route.milestones[i],
                  noteText:
                      '${getPositionAtMeters(track, route.milestones[i].km * 1000).ele.round()} m'
                      ' · ${route.milestones[i].note}',
                  reached: walkedMeters >= route.milestones[i].km * 1000 - 1,
                  isNext: i == nextIndex,
                  focusRemaining: i == nextIndex && walkedMeters > 0
                      ? l10n.exploreFocusRemaining(
                          formatDurationCompact(
                            (route.milestones[i].km * 1000 - walkedMeters) /
                                kMetersPerFocusMinute *
                                60,
                          ),
                        )
                      : null,
                  tokens: tokens,
                  onTap: () => onTap(route.milestones[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class RouteDetailMilestoneRow extends StatelessWidget {
  const RouteDetailMilestoneRow({
    super.key,
    required this.milestone,
    required this.noteText,
    required this.reached,
    required this.isNext,
    required this.tokens,
    required this.onTap,
    this.focusRemaining,
  });

  final Milestone milestone;
  final String noteText;
  final bool reached;
  final bool isNext;
  final DesignTokens tokens;
  final VoidCallback onTap;

  /// 进行中状态下「下一站」的专注倒计时副文案（规格 §3.2E）。
  final String? focusRemaining;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String distanceLabel = milestone.km <= 0
        ? l10n.exploreMilestoneStart
        : l10n.mapPinDistance(milestone.km.toStringAsFixed(1));
    final String? badge = isNext
        ? (milestone.isFinish
              ? l10n.exploreMilestoneFinish
              : l10n.exploreMilestoneNext)
        : (milestone.isFinish ? l10n.exploreMilestoneFinish : null);
    return AppPressable(
      onTap: onTap,
      semanticsLabel: l10n.exploreMilestoneSemantics(
        milestone.name,
        distanceLabel,
      ),
      excludeChildSemantics: true,
      pressedScale: 1,
      pressedColor: tokens.statePressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: AppSpacing.s3,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 26,
              child: Center(
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reached
                        ? tokens.actionPrimary
                        : (isNext
                              ? tokens.actionPrimary.withValues(alpha: 0.12)
                              : tokens.surfaceDefault),
                    border: Border.all(
                      color: reached
                          ? tokens.actionPrimary.withValues(alpha: 0)
                          : (isNext
                                ? tokens.actionPrimary
                                : tokens.borderHairline),
                      width: isNext ? 1.6 : 1,
                    ),
                  ),
                  child: AppIcon(
                    reached
                        ? const KubaiLineIcon(KubaiLineIcons.check)
                        : _milestoneIcon(milestone),
                    size: reached ? 12 : 11,
                    color: reached
                        ? tokens.actionPrimaryInk
                        : (isNext ? tokens.textPrimary : tokens.textMuted),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          milestone.name,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label(
                            size: 14,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Text(
                        distanceLabel,
                        style: AppTextStyles.numeric(
                          size: 12,
                          weight: FontWeight.w500,
                          color: tokens.textMuted,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s1),
                      // P0：行内「可定位」affordance，替代「点节点定位」黑话。
                      AppIcon(
                        const KubaiDuotoneIcon(KubaiDuotoneIcons.mapPin),
                        size: 14,
                        color: tokens.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (badge != null) ...<Widget>[
                        Container(
                          margin: const EdgeInsets.only(top: 1),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isNext && !reached
                                ? tokens.actionPrimary
                                : tokens.surfaceRaised,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            badge,
                            style: AppTextStyles.badge(
                              color: isNext && !reached
                                  ? tokens.actionPrimaryInk
                                  : tokens.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s2),
                      ],
                      Expanded(
                        child: Text(
                          noteText,
                          style: AppTextStyles.caption(
                            color: tokens.textSecondary,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (focusRemaining != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      focusRemaining!,
                      style: AppTextStyles.numeric(
                        size: 12,
                        weight: FontWeight.w500,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _milestoneIcon(Milestone milestone) {
  if (milestone.isFinish) return const KubaiDuotoneIcon(KubaiDuotoneIcons.flag);
  switch (milestone.icon) {
    case MilestoneIcon.start:
      return const KubaiDuotoneIcon(KubaiDuotoneIcons.flag);
    case MilestoneIcon.village:
      return const KubaiDuotoneIcon(KubaiDuotoneIcons.home);
    case MilestoneIcon.camp:
      return const KubaiDuotoneIcon(KubaiDuotoneIcons.tent);
    case MilestoneIcon.pass:
      return const KubaiDuotoneIcon(KubaiDuotoneIcons.mountain);
    case MilestoneIcon.peak:
      return const KubaiLineIcon(KubaiLineIcons.mountainSnow);
  }
}
