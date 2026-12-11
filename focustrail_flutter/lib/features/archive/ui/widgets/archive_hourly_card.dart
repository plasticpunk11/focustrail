import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'archive_card.dart';

class ArchiveHourlyCard extends StatelessWidget {
  const ArchiveHourlyCard({
    super.key,
    required this.hourly,
    required this.maxMinutes,
  });

  final ArchiveHourlyDistribution hourly;
  final int maxMinutes;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Duration motion = _motion(context);
    final int? peakStart = hourly.peakStartHour;

    return ArchiveCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ArchiveSectionHead(
            title: l10n.archiveHoursTitle,
            subtitle: l10n.archiveHoursSubtitle,
            trailing: Icon(
              LucideIcons.clock,
              size: 17,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 82,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final ArchiveHourlyBucket bucket in hourly.buckets)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                              final bool peak =
                                  peakStart != null &&
                                  (bucket.hour == peakStart ||
                                      bucket.hour == peakStart + 1);
                              final double pct = bucket.minutes <= 0
                                  ? 0.03
                                  : (bucket.minutes / maxMinutes).clamp(
                                      0.1,
                                      1.0,
                                    );
                              return Align(
                                alignment: Alignment.bottomCenter,
                                child: AnimatedContainer(
                                  duration: motion,
                                  height: math.max(
                                    3,
                                    constraints.maxHeight * pct,
                                  ),
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: peak
                                        ? tokens.inkPrimary
                                        : tokens.inkPrimary.withValues(
                                            alpha: bucket.minutes <= 0
                                                ? 0.12
                                                : 0.28,
                                          ),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(3),
                                      topRight: Radius.circular(3),
                                      bottomLeft: Radius.circular(1),
                                      bottomRight: Radius.circular(1),
                                    ),
                                  ),
                                ),
                              );
                            },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              for (final int hour in const <int>[0, 6, 12, 18, 23])
                Text(
                  l10n.archiveHourLabel(hour),
                  style: AppTextStyles.mono(size: 10, color: tokens.inkMuted),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: tokens.bgElevated,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                Icon(LucideIcons.clock, size: 15, color: tokens.inkPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    hourly.hasEnoughData
                        ? TextSpan(
                            style: AppTextStyles.sans(
                              size: 13,
                              color: tokens.inkPrimary,
                            ),
                            children: <InlineSpan>[
                              TextSpan(text: l10n.archivePeakWindow),
                              TextSpan(
                                text: hourly.peakWindowLabel.isEmpty
                                    ? l10n.archiveHourlyPeakEmpty
                                    : hourly.peakWindowLabel,
                                style: AppTextStyles.mono(
                                  size: 13,
                                  weight: FontWeight.w600,
                                  color: tokens.inkPrimary,
                                ),
                              ),
                            ],
                          )
                        : TextSpan(
                            text: l10n.archivePeakHint,
                            style: AppTextStyles.sans(
                              size: 13,
                              color: tokens.inkPrimary,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Duration _motion(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    return media != null && media.disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);
  }
}
