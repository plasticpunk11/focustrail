import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'diary_round_button.dart';

/// 日记刊头：左侧月历按钮 + 衬线标题「日记」与等宽统计 + 右侧「全部」与说明钮。
class DiaryMasthead extends StatelessWidget {
  const DiaryMasthead({
    super.key,
    required this.title,
    required this.meta,
    required this.onCalendar,
    required this.onAll,
    required this.onInfo,
  });

  final String title;
  final String meta;

  /// 为空时月历按钮禁用（加载中 / 加载失败）。
  final VoidCallback? onCalendar;
  final VoidCallback? onAll;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Row(
        children: <Widget>[
          DiaryRoundButton(
            key: const ValueKey<String>('journal-diary-calendar-button'),
            icon: const KubaiLineIcon(KubaiLineIcons.calendarDays),
            label: l10n.journalDiaryCalendarButton,
            onPressed: onCalendar,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.editorial(
                      size: 23,
                      weight: FontWeight.w600,
                      height: 1.15,
                      letterSpacing: 0.46,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ),
                if (meta.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.mono(
                      size: 9.5,
                      weight: FontWeight.w500,
                      height: 1.4,
                      letterSpacing: 0.095,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (onAll != null)
            _AllButton(
              key: const ValueKey<String>('journal-diary-all-button'),
              label: l10n.journalDiaryAll,
              onTap: onAll!,
              tokens: tokens,
            ),
          const SizedBox(width: 6),
          DiaryRoundButton(
            key: const ValueKey<String>('journal-diary-info-button'),
            icon: const KubaiLineIcon(KubaiLineIcons.info),
            label: l10n.journalDiaryInfoTitle,
            onPressed: onInfo,
          ),
        ],
      ),
    );
  }
}

class _AllButton extends StatelessWidget {
  const _AllButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.tokens,
  });

  final String label;
  final VoidCallback onTap;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.96,
      semanticsLabel: label,
      excludeChildSemantics: true,
      child: SizedBox(
        height: 44,
        child: Center(
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tokens.bgSurface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: tokens.hairline, width: 1),
            ),
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w600,
                height: 1.2,
                color: tokens.inkPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
