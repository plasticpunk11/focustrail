import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/roam_graph.dart';
import '../../../domain/models/roam_session_spec.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../domain/services/roam_route_resolver.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/trail_layers.dart';
import '../../../shared/overlay/overlay_controller.dart';
import '../../../shared/party/party_controller.dart';
import '../controller/focus_session_controller.dart';
import 'widgets/focus_session_journey.dart';
import 'widgets/focus_session_overlays.dart';
import 'widgets/focus_session_party.dart';
import 'widgets/focus_session_presentation.dart';
import 'widgets/focus_session_scene.dart';

/// 专注会话（全屏页，对齐 `FocusSessionView.tsx`）。
///
/// P7 迁移说明：按钮/图标按钮/滑块/加载态走 core 薄封装，图标统一
/// Kubai Icons（Line 控件 / Two-tone 对象，见 ADR-0013）；专注 HUD、地图、
/// 顶部进度条、结束确认与放弃抽屉的视觉保持
/// 自定义实现，业务状态机零改动。
///
/// 各区块已拆到 `ui/widgets/`（TopStatusStrip / SensoryStrip / Sheet /
/// MixerPopover / Banners / EndConfirmDialog / MoreMenu / PartyStrips）。
/// 地图统一走 `TrailMap(mode: focus)` 原生实现（2026-12-21 架构收敛，
/// WebView 真 3D 栈下线，不再有回退路径）。
class FocusSessionView extends ConsumerStatefulWidget {
  const FocusSessionView({
    super.key,
    required this.routeId,
    required this.config,
    this.restoredSnapshot,
    this.isParty = false,
    this.roamSpec,
    this.roamGraph,
  });

  final String routeId;
  final DepartureConfig config;
  final ActiveFocusSnapshot? restoredSnapshot;

  /// 结伴徒步模式：地图显示队友头像、底部加队伍条，本场里程从 0 起。
  final bool isParty;

  /// 漫游会话规格（非空即漫游分支：不查 `catalog.routeById`，复用同一套
  /// 计时/音频/生命周期，地图走 `TrailMap(roamMode: true)`）。
  final RoamSessionSpec? roamSpec;

  /// 漫游紧凑图（走超路线时延伸用）。
  final RoamGraph? roamGraph;

  @override
  ConsumerState<FocusSessionView> createState() => _FocusSessionViewState();
}

class _FocusSessionViewState extends ConsumerState<FocusSessionView> {
  bool _showMixer = false;
  bool _showEndConfirm = false;
  bool _showMoreMenu = false;
  double _abandonSlide = 0;

  /// §3.9 微叙事：跨段感受闪现 + 时间线日志（不碰计时状态机）。
  JourneyFeelings? _journey;
  String? _feeling;
  Timer? _feelingTimer;
  String? _journeyRouteId;
  double _journeyBase = 0;

  /// 漫游恢复：`RoamSessionOverlay` 载荷保持不变（只有 spec），进入时从
  /// `appState.activeFocusSnapshot` 里取同 routeId 的快照恢复计时/里程/encounter。
  ActiveFocusSnapshot? _roamRestoredSnapshot;
  bool _roamRestoredResolved = false;

  late final OverlayBackHandler _backHandler = _handleBack;
  late final OverlayController _overlayController;

  @override
  void initState() {
    super.initState();
    _overlayController = ref.read(overlayControllerProvider.notifier);
    _overlayController.backHandler = _backHandler;
  }

  @override
  void dispose() {
    _feelingTimer?.cancel();
    if (identical(_overlayController.backHandler, _backHandler)) {
      _overlayController.backHandler = null;
    }
    super.dispose();
  }

  bool _handleBack() {
    if (!mounted) return false;
    if (!_showMixer && !_showEndConfirm && !_showMoreMenu) return false;
    _dismissModal();
    return true;
  }

  /// 依里程变化检测跨段：闪现「天气·短地名」约 4 秒后淡回，并记一条日志。
  void _onProgress(double currentWalkedMeters, double totalMeters) {
    final JourneyFeelings? journey = _journey;
    if (journey == null) return;
    final JourneyEntry? entry = journey.detect(
      walkedMeters: currentWalkedMeters,
      totalMeters: totalMeters,
      now: DateTime.now(),
    );
    if (entry == null) return;
    _feelingTimer?.cancel();
    if (!mounted) return;
    setState(() => _feeling = entry.weatherPlace);
    _feelingTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() => _feeling = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);

    if (catalogState.isLoading) return _loadingView(tokens, l10n);

