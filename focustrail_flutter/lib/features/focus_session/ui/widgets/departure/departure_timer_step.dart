import 'package:flutter/widgets.dart' hide Route;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/design_tokens.dart';
import '../../../../../core/theme/text_styles.dart';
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
    this.onWriteFutureLetter,
    this.futureLetterSealed = false,
  });

  final Route route;
  final TimerMode mode;
  final int durationMinutes;
  final int pomoPeriod;
  final ValueChanged<TimerMode> onTimerModeChanged;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<int> onPomoPeriodChanged;
  final VoidCallback onPartyInvite;
  final VoidCallback? onWriteFutureLetter;
  final bool futureLetterSealed;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: <Widget>[
        _RouteRecap(route: route),
        const SizedBox(height: 12),
        _PartyInviteRow(
          key: const Key('departure-party-invite'),
          onTap: onPartyInvite,
        ),
        if (onWriteFutureLetter != null) ...<Widget>[
          const SizedBox(height: 10),
          _FutureLetterRow(
            key: const Key('departure-future-letter'),
            sealed: futureLetterSealed,
            onTap: onWriteFutureLetter!,
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            DepartureSectionLabel(
              icon: LucideIcons.timer,
              label: l10n.focusSessionTimerMode,
            ),
            const Spacer(),
            if (mode == TimerMode.countdown)
              Text(
                l10n.focusSessionDurationMinutes(durationMinutes),
                key: const Key('departure-duration-label'),
                style: AppTextStyles.mono(
                  size: 14,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              )
            else if (mode == TimerMode.pomodoro)
              Text(
                l10n.focusSessionPomoPerRound(pomoPeriod),
                key: const Key('departure-pomo-label'),
                style: AppTextStyles.mono(
                  size: 13,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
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
        const SizedBox(height: 8),
        Text(
          _timerModeHint(l10n, mode),
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
        const SizedBox(height: 8),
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
              style: AppTextStyles.sans(
                size: 12,
                height: 1.6,
                color: tokens.inkMuted,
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
          const SizedBox(height: 12),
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
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
        const SizedBox(height: 4),
        Text(
          route.name,
          style: AppTextStyles.editorial(
            size: 24,
            weight: FontWeight.w600,
            color: tokens.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.focusSessionRouteMeta(
            route.distanceKm.toStringAsFixed(1),
            route.difficulty,
            route.daysSuggested,
          ),
          style: AppTextStyles.sans(size: 12, color: tokens.inkSecondary),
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DashedRoundedBox(
        radius: 14,
        color: tokens.inkMuted.withValues(alpha: 0.5),
        fill: tokens.bgElevated.withValues(alpha: 0.35),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.hairline),
              ),
              child: Icon(
                LucideIcons.userPlus,
                size: 16,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.focusSessionInviteTitle,
                    style: AppTextStyles.sans(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    l10n.focusSessionInviteSubtitle,
                    style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
            Text(
              l10n.focusSessionInvite,
              style: AppTextStyles.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              LucideIcons.chevronRight,
              size: 13,
              color: tokens.inkSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _FutureLetterRow extends StatelessWidget {
  const _FutureLetterRow({
    super.key,
    required this.sealed,
    required this.onTap,
  });

  final bool sealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DashedRoundedBox(
        radius: 14,
        color: tokens.inkMuted.withValues(alpha: 0.5),
        fill: tokens.bgElevated.withValues(alpha: 0.35),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: tokens.bgSurface,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.hairline),
              ),
              child: Icon(
                sealed ? LucideIcons.mailOpen : LucideIcons.mail,
                size: 16,
                color: tokens.inkPrimary,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.futureLetterWriteEntry,
                    style: AppTextStyles.sans(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    sealed
                        ? l10n.aspirationFutureLetterSealed
                        : l10n.futureLetterWriteEntrySubtitle,
                    style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
                  ),
                ],
              ),
            ),
            if (!sealed) ...<Widget>[
              Text(
                l10n.futureLetterWriteAction,
                style: AppTextStyles.sans(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: tokens.inkSecondary,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                LucideIcons.chevronRight,
                size: 13,
                color: tokens.inkSecondary,
              ),
            ],
          ],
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
              Icon(LucideIcons.chevronRight, size: 14, color: tokens.inkMuted),
              _rhythmChip(tokens, l10n.focusSessionPomoBreak(breakMinutes)),
              Text(
                l10n.focusSessionPomoRounds(4),
                style: AppTextStyles.mono(size: 10.5, color: tokens.inkMuted),
              ),
              Icon(LucideIcons.chevronRight, size: 14, color: tokens.inkMuted),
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
              color: tokens.inkMuted,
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
