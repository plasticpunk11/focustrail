part of '../onboarding_pages.dart';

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
