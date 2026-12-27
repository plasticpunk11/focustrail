import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../domain/models/departure_config.dart';
import '../../../../domain/models/journey_whisper.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/focus_session_controller.dart';
import 'focus_session_banners.dart';
import 'focus_session_dialogs.dart';
import 'focus_session_journey.dart';
import 'focus_session_mixer.dart';

/// 专注会话浮层：混音器、提醒/达标横幅、错误条、结束确认与放弃抽屉。
class FocusSessionOverlays extends StatelessWidget {
  const FocusSessionOverlays({
    super.key,
    required this.state,
    required this.durationMinutes,
    required this.tokens,
    required this.showMixer,
    required this.showEndConfirm,
    this.journeyEntries = const <JourneyEntry>[],
    this.journeyWhispers = const <JourneyWhisper>[],
    required this.showMoreMenu,
    required this.abandonSlide,
    required this.onToggleMute,
    required this.onMixerChanged,
    required this.onCloseMixer,
    required this.onDismissAwayNotice,
    required this.onAcceptOvertime,
    required this.onSettle,
    required this.onCancelEnd,
    required this.onConfirmEnd,
    required this.onSlide,
    required this.onCloseMore,
    this.roam = false,
  });

  final FocusSessionState state;
  final int durationMinutes;

  /// 漫游模式：到点提示与结束确认使用漫游文案。
  final bool roam;
  final DesignTokens tokens;
  final bool showMixer;
  final bool showEndConfirm;
  final List<JourneyEntry> journeyEntries;
  final List<JourneyWhisper> journeyWhispers;
  final bool showMoreMenu;
  final double abandonSlide;
  final VoidCallback onToggleMute;
  final ValueChanged<AmbientMixLevels> onMixerChanged;
  final VoidCallback onCloseMixer;
  final VoidCallback onDismissAwayNotice;
  final VoidCallback onAcceptOvertime;
  final VoidCallback onSettle;
  final VoidCallback onCancelEnd;
  final VoidCallback onConfirmEnd;
  final ValueChanged<double> onSlide;
  final VoidCallback onCloseMore;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Stack(
      children: <Widget>[
        if (showMixer)
          Positioned(
            top: 56,
            left: 16,
            right: 16,
            child: FocusSessionMixerPopover(
              mix: state.ambientMix,
              muted: state.soundMuted,
              onToggleMute: onToggleMute,
              onChanged: onMixerChanged,
              onDone: onCloseMixer,
              tokens: tokens,
            ),
          ),
        if (state.awayNotice != null ||
            state.encounterToastTitle != null ||
            state.targetPromptVisible)
          Positioned(
            top: 56,
            left: 16,
            right: 16,
            child: Column(
              children: <Widget>[
                if (state.awayNotice != null)
                  FocusSessionNoticeBanner(
                    title: state.awayNotice!,
                    actionLabel: l10n.commonGotIt,
                    onAction: onDismissAwayNotice,
                    tokens: tokens,
                  ),
                if (state.encounterToastTitle != null)
                  FocusSessionEncounterToast(
                    title: state.encounterToastTitle!,
                    subtitle: state.encounterToastSubtitle ?? '',
                    tokens: tokens,
                  ),
                if (state.targetPromptVisible)
                  FocusSessionTargetPrompt(
                    minutes: durationMinutes,
                    onContinue: onAcceptOvertime,
                    onSettle: onSettle,
                    tokens: tokens,
                    roam: roam,
                  ),
              ],
            ),
          ),
        if (state.errorMessage != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 340,
            child: FocusSessionErrorBanner(
              message: state.errorMessage!,
              tokens: tokens,
            ),
          ),
        if (showEndConfirm)
          FocusSessionEndConfirmDialog(
            tagName: state.tagName,
            effectiveSeconds: state.effectiveSeconds,
            sessionMeters: state.sessionMeters,
            journeyEntries: journeyEntries,
            journeyWhispers: journeyWhispers,
            onCancel: onCancelEnd,
            onConfirm: onConfirmEnd,
            tokens: tokens,
            roam: roam,
          ),
        if (showMoreMenu)
          FocusSessionMoreMenu(
            journeyWhispers: journeyWhispers,
            slide: abandonSlide,
            onSlide: onSlide,
            onClose: onCloseMore,
            tokens: tokens,
          ),
        if (state.settling)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x99000000),
              child: Center(child: AppSpinner(size: 22)),
            ),
          ),
      ],
    );
  }
}
