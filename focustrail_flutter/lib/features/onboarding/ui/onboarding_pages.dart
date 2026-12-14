import 'dart:ui' show ColorFilter, PathMetric;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/text_styles.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'onboarding_theme.dart';
import 'onboarding_timeline.dart';
import 'widgets/onboarding_copy.dart';
import 'widgets/photo_print.dart';
import 'widgets/stamp_mark.dart';
import 'widgets/trail_line.dart';

/// 引导页数量（封面 + 5 个卖点 + 开始）。
const int onbPageCount = 7;

/// 引导页用到的本地素材：进入引导时统一预载，避免翻到照片页才闪。
const List<String> onbImages = <String>[
  'assets/images/route_cover_mist-trail.jpg',
  'assets/images/route_cover_fuji-yoshida.jpg',
  'assets/images/route_cover_tour-du-mont-blanc.jpg',
  'assets/images/photo_ridge_sunrise_1795263782120.jpg',
  'assets/images/photo_canyon_stream_1795263782009.jpg',
];

/// 第 [index] 屏。
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.index,
    required this.notifyRequested,
    required this.onRequestNotify,
  });

  final int index;
  final bool notifyRequested;
  final Future<void> Function() onRequestNotify;

  @override
  Widget build(BuildContext context) {
    return switch (index) {
      0 => const _CoverPage(),
      1 => const _RoutePage(),
      2 => const _ConvertPage(),
      3 => const _GracePage(),
      4 => const _CollectPage(),
      5 => const _PrivacyPage(),
      _ => _BeginPage(
        notifyRequested: notifyRequested,
        onRequestNotify: onRequestNotify,
      ),
    };
  }
}

// ── 0 封面 ────────────────────────────────────────────────────────────────

const List<Offset> _topo1 = <Offset>[
  Offset(-0.12, 0.75),
  Offset(0.13, 0.56),
  Offset(0.25, 0.81),
  Offset(0.46, 0.66),
  Offset(0.79, 0.38),
  Offset(1.12, 0.55),
];
const List<Offset> _topo2 = <Offset>[
  Offset(-0.12, 0.87),
  Offset(0.15, 0.69),
  Offset(0.29, 0.94),
  Offset(0.52, 0.78),
  Offset(0.86, 0.51),
  Offset(1.13, 0.69),
];
const List<Offset> _topo3 = <Offset>[
  Offset(-0.12, 0.99),
  Offset(0.18, 0.84),
  Offset(0.35, 1.05),
  Offset(0.59, 0.9),
  Offset(0.92, 0.66),
  Offset(1.14, 0.82),
];
const List<Offset> _coverTrail = <Offset>[
  Offset(0.04, 0.94),
  Offset(0.23, 0.885),
  Offset(0.21, 0.7),
  Offset(0.4, 0.657),
  Offset(0.53, 0.53),
  Offset(0.67, 0.47),
  Offset(0.8375, 0.357),
];

class _CoverPage extends StatefulWidget {
  const _CoverPage();

  @override
  State<_CoverPage> createState() => _CoverPageState();
}

class _CoverPageState extends OnbPageState<_CoverPage> {
  @override
  int get timelineMs => 3600;

  @override
  bool get wantsAmbient => true;

