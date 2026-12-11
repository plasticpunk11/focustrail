import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';

import '../../../../domain/services/archive_analytics.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../archive_l10n.dart';
import 'archive_card.dart';

class ArchiveOverviewCard extends StatelessWidget {
  const ArchiveOverviewCard({
    super.key,
    required this.summary,
    required this.window,
    required this.onOpenRecords,
  });

  final ArchiveSummary summary;
  final ArchiveRangeWindow window;
  final VoidCallback onOpenRecords;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ArchiveCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                l10n.archivePeriodFocus(archivePeriodName(l10n, window.range)),
                style: AppTextStyles.sans(size: 13, color: tokens.inkSecondary),
              ),
              const Spacer(),
              _Delta(summary: summary, tokens: tokens),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _Total(summary: summary, tokens: tokens),
                    const SizedBox(height: 9),
                    Text(
                      l10n.archiveActiveDaysSessions(
                        summary.activeDays,
                        summary.count,
                      ),
                      style: AppTextStyles.sans(
                        size: 13,
                        color: tokens.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _PurityRing(pct: summary.purityPct, tokens: tokens),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: tokens.hairline)),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _Stat(
                    value: summary.count == 0 ? '—' : '${summary.count}',
                    unit: l10n.archiveSessionCountUnit,
                    label: l10n.archiveSessionCount,
                    tokens: tokens,
                  ),
                ),
                _StatDivider(tokens: tokens),
                Expanded(
                  child: _Stat(
                    value: summary.avgDailyMin == 0
                        ? '—'
                        : '${summary.avgDailyMin}',
                    unit: l10n.archiveMinuteUnit,
                    label: l10n.archiveDailyAverage,
                    tokens: tokens,
                  ),
                ),
                _StatDivider(tokens: tokens),
                Expanded(
                  child: _Stat(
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
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.archiveOverviewCaption,
                  style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
                ),
              ),
              Semantics(
                button: true,
                child: GestureDetector(
                  key: const ValueKey<String>('archive-records'),
                  onTap: onOpenRecords,
                  child: Text(
                    l10n.archiveViewRecords,
                    style: AppTextStyles.sans(
                      size: 13,
                      weight: FontWeight.w500,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Delta extends StatelessWidget {
  const _Delta({required this.summary, required this.tokens});

  final ArchiveSummary summary;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final int? delta = summary.deltaPct;
    if (delta == null) {
      return Text(
        AppLocalizations.of(context).archiveNoPreviousComparison,
        style: AppTextStyles.mono(size: 12, color: tokens.inkMuted),
      );
    }
    final bool negative = delta < 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          negative ? LucideIcons.arrowDownRight : LucideIcons.arrowUpRight,
          size: 12,
          color: negative ? tokens.inkSecondary : tokens.inkPrimary,
        ),
        const SizedBox(width: 3),
        Text(
          '${delta > 0 ? '+' : ''}$delta%',
          style: AppTextStyles.mono(
            size: 12,
            color: negative ? tokens.inkSecondary : tokens.inkPrimary,
          ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.summary, required this.tokens});

  final ArchiveSummary summary;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final int total = summary.totalMinutes;
    if (total <= 0) {
      return Text(
        '—',
        style: AppTextStyles.mono(
          size: 34,
          weight: FontWeight.w600,
          height: 1,
          letterSpacing: -1.5,
          color: tokens.inkPrimary,
        ),
      );
    }

    final int hours = total ~/ 60;
    final int minutes = total % 60;
    final TextStyle number = AppTextStyles.mono(
      size: 34,
      weight: FontWeight.w600,
      height: 1,
      letterSpacing: -1.5,
      color: tokens.inkPrimary,
    );
    final TextStyle unit = AppTextStyles.sans(
      size: 14,
      weight: FontWeight.w500,
      color: tokens.inkSecondary,
    );
    // 单位走 ARB：同卡片其余字段已本地化，这里不能混入英文 h/m（A3-archive-03）。
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<InlineSpan> spans = <InlineSpan>[];
    if (hours > 0) {
      spans
        ..add(TextSpan(text: '$hours', style: number))
        ..add(TextSpan(text: l10n.archiveHourUnit, style: unit))
        ..add(TextSpan(text: ' ', style: number));
    }
    spans
      ..add(TextSpan(text: '$minutes', style: number))
      ..add(TextSpan(text: l10n.archiveMinuteUnit, style: unit));

    return Text.rich(TextSpan(children: spans));
  }
}

class _PurityRing extends StatelessWidget {
  const _PurityRing({required this.pct, required this.tokens});

  final int? pct;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.archivePuritySemantics(
        pct == null ? l10n.archiveNoData : '$pct%',
      ),
      child: SizedBox(
        width: 76,
        height: 76,
        child: Stack(
          children: <Widget>[
            CustomPaint(
              size: const Size.square(76),
              painter: _PurityRingPainter(
                pct: pct,
                trackColor: tokens.bgElevated,
                valueColor: tokens.inkPrimary,
              ),
            ),
            Center(
              // P5-5：环径固定 76dp，文字放大时等比缩小，不溢出环外。
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      pct == null ? '—' : '$pct%',
                      style: AppTextStyles.mono(
                        size: 18,
                        weight: FontWeight.w600,
                        height: 1,
                        letterSpacing: -0.5,
                        color: tokens.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.archiveZeroDistraction,
                      style: AppTextStyles.sans(
                        size: 11,
                        color: tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PurityRingPainter extends CustomPainter {
  const _PurityRingPainter({
    required this.pct,
    required this.trackColor,
    required this.valueColor,
  });

  final int? pct;
  final Color trackColor;
  final Color valueColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 7;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.shortestSide / 2 - 6;
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    final int? value = pct;
    if (value == null || value <= 0) return;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = valueColor;
    final double sweep = math.pi * 2 * (value.clamp(0, 100) / 100);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_PurityRingPainter oldDelegate) =>
      oldDelegate.pct != pct ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.valueColor != valueColor;
}

class _Stat extends StatelessWidget {
  const _Stat({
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
        Text.rich(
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
              TextSpan(
                text: unit,
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w500,
                  color: tokens.inkMuted,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: AppTextStyles.sans(size: 12, color: tokens.inkMuted),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.tokens});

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
