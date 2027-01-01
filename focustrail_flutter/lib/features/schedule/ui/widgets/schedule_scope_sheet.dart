import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/schedule_actions.dart';

/// 重复条目的改动范围选择：仅这一次 / 这次及以后 / 整个系列。
class ScheduleScopeSheet extends StatelessWidget {
  const ScheduleScopeSheet({super.key, required this.date});

  final DateTime date;

  static Future<ScheduleApplyScope?> show(
    BuildContext context, {
    required DateTime date,
  }) => showAppSheet<ScheduleApplyScope>(
    context,
    builder: (BuildContext sheetContext) => ScheduleScopeSheet(date: date),
  );

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.scheduleScopeTitle,
          style: AppTextStyles.editorial(
            size: 20,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.scheduleScopeQuestion,
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w500,
            color: tokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 16),
        _ScopeOption(
          optionKey: 'scope-single',
          icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.calendarDays),
          title: l10n.scheduleScopeOnce,
          description: l10n.scheduleScopeOnceHint(date),
          onTap: () => Navigator.of(context).pop(ScheduleApplyScope.single),
        ),
        const SizedBox(height: 8),
        _ScopeOption(
          optionKey: 'scope-this-and-future',
          icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.calendarClock),
          title: l10n.scheduleScopeThisAndFuture,
          description: l10n.scheduleScopeThisAndFutureHint(date),
          onTap: () =>
              Navigator.of(context).pop(ScheduleApplyScope.thisAndFuture),
        ),
        const SizedBox(height: 8),
        _ScopeOption(
          optionKey: 'scope-all',
          icon: const KubaiLineIcon(KubaiLineIcons.rotateCw),
          title: l10n.scheduleScopeAll,
          description: l10n.scheduleScopeAllHint,
          onTap: () => Navigator.of(context).pop(ScheduleApplyScope.all),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            alignment: Alignment.center,
            child: Text(
              l10n.commonCancel,
              style: AppTextStyles.sans(
                size: 13,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScopeOption extends StatelessWidget {
  const _ScopeOption({
    required this.optionKey,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final String optionKey;
  final Widget icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return GestureDetector(
      key: ValueKey<String>(optionKey),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: tokens.bgElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tokens.hairline, width: 0.8),
        ),
        child: Row(
          children: <Widget>[
            AppIcon(icon, size: 18, color: tokens.inkSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.sans(
                      size: 14,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: FontWeight.w500,
                      color: tokens.textMuted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            KubaiLineIcon(
              KubaiLineIcons.chevronRight,
              size: 16,
              color: tokens.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
