import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/clock.dart';
import '../../../core/feedback/toast.dart';
import '../../../core/navigation/app_tab.dart';
import '../../../core/overlay/app_confirm.dart';
import '../../../core/overlay/overlay_api.dart';
import '../../../core/overlay/overlay_controller.dart';
import '../../../core/utils/date_key.dart';
import '../../../core/widgets/bottom_nav.dart';
import '../../../data/providers.dart';
import '../../../domain/models/cozy_furniture.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/services/cozy_room_rules.dart';
import '../../../domain/services/cozy_room_store.dart';
import '../controller/cozy_room_controller.dart';
import '../scene/cozy_room_palette.dart';
import '../scene/iso_room_canvas.dart';
import 'widgets/cozy_room_hud.dart';
import 'widgets/cozy_room_menu.dart';

/// FocusTrail 第四个 Tab 的 CozyRoom 卧室基地场景。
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
    _controller = CozyRoomController(store: ref.read(cozyRoomStoreProvider));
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
    final CozyRoomStore store = ref.watch(cozyRoomStoreProvider);
    final bool lowMotion =
        ref.watch(settingsProvider).valueOrNull?.animationQuality ==
        AnimationQuality.low;
    return _BoundCozyRoomBaseView(
      controller: _controller,
      store: store,
      overlayAPI: ref.read(overlayAPIProvider),
      clock: ref.watch(clockProvider),
      reduceMotion: widget.reduceMotion || lowMotion,
      active: widget.active,
      onOpenArchive:
          widget.onOpenArchive ??
          () => GoRouter.maybeOf(context)?.go(AppTab.archive.path),
    );
  }
}

class _BoundCozyRoomBaseView extends StatefulWidget {
  const _BoundCozyRoomBaseView({
    required this.controller,
    this.store,
    this.overlayAPI,
    this.clock,
    required this.reduceMotion,
    required this.active,
    this.onOpenArchive,
  });

  final CozyRoomController controller;
  final CozyRoomStore? store;
  final OverlayAPI? overlayAPI;
  final DateTime Function()? clock;
  final bool reduceMotion;
  final bool active;
  final VoidCallback? onOpenArchive;

  @override
  State<_BoundCozyRoomBaseView> createState() => _CozyRoomBaseViewState();
}

