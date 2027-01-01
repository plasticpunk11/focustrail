import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';

/// 无卡片主总结：总时长、同期对比、洞察、三项指标与查看记录入口。
class ArchiveHero extends StatelessWidget {
  const ArchiveHero({
    super.key,
    required this.data,
    required this.onOpenRecords,
  });

  final ArchiveAnalyticsData data;
  final VoidCallback onOpenRecords;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ArchiveSummary summary = data.summary;
    final String compare = archiveCompareLabel(l10n, summary, data.window);
    final String peakLabel = archivePeakBucketLabel(l10n, data);
    final String windowLabel = archiveHourWindowLabel(data.hourly);

    String? insight;
    if (data.hourly.hasEnoughData && windowLabel.isNotEmpty) {
      if (peakLabel.isEmpty) {
        insight = l10n.archiveHeroInsightEmptyWindow(windowLabel);
      } else if (data.window.isCurrent &&
          data.window.period == ArchivePeriod.day) {
        insight = l10n.archiveHeroInsightToday(peakLabel, windowLabel);
      } else {
        insight = l10n.archiveHeroInsight(peakLabel, windowLabel);
      }
    } else if (peakLabel.isNotEmpty) {
      insight = l10n.archiveHeroInsightNoWindow(peakLabel);
    }

    final int zeroDistraction =
        summary.count -
        (summary.purityPct == null
            ? 0
            : ((summary.count * (summary.purityPct! / 100)).round()));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  archiveHeroFocusLabel(context, data.window),
                  maxLines: 1,
                  style: AppTextStyles.sans(
                    size: 14,
                    weight: FontWeight.w600,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  compare,
                  maxLines: 1,
                  style: AppTextStyles.sans(
                    size: 12,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Total(minutes: summary.totalMinutes, tokens: tokens),
        const SizedBox(height: 8),
        Text(
          l10n.archiveActiveDaysSessions(summary.activeDays, summary.count),
          style: AppTextStyles.sans(size: 13, color: tokens.inkSecondary),
        ),
        if (insight != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            insight,
            style: AppTextStyles.sans(
              size: 13,
              height: 1.5,
              color: tokens.inkSecondary,
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Expanded(
              child: _Metric(
                value: summary.avgDailyMin == 0
                    ? '—'
                    : '${summary.avgDailyMin}',
                unit: l10n.archiveMinuteUnit,
                label: l10n.archiveDailyAverage,
                tokens: tokens,
              ),
            ),
            _Divider(tokens: tokens),
            Expanded(
              child: _Metric(
                value: summary.count == 0
                    ? '—'
                    : l10n.archiveHeroRatio(zeroDistraction, summary.count),
                unit: '',
                label: l10n.archiveHeroZeroDistraction,
                tokens: tokens,
              ),
            ),
            _Divider(tokens: tokens),
            Expanded(
              child: _Metric(
                value: summary.meters == 0
                    ? '—'
                    : (summary.meters / 1000).toStringAsFixed(1),
                unit: l10n.archiveKmUnit,
                label: l10n.archiveDistance,
                tokens: tokens,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(height: 1, color: tokens.hairline),
        Semantics(
          button: true,
          label: l10n.archiveViewTheseRecords(summary.count),
          child: GestureDetector(
            key: const ValueKey<String>('archive-records'),
            behavior: HitTestBehavior.opaque,
            onTap: onOpenRecords,
            child: SizedBox(
              height: 44,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.archiveViewTheseRecords(summary.count),
                        maxLines: 1,
                        style: AppTextStyles.sans(
                          size: 14,
                          weight: FontWeight.w600,
                          color: tokens.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                  AppIcon(
                    const KubaiLineIcon(KubaiLineIcons.arrowRight),
                    size: 17,
                    color: tokens.inkPrimary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.minutes, required this.tokens});

  final int minutes;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (minutes <= 0) {
      return Text(
        '—',
        style: AppTextStyles.mono(
          size: 40,
          weight: FontWeight.w600,
          height: 1,
          letterSpacing: -1.6,
          color: tokens.inkPrimary,
        ),
      );
    }
    final int hours = minutes ~/ 60;
    final int rest = minutes % 60;
    final TextStyle number = AppTextStyles.mono(
      size: 40,
      weight: FontWeight.w600,
      height: 1,
      letterSpacing: -1.6,
      color: tokens.inkPrimary,
    );
    final TextStyle unit = AppTextStyles.sans(
      size: 15,
      weight: FontWeight.w500,
      color: tokens.inkSecondary,
    );
    final List<InlineSpan> spans = <InlineSpan>[];
    if (hours > 0) {
      spans
        ..add(TextSpan(text: '$hours', style: number))
        ..add(TextSpan(text: l10n.archiveHourUnit, style: unit))
        ..add(TextSpan(text: ' ', style: number));
    }
    spans
      ..add(TextSpan(text: '$rest', style: number))
      ..add(TextSpan(text: l10n.archiveMinuteUnit, style: unit));
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(TextSpan(children: spans)),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.value,
    required this.unit,
    required this.label,
    required this.tokens,
  });

  final String value;
  final String unit;
  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: value,
                  style: AppTextStyles.mono(
                    size: 16,
                    weight: FontWeight.w600,
                    color: tokens.inkPrimary,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: unit,
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: FontWeight.w500,
                      color: tokens.textMuted,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.sans(size: 12, color: tokens.textMuted),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: tokens.hairline,
    );
  }
}
