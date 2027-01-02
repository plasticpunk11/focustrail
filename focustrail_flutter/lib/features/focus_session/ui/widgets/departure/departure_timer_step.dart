import 'package:flutter/widgets.dart' hide Route;
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/layout.dart';
import '../../../../../core/theme/text_styles.dart';
import '../../../../../core/widgets/app_pressable.dart';
import '../../../../../core/widgets/app_scrubber.dart';
import '../../../../../core/widgets/app_segmented_control.dart';
import '../../../../../core/widgets/dashed_rounded_box.dart';
import '../../../../../domain/models/enums.dart';
import '../../../../../domain/models/route.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import 'departure_shared.dart';

String _timerModeHint(AppLocalizations l10n, TimerMode mode) => switch (mode) {
  TimerMode.countdown => l10n.focusSessionTimerHintCountdown,
  TimerMode.countup => l10n.focusSessionTimerHintCountup,
  TimerMode.pomodoro => l10n.focusSessionTimerHintPomodoro,
};

/// 出发第 1 步：路线摘要、结伴入口与计时/时长设置。
class DepartureTimerStep extends StatelessWidget {
  const DepartureTimerStep({
    super.key,
    required this.route,
    required this.mode,
    required this.durationMinutes,
    required this.pomoPeriod,
    required this.onTimerModeChanged,
    required this.onDurationChanged,
    required this.onPomoPeriodChanged,
    required this.onPartyInvite,
  });

  final Route route;
  final TimerMode mode;
  final int durationMinutes;
  final int pomoPeriod;
  final ValueChanged<TimerMode> onTimerModeChanged;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<int> onPomoPeriodChanged;
  final VoidCallback onPartyInvite;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: <Widget>[
        _RouteRecap(route: route),
        const SizedBox(height: AppSpacing.s3),
        _PartyInviteRow(
          key: const Key('departure-party-invite'),
          onTap: onPartyInvite,
        ),
        const SizedBox(height: AppSpacing.s5),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s1,
          children: <Widget>[
            DepartureSectionLabel(
              icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.timer),
              label: l10n.focusSessionTimerMode,
            ),
            if (mode == TimerMode.countdown)
              Text(
                l10n.focusSessionDurationMinutes(durationMinutes),
                key: const Key('departure-duration-label'),
                style: AppTextStyles.numeric(
                  size: 14,
                  color: tokens.textPrimary,
                ),
              )
            else if (mode == TimerMode.pomodoro)
              Text(
                l10n.focusSessionPomoPerRound(pomoPeriod),
                key: const Key('departure-pomo-label'),
                style: AppTextStyles.numeric(
                  size: 13,
                  color: tokens.textPrimary,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        AppSegmentedControl<TimerMode>(
          value: mode,
          onChanged: onTimerModeChanged,
          expand: true,
          options: <TimerMode, String>{
            TimerMode.countdown: l10n.focusSessionTimerCountdown,
            TimerMode.countup: l10n.focusSessionTimerCountup,
            TimerMode.pomodoro: l10n.focusSessionTimerPomodoro,
          },
          label: l10n.focusSessionTimerMode,
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          _timerModeHint(l10n, mode),
          style: AppTextStyles.caption(color: tokens.textMuted),
        ),
        const SizedBox(height: AppSpacing.s2),
        if (mode == TimerMode.countdown)
          _DurationScrubber(
            key: const Key('duration-scrubber'),
            min: 5,
            max: 240,
            step: 5,
            value: durationMinutes,
            onChanged: onDurationChanged,
          )
        else if (mode == TimerMode.countup)
          DeparturePanel(
            child: Text(
              l10n.focusSessionCountupDescription,
              style: AppTextStyles.caption(
                height: 1.6,
                color: tokens.textMuted,
              ),
            ),
          )
        else ...<Widget>[
          _DurationScrubber(
            key: const Key('pomo-scrubber'),
            min: 10,
            max: 60,
            step: 5,
            value: pomoPeriod,
            onChanged: onPomoPeriodChanged,
          ),
          const SizedBox(height: AppSpacing.s3),
          _PomoRhythm(
            tokens: tokens,
            focusMinutes: pomoPeriod,
            breakMinutes: pomoBreakMinutes(pomoPeriod),
          ),
        ],
      ],
    );
  }
}

