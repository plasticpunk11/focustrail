import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/text_styles.dart';
import '../../../../domain/models/diary.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/support/format.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// 明信片纸卡配色：固定奶油纸色，不随深浅主题切换。
abstract final class PostcardPalette {
  static const Color paperTop = Color(0xFFFBF8EF);
  static const Color paperBottom = Color(0xFFF7F2E7);
  static const Color paperDot = Color(0xFFF1ECDF);
  static const Color frame = Color(0xFFE5E0D7);
  static const Color divider = Color(0xFFDDD4C6);
  static const Color ink = Color(0xFF2A241E);
  static const Color muted = Color(0xFF8B7E6D);
  static const Color trailRed = Color(0xFFC24938);
  static const Color trailDash = Color(0xFFC9C0B2);
  static const Color trailNode = Color(0xFFB8AE9F);
  static const Color arrowBg = Color(0xFFFFFFFF);
  static const Color arrowInk = Color(0xFF3B443F);
  static const Color arrowBorder = Color(0xFFE7E1D6);
  static const Color shadow = Color(0x222A241E);
}

/// 齿边半径：参考稿 376dp 宽卡约 3.25dp，随卡宽等比缩放。
double postcardNotchRadius(double width) =>
    (width * 0.0087).clamp(1.6, 4.0).toDouble();

/// 齿边纸卡外轮廓（圆角矩形减去四边半圆缺口）。
Path buildPostcardPaperPath(Size size, double notchRadius) {
  final double r = notchRadius;
  final Path paper = Path()
    ..addRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r * 1.5)),
    );
  final Path notches = Path();
  void addEdge(double length, Offset Function(double t) at) {
    if (length <= r * 2) return;
    final double pitch = r * 4.65;
    final double corner = math.min(length / 2, pitch * 0.85);
    final double span = length - corner * 2;
    final int intervals = math.max(0, (span / pitch).round());
    final int count = intervals + 1;
    for (int i = 0; i < count; i++) {
      final double t = intervals == 0
          ? length / 2
          : corner + span * i / intervals;
      notches.addOval(Rect.fromCircle(center: at(t), radius: r));
    }
  }

  addEdge(size.width, (double t) => Offset(t, 0));
  addEdge(size.width, (double t) => Offset(t, size.height));
  addEdge(size.height, (double t) => Offset(0, t));
  addEdge(size.height, (double t) => Offset(size.width, t));
  return Path.combine(ui.PathOperation.difference, paper, notches);
}

/// 邮票齿边纸卡：奶油纸底 + 点阵 + 细内框 + 齿边裁切。
class PostcardPaperSurface extends StatelessWidget {
  const PostcardPaperSurface({
    super.key,
    required this.child,
    this.notchRadius,
  });

  final Widget child;
  final double? notchRadius;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 330;
        final double radius = notchRadius ?? postcardNotchRadius(width);
        return CustomPaint(
          painter: _PostcardPaperPainter(notchRadius: radius),
          child: ClipPath(
            clipper: _PostcardPaperClipper(notchRadius: radius),
            child: child,
          ),
        );
      },
    );
  }
}

class _PostcardPaperClipper extends CustomClipper<Path> {
  const _PostcardPaperClipper({required this.notchRadius});

  final double notchRadius;

  @override
  Path getClip(Size size) => buildPostcardPaperPath(size, notchRadius);

  @override
  bool shouldReclip(covariant _PostcardPaperClipper oldClipper) =>
      oldClipper.notchRadius != notchRadius;
}

class _PostcardPaperPainter extends CustomPainter {
  const _PostcardPaperPainter({required this.notchRadius});

  final double notchRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final Path paper = buildPostcardPaperPath(size, notchRadius);
    canvas.drawPath(
      paper.shift(const Offset(0, 5)),
      Paint()
        ..color = PostcardPalette.shadow
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 10),
    );

    canvas.save();
    canvas.clipPath(paper);
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            PostcardPalette.paperTop,
            PostcardPalette.paperBottom,
          ],
        ).createShader(rect),
    );
    final double spacing = (size.width * 0.029).clamp(7.0, 11.0);
    final double dotRadius = (size.width * 0.003).clamp(0.7, 1.1);
    final Paint dotPaint = Paint()..color = PostcardPalette.paperDot;
    for (double y = spacing * 0.6; y < size.height; y += spacing) {
      for (double x = spacing * 0.6; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, dotPaint);
      }
    }
    final double inset = (size.width * 0.036).clamp(6.0, 12.0);
    final RRect frame = RRect.fromRectAndRadius(
      rect.deflate(inset),
      Radius.circular((size.width * 0.012).clamp(2.0, 4.0)),
    );
    canvas.drawRRect(
      frame,
      Paint()
        ..color = PostcardPalette.frame
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PostcardPaperPainter oldDelegate) =>
      oldDelegate.notchRadius != notchRadius;
}

