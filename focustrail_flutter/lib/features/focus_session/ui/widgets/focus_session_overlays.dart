import 'package:flutter/widgets.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../core/theme/motion_tokens.dart';
import '../../../../core/widgets/app_spinner.dart';
import '../../../../domain/models/departure_config.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../controller/focus_session_controller.dart';
import 'focus_session_banners.dart';
import 'focus_session_dialogs.dart';
import 'focus_session_journey.dart';
import 'focus_session_mixer.dart';

/// 专注会话浮层：混音 Sheet、提醒/达标横幅、错误条、结束确认与放弃抽屉。
class FocusSessionOverlays extends StatelessWidget {
  const FocusSessionOverlays({
    super.key,
    required this.state,
    required this.durationMinutes,
    required this.tokens,
    required this.showMixer,
    required this.showEndConfirm,
    this.journeyEntries = const <JourneyEntry>[],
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
    final bool reduced = MotionTokens.reducedMotionOf(context);
    final Duration scrimIn = MotionTokens.adaptive(
      context,
      MotionTokens.scrim,
      reduced: MotionTokens.reducedFade,
    );
    final Duration sheetIn = MotionTokens.adaptive(
      context,
      MotionTokens.sheetIn,
      reduced: MotionTokens.reducedFadeSlow,
    );
    final Duration sheetOut = MotionTokens.adaptive(
      context,
      MotionTokens.sheetOut,
      reduced: MotionTokens.reducedFade,
    );
    final Duration scrimOut = MotionTokens.adaptive(
      context,
      MotionTokens.scrimOut,
      reduced: MotionTokens.reducedFade,
    );
    final bool modalOpen = showMixer || showEndConfirm || showMoreMenu;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: scrimIn,
            reverseDuration: scrimOut,
            child: showMixer
                ? GestureDetector(
                    key: const ValueKey<String>('mixer-scrim'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onCloseMixer,
                    child: ColoredBox(color: tokens.surfaceScrim),
                  )
                : const SizedBox.shrink(
                    key: ValueKey<String>('mixer-scrim-empty'),
                  ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedSwitcher(
            duration: sheetIn,
            reverseDuration: sheetOut,
            transitionBuilder: (Widget child, Animation<double> animation) {
              if (child.key == const ValueKey<String>('mixer-sheet-empty')) {
                return const SizedBox.shrink();
              }
              if (reduced) {
                return FadeTransition(opacity: animation, child: child);
              }
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: MotionTokens.easeDrawer,
                          reverseCurve: MotionTokens.easeOutStrong,
                        ),
                      ),
                  child: child,
                ),
              );
            },
            child: showMixer
                ? FocusSessionMixerPopover(
                    key: const ValueKey<String>('mixer-sheet'),
                    mix: state.ambientMix,
                    muted: state.soundMuted,
                    onToggleMute: onToggleMute,
                    onChanged: onMixerChanged,
                    onDone: onCloseMixer,
                    tokens: tokens,
                  )
                : const SizedBox.shrink(
                    key: ValueKey<String>('mixer-sheet-empty'),
                  ),
          ),
        ),
        if (state.awayNotice != null ||
            state.encounterToastTitle != null ||
            state.targetPromptVisible)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 84,
            left: AppSpacing.page,
            right: AppSpacing.page,
            child: ExcludeFocus(
              excluding: modalOpen,
              child: ExcludeSemantics(
                excluding: modalOpen,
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
            ),
          ),
        if (state.errorMessage != null)
          Positioned(
            left: AppSpacing.page,
            right: AppSpacing.page,
            bottom: 120 + MediaQuery.paddingOf(context).bottom,
            child: ExcludeFocus(
              excluding: modalOpen,
              child: ExcludeSemantics(
                excluding: modalOpen,
                child: FocusSessionErrorBanner(
                  message: state.errorMessage!,
                  tokens: tokens,
                ),
              ),
            ),
          ),
        if (showEndConfirm)
          FocusSessionEndConfirmDialog(
            tagName: state.tagName,
            effectiveSeconds: state.effectiveSeconds,
            sessionMeters: state.sessionMeters,
            journeyEntries: journeyEntries,
            onCancel: onCancelEnd,
            onConfirm: onConfirmEnd,
            tokens: tokens,
            roam: roam,
          ),
        if (showMoreMenu)
          FocusSessionMoreMenu(
            slide: abandonSlide,
            onSlide: onSlide,
            onClose: onCloseMore,
            tokens: tokens,
          ),
        if (state.settling)
          Positioned.fill(
            child: ColoredBox(
              color: tokens.surfaceScrim,
              child: Semantics(
                label: l10n.commonLoading,
                liveRegion: true,
                child: const Center(child: AppSpinner(size: 22)),
              ),
            ),
          ),
      ],
    );
  }
}
