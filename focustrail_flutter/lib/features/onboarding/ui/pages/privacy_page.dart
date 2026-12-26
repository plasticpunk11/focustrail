part of '../onboarding_pages.dart';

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