    final TrailCatalog? catalog = catalogState.valueOrNull;
    final RoamSessionSpec? roamSpec = widget.roamSpec;
    final bool isRoam = roamSpec != null;
    final Route? route = isRoam
        ? roamSpec.route
        : catalog?.routeById(widget.routeId);
    if (catalog == null || route == null) {
      return _missingView(tokens, l10n);
    }

    if (isRoam && !_roamRestoredResolved) {
      final AsyncValue<AppStateData> appState = ref.watch(appStateProvider);
      if (!appState.isLoading) {
        _roamRestoredResolved = true;
        final ActiveFocusSnapshot? active =
            appState.valueOrNull?.activeFocusSnapshot;
        if (active != null && active.routeId == roamSpec.routeId) {
          _roamRestoredSnapshot = active;
        }
      }
    }
    final ActiveFocusSnapshot? restoredSnapshot =
        widget.restoredSnapshot ?? _roamRestoredSnapshot;
    final FocusSessionArgs args = FocusSessionArgs(
      route: route,
      catalog: catalog,
      config: widget.config,
      restoredSnapshot: restoredSnapshot,
      isParty: widget.isParty,
      roamSpec: roamSpec,
      roamGraph: widget.roamGraph,
    );
    final FocusSessionState state = ref.watch(
      focusSessionControllerProvider(args),
    );
    final FocusSessionController controller = ref.read(
      focusSessionControllerProvider(args).notifier,
    );
    // 漫游走超路线延伸后，路线坐标/里程随 state.roamRoute 更新。
    final Route activeRoute = isRoam && state.roamRoute != null
        ? RoamRouteResolver.buildRoute(
            place: roamSpec.place,
            route: state.roamRoute!,
          )
        : route;
    // 结伴模式：队友与队伍汇总数据来自独立 PartyController，不碰单人计时状态机。
    final PartyState? party = widget.isParty
        ? ref.watch(partyControllerProvider)
        : null;
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final FocusSessionPresentation presentation = FocusSessionPresentation.from(
      route: activeRoute,
      catalog: catalog,
      state: state,
      treks: treks,
      config: widget.config,
      isParty: widget.isParty,
      l10n: l10n,
      roamSpec: roamSpec,
    );
    // §3.9 微叙事：按路线惰性初始化 JourneyFeelings，seed 当前进度作基线。
    // 漫游没有叙事段，跳过微叙事（不显示「下一站/终点」）。
    if (!isRoam) {
      if (_journeyRouteId != activeRoute.id || _journey == null) {
        _journeyRouteId = activeRoute.id;
        _journey = JourneyFeelings(
          segments: catalog.narrativesFor(activeRoute.id),
        );
        _journeyBase = presentation.currentWalkedMeters - state.sessionMeters;
        _journey!.seed(
          presentation.currentWalkedMeters,
          activeRoute.totalMeters,
        );
      }
      ref.listen<double>(
        focusSessionControllerProvider(
          args,
        ).select((FocusSessionState s) => s.sessionMeters),
        (double? previous, double next) {
          _onProgress(_journeyBase + next, activeRoute.totalMeters);
        },
      );
    }

    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final List<TrailTeammate> partyTeammates = _buildPartyTeammates(
      party: party,
      selfRunMeters: presentation.currentWalkedMeters,
      selfPaused: state.isPaused,
    );
    final Widget? partyPanel = widget.isParty && party != null
        ? _buildPartyPanel(party)
        : null;

    // 把本机【本场】里程同步进 PartyController（队伍总里程 / 目标进度随之推进）。
    if (widget.isParty) {
      ref.listen<double>(
        focusSessionControllerProvider(
          args,
        ).select((FocusSessionState s) => s.sessionMeters),
        (double? previous, double next) {
          if (ref.read(partyControllerProvider) == null) return;
          ref.read(partyControllerProvider.notifier).updateSelfMeters(next);
        },
      );
    }

