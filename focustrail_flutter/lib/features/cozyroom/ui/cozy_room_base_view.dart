import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/feedback/toast.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/overlay/overlay_api.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/date_key.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/bottom_nav.dart';
import '../../../data/providers.dart';
import '../../../domain/models/cozy_furniture.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../domain/services/cozy_room_store.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cabin/controller/base_overview_controller.dart';
import '../controller/cozy_room_controller.dart';
import '../scene/iso_room_canvas.dart';
import 'cozy_furniture_l10n.dart';
import 'widgets/base_collection_panel.dart';
import 'widgets/cozy_room_menu.dart';

/// 基地视图可能在没有 Localizations 的宿主里单独渲染（交互测试 / golden），
/// 缺失时回落到简体中文，避免只为读文案就抛异常。
AppLocalizations _baseL10n(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations) ??
    lookupAppLocalizations(const Locale('zh'));

/// 基地 Tab：保留原有等距房间，以可展开的旅程陈列面板承载内容。
class CozyRoomBaseView extends StatelessWidget {
  const CozyRoomBaseView({
    super.key,
    this.controller,
    this.reduceMotion = false,
    this.active = true,
    this.onOpenArchive,
  });

  final CozyRoomController? controller;
  final bool reduceMotion;
  final bool active;
  final VoidCallback? onOpenArchive;

  @override
  Widget build(BuildContext context) => controller == null
      ? _ProviderCozyRoomBaseView(
          reduceMotion: reduceMotion,
          active: active,
          onOpenArchive: onOpenArchive,
        )
      : _BoundCozyRoomBaseView(
          controller: controller!,
          reduceMotion: reduceMotion,
          active: active,
          onOpenArchive: onOpenArchive,
        );
}

class _ProviderCozyRoomBaseView extends ConsumerStatefulWidget {
  const _ProviderCozyRoomBaseView({
    required this.reduceMotion,
    required this.active,
    this.onOpenArchive,
  });

  final bool reduceMotion;
  final bool active;
  final VoidCallback? onOpenArchive;

  @override
  ConsumerState<_ProviderCozyRoomBaseView> createState() =>
      _ProviderCozyRoomBaseViewState();
}

class _ProviderCozyRoomBaseViewState
    extends ConsumerState<_ProviderCozyRoomBaseView> {
  late final CozyRoomController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CozyRoomController(
      store: ref.read(cozyRoomStoreProvider),
      // 反馈是交互后的瞬时提示，延迟按当时的语言求值。
      l10n: () => _baseL10n(context),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(cozyRoomStoreProvider, (_, CozyRoomStore next) {
      _controller.attachStore(next);
    });
    final bool lowMotion =
        ref.watch(settingsProvider).valueOrNull?.animationQuality ==
        AnimationQuality.low;
    return _BoundCozyRoomBaseView(
      controller: _controller,
      overlayAPI: ref.read(overlayAPIProvider),
      reduceMotion: widget.reduceMotion || lowMotion,
      active: widget.active,
      onOpenArchive:
          widget.onOpenArchive ??
          () => GoRouter.maybeOf(context)?.go(AppTab.archive.path),
      onExplore: () => GoRouter.maybeOf(context)?.go(AppTab.explore.path),
      onStartFocus: () => GoRouter.maybeOf(context)?.go(AppTab.home.path),
    );
  }
}

class _BoundCozyRoomBaseView extends StatefulWidget {
  const _BoundCozyRoomBaseView({
    required this.controller,
    this.overlayAPI,
    required this.reduceMotion,
    required this.active,
    this.onOpenArchive,
    this.onExplore,
    this.onStartFocus,
  });

  final CozyRoomController controller;
  final OverlayAPI? overlayAPI;
  final bool reduceMotion;
  final bool active;
  final VoidCallback? onOpenArchive;
  final VoidCallback? onExplore;
  final VoidCallback? onStartFocus;

  @override
  State<_BoundCozyRoomBaseView> createState() => _CozyRoomBaseViewState();
}

class _CozyRoomBaseViewState extends State<_BoundCozyRoomBaseView> {
  bool _showFurnitureLabels = false;
  bool _panelExpanded = false;
  bool _immersive = false;
  bool _openingChest = false;
  bool _openingFurniture = false;

