part of '../onboarding_pages.dart';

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
