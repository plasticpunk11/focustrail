import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/map/focus_terrain_webview.dart';
import '../../../../shared/map/trail_layers.dart';
import '../../../../shared/map/trail_map.dart';
import '../../controller/focus_session_controller.dart';
import 'focus_session_hud.dart';
import 'focus_session_presentation.dart';
import 'focus_session_sheet.dart';
import 'focus_session_top_strip.dart';

/// 专注会话场景层：3D/伪 3D 地图 + 暂停遮罩 + 顶部状态与底部 HUD。
class FocusSessionScene extends StatelessWidget {
  const FocusSessionScene({
    super.key,
    required this.route,
    required this.catalog,
    required this.settings,
    required this.state,
    required this.presentation,
    required this.useWebView,
    required this.partyTeammates,
    required this.partyPanel,
    required this.bottomInset,
    required this.tokens,
    required this.onWebViewUnavailable,
    required this.onTogglePause,
    required this.onToggleSpeed,
    required this.onOpenMixer,
    required this.onOpenMore,
    required this.onEnd,
  });

  final Route route;
  final TrailCatalog catalog;
  final UserSettings settings;
  final FocusSessionState state;
  final FocusSessionPresentation presentation;
  final bool useWebView;
  final List<TrailTeammate> partyTeammates;
  final Widget? partyPanel;
  final double bottomInset;
  final DesignTokens tokens;
  final ValueChanged<String> onWebViewUnavailable;
  final VoidCallback onTogglePause;
  final VoidCallback onToggleSpeed;
  final VoidCallback onOpenMixer;
  final VoidCallback onOpenMore;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: useWebView
              ? FocusTerrainWebView(
                  route: route,
                  walkedMeters: presentation.currentWalkedMeters,
                  paused: state.isPaused || state.settling,
                  theme: settings.theme,
                  quality: settings.animationQuality,
                  landmarks: catalog.landmarks,
                  teammates: partyTeammates,
                  onUnavailable: onWebViewUnavailable,
                  onTap: onTogglePause,
                )
              : TrailMap(
                  mode: TrailMapMode.focus,
                  theme: settings.theme,
                  route: route,
                  landmarks: catalog.landmarks,
                  walkedMeters: presentation.currentWalkedMeters,
                  animationQuality: settings.animationQuality,
                  cameraFollowPaused: state.isPaused || state.settling,
                  teammates: partyTeammates,
                ),
        ),
        if (state.isPaused)
          const Positioned.fill(child: FocusSessionPauseMask()),
        Positioned.fill(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                FocusSessionTopStatusStrip(
                  title: presentation.nextMilestone == null
                      ? l10n.focusSessionSprintFinish
                      : l10n.focusSessionNextStop(
                          presentation.nextMilestone!.name,
                        ),
                  sublabel: route.name,
                  speedMultiplier: state.speedMultiplier,
                  muted: state.soundMuted || !state.hasAnySound,
                  onToggleSpeed: onToggleSpeed,
                  onOpenMixer: onOpenMixer,
                  onOpenMore: onOpenMore,
                  tokens: tokens,
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FocusSessionSensoryStrip(
                      elevationM: presentation.position.ele,
                      weather: presentation.weather,
                      tokens: tokens,
                    ),
                  ),
                ),
                FocusSessionSheet(
                  taskLine: presentation.taskLine,
                  timerText: presentation.timerText,
                  whisper: null,
                  progressPct: presentation.progressPct,
                  sessionMeters: presentation.sessionMeters,
                  remainingMeters: presentation.remainingMeters,
                  paused: state.isPaused,
                  onTogglePause: onTogglePause,
                  onEnd: onEnd,
                  bottomInset: bottomInset,
                  tokens: tokens,
                  partyPanel: partyPanel,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