    final bool modalOpen = _showMixer || _showEndConfirm || _showMoreMenu;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        if (modalOpen)
          const SingleActivator(LogicalKeyboardKey.escape): _dismissModal,
      },
      child: Focus(
        autofocus: true,
        child: ColoredBox(
          color: tokens.surfaceCanvas,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: ExcludeFocus(
                  excluding: modalOpen,
                  child: ExcludeSemantics(
                    excluding: modalOpen,
                    child: FocusSessionScene(
                      route: activeRoute,
                      catalog: catalog,
                      settings: settings,
                      state: state,
                      presentation: presentation,
                      feeling: _feeling,
                      partyTeammates: partyTeammates,
                      partyPanel: partyPanel,
                      bottomInset: bottomInset,
                      tokens: tokens,
                      roamSpec: roamSpec,
                      onTogglePause: controller.togglePause,
                      onToggleSpeed: () => controller.setSpeedMultiplier(
                        state.speedMultiplier == 1 ? 60 : 1,
                      ),
                      onOpenMixer: () =>
                          setState(() => _showMixer = !_showMixer),
                      onOpenMore: () => setState(() => _showMoreMenu = true),
                      onEnd: () => setState(() => _showEndConfirm = true),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: FocusSessionOverlays(
                  state: state,
                  durationMinutes: widget.config.durationMinutes,
                  tokens: tokens,
                  showMixer: _showMixer,
                  showEndConfirm: _showEndConfirm,
                  journeyEntries: _journey?.entries ?? const <JourneyEntry>[],
                  showMoreMenu: _showMoreMenu,
                  abandonSlide: _abandonSlide,
                  onToggleMute: controller.toggleMute,
                  onMixerChanged: controller.setAmbientMix,
                  onCloseMixer: () => setState(() => _showMixer = false),
                  onDismissAwayNotice: controller.dismissAwayNotice,
                  onAcceptOvertime: controller.acceptOvertime,
                  onSettle: () =>
                      unawaited(controller.finish(abandoned: false)),
                  onCancelEnd: () => setState(() => _showEndConfirm = false),
                  onConfirmEnd: () => _confirmEnd(controller, state, party),
                  onSlide: (double value) =>
                      _handleAbandonSlide(value, controller),
                  onCloseMore: _closeMoreMenu,
                  roam: isRoam,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _dismissModal() {
    setState(() {
      _showMixer = false;
      _showEndConfirm = false;
      _showMoreMenu = false;
      _abandonSlide = 0;
    });
  }

  Widget _loadingView(DesignTokens tokens, AppLocalizations l10n) => ColoredBox(
    color: tokens.surfaceCanvas,
    child: Semantics(
      label: l10n.commonLoading,
      liveRegion: true,
      child: const Center(child: AppSpinner(size: 22)),
    ),
  );

  Widget _missingView(DesignTokens tokens, AppLocalizations l10n) => ColoredBox(
    color: tokens.surfaceCanvas,
    child: Center(
      child: Text(
        l10n.focusSessionRouteMissing,
        style: AppTextStyles.body(color: tokens.textSecondary),
      ),
    ),
  );

  void _confirmEnd(
    FocusSessionController controller,
    FocusSessionState state,
    PartyState? party,
  ) {
    setState(() => _showEndConfirm = false);
    if (widget.isParty && party != null) {
      final PartyController partyController = ref.read(
        partyControllerProvider.notifier,
      );
      partyController.updateSelfMeters(state.sessionMeters);
      partyController.finish();
    }
    unawaited(controller.finish(abandoned: false));
  }

  void _handleAbandonSlide(double value, FocusSessionController controller) {
    setState(() => _abandonSlide = value);
    if (value >= 96) {
      setState(() => _showMoreMenu = false);
      unawaited(controller.finish(abandoned: true));
    }
  }

  void _closeMoreMenu() {
    setState(() {
      _showMoreMenu = false;
      _abandonSlide = 0;
    });
  }

  List<TrailTeammate> _buildPartyTeammates({
    required PartyState? party,
    required double selfRunMeters,
    required bool selfPaused,
  }) {
    if (party == null) return const <TrailTeammate>[];
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<String, PartyMember> byId = <String, PartyMember>{
      for (final PartyMember member in party.members) member.memberId: member,
    };
    final PartyMember? self = party.selfMember;
    return <TrailTeammate>[
      if (self != null)
        TrailTeammate(
          memberId: self.memberId,
          nickname: l10n.focusSessionSelf,
          avatarId: self.avatarId,
          runWalkedMeters: selfRunMeters,
          status: selfPaused ? TeammateStatus.resting : TeammateStatus.focusing,
          isSelf: true,
        ),
      for (final TeammateSnapshot teammate in party.teammates)
        TrailTeammate(
          memberId: teammate.memberId,
          nickname:
              byId[teammate.memberId]?.nickname ??
              l10n.focusSessionTeammateFallback,
          avatarId: byId[teammate.memberId]?.avatarId ?? 'soft',
          runWalkedMeters: teammate.runWalkedMeters,
          status: teammate.status,
        ),
    ];
  }

  Widget _buildPartyPanel(PartyState party) {
    final DesignTokens tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FocusSessionPartyTeamStrip(party: party, tokens: tokens),
        if (party.room.goal != null) ...<Widget>[
          const SizedBox(height: 12),
          FocusSessionPartyGoalStrip(party: party, tokens: tokens),
        ],
      ],
    );
  }
}
