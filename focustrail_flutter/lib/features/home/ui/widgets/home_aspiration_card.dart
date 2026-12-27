import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/aspiration.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'aspiration_copy.dart';

/// 首页心愿卡：同一张卡随类型变化（地点型 / 事件型 / 已达成 / 空态）。
class HomeAspirationCard extends StatelessWidget {
  const HomeAspirationCard({
    super.key,
    required this.aspirations,
    required this.totalKm,
    required this.totalFocusMinutes,
    required this.now,
    required this.onOpen,
  });

  final List<Aspiration> aspirations;
  final double totalKm;
  final double totalFocusMinutes;
  final DateTime now;
  final VoidCallback onOpen;

  Aspiration? get _featured {
    for (final Aspiration a in aspirations) {
      if (!a.isAchieved) return a;
    }
    return aspirations.isEmpty ? null : aspirations.first;
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Aspiration? featured = _featured;
    final String subtitle = featured == null
        ? l10n.aspirationHomeEmpty
        : featured.isAchieved
        ? aspirationAchievedLine(l10n, featured, locale: l10n.localeName)
        : aspirationProgressLine(
            l10n,
            featured,
            totalKm: totalKm,
            totalFocusMinutes: totalFocusMinutes,
            now: now,
          );
    return Semantics(
      button: true,
      label: l10n.aspirationHomeOpen,
      child: GestureDetector(
        key: const Key('home-aspiration-card'),
        onTap: onOpen,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            color: tokens.bgSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.hairline),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tokens.bgElevated,
                  shape: BoxShape.circle,
                  border: Border.all(color: tokens.hairline),
                ),
                child: Icon(
                  featured?.isPlace == true
                      ? LucideIcons.mapPin
                      : LucideIcons.sparkles,
                  size: 16,
                  color: tokens.inkPrimary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          l10n.aspirationHomeTitle,
                          style: AppTextStyles.sans(
                            size: 10.5,
                            letterSpacing: 0.6,
                            color: tokens.inkMuted,
                          ),
                        ),
                        if (featured != null) ...<Widget>[
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              featured.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sans(
                                size: 13.5,
                                weight: FontWeight.w600,
                                color: tokens.inkPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sans(
                        size: 11.5,
                        height: 1.35,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(LucideIcons.chevronRight, size: 15, color: tokens.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