class _CozyRoomBaseViewState extends State<_BoundCozyRoomBaseView> {
  late CozyRoomController _controller;
  bool _showFurnitureLabels = true;
  bool _busyAction = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, Widget? child) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double dockBottom = BottomNav.reservedHeight(context) + 12;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              CozyRoomSceneView(
                controller: _controller,
                reduceMotion: widget.reduceMotion,
                active: widget.active,
                showFurnitureLabels: _showFurnitureLabels,
                onFurnitureActivated: _handleFurnitureActivated,
              ),
              Positioned(
                left: 20,
                top: MediaQuery.paddingOf(context).top + 12,
                child: CozyRoomHudButton(
                  key: const ValueKey<String>('cozyroom-hud-menu'),
                  label: '打开卧室快捷菜单',
                  onPressed: _openMenu,
                  child: const Icon(
                    LucideIcons.layoutGrid,
                    size: 22,
                    color: CozyRoomPalette.inkPrimary,
                  ),
                ),
              ),
              Positioned(
                right: 20,
                top: MediaQuery.paddingOf(context).top + 12,
                child: CozyRoomHudButton(
                  key: const ValueKey<String>('cozyroom-hud-coins'),
                  label: '金币 ${_controller.profile.coins}',
                  onPressed: () =>
                      _controller.feedback('character', '金币用于解锁卧室收集品'),
                  shape: BorderRadius.circular(999),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const CozyCoinBadge(),
                      const SizedBox(width: 8),
                      Text(
                        '${_controller.profile.coins}',
                        style: const TextStyle(
                          color: CozyRoomPalette.inkPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFeatures: <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: dockBottom,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (_controller.isBuildMode) _buildPanel(),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        CozyRoomHudButton(
                          key: const ValueKey<String>('cozyroom-hud-chest'),
                          label:
                              '惊喜宝箱，剩余 ${_controller.profile.unopenedChests} 个',
                          onPressed: _busyAction ? () {} : _openChest,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: <Widget>[
                              Image.asset(
                                'assets/scene/cozyroom/sprite_chest.png',
                                width: 34,
                                height: 34,
                                excludeFromSemantics: true,
                              ),
                              if (_controller.profile.unopenedChests > 0)
                                Positioned(
                                  right: -8,
                                  top: -8,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFDC2626),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${_controller.profile.unopenedChests}',
                                      style: const TextStyle(
                                        color: Color(0xFFFFFFFF),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        CozyRoomHudButton(
                          key: const ValueKey<String>('cozyroom-hud-build'),
                          label: _controller.isBuildMode ? '完成装修' : '开启装修模式',
                          onPressed: _controller.toggleBuildMode,
                          color: _controller.isBuildMode
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFFF97316),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          shape: BorderRadius.circular(999),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                _controller.isBuildMode
                                    ? LucideIcons.check
                                    : LucideIcons.hammer,
                                size: 20,
                                color: CozyRoomPalette.pureWhite,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _controller.isBuildMode ? '完成' : '装修',
                                style: const TextStyle(
                                  color: CozyRoomPalette.pureWhite,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        CozyRoomHudButton(
                          key: const ValueKey<String>('cozyroom-hud-compass'),
                          label: '重置视角',
                          onPressed: _controller.resetCamera,
                          child: const Icon(
                            LucideIcons.compass,
                            size: 26,
                            color: Color(0xFFF97316),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPanel() {
    final CozyFurnitureItem? selected = _controller.furniture
        .where((item) => item.id == _controller.selectedFurnitureId)
        .firstOrNull;
    return Container(
      key: const ValueKey<String>('cozyroom-build-panel'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xF7FFFFFF),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x22100F17),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  selected?.type.displayName ?? '装修模式已开启',
                  style: const TextStyle(
                    color: CozyRoomPalette.inkPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  selected == null ? '点击房间中的任意家具开始调整位置' : '点击绿色地板网格移动，或切换朝向',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (selected != null) ...[
            const SizedBox(width: 8),
            CozyRoomHudButton(
              key: const ValueKey<String>('cozyroom-flip-furniture'),
              label: '切换 ${selected.type.displayName} 朝向',
              onPressed: _controller.flipSelected,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    LucideIcons.flipHorizontal2,
                    size: 18,
                    color: CozyRoomPalette.inkPrimary,
                  ),
                  SizedBox(width: 4),
                  Text(
                    '切换朝向',
                    style: TextStyle(
                      color: CozyRoomPalette.inkPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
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
      case CozyRoomMenuAction.daily:
        await _claimDaily();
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
      case CozyRoomMenuAction.store:
        _openOverlay(const StoreOverlay());
      case CozyRoomMenuAction.archive:
        if (widget.onOpenArchive != null) {
          widget.onOpenArchive!();
        } else {
          showAppToast(context, message: '请从应用底部导航前往足迹');
        }
      case CozyRoomMenuAction.settings:
        _openOverlay(const SettingsOverlay());
    }
  }

  Future<void> _openFurnitureList() async {
    final CozyRoomController controller = _controller;
    final CozyFurnitureItem? selected = await showCozyFurnitureList(
      context,
      controller.furniture,
    );
    if (!mounted || selected == null) return;
    if (!controller.isBuildMode) controller.toggleBuildMode();
    controller.selectFurniture(selected.id);
  }

  Future<void> _handleFurnitureActivated(CozyFurnitureItem item) async {
    final AppOverlay? overlay = switch (item.type) {
      CozyFurnitureType.wardrobe => const CozyWardrobeOverlay(),
      CozyFurnitureType.drawer => const CozyCollectiblesOverlay(),
      CozyFurnitureType.deskDiary => const CozyDiaryOverlay(),
      _ => null,
    };
    if (overlay == null) return;
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (!mounted || _controller.isBuildMode) return;
    _openOverlay(overlay);
  }

  void _openOverlay(AppOverlay overlay) {
    final OverlayAPI? api = widget.overlayAPI;
    if (api == null) {
      showAppToast(context, message: '请在应用基地中使用此入口');
      return;
    }
    api.openPage(overlay);
  }

  Future<void> _openChest() async {
    final CozyRoomStore? store = widget.store;
    if (_busyAction || store == null) return;
    setState(() => _busyAction = true);
    try {
      final CozyReward? reward = await store.openChest();
      if (!mounted) return;
      if (reward == null) {
        showAppToast(context, message: '暂无宝箱，领取今日补给后再来试试');
      } else {
        _openOverlay(CozyChestRewardOverlay(reward: reward));
      }
    } catch (_) {
      if (mounted) {
        showAppToast(context, message: '宝箱开启失败，请重试', destructive: true);
      }
    } finally {
      if (mounted) setState(() => _busyAction = false);
    }
  }

  Future<void> _claimDaily() async {
    final CozyRoomStore? store = widget.store;
    if (_busyAction || store == null) return;
    setState(() => _busyAction = true);
    try {
      final CozyClaimResult result = await store.claimDailyBonus(
        today: dateKey((widget.clock ?? DateTime.now)()),
      );
      if (!mounted) return;
      showAppToast(
        context,
        message: switch (result) {
          CozyClaimResult.claimed => '今日补给已到账：+200 金币、+1 宝箱',
          CozyClaimResult.alreadyClaimed => '今天已经领取过生活补给了',
          CozyClaimResult.clockMovedBackwards => '系统日期回拨，暂不能领取补给',
        },
      );
    } catch (_) {
      if (mounted) {
        showAppToast(context, message: '补给领取失败，请重试', destructive: true);
      }
    } finally {
      if (mounted) setState(() => _busyAction = false);
    }
  }

  Future<void> _confirmResetLayout() async {
    final bool confirmed = await showAppConfirm(
      context: context,
      title: '恢复默认卧室布局？',
      message: '当前家具位置、朝向和台灯状态将恢复为初始值。',
      confirmLabel: '恢复默认',
    );
    if (!confirmed || !mounted) return;
    await _controller.resetLayout();
  }
}
