import 'package:flutter/widgets.dart' hide Route;
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_progress.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/milestone.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/trek.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 已完成态成就卡（规格 §3.2F）：完走日期 + 累计专注大数字。
/// 「查看徒步手账」入口属 P2，暂不加入。
class RouteDetailAchievementCard extends StatelessWidget {
  const RouteDetailAchievementCard({
    super.key,
    required this.trek,
    required this.tokens,
  });

  final Trek trek;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? finishedAt = trek.finishedAt == null
        ? null
        : DateTime.tryParse(trek.finishedAt!);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              KubaiLineIcon(
                KubaiLineIcons.circleCheck,
                size: 18,
                color: tokens.actionPrimary,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  finishedAt != null
                      ? l10n.exploreFinishedOn(finishedAt)
                      : l10n.exploreFinished,
                  style: AppTextStyles.label(
                    size: 14,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s1,
                  children: <Widget>[
                    Text(
                      formatDurationCompact(trek.focusSecondsTotal),
                      style: AppTextStyles.numeric(
                        size: 22,
                        weight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        l10n.exploreFocusTotalLabel,
                        style: AppTextStyles.caption(
                          color: tokens.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  formatDistance(trek.walkedMeters),
                  style: AppTextStyles.numeric(
                    size: 12,
                    weight: FontWeight.w600,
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

/// 进行中进度卡（规格 §3.2F）：前置到地图之前，新增下一站专注倒计时主行。
class RouteDetailProgressCard extends StatelessWidget {
  const RouteDetailProgressCard({
    super.key,
    required this.route,
    required this.trek,
    required this.walkedMeters,
    required this.progressPct,
    required this.tokens,
  });

  final Route route;
  final Trek trek;
  final double walkedMeters;
  final double progressPct;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Milestone? next;
    for (final Milestone milestone in route.milestones) {
      if (walkedMeters < milestone.km * 1000 - 1) {
        next = milestone;
        break;
      }
    }
    final String? nextLine = next == null
        ? null
        : l10n.exploreNextStopFocus(
            next.name,
            formatDurationCompact(
              (next.km * 1000 - walkedMeters) / kMetersPerFocusMinute * 60,
            ),
          );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.exploreYourJourney,
                  style: AppTextStyles.label(
                    size: 14,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Text(
                  '${formatDistance(walkedMeters)} '
                  '(${progressPct.toStringAsFixed(1)}%)',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.numeric(
                    size: 12,
                    weight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          AppProgress(
            value: progressPct / 100,
            height: 4,
            semanticsLabel: l10n.exploreHikeProgressSemantics(
              progressPct.toStringAsFixed(1),
            ),
          ),
          if (nextLine != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s3),
            Text(
              nextLine,
              style: AppTextStyles.label(size: 14, color: tokens.textPrimary),
            ),
          ],
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s1,
            children: <Widget>[
              Text(
                l10n.exploreRemainingDistance(
                  formatDistance(route.totalMeters - walkedMeters),
                ),
                style: AppTextStyles.numeric(
                  size: 12,
                  weight: FontWeight.w500,
                  color: tokens.textSecondary,
                ),
              ),
              Text(
                l10n.exploreTotalDistance(route.distanceKm.toStringAsFixed(2)),
                style: AppTextStyles.numeric(
                  size: 12,
                  weight: FontWeight.w500,
                  color: tokens.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.exploreSessionStats(
              formatDurationCompact(trek.focusSecondsTotal),
              trek.distractionCount,
              trek.abandonCount,
            ),
            style: AppTextStyles.caption(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
