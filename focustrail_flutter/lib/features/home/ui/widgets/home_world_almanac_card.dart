import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/world_now.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 首页「世界时令志」月度卡：展示当月世界各地的时令事件（离线、非实时）。
class HomeWorldAlmanacCard extends StatelessWidget {
  const HomeWorldAlmanacCard({
    super.key,
    required this.catalog,
    required this.month,
  });

  final WorldNowCatalog catalog;
  final int month;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<WorldAlmanacEvent> events = catalog.almanac
        .where((WorldAlmanacEvent e) => e.months.contains(month))
        .take(3)
        .toList(growable: false);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(LucideIcons.calendarDays, size: 14, color: tokens.inkMuted),
              const SizedBox(width: 6),
              Text(
                l10n.worldNowMonthlyTitle,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: tokens.inkSecondary,
                ),
              ),
              const Spacer(),
              Text(
                l10n.worldNowMonthlySubtitle(month),
                style: AppTextStyles.mono(size: 10, color: tokens.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (events.isEmpty)
            Text(
              l10n.worldNowMonthlyEmpty,
              style: AppTextStyles.sans(size: 11.5, color: tokens.inkMuted),
            )
          else
            for (final WorldAlmanacEvent event in events) ...<Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.inkMuted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${catalog.placeById(event.placeId)?.name ?? event.placeId} · ${event.title}',
                          style: AppTextStyles.sans(
                            size: 12,
                            weight: FontWeight.w600,
                            color: tokens.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          event.line,
                          style: AppTextStyles.sans(
                            size: 11,
                            height: 1.4,
                            color: tokens.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (event != events.last) const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}
