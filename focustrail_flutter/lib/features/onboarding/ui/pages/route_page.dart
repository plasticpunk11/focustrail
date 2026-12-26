part of '../onboarding_pages.dart';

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
