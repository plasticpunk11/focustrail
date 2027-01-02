import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 公共小工具：km 展示去掉尾随 .0（指标行与海拔剖条共用）。
String formatRouteKm(double km) {
  final String fixed = km.toStringAsFixed(1);
  return fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
}

/// 双单位指标行：里程/专注成本、爬升/最高海拔、难度。
class RouteDetailMetricsRow extends StatelessWidget {
  const RouteDetailMetricsRow({
    super.key,
    required this.route,
    required this.tokens,
    required this.maxEle,
  });

  final Route route;
  final DesignTokens tokens;
  final double maxEle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double focusSeconds = route.totalMeters / kMetersPerFocusMinute * 60;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      decoration: BoxDecoration(
        color: tokens.surfaceDefault,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: tokens.borderHairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: RouteDetailMetricCell(
              value: l10n.mapPinDistance(formatRouteKm(route.distanceKm)),
              label: l10n.exploreFocusCost(formatDurationCompact(focusSeconds)),
              tokens: tokens,
            ),
          ),
          RouteDetailMetricDivider(tokens: tokens),
          Expanded(
            child: RouteDetailMetricCell(
              value: '${route.elevationGainM} m',
              label: l10n.exploreGainAndMax(maxEle.round()),
              tokens: tokens,
            ),
          ),
          RouteDetailMetricDivider(tokens: tokens),
          Expanded(
            child: RouteDetailDifficultyMetric(
              difficulty: route.difficulty,
              tokens: tokens,
            ),
          ),
        ],
      ),
    );
  }
}

class RouteDetailMetricCell extends StatelessWidget {
  const RouteDetailMetricCell({
    super.key,
    required this.value,
    required this.label,
    required this.tokens,
  });

  final String value;
  final String label;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          textAlign: TextAlign.center,
          style: AppTextStyles.numeric(size: 22, color: tokens.textPrimary),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.caption(color: tokens.textSecondary),
        ),
      ],
    );
  }
}

class RouteDetailDifficultyMetric extends StatelessWidget {
  const RouteDetailDifficultyMetric({
    super.key,
    required this.difficulty,
    required this.tokens,
  });

  final int difficulty;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          label: l10n.exploreDifficultySemantics(difficulty),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 5; i += 1)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.3),
                  child: RouteDetailSolidStar(
                    size: 12,
                    color: i < difficulty
                        ? tokens.actionPrimary
                        : tokens.borderControl.withValues(alpha: 0.4),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          l10n.exploreDifficultyValue(_difficultyLabel(l10n, difficulty)),
          textAlign: TextAlign.center,
          style: AppTextStyles.caption(color: tokens.textSecondary),
        ),
      ],
    );
  }
}

class RouteDetailMetricDivider extends StatelessWidget {
  const RouteDetailMetricDivider({super.key, required this.tokens});

  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: tokens.borderHairline);
  }
}

/// 内容区小节标题：左侧色条 + 标题。
class RouteDetailSectionHeader extends StatelessWidget {
  const RouteDetailSectionHeader({
    super.key,
    required this.title,
    required this.tokens,
  });

  final String title;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: tokens.actionPrimary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.title(
                size: 18,
                letterSpacing: 0.2,
                color: tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// P0：实心难度星。原线框星仅改颜色，5/5 满难度看起来像「未评分」。
class RouteDetailSolidStar extends StatelessWidget {
  const RouteDetailSolidStar({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _StarPainter(color));
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double outer = size.width / 2;
    final double inner = outer * 0.42;
    final Path path = Path();
    for (int i = 0; i < 10; i += 1) {
      final double radius = i.isEven ? outer : inner;
      final double angle = -math.pi / 2 + i * math.pi / 5;
      final double x = cx + radius * math.cos(angle);
      final double y = cy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) => oldDelegate.color != color;
}

String _difficultyLabel(AppLocalizations l10n, int difficulty) {
  final List<String> labels = <String>[
    l10n.difficultyEasy1,
    l10n.difficultyEasy2,
    l10n.difficultyModerate,
    l10n.difficultyHard,
    l10n.difficultyExtreme,
  ];
  final int index = (difficulty - 1).clamp(0, labels.length - 1).toInt();
  return labels[index];
}
