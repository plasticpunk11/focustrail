import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 今日专注一行条：今日进度 + 连续天数 + 日程入口，点击进日程 Tab。
///
/// 约 44dp 高，取代旧版多层「今日专注」卡片；大字号下左侧信息自动换行。
/// 有进度时底部显示 2dp 细进度线，零进度不画线。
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
    return AppPressable(
      key: const Key('home-today-bar'),
      onTap: onOpenSchedule,
      semanticsLabel: semanticsLabel,
      excludeChildSemantics: true,
      pressedScale: 0.995,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tokens.hairline),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 2,
                          children: <Widget>[
                            Text(
                              l10n.homeTodayFocus,
                              style: AppTextStyles.sans(
                                size: 11,
                                color: tokens.textMuted,
                              ),
                            ),
                            Text(
                              '$todayMinutes '
                              '${l10n.homeGoalMinutes(dailyGoal)}',
                              style: AppTextStyles.mono(
                                size: 13,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 14,
                              color: tokens.hairline,
                            ),
                            Text(
                              l10n.homeStreakDays(streakDays),
                              style: AppTextStyles.sans(
                                size: 11,
                                color: tokens.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.tabSchedule,
                        style: AppTextStyles.sans(
                          size: 11.5,
                          weight: FontWeight.w600,
                          color: tokens.inkSecondary,
                        ),
                      ),
                      const SizedBox(width: 1),
                      AppIcon(
                        const KubaiLineIcon(KubaiLineIcons.chevronRight),
                        size: 12,
                        color: tokens.inkSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              if (ratio > 0)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: FractionallySizedBox(
                      widthFactor: ratio,
                      child: SizedBox(
                        height: 2,
                        child: ColoredBox(color: tokens.inkPrimary),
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
