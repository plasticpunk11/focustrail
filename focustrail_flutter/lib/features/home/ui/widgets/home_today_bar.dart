import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 今日专注卡：今日进度 + 连续天数 + 山径线 + 查看日程入口。
///
/// B5 试点（`docs/design.md` §3.2 / §3.4）：卡片 16 圆角 + `shadow.sm`；
/// 大数字 Allo 800 tabular，进度用 3dp 山径线 + 墨点；整卡可点进日程 Tab。
class HomeTodayBar extends StatelessWidget {
  const HomeTodayBar({
    super.key,
    required this.tokens,
    required this.todayMinutes,
    required this.dailyGoal,
    required this.streakDays,
    required this.onOpenSchedule,
  });

  final DesignTokens tokens;
  final int todayMinutes;
  final int dailyGoal;
  final int streakDays;
  final VoidCallback onOpenSchedule;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double ratio = dailyGoal <= 0
        ? 0
        : (todayMinutes / dailyGoal).clamp(0.0, 1.0).toDouble();
    final String semanticsLabel =
        '${l10n.homeTodayFocus} $todayMinutes '
        '${l10n.homeGoalMinutes(dailyGoal)} · '
        '${l10n.homeStreakDays(streakDays)}';
    final Duration motion = MotionTokens.adaptive(
      context,
      MotionTokens.pagePush,
      reduced: Duration.zero,
    );
    return AppPressable(
      key: const Key('home-today-bar'),
      onTap: onOpenSchedule,
      semanticsLabel: semanticsLabel,
      excludeChildSemantics: true,
      pressedScale: 0.995,
      child: Container(
        decoration: BoxDecoration(
          color: tokens.surfaceDefault,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: tokens.borderHairline),
          boxShadow: AppShadows.sm(tokens),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4,
          AppSpacing.s3,
          AppSpacing.s4,
          AppSpacing.s2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s1,
                    children: <Widget>[
                      Text(
                        l10n.homeTodayFocus,
                        style: AppTextStyles.label(color: tokens.textPrimary),
                      ),
                      Text(
                        '$todayMinutes',
                        style: AppTextStyles.numericLg(
                          color: tokens.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.homeGoalMinutes(dailyGoal),
                        style: AppTextStyles.caption(color: tokens.textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s1),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppIcon(
                        const KubaiDuotoneIcon(KubaiDuotoneIcons.flame),
                        size: 14,
                        color: tokens.statusWarning,
                      ),
                      const SizedBox(width: AppSpacing.s1),
                      Text(
                        l10n.homeStreakDays(streakDays),
                        style: AppTextStyles.caption(color: tokens.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s3),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: ratio),
              duration: motion,
              curve: MotionTokens.easeOutStrong,
              builder: (BuildContext context, double value, Widget? child) =>
                  _TrailTrack(tokens: tokens, ratio: value),
            ),
            const SizedBox(height: AppSpacing.s1),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: <Widget>[
                  Text(
                    '${(ratio * 100).toStringAsFixed(1)}%',
                    style: AppTextStyles.numericSm(color: tokens.textMuted),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            l10n.homeViewSchedule,
                            textAlign: TextAlign.right,
                            style: AppTextStyles.label(
                              size: 12,
                              color: tokens.textSecondary,
                            ),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 山径线：3dp 轨道 + 墨线填充 + 8dp 墨点（带表面描边）。
class _TrailTrack extends StatelessWidget {
  const _TrailTrack({required this.tokens, required this.ratio});

  final DesignTokens tokens;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          final double filled = (width * ratio.clamp(0.0, 1.0)).clamp(
            0.0,
            width,
          );
          final double dotLeft = (filled - 4).clamp(
            0.0,
            width > 8 ? width - 8 : 0,
          );
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                left: 0,
                right: 0,
                top: 2.5,
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.surfaceRaised,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
              if (filled > 0)
                Positioned(
                  left: 0,
                  top: 2.5,
                  width: filled,
                  height: 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.actionPrimary,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                  ),
                ),
              if (ratio > 0)
                Positioned(
                  left: dotLeft,
                  top: 0,
                  width: 8,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.actionPrimary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: tokens.surfaceDefault,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
