part of '../onboarding_pages.dart';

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
                                          icon: const KubaiDuotoneIcon(
                                            KubaiDuotoneIcons.mountain,
                                          ),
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
