import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/text_styles.dart';
import '../../../../../core/widgets/app_scrubber.dart';
import '../../../../../core/widgets/app_segmented_control.dart';
import '../../../../../domain/models/enums.dart';
import '../../../../../domain/models/roam_place.dart';
import '../../../../../domain/support/roam_policy.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../../../../shared/l10n/roam_place_copy.dart';
import 'departure_shared.dart';

String _roamTimerHint(AppLocalizations l10n, TimerMode mode) => switch (mode) {
  TimerMode.countdown => l10n.roamTimerHintCountdown,
  TimerMode.countup => l10n.roamTimerHintCountup,
  TimerMode.pomodoro => l10n.roamTimerHintPomodoro,
};

/// 漫游出发第 1 步：地点摘要卡 + 计时/时长设置（去掉路线进度/终点语义）。
class RoamDepartureTimerStep extends StatelessWidget {
  const RoamDepartureTimerStep({
    super.key,
    required this.place,
    required this.mode,
    required this.durationMinutes,
    required this.pomoPeriod,
    required this.onTimerModeChanged,
    required this.onDurationChanged,
    required this.onPomoPeriodChanged,
  });

  final RoamPlace place;
  final TimerMode mode;
  final int durationMinutes;
  final int pomoPeriod;
  final ValueChanged<TimerMode> onTimerModeChanged;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<int> onPomoPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RoamPlaceCopy copy = roamPlaceCopy(l10n, place);
    final int plannedMinutes = roamPlannedMinutes(
      mode: mode,
      durationMinutes: durationMinutes,
      pomoPeriod: pomoPeriod,
    );
    final double targetMeters = roamTargetMeters(
      mode: mode,
      durationMinutes: durationMinutes,
      pomoPeriod: pomoPeriod,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: <Widget>[
        _RoamPlaceRecap(place: place, copy: copy),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            DepartureSectionLabel(
              icon: const KubaiDuotoneIcon(KubaiDuotoneIcons.timer),
              label: l10n.focusSessionTimerMode,
            ),
            const Spacer(),
            if (mode == TimerMode.countdown)
              Text(
                l10n.roamDurationMinutes(plannedMinutes),
                key: const Key('roam-departure-duration-label'),
                style: AppTextStyles.mono(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              )
            else if (mode == TimerMode.pomodoro)
              Text(
                l10n.focusSessionPomoPerRound(pomoPeriod),
                key: const Key('roam-departure-pomo-label'),
                style: AppTextStyles.mono(
                  size: 13,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              )
            else
              Text(
                l10n.roamCountupCap,
                key: const Key('roam-departure-countup-label'),
                style: AppTextStyles.mono(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        AppSegmentedControl<TimerMode>(
          key: const Key('roam-departure-timer-mode'),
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
        const SizedBox(height: 8),
        Text(
          _roamTimerHint(l10n, mode),
          key: const Key('roam-departure-timer-hint'),
          style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
        ),
        const SizedBox(height: 8),
        if (mode == TimerMode.countdown)
          AppScrubber(
            key: const Key('roam-departure-duration-scrubber'),
            min: kRoamMinMinutes,
            max: kRoamMaxMinutes,
            step: kRoamMinuteStep,
            majorEvery: 15,
            value: durationMinutes,
            onChanged: onDurationChanged,
            unitLabel: l10n.focusSessionHoursMinutes,
            valueKey: const Key('roam-departure-duration-value'),
            rulerKey: const Key('roam-departure-duration-ruler'),
          )
        else if (mode == TimerMode.countup)
          DeparturePanel(
            key: const Key('roam-departure-countup-panel'),
            child: Text(
              l10n.roamTimerHintCountup,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.6,
                color: tokens.textMuted,
              ),
            ),
          )
        else ...<Widget>[
          AppScrubber(
            key: const Key('roam-departure-pomo-scrubber'),
            min: kRoamPomodoroMinMinutes,
            max: kRoamPomodoroMaxMinutes,
            step: kRoamMinuteStep,
            majorEvery: 15,
            value: pomoPeriod,
            onChanged: onPomoPeriodChanged,
            unitLabel: l10n.focusSessionHoursMinutes,
            valueKey: const Key('roam-departure-pomo-value'),
            rulerKey: const Key('roam-departure-pomo-ruler'),
          ),
          const SizedBox(height: 12),
          _RoamPomoRhythm(
            tokens: tokens,
            focusMinutes: pomoPeriod,
            breakMinutes: pomoBreakMinutes(pomoPeriod),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            KubaiLineIcon(
              KubaiLineIcons.footprints,
              size: 14,
              color: tokens.inkSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.roamTargetDistance((targetMeters / 1000).toStringAsFixed(1)),
              key: const Key('roam-departure-target-distance'),
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: tokens.inkPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoamPlaceRecap extends StatelessWidget {
  const _RoamPlaceRecap({required this.place, required this.copy});

  final RoamPlace place;
  final RoamPlaceCopy copy;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFFFFB020).withValues(alpha: 0.5),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                copy.region,
                style: AppTextStyles.sans(size: 11, color: tokens.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          copy.name,
          key: const Key('roam-departure-place-name'),
          style: AppTextStyles.editorial(
            size: 24,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.roamNoDestinationHint,
          key: const Key('roam-departure-no-destination'),
          style: AppTextStyles.sans(
            size: 12,
            weight: FontWeight.w500,
            color: tokens.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _RoamPomoRhythm extends StatelessWidget {
  const _RoamPomoRhythm({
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
                style: AppTextStyles.mono(size: 10.5, color: tokens.textMuted),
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
          const SizedBox(height: 10),
          Text(
            l10n.focusSessionPomoExplanation,
            style: AppTextStyles.sans(
              size: 11,
              height: 1.5,
              color: tokens.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rhythmChip(DesignTokens tokens, String text, {bool accent = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent ? tokens.ctaBg : tokens.bgElevated,
        borderRadius: BorderRadius.circular(10),
        border: accent ? null : Border.all(color: tokens.hairline),
      ),
      child: Text(
        text,
        style: AppTextStyles.mono(
          size: 11.5,
          weight: FontWeight.w600,
          color: accent ? tokens.ctaInk : tokens.inkPrimary,
        ),
      ),
    );
  }
}