  late final Animation<double> _topoA = enter(
    250,
    durationMs: 2200,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _topoB = enter(
    450,
    durationMs: 2200,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _topoC = enter(
    650,
    durationMs: 2200,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _trail = enter(
    550,
    durationMs: 2100,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _rule = enter(550, durationMs: 800);
  late final Animation<double> _foot = enter(720);
  late final Animation<double> _body = enter(600);
  late final Animation<double> _note = enter(780);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    return Column(
      children: <Widget>[
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                right: -46,
                bottom: -18,
                width: 340,
                height: 286,
                child: AnimatedBuilder(
                  animation: Listenable.merge(<Listenable>[
                    _topoA,
                    _topoB,
                    _topoC,
                  ]),
                  builder: (BuildContext context, Widget? child) => CustomPaint(
                    painter: _TopoPainter(
                      progresses: <double>[
                        _topoA.value,
                        _topoB.value,
                        _topoC.value,
                      ],
                      color: palette.accent,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -16,
                bottom: 54,
                width: 320,
                height: 280,
                child: AnimatedBuilder(
                  animation: timeline,
                  builder: (BuildContext context, Widget? child) {
                    final bool canPulse =
                        !reduceMotion && timeline.value * timelineMs > 1800;
                    return TrailLine(
                      points: _coverTrail,
                      progress: _trail,
                      color: palette.accent,
                      opacity: 0.6,
                      head: true,
                      headPulse: canPulse ? ambient : null,
                      milestones: const <Offset>[
                        Offset(0.4, 0.657),
                        Offset(0.644, 0.536),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 30, bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        OnbTitle(
                          text: l10n.onboardingCoverTitle,
                          controller: timeline,
                          timelineMs: timelineMs,
                          startMs: 200,
                          staggerMs: 130,
                          durationMs: 1000,
                          size: 33,
                          height: 1.34,
                        ),
                        const SizedBox(height: 22),
                        AnimatedBuilder(
                          animation: _rule,
                          builder: (BuildContext context, Widget? child) =>
                              Transform.scale(
                                scaleX: _rule.value.clamp(0.0, 1.0),
                                alignment: Alignment.centerLeft,
                                child: SizedBox(
                                  width: 44,
                                  height: 1,
                                  child: ColoredBox(color: palette.accent),
                                ),
                              ),
                        ),
                      ],
                    ),
                    OnbRise(
                      progress: _foot,
                      child: Row(
                        children: <Widget>[
                          Text(
                            '${DateTime.now().year}',
                            style: AppTextStyles.mono(
                              size: 9.5,
                              letterSpacing: 1.4,
                              color: palette.inkMuted,
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 30,
                            height: 1,
                            child: ColoredBox(color: palette.hairline),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l10n.onboardingCoverVolume,
                            style: AppTextStyles.mono(
                              size: 9.5,
                              letterSpacing: 1.4,
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OnbBody(text: l10n.onboardingCoverBody, progress: _body),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: OnbFootnote(
            text: l10n.onboardingCoverFootnote,
            progress: _note,
          ),
        ),
      ],
    );
  }
}

class _TopoPainter extends CustomPainter {
  const _TopoPainter({required this.progresses, required this.color});

  final List<double> progresses;
  final Color color;

  static const List<List<Offset>> _paths = <List<Offset>>[
    _topo1,
    _topo2,
    _topo3,
  ];
  static const List<double> _opacities = <double>[0.3, 0.2, 0.12];

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < _paths.length; i += 1) {
      final Path path = onbSmoothPath(_paths[i], size);
      final double ratio = progresses[i].clamp(0.0, 1.0);
      if (ratio <= 0) {
        continue;
      }
      final Paint paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = color.withValues(alpha: _opacities[i]);
      for (final PathMetric metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * ratio), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_TopoPainter oldDelegate) => true;
}

// ── 1 选路 ────────────────────────────────────────────────────────────────

const List<Offset> _photoTrail = <Offset>[
  Offset(0.07, 0.8),
  Offset(0.2, 0.68),
  Offset(0.26, 0.41),
  Offset(0.42, 0.47),
  Offset(0.55, 0.6),
  Offset(0.71, 0.67),
  Offset(0.91, 0.22),
];

class _RoutePage extends StatefulWidget {
  const _RoutePage();

  @override
  State<_RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends OnbPageState<_RoutePage> {
  @override
  int get timelineMs => 3000;

  late final Animation<double> _card0 = enter(20, durationMs: 620);
  late final Animation<double> _card1 = enter(130, durationMs: 620);
  late final Animation<double> _card2 = enter(240, durationMs: 620);
  late final Animation<double> _photoLine = enter(
    500,
    durationMs: 1900,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _kicker = enter(100);
  late final Animation<double> _body = enter(400);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 296,
                height: 356,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    _stackedCard(
                      depth: 2,
                      entrance: _card2,
                      card: _RouteCard(
                        asset: onbImages[2],
                        name: l10n.onboardingRouteTmbName,
                        meta: l10n.onboardingRouteTmbMeta,
                      ),
                    ),
                    _stackedCard(
                      depth: 1,
                      entrance: _card1,
                      card: _RouteCard(
                        asset: onbImages[1],
                        name: l10n.onboardingRouteFujiName,
                        meta: l10n.onboardingRouteFujiMeta,
                      ),
                    ),
                    _stackedCard(
                      depth: 0,
                      entrance: _card0,
                      card: _RouteCard(
                        asset: onbImages[0],
                        name: l10n.onboardingRouteMistName,
                        meta: l10n.onboardingRouteMistMeta,
                        chip: l10n.onboardingRouteChip,
                        trail: _photoLine,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OnbKicker(
          index: '01',
          label: l10n.onboardingRouteKicker,
          progress: _kicker,
        ),
        const SizedBox(height: 11),
        OnbTitle(
          text: l10n.onboardingRouteTitle,
          controller: timeline,
          timelineMs: timelineMs,
        ),
        const SizedBox(height: 11),
        OnbBody(text: l10n.onboardingRouteBody, progress: _body),
      ],
    );
  }

  Widget _stackedCard({
    required int depth,
    required Animation<double> entrance,
    required Widget card,
  }) {
    return Positioned(
      left: 4,
      top: 6 + depth * 80,
      width: 288,
      child: Transform.scale(
        scale: 1 - depth * 0.035,
        alignment: Alignment.topCenter,
        child: AnimatedBuilder(
          animation: entrance,
          child: card,
          builder: (BuildContext context, Widget? child) {
            final double t = entrance.value.clamp(0.0, 1.0);
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, 18 * (1 - t)),
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.asset,
    required this.name,
    required this.meta,
    this.chip,
    this.trail,
  });

  final String asset;
  final String name;
  final String meta;
  final String? chip;
  final Animation<double>? trail;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    final Animation<double>? line = trail;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: palette.hairlineSoft),
        boxShadow: palette.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          height: 150,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(asset, fit: BoxFit.cover, cacheWidth: 720),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: <double>[0, 0.42, 0.7],
                    colors: <Color>[
                      Color(0x940F0D0A),
                      Color(0x1F0F0D0A),
                      Color(0x00000000),
                    ],
                  ),
                ),
              ),
              if (line != null)
                TrailLine(
                  points: _photoTrail,
                  progress: line,
                  color: palette.onPhoto,
                  strokeWidth: 1.5,
                  opacity: 0.92,
                  head: true,
                ),
              if (chip != null)
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x6B14110D),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      chip!,
                      style: AppTextStyles.mono(
                        size: 8.5,
                        height: 1.3,
                        letterSpacing: 0.85,
                        color: palette.onPhoto.withValues(alpha: 0.92),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      name,
                      style: AppTextStyles.editorial(
                        size: 13.5,
                        weight: FontWeight.w600,
                        height: 1.2,
                        letterSpacing: 0.1,
                        color: palette.onPhoto,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mono(
                          size: 8.5,
                          height: 1.3,
                          letterSpacing: 1,
                          color: palette.onPhoto.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 2 换算 ────────────────────────────────────────────────────────────────

class _ConvertPage extends StatefulWidget {
  const _ConvertPage();

  @override
  State<_ConvertPage> createState() => _ConvertPageState();
}

class _ConvertPageState extends OnbPageState<_ConvertPage> {
  @override
  int get timelineMs => 2800;

  late final Animation<double> _counter = enter(
    150,
    durationMs: 1600,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _ruler = enter(
    150,
    durationMs: 1650,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _dot = enter(1500, durationMs: 400);
  late final Animation<double> _elevation = enter(
    150,
    durationMs: 1650,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _figures = enter(0);
  late final Animation<double> _kicker = enter(100);
  late final Animation<double> _body = enter(400);
  late final Animation<double> _note = enter(1600);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    final String locale = Localizations.localeOf(context).toString();
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    OnbRise(
                      progress: _figures,
                      child: AnimatedBuilder(
                        animation: _counter,
                        builder: (BuildContext context, Widget? child) {
                          final int seconds = (1500 * _counter.value).round();
                          final String clock =
                              '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
                              '${(seconds % 60).toString().padLeft(2, '0')}';
                          final String distance = NumberFormat(
                            '0.00',
                            locale,
                          ).format(seconds / 600);
                          return SizedBox(
                            width: 300,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                _figure(
                                  value: clock,
                                  label: l10n.onboardingConvertClockLabel,
                                  size: 31,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 22,
                                      left: 12,
                                      right: 12,
                                    ),
                                    child: CustomPaint(
                                      painter: _ArrowPainter(
                                        color: palette.accent,
                                      ),
                                      size: const Size(double.infinity, 14),
                                    ),
                                  ),
                                ),
                                _figure(
                                  value: distance,
                                  unit: 'km',
                                  label: l10n.onboardingConvertDistanceLabel,
                                  size: 26,
                                  alignEnd: true,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 26),
                    AnimatedBuilder(
                      animation: Listenable.merge(<Listenable>[_ruler, _dot]),
                      builder: (BuildContext context, Widget? child) =>
                          CustomPaint(
                            size: const Size(300, 42),
                            painter: _RulerPainter(
                              progress: _ruler.value,
                              dot: _dot.value,
                              palette: palette,
                            ),
                          ),
                    ),
                    const SizedBox(height: 12),
                    AnimatedBuilder(
                      animation: _elevation,
                      builder: (BuildContext context, Widget? child) =>
                          CustomPaint(
                            size: const Size(300, 62),
                            painter: _ElevationPainter(
                              progress: _elevation.value,
                              color: palette.accent,
                            ),
                          ),
                    ),
                    const SizedBox(height: 14),
                    OnbFootnote(
                      text: l10n.onboardingConvertNote,
                      progress: _note,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OnbKicker(
          index: '02',
          label: l10n.onboardingConvertKicker,
          progress: _kicker,
        ),
        const SizedBox(height: 11),
        OnbTitle(
          text: l10n.onboardingConvertTitle,
          controller: timeline,
          timelineMs: timelineMs,
        ),
        const SizedBox(height: 11),
        OnbBody(text: l10n.onboardingConvertBody, progress: _body),
      ],
    );
  }

  Widget _figure({
    required String value,
    required String label,
    required double size,
    String? unit,
    bool alignEnd = false,
  }) {
    final OnbPalette palette = OnbPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Text(
              value,
              style: AppTextStyles.mono(
                size: size,
                weight: FontWeight.w600,
                height: 1,
                letterSpacing: -0.6,
                color: palette.ink,
              ),
            ),
            if (unit != null)
              Text(
                ' $unit',
                style: AppTextStyles.mono(
                  size: size * 0.52,
                  letterSpacing: 0.5,
                  color: palette.inkMuted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.mono(
            size: 8.5,
            height: 1.3,
            letterSpacing: 1.1,
            color: palette.inkMuted,
          ),
        ),
      ],
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    canvas.drawPath(
      Path()
        ..moveTo(size.width - 6, y - 5)
        ..lineTo(size.width, y)
        ..lineTo(size.width - 6, y + 5),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.color != color;
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.progress,
    required this.dot,
    required this.palette,
  });

  final double progress;
  final double dot;
  final OnbPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint tick = Paint()
      ..strokeWidth = 1
      ..color = palette.hairline;
    for (double x = 0; x <= size.width; x += 14.2) {
      canvas.drawLine(Offset(x, 16), Offset(x, 25), tick);
    }
    canvas.drawLine(
      const Offset(0, 25),
      Offset(size.width, 25),
      Paint()
        ..strokeWidth = 1
        ..color = palette.hairline,
    );

    final double ratio = progress.clamp(0.0, 1.0);
    if (ratio > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 24, size.width * ratio, 2),
          const Radius.circular(2),
        ),
        Paint()..color = palette.accent,
      );
    }
    final double dotOpacity = dot.clamp(0.0, 1.0);
    if (dotOpacity > 0) {
      final double x = (size.width * ratio - 3.5).clamp(0.0, size.width - 7);
      canvas.drawCircle(
        Offset(x + 3.5, 25),
        3.5,
        Paint()..color = palette.accent.withValues(alpha: dotOpacity),
      );
    }
  }

  @override
  bool shouldRepaint(_RulerPainter oldDelegate) => true;
}

class _ElevationPainter extends CustomPainter {
  const _ElevationPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  static const List<Offset> _profile = <Offset>[
    Offset(0, 58 / 62),
    Offset(18 / 300, 52 / 62),
    Offset(36 / 300, 54 / 62),
    Offset(56 / 300, 40 / 62),
    Offset(74 / 300, 44 / 62),
    Offset(94 / 300, 30 / 62),
    Offset(116 / 300, 36 / 62),
    Offset(136 / 300, 24 / 62),
    Offset(158 / 300, 28 / 62),
    Offset(180 / 300, 16 / 62),
    Offset(202 / 300, 22 / 62),
    Offset(224 / 300, 12 / 62),
    Offset(246 / 300, 18 / 62),
    Offset(268 / 300, 8 / 62),
    Offset(1, 12 / 62),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double ratio = progress.clamp(0.0, 1.0);
    if (ratio <= 0) {
      return;
    }
    final Path line = onbSmoothPath(_profile, size);
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * ratio, size.height));
    final Path fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.14));
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.55),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ElevationPainter oldDelegate) => true;
}

// ── 3 宽限 ────────────────────────────────────────────────────────────────

class _GracePage extends StatefulWidget {
  const _GracePage();

  @override
  State<_GracePage> createState() => _GracePageState();
}

class _GracePageState extends OnbPageState<_GracePage> {
  @override
  int get timelineMs => 5600;

  late final Animation<double> _dim =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 0,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 8,
        ),
        TweenSequenceItem<double>(tween: ConstantTween<double>(1), weight: 38),
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 1,
            end: 0,
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 16,
        ),
        TweenSequenceItem<double>(tween: ConstantTween<double>(0), weight: 38),
      ]).animate(timeline);

  late final Animation<double> _haloOpacity =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(tween: ConstantTween<double>(0), weight: 12),
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 0,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 12,
        ),
        TweenSequenceItem<double>(tween: ConstantTween<double>(1), weight: 26),
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 1,
            end: 0,
          ).chain(CurveTween(curve: Curves.easeIn)),
          weight: 16,
        ),
        TweenSequenceItem<double>(tween: ConstantTween<double>(0), weight: 34),
      ]).animate(timeline);

  late final Animation<double> _haloScale = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(tween: ConstantTween<double>(0.9), weight: 12),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.9, end: 1.02),
        weight: 12,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.02, end: 1.06),
        weight: 42,
      ),
      TweenSequenceItem<double>(tween: ConstantTween<double>(1.06), weight: 34),
    ],
  ).animate(timeline);

  late final Animation<double> _chipOpacity =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(tween: ConstantTween<double>(0), weight: 14),
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 0,
            end: 1,
          ).chain(CurveTween(curve: Curves.easeOut)),
          weight: 8,
        ),
        TweenSequenceItem<double>(tween: ConstantTween<double>(1), weight: 28),
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: 1,
            end: 0,
          ).chain(CurveTween(curve: Curves.easeIn)),
          weight: 10,
        ),
        TweenSequenceItem<double>(tween: ConstantTween<double>(0), weight: 40),
      ]).animate(timeline);

  /// 进度条停在原处（60%），不回到起点——这正是本页要说的事。
  late final Animation<double> _bar = const AlwaysStoppedAnimation<double>(0.6);

  late final Animation<double> _kicker = enter(100);
  late final Animation<double> _body = enter(400);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final NumberFormat decimal = NumberFormat('0.00', locale);
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 326,
                height: 326,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    AnimatedBuilder(
                      animation: Listenable.merge(<Listenable>[
                        _haloOpacity,
                        _haloScale,
                      ]),
                      builder: (BuildContext context, Widget? child) {
                        final double opacity = _haloOpacity.value;
                        if (opacity <= 0.001) {
                          return const SizedBox.shrink();
                        }
                        return Opacity(
                          opacity: opacity,
                          child: Transform.scale(
                            scale: _haloScale.value,
                            child: Container(
                              width: 326,
                              height: 326,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: <Color>[
                                    palette.halo,
                                    palette.halo.withValues(alpha: 0.08),
                                    palette.halo.withValues(alpha: 0),
                                  ],
                                  stops: const <double>[0, 0.42, 0.68],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    AnimatedBuilder(
                      animation: _dim,
                      builder: (BuildContext context, Widget? child) {
                        final double t = _dim.value;
                        if (t <= 0.001) {
                          return child!;
                        }
                        return ColorFiltered(
                          colorFilter: _dimFilter(t),
                          child: child,
                        );
                      },
                      child: _SessionCard(
                        live: l10n.onboardingGraceLive,
                        route: l10n.onboardingGraceRoute,
                        time: '15:00',
                        distance: decimal.format(1.5),
                        progress: l10n.onboardingGraceProgress(60),
                        remaining: l10n.onboardingGraceRemaining(
                          decimal.format(1),
                        ),
                        bar: _bar,
                        palette: palette,
                      ),
                    ),
                    Positioned(
                      top: 44,
                      right: 20,
                      child: AnimatedBuilder(
                        animation: _chipOpacity,
                        builder: (BuildContext context, Widget? child) {
                          final double t = _chipOpacity.value.clamp(0.0, 1.0);
                          if (t <= 0.001) {
                            return const SizedBox.shrink();
                          }
                          return Opacity(
                            opacity: t,
                            child: Transform.translate(
                              offset: Offset(0, 4 * (1 - t)),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: palette.hairline),
                            boxShadow: palette.smallShadow,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: palette.accent,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.onboardingGraceAway(12),
                                style: AppTextStyles.mono(
                                  size: 9,
                                  height: 1.3,
                                  letterSpacing: 0.6,
                                  color: palette.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OnbKicker(
          index: '03',
          label: l10n.onboardingGraceKicker,
          progress: _kicker,
        ),
        const SizedBox(height: 11),
        OnbTitle(
          text: l10n.onboardingGraceTitle,
          controller: timeline,
          timelineMs: timelineMs,
        ),
        const SizedBox(height: 11),
        OnbBody(text: l10n.onboardingGraceBody, progress: _body),
      ],
    );
  }
}

/// 降饱和 + 压暗：与原型 `saturate(.68) brightness(.95)` 等价的颜色矩阵。
ColorFilter _dimFilter(double t) {
  const double lr = 0.213;
  const double lg = 0.715;
  const double lb = 0.072;
  final double s = 1 - 0.32 * t;
  final double b = 1 - 0.05 * t;
  return ColorFilter.matrix(<double>[
    (lr + (1 - lr) * s) * b,
    (lg - lg * s) * b,
    (lb - lb * s) * b,
    0,
    0,
    (lr - lr * s) * b,
    (lg + (1 - lg) * s) * b,
    (lb - lb * s) * b,
    0,
    0,
    (lr - lr * s) * b,
    (lg - lg * s) * b,
    (lb + (1 - lb) * s) * b,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.live,
    required this.route,
    required this.time,
    required this.distance,
    required this.progress,
    required this.remaining,
    required this.bar,
    required this.palette,
  });

  final String live;
  final String route;
  final String time;
  final String distance;
  final String progress;
  final String remaining;
  final Animation<double> bar;
  final OnbPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 286,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 15),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: palette.hairlineSoft),
        boxShadow: palette.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.moss,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: palette.moss.withValues(alpha: 0.14),
                      spreadRadius: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Text(
                live,
                style: AppTextStyles.mono(
                  size: 8.5,
                  height: 1.3,
                  letterSpacing: 0.9,
                  color: palette.inkMuted,
                ),
              ),
              const Spacer(),
              Text(
                time,
                style: AppTextStyles.mono(
                  size: 8.5,
                  height: 1.3,
                  letterSpacing: 0.9,
                  color: palette.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            route,
            style: AppTextStyles.editorial(
              size: 16,
              weight: FontWeight.w600,
              height: 1.25,
              letterSpacing: -0.1,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                distance,
                style: AppTextStyles.mono(
                  size: 27,
                  weight: FontWeight.w600,
                  height: 1,
                  letterSpacing: -0.6,
                  color: palette.ink,
                ),
              ),
              Text(
                ' km',
                style: AppTextStyles.mono(
                  size: 12.5,
                  height: 1.2,
                  letterSpacing: 0.4,
                  color: palette.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          AnimatedBuilder(
            animation: bar,
            builder: (BuildContext context, Widget? child) => ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 4,
                width: double.infinity,
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: ColoredBox(color: palette.paperDeepest),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: bar.value.clamp(0.0, 1.0),
                        heightFactor: 1,
                        child: ColoredBox(color: palette.accent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: <Widget>[
              Text(
                progress,
                style: AppTextStyles.mono(
                  size: 8.5,
                  height: 1.3,
                  letterSpacing: 0.7,
                  color: palette.inkMuted,
                ),
              ),
              const Spacer(),
              Text(
                remaining,
                style: AppTextStyles.mono(
                  size: 8.5,
                  height: 1.3,
                  letterSpacing: 0.7,
                  color: palette.inkMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 4 收录 ────────────────────────────────────────────────────────────────

class _CollectPage extends StatefulWidget {
  const _CollectPage();

  @override
  State<_CollectPage> createState() => _CollectPageState();
}

class _CollectPageState extends OnbPageState<_CollectPage> {
  @override
  int get timelineMs => 3200;

  late final Animation<double> _develop = enter(
    250,
    durationMs: 1500,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _postcard = enter(500, durationMs: 800);
  late final Animation<double> _stamp = enter(
    950,
    durationMs: 500,
    curve: OnbMotion.pressCurve,
  );
  late final Animation<double> _tag1 = enter(1250, durationMs: 600);
  late final Animation<double> _tag2 = enter(1350, durationMs: 600);
  late final Animation<double> _tag3 = enter(1450, durationMs: 600);
  late final Animation<double> _kicker = enter(100);
  late final Animation<double> _body = enter(400);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 322,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      height: 222,
                      child: Container(
                        decoration: BoxDecoration(
                          color: palette.paperDeep,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: palette.hairlineSoft),
                          boxShadow: palette.cardShadow,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Stack(
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _bookPage(
                                      children: <Widget>[
                                        Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: palette.surface,
                                            border: Border.all(
                                              color: palette.hairlineSoft,
                                            ),
                                            boxShadow: palette.smallShadow,
                                          ),
                                          child: PhotoPrint(
                                            asset: onbImages[3],
                                            width: 128,
                                            height: 130,
                                            develop: _develop,
                                            semanticLabel:
                                                l10n.onboardingCollectCaption,
                                          ),
                                        ),
                                        const SizedBox(height: 9),
                                        Text(
                                          l10n.onboardingCollectCaption,
                                          style: AppTextStyles.mono(
                                            size: 8,
                                            height: 1.3,
                                            letterSpacing: 0.8,
                                            color: palette.inkMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: _bookPage(
                                      children: <Widget>[
                                        AnimatedBuilder(
                                          animation: _postcard,
                                          builder:
                                              (
                                                BuildContext context,
                                                Widget? child,
                                              ) {
                                                final double t = _postcard.value
                                                    .clamp(0.0, 1.0);
                                                return Opacity(
                                                  opacity: t,
                                                  child: Transform.translate(
                                                    offset: Offset(
                                                      0,
                                                      12 * (1 - t),
                                                    ),
                                                    child: child,
                                                  ),
                                                );
                                              },
                                          child: _postcardCard(context),
                                        ),
                                        const SizedBox(height: 9),
                                        StampMark(
                                          size: 58,
                                          press: _stamp,
                                          icon: LucideIcons.mountain,
                                          label: l10n.onboardingCollectStamp,
                                          background: palette.paperDeep,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Center(
                                    child: Container(
                                      width: 14,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: <Color>[
                                            palette.ink.withValues(alpha: 0),
                                            palette.ink.withValues(alpha: 0.13),
                                            palette.ink.withValues(alpha: 0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _tag(l10n.onboardingCollectTagPhoto, _tag1),
                        const SizedBox(width: 8),
                        _tag(l10n.onboardingCollectTagEncounter, _tag2),
                        const SizedBox(width: 8),
                        _tag(l10n.onboardingCollectTagKeepsake, _tag3),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OnbKicker(
          index: '04',
          label: l10n.onboardingCollectKicker,
          progress: _kicker,
        ),
        const SizedBox(height: 11),
        OnbTitle(
          text: l10n.onboardingCollectTitle,
          controller: timeline,
          timelineMs: timelineMs,
        ),
        const SizedBox(height: 11),
        OnbBody(text: l10n.onboardingCollectBody, progress: _body),
      ],
    );
  }

  Widget _bookPage({required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }

  Widget _postcardCard(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    return Container(
      width: 128,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.hairlineSoft),
        boxShadow: palette.smallShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PhotoPrint(asset: onbImages[4], width: 120, height: 76),
          const SizedBox(height: 5),
          for (int i = 0; i < 3; i += 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: SizedBox(
                height: 1,
                width: double.infinity,
                child: ColoredBox(color: palette.hairline),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tag(String label, Animation<double> progress) {
    final OnbPalette palette = OnbPalette.of(context);
    return OnbRise(
      progress: progress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: palette.hairline),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTextStyles.mono(
            size: 8.5,
            height: 1.3,
            letterSpacing: 0.85,
            color: palette.inkMuted,
          ),
        ),
      ),
    );
  }
}

// ── 5 隐私 ────────────────────────────────────────────────────────────────

const List<Offset> _privacyTrail = <Offset>[
  Offset(0.047, 0.79),
  Offset(0.13, 0.63),
  Offset(0.3, 0.37),
  Offset(0.44, 0.6),
  Offset(0.6, 0.75),
  Offset(0.72, 0.6),
  Offset(0.86, 0.25),
  Offset(0.913, 0.23),
];

class _PrivacyPage extends StatefulWidget {
  const _PrivacyPage();

  @override
  State<_PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends OnbPageState<_PrivacyPage> {
  @override
  int get timelineMs => 3200;

  late final Animation<double> _route = enter(
    150,
    durationMs: 2200,
    curve: OnbMotion.softCurve,
  );
  late final Animation<double> _flag = enter(1900, durationMs: 500);
  late final Animation<double> _point1 = enter(500);
  late final Animation<double> _point2 = enter(620);
  late final Animation<double> _point3 = enter(740);
  late final Animation<double> _kicker = enter(100);
  late final Animation<double> _body = enter(400);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      height: 104,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Positioned.fill(
                            child: TrailLine(
                              points: _privacyTrail,
                              progress: _route,
                              color: palette.inkMuted,
                              strokeWidth: 1.2,
                              opacity: 0.75,
                              dashed: true,
                            ),
                          ),
                          Positioned(
                            left: 258,
                            top: 0,
                            child: AnimatedBuilder(
                              animation: _flag,
                              builder: (BuildContext context, Widget? child) {
                                final double t = _flag.value.clamp(0.0, 1.0);
                                if (t <= 0.001) {
                                  return const SizedBox.shrink();
                                }
                                return Opacity(
                                  opacity: t,
                                  child: CustomPaint(
                                    size: const Size(22, 28),
                                    painter: _FlagPainter(
                                      color: palette.accent,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Positioned(
                            left: 12,
                            bottom: 0,
                            child: _routeLabel(
                              l10n.onboardingPrivacyStart,
                              palette,
                            ),
                          ),
                          Positioned(
                            right: 44,
                            bottom: 0,
                            child: _routeLabel(
                              l10n.onboardingPrivacyEnd,
                              palette,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _promise(
                      index: '01',
                      title: l10n.onboardingPrivacyPoint1Title,
                      body: l10n.onboardingPrivacyPoint1Body,
                      progress: _point1,
                      divided: false,
                    ),
                    _promise(
                      index: '02',
                      title: l10n.onboardingPrivacyPoint2Title,
                      body: l10n.onboardingPrivacyPoint2Body,
                      progress: _point2,
                      divided: true,
                    ),
                    _promise(
                      index: '03',
                      title: l10n.onboardingPrivacyPoint3Title,
                      body: l10n.onboardingPrivacyPoint3Body,
                      progress: _point3,
                      divided: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OnbKicker(
          index: '05',
          label: l10n.onboardingPrivacyKicker,
          progress: _kicker,
        ),
        const SizedBox(height: 11),
        OnbTitle(
          text: l10n.onboardingPrivacyTitle,
          controller: timeline,
          timelineMs: timelineMs,
        ),
        const SizedBox(height: 11),
        OnbBody(text: l10n.onboardingPrivacyBody, progress: _body),
      ],
    );
  }

  Widget _routeLabel(String text, OnbPalette palette) {
    return Text(
      text,
      style: AppTextStyles.mono(
        size: 8,
        height: 1.3,
        letterSpacing: 1,
        color: palette.inkMuted,
      ),
    );
  }

  Widget _promise({
    required String index,
    required String title,
    required String body,
    required Animation<double> progress,
    required bool divided,
  }) {
    final OnbPalette palette = OnbPalette.of(context);
    return OnbRise(
      progress: progress,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: divided
            ? BoxDecoration(
                border: Border(top: BorderSide(color: palette.hairlineSoft)),
              )
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                index,
                style: AppTextStyles.mono(
                  size: 9,
                  height: 1.3,
                  letterSpacing: 0.7,
                  color: palette.accent,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTextStyles.sans(
                      size: 13,
                      weight: FontWeight.w600,
                      height: 1.4,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: AppTextStyles.sans(
                      size: 11.5,
                      height: 1.55,
                      color: palette.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color;
    canvas.drawLine(
      Offset(size.width / 2, size.height),
      Offset(size.width / 2, size.height * 0.45),
      stroke,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width / 2, size.height * 0.12)
        ..lineTo(size.width, size.height * 0.3)
        ..lineTo(size.width / 2, size.height * 0.45)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_FlagPainter oldDelegate) => oldDelegate.color != color;
}

// ── 6 开始 ────────────────────────────────────────────────────────────────

class _BeginPage extends StatefulWidget {
  const _BeginPage({
    required this.notifyRequested,
    required this.onRequestNotify,
  });

  final bool notifyRequested;
  final Future<void> Function() onRequestNotify;

  @override
  State<_BeginPage> createState() => _BeginPageState();
}

class _BeginPageState extends OnbPageState<_BeginPage> {
  @override
  int get timelineMs => 3000;

  late final Animation<double> _entry = enter(120);
  late final Animation<double> _notify = enter(600, durationMs: 700);
  late final Animation<double> _stamp = enter(
    1150,
    durationMs: 550,
    curve: OnbMotion.pressCurve,
  );
  late final Animation<double> _kicker = enter(100);
  late final Animation<double> _body = enter(400);
  late final Animation<double> _note = enter(500);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OnbPalette palette = OnbPalette.of(context);
    final NumberFormat decimal = NumberFormat(
      '0.0',
      Localizations.localeOf(context).toString(),
    );
    return Column(
      children: <Widget>[
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 314,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    OnbRise(
                      progress: _entry,
                      child: SizedBox(
                        height: 208,
                        child: Container(
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: palette.hairlineSoft),
                            boxShadow: palette.cardShadow,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Stack(
                              children: <Widget>[
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _RuledPainter(
                                      color: palette.hairlineSoft,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    20,
                                    20,
                                    0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      Text(
                                        DateFormat(
                                          'yyyy / MM / dd',
                                        ).format(DateTime.now()),
                                        textAlign: TextAlign.right,
                                        style: AppTextStyles.mono(
                                          size: 8.5,
                                          height: 1.3,
                                          letterSpacing: 1,
                                          color: palette.inkMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 26),
                                      Row(
                                        children: <Widget>[
                                          Container(
                                            width: 5,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: palette.accent,
                                            ),
                                          ),
                                          const SizedBox(width: 9),
                                          Expanded(
                                            child: Text(
                                              l10n.onboardingBeginEntry(
                                                decimal.format(0.4),
                                              ),
                                              style: AppTextStyles.editorial(
                                                size: 16,
                                                weight: FontWeight.w500,
                                                height: 1.7,
                                                letterSpacing: 0.1,
                                                color: palette.ink,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  right: 20,
                                  bottom: 50,
                                  child: StampMark(
                                    size: 62,
                                    press: _stamp,
                                    label: l10n.onboardingBeginStamp,
                                    background: palette.surface,
                                  ),
                                ),
                                Positioned(
                                  right: 20,
                                  bottom: 22,
                                  child: Text(
                                    l10n.onboardingBeginSign,
                                    style: AppTextStyles.mono(
                                      size: 8,
                                      height: 1.3,
                                      letterSpacing: 1,
                                      color: palette.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OnbRise(
                      progress: _notify,
                      child: _NotifyToggle(
                        enabled: widget.notifyRequested,
                        title: l10n.onboardingBeginNotifyTitle,
                        body: l10n.onboardingBeginNotifyBody,
                        semanticLabel: l10n.onboardingNotifySemantics,
                        onTap: widget.onRequestNotify,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OnbKicker(
          index: '06',
          label: l10n.onboardingBeginKicker,
          progress: _kicker,
        ),
        const SizedBox(height: 11),
        OnbTitle(
          text: l10n.onboardingBeginTitle,
          controller: timeline,
          timelineMs: timelineMs,
        ),
        const SizedBox(height: 11),
        OnbBody(text: l10n.onboardingBeginBody, progress: _body),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: OnbFootnote(
            text: l10n.onboardingBeginFootnote,
            progress: _note,
          ),
        ),
      ],
    );
  }
}

class _RuledPainter extends CustomPainter {
  const _RuledPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..strokeWidth = 1
      ..color = color;
    for (double y = 20 + 36; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_RuledPainter oldDelegate) => oldDelegate.color != color;
}

class _NotifyToggle extends StatelessWidget {
  const _NotifyToggle({
    required this.enabled,
    required this.title,
    required this.body,
    required this.semanticLabel,
    required this.onTap,
  });

  final bool enabled;
  final String title;
  final String body;
  final String semanticLabel;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final OnbPalette palette = OnbPalette.of(context);
    return Semantics(
      button: true,
      toggled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: palette.hairlineSoft),
            boxShadow: palette.smallShadow,
          ),
          child: Row(
            children: <Widget>[
              Icon(LucideIcons.bell, size: 18, color: palette.inkSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTextStyles.sans(
                        size: 12.5,
                        weight: FontWeight.w600,
                        height: 1.4,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      body,
                      style: AppTextStyles.sans(
                        size: 10.5,
                        height: 1.45,
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 38,
                height: 22,
                decoration: BoxDecoration(
                  color: enabled ? palette.moss : palette.paperDeepest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 280),
                  curve: OnbMotion.softCurve,
                  alignment: enabled
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: enabled
                            ? palette.paper
                            : palette.isDark
                            ? const Color(0xFF6E6659)
                            : palette.surface,
                        boxShadow: <BoxShadow>[
                          const BoxShadow(
                            color: Color(0x2E000000),
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
