import 'dart:math' as math;

import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/painting/elevation_profile_painter.dart';
import 'route_detail_metrics.dart';

/// 紧凑海拔剖面条（仅已解锁显示；规格 §3.2D）。
///
/// 复用 [ElevationProfileGeometry] 与现有 painter：已走段 ctaBg 填充 10%，
/// 未走段 inkMuted 40% 虚线；进行中显示「你在这里」旗标标签。
class RouteDetailProfileStrip extends StatelessWidget {
  const RouteDetailProfileStrip({
    super.key,
    required this.route,
    required this.walkedMeters,
    required this.maxEle,
    required this.tokens,
  });

  final Route route;
  final double walkedMeters;
  final double maxEle;
  final DesignTokens tokens;

  static const double _chartHeight = 70;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ElevationProfileGeometry geometry = ElevationProfileGeometry.compute(
      route: route,
      walkedMeters: walkedMeters,
      height: _chartHeight,
    );
    final bool showHere = walkedMeters > 0 && walkedMeters < route.totalMeters;
    return Semantics(
      label: l10n.exploreProfileSemantics(
        formatDistance(walkedMeters),
        formatDistance(route.totalMeters),
        maxEle.round(),
      ),
      container: true,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        decoration: BoxDecoration(
          color: tokens.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${maxEle.round()} m',
              style: AppTextStyles.mono(size: 11.5, color: tokens.textMuted),
            ),
            const SizedBox(height: 2),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                // painter 按 viewBox 320×70 等比缩放，标签坐标同比例换算。
                final double scale = constraints.maxWidth / 320;
                final double hereX = geometry.walkedX * scale;
                final double flagTopY = (geometry.walkedPoint.dy - 13) * scale;
                return SizedBox(
                  height: _chartHeight * scale,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: ElevationProfilePainter(
                            geometry: geometry,
                            lineColor: tokens.ctaBg,
                            surfaceColor: tokens.bgSurface,
                            height: _chartHeight,
                            unwalkedColor: tokens.textMuted,
                            unwalkedAlpha: 0.4,
                            fillTopAlpha: 0.10,
                          ),
                        ),
                      ),
                      if (showHere)
                        Positioned(
                          left: (hereX - 30).clamp(
                            0.0,
                            math.max(0.0, constraints.maxWidth - 60),
                          ),
                          top: math.max(0.0, flagTopY - 16),
                          child: SizedBox(
                            width: 60,
                            child: Text(
                              l10n.exploreYouAreHere,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.sans(
                                size: 11.5,
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 2),
            Row(
              children: <Widget>[
                Text(
                  '0 km',
                  style: AppTextStyles.mono(
                    size: 11.5,
                    color: tokens.textMuted,
                  ),
                ),
                const Spacer(),
                Text(
                  '${formatRouteKm(route.distanceKm)} km',
                  style: AppTextStyles.mono(
                    size: 11.5,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
