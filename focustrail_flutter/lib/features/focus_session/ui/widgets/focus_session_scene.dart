import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/layout.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/roam_session_spec.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/l10n/roam_place_copy.dart';
import '../../../../shared/map/focus_extras.dart';
import '../../../../shared/map/trail_layers.dart';
import '../../../../shared/map/trail_map.dart';
import '../../controller/focus_session_controller.dart';
import 'focus_session_hud.dart';
import 'focus_session_presentation.dart';
import 'focus_session_sheet.dart';
import 'focus_session_top_strip.dart';

/// 专注会话场景层：原生 TrailMap 地图 + 玻璃路线胶囊 + 计时卡 + 玻璃控制坞。
///
/// 地图统一走 [TrailMap] 的 `focus` 模式（与探索页同引擎），不再有 WebView
/// 真 3D 与原生两条路径（2026-12-21 架构收敛）。B5 试点把 HUD 改为
/// `docs/design.md` §3.5 / §3.6 的玻璃与计时卡规格：顶栏 regular + 底部
/// thick（同屏 2 层），计时卡 / 暂停卡 / 混音 Sheet 实心表面。
class FocusSessionScene extends StatelessWidget {
  const FocusSessionScene({
    super.key,
    required this.route,
    required this.catalog,
    required this.settings,
    required this.state,
    required this.presentation,
    this.feeling,
    required this.partyTeammates,
    required this.partyPanel,
    required this.bottomInset,
    required this.tokens,
    required this.onTogglePause,
    required this.onToggleSpeed,
    required this.onOpenMixer,
    required this.onOpenMore,
    required this.onEnd,
    this.roamSpec,
  });

  final Route route;
  final TrailCatalog catalog;

  /// 漫游会话规格（非空即漫游：3D 追尾相机、只画已走轨迹、无终点/进度条）。
  final RoamSessionSpec? roamSpec;
  final UserSettings settings;
  final FocusSessionState state;
  final FocusSessionPresentation presentation;

  /// §3.9 跨段感受文字（跨段时闪现约 4 秒，其余时间为 null）。
  final String? feeling;
  final List<TrailTeammate> partyTeammates;
  final Widget? partyPanel;
  final double bottomInset;
  final DesignTokens tokens;
  final VoidCallback onTogglePause;
  final VoidCallback onToggleSpeed;
  final VoidCallback onOpenMixer;
  final VoidCallback onOpenMore;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isRoam = roamSpec != null;
    final String placeName = isRoam
        ? roamPlaceCopy(l10n, roamSpec!.place).name
        : route.name;
    final String phaseLabel = isRoam
        ? l10n.roamFocusTitle
        : state.pomodoroBreak
        ? l10n.focusSessionPhaseShortBreak
        : l10n.focusSessionPhaseFocus;
    final String? nextStopLabel = isRoam
        ? null
        : presentation.nextMilestone == null
        ? l10n.focusSessionSprintFinish
        : l10n.focusSessionNextStop(presentation.nextMilestone!.name);
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: TrailMap(
            mode: TrailMapMode.focus,
            theme: settings.theme,
            route: route,
            landmarks: catalog.landmarks,
            walkedMeters: presentation.currentWalkedMeters,
            animationQuality: settings.animationQuality,
            cameraFollowPaused: state.isPaused || state.settling,
            teammates: partyTeammates,
            roamMode: isRoam,
            roamZoom: isRoam
                ? roamZoomForRadius(roamSpec!.place.radiusM)
                : null,
          ),
        ),
        if (state.isPaused) FocusSessionPauseMask(tokens: tokens),
        Positioned.fill(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                FocusSessionTopStatusStrip(
                  title: phaseLabel,
                  feeling: isRoam ? null : feeling,
                  sublabel: placeName,
                  speedMultiplier: state.speedMultiplier,
                  muted: state.soundMuted || !state.hasAnySound,
                  onToggleSpeed: onToggleSpeed,
                  onOpenMixer: onOpenMixer,
                  onOpenMore: onOpenMore,
                  onBack: onEnd,
                  tokens: tokens,
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.page,
                        vertical: AppSpacing.s4,
                      ),
                      child: FocusSessionTimerCard(
                        timerText: presentation.timerText,
                        modeCopy: presentation.modeCopy,
                        nextStopLabel: nextStopLabel,
                        whisper: null,
                        progressPct: presentation.progressPct,
                        sessionMeters: presentation.sessionMeters,
                        remainingMeters: presentation.remainingMeters,
                        paused: state.isPaused,
                        tokens: tokens,
                        roam: isRoam,
                      ),
                    ),
                  ),
                ),
                if (partyPanel != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.page,
                      0,
                      AppSpacing.page,
                      AppSpacing.s2,
                    ),
                    child: partyPanel!,
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    0,
                    AppSpacing.page,
                    AppSpacing.s4 + bottomInset,
                  ),
                  child: FocusSessionControlDock(
                    paused: state.isPaused,
                    onTogglePause: onTogglePause,
                    onEnd: onEnd,
                    tokens: tokens,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.isPaused)
          Positioned.fill(
            child: FocusSessionPauseCard(
              tokens: tokens,
              roam: isRoam,
              onResume: onTogglePause,
            ),
          ),
      ],
    );
  }
}