class _RouteRecap extends StatelessWidget {
  const _RouteRecap({required this.route});

  final Route route;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          route.region,
          style: AppTextStyles.caption(color: tokens.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          route.name,
          style: AppTextStyles.editorial(
            size: 24,
            weight: FontWeight.w600,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.focusSessionRouteMeta(
            route.distanceKm.toStringAsFixed(1),
            route.difficulty,
            route.daysSuggested,
          ),
          style: AppTextStyles.caption(color: tokens.textSecondary),
        ),
      ],
    );
  }
}

class _PartyInviteRow extends StatelessWidget {
  const _PartyInviteRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppPressable(
      onTap: onTap,
      semanticsLabel:
          '${l10n.focusSessionInviteTitle} · ${l10n.focusSessionInvite}',
      excludeChildSemantics: true,
      pressedScale: 0.98,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: DashedRoundedBox(
          radius: AppRadii.sm,
          color: tokens.borderControl,
          fill: tokens.surfaceRaised.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: tokens.surfaceDefault,
                  shape: BoxShape.circle,
                  border: Border.all(color: tokens.borderHairline),
                ),
                child: AppIcon(
                  const KubaiLineIcon(KubaiLineIcons.userPlus),
                  size: 16,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      l10n.focusSessionInviteTitle,
                      style: AppTextStyles.label(color: tokens.textPrimary),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.focusSessionInviteSubtitle,
                      style: AppTextStyles.caption(color: tokens.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                l10n.focusSessionInvite,
                style: AppTextStyles.label(
                  size: 12,
                  color: tokens.textSecondary,
                ),
              ),
              const SizedBox(width: 2),
              AppIcon(
                const KubaiLineIcon(KubaiLineIcons.chevronRight),
                size: 14,
                color: tokens.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PomoRhythm extends StatelessWidget {
  const _PomoRhythm({
    required this.tokens,
    required this.focusMinutes,
    required this.breakMinutes,
  });

  final DesignTokens tokens;
  final int focusMinutes;
  final int breakMinutes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DeparturePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _rhythmChip(tokens, l10n.focusSessionPomoFocus(focusMinutes)),
              KubaiLineIcon(
                KubaiLineIcons.chevronRight,
                size: 14,
                color: tokens.textMuted,
              ),
              _rhythmChip(tokens, l10n.focusSessionPomoBreak(breakMinutes)),
              Text(
                l10n.focusSessionPomoRounds(4),
                style: AppTextStyles.numeric(size: 12, color: tokens.textMuted),
              ),
              KubaiLineIcon(
                KubaiLineIcons.chevronRight,
                size: 14,
                color: tokens.textMuted,
              ),
              _rhythmChip(
                tokens,
                l10n.focusSessionPomoLongBreak(15),
                accent: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.focusSessionPomoExplanation,
            style: AppTextStyles.caption(height: 1.5, color: tokens.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _rhythmChip(DesignTokens tokens, String text, {bool accent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent ? tokens.actionPrimary : tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: accent ? null : Border.all(color: tokens.borderHairline),
      ),
      child: Text(
        text,
        style: AppTextStyles.label(
          size: 12,
          color: accent ? tokens.actionPrimaryInk : tokens.textPrimary,
        ),
      ),
    );
  }
}

class _DurationScrubber extends StatelessWidget {
  const _DurationScrubber({
    super.key,
    required this.min,
    required this.max,
    required this.step,
    required this.value,
    required this.onChanged,
  });

  final int min;
  final int max;
  final int step;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppScrubber(
      min: min,
      max: max,
      step: step,
      majorEvery: 30,
      value: value,
      onChanged: onChanged,
      unitLabel: l10n.focusSessionHoursMinutes,
      valueKey: const Key('duration-scrubber-value'),
      rulerKey: const Key('duration-scrubber-ruler'),
    );
  }
}
