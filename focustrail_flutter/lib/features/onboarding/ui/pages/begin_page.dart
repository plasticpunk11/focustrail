part of '../onboarding_pages.dart';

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
              KubaiDuotoneIcon(
                KubaiDuotoneIcons.bell,
                size: 18,
                color: palette.inkSecondary,
              ),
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
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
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
