import 'package:flutter/widgets.dart' hide Route;

import '../../../../core/theme/design_tokens.dart';
import '../../../../domain/models/catalog.dart';
import '../../../../domain/models/roam_session_spec.dart';
import '../../../../domain/models/route.dart';
import '../../../../domain/models/user_settings.dart';
import '../../../../domain/models/world_now.dart';
import '../../../../domain/services/world_now_engine.dart';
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

/// 专注会话场景层：原生 TrailMap 地图 + 暂停遮罩 + 顶部状态与底部 HUD。
///
/// 地图统一走 [TrailMap] 的 `focus` 模式（与探索页同引擎），不再有 WebView
/// 真 3D 与原生两条路径（2026-12-21 架构收敛）。
Color? _hexColor(String raw) {
  final String hex = raw.replaceFirst('#', '');
  if (hex.length != 6) return null;
  final int? value = int.tryParse(hex, radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}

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
    Color? skyTop;
    Color? skyBottom;
    if (!isRoam && catalog.worldNow.places.isNotEmpty) {
      final List<WorldPlace> routePlaces = catalog.worldNow.routePlacesFor(
        route.id,
      );
      final WorldPlace place = routePlaces.isNotEmpty
          ? routePlaces.last
          : catalog.worldNow.worldPlaces.first;
      final WorldNowEngine engine = WorldNowEngine(catalog: catalog);
      final DateTime local = engine.localTimeAt(place, DateTime.now());
      final String daypart = engine.daypartForHour(local.hour);
      final WorldPalette? palette = place.palette[daypart];
      if (palette != null) {
        skyTop = _hexColor(palette.skyTop);
        skyBottom = _hexColor(palette.skyBottom);
      }
    }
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
        if (state.isPaused)
          Positioned.fill(
            child: FocusSessionPauseMask(tokens: tokens, roam: isRoam),
          ),
        Positioned.fill(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                FocusSessionTopStatusStrip(
                  title: isRoam
                      ? l10n.roamFocusTitle
                      : presentation.nextMilestone == null
                      ? l10n.focusSessionSprintFinish
                      : l10n.focusSessionNextStop(
                          presentation.nextMilestone!.name,
                        ),
                  feeling: isRoam ? null : feeling,
                  sublabel: placeName,
                  speedMultiplier: state.speedMultiplier,
                  muted: state.soundMuted || !state.hasAnySound,
                  onToggleSpeed: onToggleSpeed,
                  onOpenMixer: onOpenMixer,
                  onOpenMore: onOpenMore,
                  tokens: tokens,
                ),
                const Spacer(),
                FocusSessionSheet(
                  taskLine: presentation.taskLine,
                  timerText: presentation.timerText,
                  whisper: presentation.journeyWhisper?.text,
                  progressPct: presentation.progressPct,
                  sessionMeters: presentation.sessionMeters,
                  remainingMeters: presentation.remainingMeters,
                  paused: state.isPaused,
                  onTogglePause: onTogglePause,
                  onEnd: onEnd,
                  bottomInset: bottomInset,
                  tokens: tokens,
                  skyTop: skyTop,
                  skyBottom: skyBottom,
                  partyPanel: partyPanel,
                  roam: isRoam,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