/// 明信片正面纸卡：轨迹插画 + 分隔线 + 衬线引文 + 底部「路线 · 里程 / 日期」。
class PostcardCardFace extends StatelessWidget {
  const PostcardCardFace({
    super.key,
    required this.postcard,
    required this.l10n,
  });

  final DiaryPostcard postcard;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 330;
        final double scale = width / 330;
        final double inset = (width * 0.036).clamp(6.0, 12.0);
        final double horizontal = 16 * scale;
        final String quote = postcardMotivationQuote(l10n, postcard);
        final List<String> facts = <String>[
          postcard.routeName.trim(),
          _postcardDistanceLabel(l10n, postcard.distanceM),
        ].where((String s) => s.isNotEmpty).toList(growable: false);
        return PostcardPaperSurface(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              inset + horizontal,
              inset + 20 * scale,
              inset + horizontal,
              inset + 12 * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(
                  height: 58 * scale,
                  child: PostcardTrail(
                    track: postcard.track,
                    progress: postcard.trackProgress,
                  ),
                ),
                SizedBox(height: 8 * scale),
                Container(
                  height: 1,
                  margin: EdgeInsets.symmetric(horizontal: 6 * scale),
                  color: PostcardPalette.divider,
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 190 * scale),
                      child: Text(
                        quote,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.editorial(
                          size: 14.2 * scale,
                          weight: FontWeight.w600,
                          height: 1.65,
                          color: PostcardPalette.ink,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        facts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sans(
                          size: 10.5 * scale,
                          height: 1.3,
                          letterSpacing: 0.2 * scale,
                          color: PostcardPalette.muted,
                        ),
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    Text(
                      _postcardDateLabel(postcard.date),
                      maxLines: 1,
                      style: AppTextStyles.sans(
                        size: 10.5 * scale,
                        height: 1.3,
                        letterSpacing: 0.2 * scale,
                        color: PostcardPalette.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 明信片正面短句池：鼓舞 / 自我肯定，与徒步或漫游内容无关。
///
/// 字数已受控（CJK 每条 ≤ 13 字，英文每条 ≤ 50 字符），正面最多 2 行。
List<String> postcardMotivationQuotes(AppLocalizations l10n) => <String>[
  l10n.journalPostcardQuote1,
  l10n.journalPostcardQuote2,
  l10n.journalPostcardQuote3,
  l10n.journalPostcardQuote4,
  l10n.journalPostcardQuote5,
  l10n.journalPostcardQuote6,
  l10n.journalPostcardQuote7,
  l10n.journalPostcardQuote8,
  l10n.journalPostcardQuote9,
  l10n.journalPostcardQuote10,
  l10n.journalPostcardQuote11,
  l10n.journalPostcardQuote12,
];

/// 按明信片 ID 稳定选一句（切语言只换文案，不换序号）。
String postcardMotivationQuote(AppLocalizations l10n, DiaryPostcard postcard) {
  final List<String> quotes = postcardMotivationQuotes(l10n);
  int hash = 0;
  for (final int unit in postcard.id.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return quotes[hash % quotes.length];
}

String _postcardDateLabel(DateTime date) =>
    '${date.year}.${pad2(date.month)}.${pad2(date.day)}';

/// 里程：< 1km 用米，其余保留至多两位小数并去掉末尾 0（2.5 km）。
String _postcardDistanceLabel(AppLocalizations l10n, double meters) {
  if (meters < 1000) return formatDistance(meters);
  final String km = (meters / 1000)
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'\.?0+$'), '');
  return l10n.journalDiaryDistanceKm(km);
}

/// 真实轨迹插画：旋转 + 等比缩放后放进固定轨迹框，红色已完成段 + 虚线未完成段。
class PostcardTrail extends StatelessWidget {
  const PostcardTrail({super.key, required this.track, required this.progress});

  /// 真实轨迹坐标（少于 2 点时不绘制）。
  final List<LatLngPoint> track;

  /// 红色进度（0..1）。
  final double progress;

  @override
  Widget build(BuildContext context) {
    if (track.length < 2) return const SizedBox.expand();
    return CustomPaint(
      painter: _PostcardTrailPainter(track: track, progress: progress),
    );
  }
}

class _PostcardTrailPainter extends CustomPainter {
  const _PostcardTrailPainter({required this.track, required this.progress});

  final List<LatLngPoint> track;
  final double progress;

  static const int _maxSamples = 160;

  /// 未完成段上的空心途经点（按全轨迹弧长比例）。
  static const List<double> _nodeFractions = <double>[0.38, 0.70, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final List<Offset> fitted = _fitTrack(track, size);
    if (fitted.length < 2) return;
    final Path full = Path()..moveTo(fitted.first.dx, fitted.first.dy);
    for (int i = 1; i < fitted.length; i++) {
      full.lineTo(fitted[i].dx, fitted[i].dy);
    }
    final ui.PathMetric metric = full.computeMetrics().first;
    if (metric.length <= 0) return;
    final double unit = size.height / 58;
    final double clamped = progress.clamp(0.05, 1.0).toDouble();
    final double redEnd = metric.length * clamped;

    final Paint dashPaint = Paint()
      ..color = PostcardPalette.trailDash
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double dash = 4.2 * unit;
    final double gap = 4.2 * unit;
    double cursor = redEnd + gap * 0.8;
    while (cursor < metric.length) {
      final double end = math.min(metric.length, cursor + dash);
      canvas.drawPath(metric.extractPath(cursor, end), dashPaint);
      cursor += dash + gap;
    }

    final Paint nodeFill = Paint()..color = PostcardPalette.paperTop;
    final Paint nodeStroke = Paint()
      ..color = PostcardPalette.trailNode
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * unit;
    for (final double fraction in _nodeFractions) {
      final double distance = metric.length * fraction;
      if (distance <= redEnd + 2 * unit) continue;
      final Offset? center = _pointAt(metric, distance);
      if (center == null) continue;
      final double radius =
          (fraction == _nodeFractions.last ? 3.1 : 2.5) * unit;
      canvas.drawCircle(center, radius, nodeFill);
      canvas.drawCircle(center, radius, nodeStroke);
    }

    final Paint redPaint = Paint()
      ..color = PostcardPalette.trailRed
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (redEnd > 0) {
      canvas.drawPath(metric.extractPath(0, redEnd), redPaint);
    }

    canvas.drawCircle(
      fitted.first,
      3.3 * unit,
      Paint()..color = PostcardPalette.trailRed,
    );
    final Offset current = _pointAt(metric, redEnd) ?? fitted.last;
    canvas.drawCircle(
      current,
      7.8 * unit,
      Paint()..color = PostcardPalette.trailRed.withValues(alpha: 0.10),
    );
    canvas.drawCircle(
      current,
      6.6 * unit,
      Paint()
        ..color = PostcardPalette.trailRed.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * unit,
    );
    canvas.drawCircle(
      current,
      3.5 * unit,
      Paint()..color = PostcardPalette.trailRed,
    );
  }

  static Offset? _pointAt(ui.PathMetric metric, double distance) {
    final double clamped = distance.clamp(0.0, metric.length).toDouble();
    if (clamped >= metric.length) {
      return metric.getTangentForOffset(metric.length - 0.01)?.position;
    }
    return metric.getTangentForOffset(clamped)?.position;
  }

  /// 经纬度 → 局部平面 → 主轴旋转水平 → 等比缩放居中到固定留白框内。
  static List<Offset> _fitTrack(List<LatLngPoint> raw, Size size) {
    final List<LatLngPoint> valid = <LatLngPoint>[];
    for (final LatLngPoint p in raw) {
      if (!p.lat.isFinite || !p.lng.isFinite) continue;
      if (p.lat == 0 && p.lng == 0) continue;
      if (valid.isNotEmpty) {
        final LatLngPoint last = valid.last;
        if ((p.lat - last.lat).abs() < 1e-7 &&
            (p.lng - last.lng).abs() < 1e-7) {
          continue;
        }
      }
      valid.add(p);
    }
    if (valid.length < 2) return const <Offset>[];

    final double latRef = valid.first.lat;
    final double lngRef = valid.first.lng;
    final double cosLat = math
        .cos(latRef * math.pi / 180)
        .abs()
        .clamp(0.05, 1.0)
        .toDouble();
    final List<Offset> planar = valid
        .map(
          (LatLngPoint p) =>
              Offset((p.lng - lngRef) * cosLat, -(p.lat - latRef)),
        )
        .toList(growable: false);

    final List<Offset> sampled = _downsample(planar, _maxSamples);
    final double unit = size.height / 58;
    final double pad = 9 * unit;
    final double boxW = math.max(1, size.width - pad * 2);
    final double boxH = math.max(1, size.height - pad * 2);

    // 扫一圈倾角，选等比缩放到固定框后「画得最大」的方向。
    double bestAngle = 0;
    double bestScale = -1;
    const int sweep = 90;
    for (int i = 0; i < sweep; i++) {
      final double angle = math.pi * i / sweep;
      final double cosA = math.cos(angle);
      final double sinA = math.sin(angle);
      double minX = double.infinity;
      double maxX = double.negativeInfinity;
      double minY = double.infinity;
      double maxY = double.negativeInfinity;
      for (final Offset p in sampled) {
        final double x = p.dx * cosA - p.dy * sinA;
        final double y = p.dx * sinA + p.dy * cosA;
        minX = math.min(minX, x);
        maxX = math.max(maxX, x);
        minY = math.min(minY, y);
        maxY = math.max(maxY, y);
      }
      final double bw = maxX - minX;
      final double bh = maxY - minY;
      final double s = _fitScale(bw, bh, boxW, boxH);
      if (s > bestScale) {
        bestScale = s;
        bestAngle = angle;
      }
    }
    if (bestScale <= 0 || !bestScale.isFinite) return const <Offset>[];

    final double cosA = math.cos(bestAngle);
    final double sinA = math.sin(bestAngle);
    List<Offset> rotated = sampled
        .map(
          (Offset p) =>
              Offset(p.dx * cosA - p.dy * sinA, p.dx * sinA + p.dy * cosA),
        )
        .toList(growable: false);
    if (rotated.last.dx < rotated.first.dx) {
      rotated = rotated
          .map((Offset p) => Offset(-p.dx, -p.dy))
          .toList(growable: false);
    }
    double rx0 = rotated.first.dx;
    double rx1 = rx0;
    double ry0 = rotated.first.dy;
    double ry1 = ry0;
    for (final Offset p in rotated) {
      rx0 = math.min(rx0, p.dx);
      rx1 = math.max(rx1, p.dx);
      ry0 = math.min(ry0, p.dy);
      ry1 = math.max(ry1, p.dy);
    }
    final double bw = rx1 - rx0;
    final double bh = ry1 - ry0;
    final double scale = _fitScale(bw, bh, boxW, boxH);
    if (!scale.isFinite || scale <= 0) return const <Offset>[];
    final Offset bboxCenter = Offset((rx0 + rx1) / 2, (ry0 + ry1) / 2);
    final Offset boxCenter = Offset(size.width / 2, size.height / 2);
    return rotated
        .map(
          (Offset p) => Offset(
            (p.dx - bboxCenter.dx) * scale + boxCenter.dx,
            (p.dy - bboxCenter.dy) * scale + boxCenter.dy,
          ),
        )
        .toList(growable: false);
  }

  static double _fitScale(double bw, double bh, double boxW, double boxH) {
    if (bw <= 0 && bh <= 0) return 0;
    final double sx = bw > 0 ? boxW / bw : double.infinity;
    final double sy = bh > 0 ? boxH / bh : double.infinity;
    final double scale = math.min(sx, sy);
    return scale.isFinite ? scale : 0;
  }

  static List<Offset> _downsample(List<Offset> points, int max) {
    if (points.length <= max) return points;
    final int last = points.length - 1;
    return List<Offset>.generate(
      max,
      (int i) => points[(i * last / (max - 1)).round()],
      growable: false,
    );
  }

  @override
  bool shouldRepaint(covariant _PostcardTrailPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.track != track;
}