  CozyRoomController get _controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final double navHeight = BottomNav.reservedHeight(context);
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double topInset = MediaQuery.paddingOf(context).top;
    final double collapsedPanelHeight = math.min(
      404,
      math.max(280, screenHeight - navHeight - topInset - 220),
    );
    final double roomBottom = navHeight + collapsedPanelHeight - 70;
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) {
        final bool editing = _controller.isBuildMode;
        final bool immersive = _immersive || editing;
        return ColoredBox(
          color: tokens.bgCanvas,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned(
                top: immersive ? 0 : topInset + 74,
                left: 0,
                right: 0,
                bottom: immersive ? 0 : roomBottom,
                child: CozyRoomSceneView(
                  key: const ValueKey<String>('base-room-scene'),
                  controller: _controller,
                  reduceMotion: widget.reduceMotion,
                  active: widget.active,
                  compact: !immersive,
                  backgroundColor: tokens.bgCanvas,
                  showFurnitureLabels: _showFurnitureLabels,
                  onFurnitureActivated: _handleFurnitureActivated,
                ),
              ),
              if (!immersive)
                Positioned(
                  left: 20,
                  right: 20,
                  top: MediaQuery.paddingOf(context).top + 8,
                  child: _buildHeader(tokens),
                ),
              if (!immersive)
                AnimatedPositioned(
                  duration: widget.reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  left: 14,
                  right: 14,
                  bottom: navHeight + 8,
                  top: _panelExpanded
                      ? topInset + 76
                      : screenHeight - navHeight - 8 - collapsedPanelHeight,
                  child: Consumer(
                    builder: (BuildContext context, WidgetRef ref, _) {
                      final BaseOverview overview = ref.watch(
                        baseOverviewProvider,
                      );
                      return BaseCollectionPanel(
                        overview: overview,
                        expanded: _panelExpanded,
                        onToggle: () =>
                            setState(() => _panelExpanded = !_panelExpanded),
                        onOpenRecent: _openRecent,
                        onOpenDestination: _openDestination,
                        onOpenArchive: _openArchive,
                        onStartBuild: _enterBuildMode,
                        onExplore: _openExplore,
                        onStartFocus: _openHome,
                        onRetry: () {
                          ref.invalidate(journalEntriesProvider);
                          ref.invalidate(tripPhotosProvider);
                          ref.invalidate(unlockedEncountersProvider);
                          ref.invalidate(souvenirIdsProvider);
                        },
                      );
                    },
                  ),
                ),
              if (immersive) _buildImmersiveChrome(tokens, editing),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(DesignTokens tokens) {
    final AppLocalizations l10n = _baseL10n(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'BASE · YOUR TRAILS',
                style: AppTextStyles.mono(
                  size: 8.5,
                  letterSpacing: 1.5,
                  color: tokens.inkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.cozyBaseTitle,
                style: AppTextStyles.editorial(
                  size: 30,
                  weight: FontWeight.w600,
                  height: 1.15,
                  letterSpacing: -0.8,
                  color: tokens.inkPrimary,
                ),
              ),
            ],
          ),
        ),
        Consumer(
          builder: (BuildContext context, WidgetRef ref, _) {
            // 宝箱入口：金币唯一的「收入」来源（A3-cozy-01）。
            ref.watch(cozyProfileProvider);
            return AppIconButton(
              key: const ValueKey<String>('base-open-chest'),
              icon: LucideIcons.gift,
              label: _baseL10n(context).cozyChestOpen,
              variant: AppIconButtonVariant.ghost,
              onPressed: () => _openChest(ref),
            );
          },
        ),
        const SizedBox(width: 6),
        AppIconButton(
          key: const ValueKey<String>('base-open-immersive'),
          icon: LucideIcons.expand,
          label: l10n.cozyBaseImmersiveOpen,
          variant: AppIconButtonVariant.ghost,
          onPressed: () => setState(() => _immersive = true),
        ),
        const SizedBox(width: 6),
        Semantics(
          key: const ValueKey<String>('cozyroom-hud-menu-semantics'),
          container: true,
          child: AppIconButton(
            key: const ValueKey<String>('cozyroom-hud-menu'),
            icon: LucideIcons.ellipsis,
            label: l10n.cozyBaseMenuOpen,
            variant: AppIconButtonVariant.outline,
            onPressed: _openMenu,
          ),
        ),
      ],
    );
  }

  Widget _buildImmersiveChrome(DesignTokens tokens, bool editing) {
    final AppLocalizations l10n = _baseL10n(context);
    final double top = MediaQuery.paddingOf(context).top + 8;
    return Stack(
      children: <Widget>[
        Positioned(
          left: 20,
          right: 20,
          top: top,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      editing ? 'EDIT ROOM' : 'YOUR SPACE',
                      style: AppTextStyles.mono(
                        size: 8.5,
                        letterSpacing: 1.3,
                        color: tokens.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      editing ? l10n.cozyBaseEditTitle : l10n.cozyBaseRoomTitle,
                      style: AppTextStyles.editorial(
                        size: 21,
                        weight: FontWeight.w600,
                        color: tokens.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              AppIconButton(
                key: const ValueKey<String>('base-immersive-close'),
                icon: LucideIcons.x,
                label: editing
                    ? l10n.cozyBaseBuildClose
                    : l10n.cozyBaseImmersiveClose,
                variant: AppIconButtonVariant.outline,
                onPressed: _leaveImmersive,
              ),
            ],
          ),
        ),
        if (editing)
          Positioned(
            left: 20,
            right: 20,
            bottom: BottomNav.reservedHeight(context) + 12,
            child: _buildBuildPanel(tokens),
          )
        else
          Positioned(
            left: 20,
            right: 20,
            bottom: BottomNav.reservedHeight(context) + 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppButton(
                  key: const ValueKey<String>('cozyroom-hud-compass'),
                  label: l10n.cozyBaseResetCamera,
                  variant: AppButtonVariant.outline,
                  height: 48,
                  icon: const Icon(LucideIcons.compass, size: 18),
                  onPressed: _controller.resetCamera,
                ),
                const SizedBox(width: 10),
                AppButton(
                  key: const ValueKey<String>('cozyroom-hud-build'),
                  label: l10n.cozyBaseEditTitle,
                  height: 48,
                  icon: const Icon(LucideIcons.hammer, size: 18),
                  onPressed: _enterBuildMode,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBuildPanel(DesignTokens tokens) {
    final AppLocalizations l10n = _baseL10n(context);
    final CozyFurnitureItem? selected = _controller.furniture
        .where(
          (CozyFurnitureItem item) =>
              item.id == _controller.selectedFurnitureId,
        )
        .firstOrNull;
    return Container(
      key: const ValueKey<String>('cozyroom-build-panel'),
      padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
      decoration: BoxDecoration(
        color: tokens.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.hairline),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            selected == null
                ? l10n.cozyBaseSelectFurniture
                : cozyFurnitureTypeName(l10n, selected.type),
            style: AppTextStyles.sans(
              size: 14,
              weight: FontWeight.w600,
              color: tokens.inkPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            selected == null
                ? l10n.cozyBaseBuildHintNone
                : l10n.cozyBaseBuildHintSelected,
            style: AppTextStyles.sans(size: 11, color: tokens.inkSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              if (selected != null)
                Expanded(
                  child: AppButton(
                    key: const ValueKey<String>('cozyroom-flip-furniture'),
                    label: l10n.cozyBaseFlip,
                    variant: AppButtonVariant.outline,
                    height: 44,
                    icon: const Icon(LucideIcons.flipHorizontal2, size: 17),
                    onPressed: _controller.flipSelected,
                  ),
                ),
              if (selected != null) const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>('base-build-done'),
                  label: l10n.commonDone,
                  height: 44,
                  icon: const Icon(LucideIcons.check, size: 17),
                  onPressed: _leaveImmersive,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _enterBuildMode() {
    setState(() {
      _panelExpanded = false;
      _immersive = true;
    });
    if (!_controller.isBuildMode) _controller.toggleBuildMode();
  }

  void _leaveImmersive() {
    if (_controller.isBuildMode) _controller.toggleBuildMode();
    setState(() => _immersive = false);
  }

  Future<void> _openMenu() async {
    final CozyRoomMenuAction? action = await showCozyRoomMenu(
      context,
      showFurnitureLabels: _showFurnitureLabels,
      onShowFurnitureLabelsChanged: (bool value) {
        if (mounted) setState(() => _showFurnitureLabels = value);
      },
    );
    if (!mounted || action == null) return;
    switch (action) {
      case CozyRoomMenuAction.wardrobe:
        _openOverlay(const CozyWardrobeOverlay());
      case CozyRoomMenuAction.collectibles:
        _openOverlay(const CozyCollectiblesOverlay());
      case CozyRoomMenuAction.diary:
        _openOverlay(const CozyDiaryOverlay());
      case CozyRoomMenuAction.furniture:
        await _openFurnitureList();
      case CozyRoomMenuAction.reset:
        await _confirmResetLayout();
      case CozyRoomMenuAction.journal:
        _openOverlay(const BaseModalOverlay(kind: BaseModalKind.journal));
      case CozyRoomMenuAction.photo:
        _openOverlay(const BaseModalOverlay(kind: BaseModalKind.photo));
      case CozyRoomMenuAction.souvenir:
        _openOverlay(const BookOverlay(kind: BookKind.souvenir));
      case CozyRoomMenuAction.encounter:
        _openOverlay(const BookOverlay(kind: BookKind.encounter));
      case CozyRoomMenuAction.achievement:
        _openOverlay(const BookOverlay(kind: BookKind.achievement));
      case CozyRoomMenuAction.handbook:
        _openOverlay(const BaseModalOverlay(kind: BaseModalKind.handbook));
      case CozyRoomMenuAction.archive:
        _openArchive();
    }
  }

  Future<void> _openFurnitureList() async {
    final CozyFurnitureItem? selected = await showCozyFurnitureList(
      context,
      _controller.furniture,
    );
    if (!mounted || selected == null) return;
    _enterBuildMode();
    _controller.selectFurniture(selected.id);
  }

  Future<void> _handleFurnitureActivated(CozyFurnitureItem item) async {
    // 240ms 延迟开面板：快速连点会双开（A3-cozy-09），用 busy 去重。
    if (_openingFurniture) return;
    final AppOverlay? overlay = switch (item.type) {
      CozyFurnitureType.wardrobe => const CozyWardrobeOverlay(),
      CozyFurnitureType.drawer => const CozyCollectiblesOverlay(),
      CozyFurnitureType.deskDiary => const CozyDiaryOverlay(),
      _ => null,
    };
    if (overlay == null) return;
    _openingFurniture = true;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 240));
      if (!mounted || _controller.isBuildMode) return;
      _openOverlay(overlay);
    } finally {
      _openingFurniture = false;
    }
  }

  /// 开宝箱：唯一的金币「收入」入口（A3-cozy-01）。
  Future<void> _openChest(WidgetRef ref) async {
    if (_openingChest) return;
    _openingChest = true;
    final AppLocalizations l10n = _baseL10n(context);
    try {
      // 开箱前先结算当日奖励（store 按日期幂等）：金币的「收入」入口
      // 与「支出」入口都在这里，避免死路径（A3-cozy-01）。
      await ref
          .read(cozyRoomStoreProvider)
          .claimDailyBonus(today: dateKey(DateTime.now()));
      final CozyReward? reward = await ref
          .read(cozyRoomStoreProvider)
          .openChest();
      if (!mounted) return;
      if (reward == null) {
        showAppToast(context, message: l10n.cozyChestEmpty);
        return;
      }
      _openOverlay(CozyChestRewardOverlay(reward: reward));
    } on Object {
      if (!mounted) return;
      showAppToast(context, message: l10n.cozyChestFailed, destructive: true);
    } finally {
      _openingChest = false;
    }
  }

  void _openRecent(BaseRecentItem item) {
    switch (item.kind) {
      case BaseRecentKind.journal:
        _openOverlay(CozyDiaryOverlay(initialTrailEntryId: item.id));
      case BaseRecentKind.photo:
        _openOverlay(
          BaseModalOverlay(kind: BaseModalKind.photo, initialPhotoId: item.id),
        );
      case BaseRecentKind.encounter:
        _openOverlay(
          BookOverlay(kind: BookKind.encounter, initialEncounterId: item.id),
        );
    }
  }

  void _openDestination(BaseDestination destination) {
    switch (destination) {
      case BaseDestination.journal:
        _openOverlay(const BaseModalOverlay(kind: BaseModalKind.journal));
      case BaseDestination.photo:
        _openOverlay(const BaseModalOverlay(kind: BaseModalKind.photo));
      case BaseDestination.souvenir:
        _openOverlay(const BookOverlay(kind: BookKind.souvenir));
      case BaseDestination.encounter:
        _openOverlay(const BookOverlay(kind: BookKind.encounter));
      case BaseDestination.achievement:
        _openOverlay(const BookOverlay(kind: BookKind.achievement));
      case BaseDestination.wardrobe:
        _openOverlay(const CozyWardrobeOverlay());
      case BaseDestination.cozyDiary:
        _openOverlay(const CozyDiaryOverlay());
      case BaseDestination.handbook:
        _openOverlay(const BaseModalOverlay(kind: BaseModalKind.handbook));
    }
  }

  void _openOverlay(AppOverlay overlay) {
    final OverlayAPI? api = widget.overlayAPI;
    if (api == null) {
      showAppToast(
        context,
        message: _baseL10n(context).cozyBaseOverlayUnavailable,
      );
      return;
    }
    api.openPage(overlay);
  }

  void _openArchive() {
    if (widget.onOpenArchive != null) {
      widget.onOpenArchive!();
    } else {
      showAppToast(
        context,
        message: _baseL10n(context).cozyBaseArchiveUnavailable,
      );
    }
  }

  void _openExplore() {
    if (widget.onExplore != null) {
      widget.onExplore!();
    } else {
      showAppToast(
        context,
        message: _baseL10n(context).cozyBaseExploreUnavailable,
      );
    }
  }

  void _openHome() {
    if (widget.onStartFocus != null) {
      widget.onStartFocus!();
    } else {
      showAppToast(
        context,
        message: _baseL10n(context).cozyBaseFocusUnavailable,
      );
    }
  }

  Future<void> _confirmResetLayout() async {
    final AppLocalizations l10n = _baseL10n(context);
    final bool confirmed = await showAppConfirm(
      context: context,
      title: l10n.cozyBaseResetConfirmTitle,
      message: l10n.cozyBaseResetConfirmBody,
      confirmLabel: l10n.cozyBaseResetConfirmAction,
    );
    if (!confirmed || !mounted) return;
    await _controller.resetLayout();
  }
}
