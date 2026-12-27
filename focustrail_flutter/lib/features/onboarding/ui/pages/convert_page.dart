part of '../onboarding_pages.dart';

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _ThreePanel(
                          icon: LucideIcons.house,
                          label: l10n.onboardingThreePanelDesk,
                          palette: palette,
                        ),
                        Icon(
                          LucideIcons.arrowRight,
                          size: 12,
                          color: palette.inkMuted,
                        ),
                        _ThreePanel(
                          icon: LucideIcons.mountain,
                          label: l10n.onboardingThreePanelWindow,
                          palette: palette,
                        ),
                        Icon(
                          LucideIcons.arrowRight,
                          size: 12,
                          color: palette.inkMuted,
                        ),
                        _ThreePanel(
                          icon: LucideIcons.globe,
                          label: l10n.onboardingThreePanelEarth,
                          palette: palette,
                        ),
                      ],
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

class _ThreePanel extends StatelessWidget {
  const _ThreePanel({
    required this.icon,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String label;
  final OnbPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: palette.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: palette.ink),
          const SizedBox(height: 5),
          Text(
            label,
            style: AppTextStyles.mono(
              size: 9,
              letterSpacing: 0.8,
              color: palette.inkMuted,
            ),
          ),
        ],
      ),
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
