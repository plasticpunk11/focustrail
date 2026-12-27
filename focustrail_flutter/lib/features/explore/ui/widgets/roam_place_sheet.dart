import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_scrubber.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_separator.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/roam_place.dart';
import '../../../../domain/services/social_link_builder.dart';
import '../../../../domain/support/roam_policy.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/l10n/roam_place_copy.dart';
import '../../../../shared/overlay/overlay_controller.dart';
import 'social_scenery_button.dart';

/// 漫游地点卡（底部抽屉）：简介、标签、时长选择（5–90 分钟 / 5 分钟步进）、
/// 计时模式（倒计时 / 正计时 90 分钟上限 / 番茄 10–60 分钟）与开始漫游。
///
/// 点击「开始漫游」打开漫游出发配置（复用现有出发配置的计时/标签/防分心）。
class RoamPlaceSheet extends ConsumerStatefulWidget {
  const RoamPlaceSheet({super.key, required this.place});

  final RoamPlace place;

  static Future<void> show(BuildContext context, {required RoamPlace place}) =>
      showAppSheet<void>(
        context,
        builder: (BuildContext sheetContext) => RoamPlaceSheet(place: place),
      );

  @override
  ConsumerState<RoamPlaceSheet> createState() => _RoamPlaceSheetState();
}

class _RoamPlaceSheetState extends ConsumerState<RoamPlaceSheet> {
  int _durationMinutes = 15;
  int _pomoPeriod = 25;
  TimerMode _timerMode = TimerMode.countdown;

  int get _plannedMinutes => roamPlannedMinutes(
    mode: _timerMode,
    durationMinutes: _durationMinutes,
    pomoPeriod: _pomoPeriod,
  );

  double get _targetMeters => roamTargetMeters(
    mode: _timerMode,
    durationMinutes: _durationMinutes,
    pomoPeriod: _pomoPeriod,
  );

  String _timerHint(AppLocalizations l10n) => switch (_timerMode) {
    TimerMode.countdown => l10n.roamTimerHintCountdown,
    TimerMode.countup => l10n.roamTimerHintCountup,
    TimerMode.pomodoro => l10n.roamTimerHintPomodoro,
  };

  void _start() {
    final OverlayController overlay = ref.read(
      overlayControllerProvider.notifier,
    );
    Navigator.of(context).pop();
    overlay.open(
      RoamDepartureConfigOverlay(
        placeId: widget.place.id,
        initialDurationMinutes: _durationMinutes,
        initialTimerMode: _timerMode,
        initialPomoPeriod: _pomoPeriod,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RoamPlaceCopy copy = roamPlaceCopy(l10n, widget.place);
    final String km = (_targetMeters / 1000).toStringAsFixed(1);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: 12,
              height: 12,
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
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    copy.name,
                    key: const Key('roam-place-sheet-name'),
                    style: AppTextStyles.editorial(
                      size: 24,
                      weight: FontWeight.w600,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${copy.englishName} · ${copy.region}',
                    style: AppTextStyles.sans(
                      size: 12,
                      color: tokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AppIconButton(
              key: const Key('roam-place-close'),
              icon: const KubaiLineIcon(KubaiLineIcons.x),
              label: l10n.roamPlaceSheetClose,
              size: 18,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          copy.blurb,
          style: AppTextStyles.sans(
            size: 13,
            height: 1.6,
            color: tokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final String tag in copy.tags)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: tokens.bgElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Text(
                  tag,
                  style: AppTextStyles.sans(
                    size: 11,
                    weight: FontWeight.w500,
                    color: tokens.inkSecondary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            KubaiLineIcon(
              KubaiLineIcons.sunMedium,
              size: 13,
              color: tokens.inkMuted,
            ),
            const SizedBox(width: 5),
            Text(
              l10n.roamPlaceBestTime(copy.bestTime),
              style: AppTextStyles.sans(size: 11.5, color: tokens.inkMuted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const AppSeparator(),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            KubaiDuotoneIcon(
              KubaiDuotoneIcons.timer,
              size: 14,
              color: tokens.inkSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.focusSessionTimerMode,
              style: AppTextStyles.sans(
                size: 12,
                weight: FontWeight.w600,
                color: tokens.inkSecondary,
              ),
            ),
            const Spacer(),
            Text(
              l10n.roamDurationMinutes(_plannedMinutes),
              key: const Key('roam-place-duration-label'),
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
          key: const Key('roam-place-timer-mode'),
          value: _timerMode,
          onChanged: (TimerMode mode) => setState(() => _timerMode = mode),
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
          _timerHint(l10n),
          key: const Key('roam-place-timer-hint'),
          style: AppTextStyles.sans(size: 11, color: tokens.inkMuted),
        ),
        const SizedBox(height: 8),
        if (_timerMode == TimerMode.countdown)
          AppScrubber(
            key: const Key('roam-duration-scrubber'),
            min: kRoamMinMinutes,
            max: kRoamMaxMinutes,
            step: kRoamMinuteStep,
            majorEvery: 15,
            value: _durationMinutes,
            onChanged: (int minutes) =>
                setState(() => _durationMinutes = minutes),
            unitLabel: l10n.focusSessionHoursMinutes,
            valueKey: const Key('roam-duration-value'),
            rulerKey: const Key('roam-duration-ruler'),
          )
        else if (_timerMode == TimerMode.countup)
          Container(
            key: const Key('roam-countup-cap'),
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.bgSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.hairline),
            ),
            child: Text(
              l10n.roamCountupCap,
              style: AppTextStyles.sans(
                size: 12,
                height: 1.5,
                color: tokens.inkSecondary,
              ),
            ),
          )
        else ...<Widget>[
          AppScrubber(
            key: const Key('roam-pomo-scrubber'),
            min: kRoamPomodoroMinMinutes,
            max: kRoamPomodoroMaxMinutes,
            step: kRoamMinuteStep,
            majorEvery: 15,
            value: _pomoPeriod,
            onChanged: (int minutes) => setState(() => _pomoPeriod = minutes),
            unitLabel: l10n.focusSessionHoursMinutes,
            valueKey: const Key('roam-pomo-value'),
            rulerKey: const Key('roam-pomo-ruler'),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.focusSessionPomoPerRound(_pomoPeriod),
            style: AppTextStyles.mono(size: 11, color: tokens.inkMuted),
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
            Expanded(
              child: Text(
                l10n.roamTargetDistance(km),
                key: const Key('roam-place-target-distance'),
                style: AppTextStyles.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: tokens.inkPrimary,
                ),
              ),
            ),
            Text(
              l10n.roamNoDestinationHint,
              style: AppTextStyles.sans(size: 10.5, color: tokens.inkMuted),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SocialSceneryButton(
          key: const Key('roam-place-scenery'),
          target: SocialTarget.fromPlace(widget.place),
        ),
        const SizedBox(height: 10),
        AppButton(
          key: const Key('roam-place-start'),
          label: l10n.roamStart,
          expand: true,
          onPressed: _start,
        ),
      ],
    );
  }
}
