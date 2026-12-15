import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/plan_item.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'home_card_parts.dart';

/// 今日专注卡：进度 + 目标提示 + 日程摘要，点击进日程 Tab。
class HomeTodayCard extends StatelessWidget {
  const HomeTodayCard({
    super.key,
    required this.tokens,
    required this.todayMinutes,
    required this.dailyGoal,
    required this.streakDays,
    required this.blocks,
    required this.now,
    required this.onOpenSchedule,
  });

  final DesignTokens tokens;
  final int todayMinutes;
  final int dailyGoal;
  final int streakDays;
  final List<PlanItem> blocks;
  final DateTime now;
  final VoidCallback onOpenSchedule;

  String _hint(AppLocalizations l10n) {
    final int left = dailyGoal - todayMinutes > 0
        ? dailyGoal - todayMinutes
        : 0;
    if (left <= 0) return l10n.homeGoalDone;
    final int h = now.hour;
    if (h >= 23) return l10n.homeGoalLeftLate(left);
    if (h < 11) return l10n.homeGoalLeftMorning(left);
    if (h < 18) return l10n.homeGoalLeftAfternoon(left);
    return l10n.homeGoalLeftEvening(left);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // 新版日程按起始日期与重复规则展开；首页只统计开始日期覆盖今天的
    // 启用项，具体重复实例由日程页负责。这里不恢复已删除的 PlanBlock。
    final String todayIso =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final List<PlanItem> todays = blocks
        .where(
          (PlanItem b) => b.enabled && b.startDate.compareTo(todayIso) <= 0,
        )
        .toList(growable: false);
    final int nowMinute = now.hour * 60 + now.minute;
    final int doneCount = todays.where((PlanItem b) {
      return b.startMinute != null &&
          nowMinute >= b.startMinute! + b.durationMinutes;
    }).length;
    final double ratio = dailyGoal <= 0
        ? 0
        : (todayMinutes / dailyGoal).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onOpenSchedule,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: homeCardDecoration(tokens, radius: 18),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  l10n.homeTodayFocus,
                  style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
                ),
                const Spacer(),
                Text(
                  l10n.homeStreakDays(streakDays),
                  style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '$todayMinutes',
                  style: AppTextStyles.mono(
                    size: 26,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 3),
                  child: Text(
                    l10n.homeGoalMinutes(dailyGoal),
                    style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 5,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: ColoredBox(color: tokens.bgElevated),
                    ),
                    FractionallySizedBox(
                      widthFactor: ratio,
                      heightFactor: 1,
                      child: ColoredBox(color: tokens.inkPrimary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _hint(l10n),
              style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
            ),
            const SizedBox(height: 10),
            Container(height: 1, color: tokens.hairline),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.homeScheduleSummary(todays.length, doneCount),
                    style: AppTextStyles.sans(
                      size: 11.5,
                      weight: FontWeight.w600,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ),
                Text(
                  l10n.homeViewSchedule,
                  style: AppTextStyles.sans(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
