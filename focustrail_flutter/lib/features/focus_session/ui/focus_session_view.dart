import 'dart:async';

import 'package:flutter/widgets.dart' hide Route;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/app_spinner.dart';
import '../../../data/providers.dart';
import '../../../domain/models/active_focus_snapshot.dart';
import '../../../domain/models/catalog.dart';
import '../../../domain/models/departure_config.dart';
import '../../../domain/models/party.dart';
import '../../../domain/models/route.dart';
import '../../../domain/models/trek.dart';
import '../../../domain/models/user_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/map/map_runtime.dart';
import '../../../shared/map/trail_layers.dart';
import '../../../shared/party/party_controller.dart';
import '../controller/focus_session_controller.dart';
import 'widgets/focus_session_overlays.dart';
import 'widgets/focus_session_party.dart';
import 'widgets/focus_session_presentation.dart';
import 'widgets/focus_session_scene.dart';

/// 专注会话（全屏页，对齐 `FocusSessionView.tsx`）。
///
/// P7 迁移说明：按钮/图标按钮/滑块/加载态走 core 薄封装，图标统一
/// Lucide；专注 HUD、地图、顶部进度条、结束确认与放弃抽屉的视觉保持
/// 自定义实现，业务状态机零改动。
///
/// 各区块已拆到 `ui/widgets/`（TopStatusStrip / SensoryStrip / Sheet /
/// MixerPopover / Banners / EndConfirmDialog / MoreMenu / PartyStrips）。
/// Phase 3 地图位置为占位视图；Phase 5 接入 maplibre 专注模式。
class FocusSessionView extends ConsumerStatefulWidget {
  const FocusSessionView({
    super.key,
    required this.routeId,
    required this.config,
    this.restoredSnapshot,
    this.isParty = false,
  });

  final String routeId;
  final DepartureConfig config;
  final ActiveFocusSnapshot? restoredSnapshot;

  /// 结伴徒步模式：地图显示队友头像、底部加队伍条，本场里程从 0 起。
  final bool isParty;

  @override
  ConsumerState<FocusSessionView> createState() => _FocusSessionViewState();
}

class _FocusSessionViewState extends ConsumerState<FocusSessionView> {
  bool _showMixer = false;
  bool _showEndConfirm = false;
  bool _showMoreMenu = false;
  double _abandonSlide = 0;

  /// WebView 真 3D 初始化失败后回退到原生伪 3D（保证「一定有山体」）。
  /// Web 上同样启用：W-3 后 iframe 复用 focus_map.html，与真机同源；
  /// 加载失败仍由 onUnavailable 回退到 TrailMap。
  bool _webviewUnavailable = false;

  bool get _useWebView => mapRuntimeSupported && !_webviewUnavailable;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final AsyncValue<TrailCatalog> catalogState = ref.watch(catalogProvider);

    if (catalogState.isLoading) return _loadingView(tokens);

    final TrailCatalog? catalog = catalogState.valueOrNull;
    final Route? route = catalog?.routeById(widget.routeId);
    if (catalog == null || route == null) {
      return _missingView(tokens, l10n);
    }

    final FocusSessionArgs args = FocusSessionArgs(
      route: route,
      catalog: catalog,
      config: widget.config,
      restoredSnapshot: widget.restoredSnapshot,
      isParty: widget.isParty,
    );
    final FocusSessionState state = ref.watch(
      focusSessionControllerProvider(args),
    );
    final FocusSessionController controller = ref.read(
      focusSessionControllerProvider(args).notifier,
    );
    // 结伴模式：队友与队伍汇总数据来自独立 PartyController，不碰单人计时状态机。
    final PartyState? party = widget.isParty
        ? ref.watch(partyControllerProvider)
        : null;
    final List<Trek> treks =
        ref.watch(treksProvider).valueOrNull ?? const <Trek>[];
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final FocusSessionPresentation presentation = FocusSessionPresentation.from(
      route: route,
      catalog: catalog,
      state: state,
      treks: treks,
      config: widget.config,
      isParty: widget.isParty,
      l10n: l10n,
    );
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

    return ColoredBox(
      color: tokens.bgCanvas,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: FocusSessionScene(
              route: route,
              catalog: catalog,
              settings: settings,
              state: state,
              presentation: presentation,
              useWebView: _useWebView,
              partyTeammates: partyTeammates,
              partyPanel: partyPanel,
              bottomInset: bottomInset,
              tokens: tokens,
              onWebViewUnavailable: _handleWebViewUnavailable,
              onTogglePause: controller.togglePause,
              onToggleSpeed: () => controller.setSpeedMultiplier(
                state.speedMultiplier == 1 ? 60 : 1,
              ),
              onOpenMixer: () => setState(() => _showMixer = !_showMixer),
              onOpenMore: () => setState(() => _showMoreMenu = true),
              onEnd: () => setState(() => _showEndConfirm = true),
            ),
          ),
          Positioned.fill(
            child: FocusSessionOverlays(
              state: state,
              durationMinutes: widget.config.durationMinutes,
              tokens: tokens,
              showMixer: _showMixer,
              showEndConfirm: _showEndConfirm,
              showMoreMenu: _showMoreMenu,
              abandonSlide: _abandonSlide,
              onToggleMute: controller.toggleMute,
              onMixerChanged: controller.setAmbientMix,
              onCloseMixer: () => setState(() => _showMixer = false),
              onDismissAwayNotice: controller.dismissAwayNotice,
              onAcceptOvertime: controller.acceptOvertime,
              onSettle: () => unawaited(controller.finish(abandoned: false)),
              onCancelEnd: () => setState(() => _showEndConfirm = false),
              onConfirmEnd: () => _confirmEnd(controller, state, party),
              onSlide: (double value) => _handleAbandonSlide(value, controller),
              onCloseMore: _closeMoreMenu,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingView(DesignTokens tokens) => ColoredBox(
    color: tokens.bgCanvas,
    child: const Center(child: AppSpinner(size: 22)),
  );

  Widget _missingView(DesignTokens tokens, AppLocalizations l10n) => ColoredBox(
    color: tokens.bgCanvas,
    child: Center(
      child: Text(
        l10n.focusSessionRouteMissing,
        style: AppTextStyles.sans(size: 14, color: tokens.inkSecondary),
      ),
    ),
  );

  void _handleWebViewUnavailable(String reason) {
    debugPrint(
      '[focus] WebView 真 3D 不可用，回退原生伪 3D: $reason', // i18n-ignore: 调试日志
    );
    if (mounted) {
      setState(() => _webviewUnavailable = true);
    }
  }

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
