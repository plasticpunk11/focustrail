import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 路标尺：当前年份 + 01–12 月站点。
///
/// - 有日记的月份圆点为 warning 色；
/// - 当前可见月份为 ctaBg 胶囊；
/// - 点击月份回调由列表滚动定位（无日记月份由上层给轻提示）。
class DiaryWaypointRail extends StatelessWidget {
  const DiaryWaypointRail({
    super.key,
    required this.year,
    required this.month,
    required this.monthsWithEntries,
    required this.onTapMonth,
  });

  final int year;
  final int month;

  /// 当前年份内有日记的月份（1–12）。
  final Set<int> monthsWithEntries;
  final void Function(int year, int month) onTapMonth;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      width: 48,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 8,
            top: 28,
            bottom: 12,
            child: Container(width: 1, color: tokens.hairline),
          ),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                children: <Widget>[
                  SizedBox(
                    height: 18,
                    child: Center(
                      child: Text(
                        '$year',
                        maxLines: 1,
                        style: AppTextStyles.mono(
                          size: 10,
                          weight: FontWeight.w600,
                          height: 1.2,
                          letterSpacing: 0.2,
                          color: tokens.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (int m = 12; m >= 1; m -= 1)
                    _RailMonth(
                      key: ValueKey<String>('diary-rail-month-$m'),
                      month: m,
                      active: m == month,
                      hasEntry: monthsWithEntries.contains(m),
                      label: monthsWithEntries.contains(m)
                          ? l10n.journalDiaryRailMonthWithEntries(year, m)
                          : l10n.journalDiaryRailMonthNoEntries(year, m),
                      onTap: () => onTapMonth(year, m),
                      tokens: tokens,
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

class _RailMonth extends StatelessWidget {
  const _RailMonth({
    super.key,
    required this.month,
    required this.active,
    required this.hasEntry,
    required this.label,
    required this.onTap,
    required this.tokens,
  });

  final int month;
  final bool active;
  final bool hasEntry;
  final String label;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final Color dotBorder;
    if (active) {
      dotColor = tokens.ctaBg;
      dotBorder = tokens.ctaBg;
    } else if (hasEntry) {
      dotColor = tokens.warning;
      dotBorder = tokens.warning;
    } else {
      dotColor = const Color(0x00000000);
      dotBorder = tokens.hairline;
    }
    return SizedBox(
      height: 32,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 16,
            child: Center(
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: dotBorder, width: 1),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 32,
            height: 28,
            child: AppPressable(
              onTap: onTap,
              pressedScale: 0.94,
              semanticsLabel: label,
              semanticsSelected: active,
              excludeChildSemantics: true,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? tokens.ctaBg : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  month.toString().padLeft(2, '0'),
                  maxLines: 1,
                  style: AppTextStyles.mono(
                    size: 10.5,
                    weight: FontWeight.w600,
                    height: 1.2,
                    color: active ? tokens.ctaInk : tokens.inkSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
