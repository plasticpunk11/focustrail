import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/navigation_tab.dart';
import '../../../app/overlay_controller.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../domain/models/app_state_data.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/user_settings.dart';
import '../controller/cabin_controller.dart';
import 'interactions/cabin_hit_test.dart';
import 'painters/cabin_scene_painter.dart';
import 'scene/cabin_layout.dart';
import 'scene/cabin_palette.dart';
import 'scene/cabin_scene_motion.dart';

/// 基地 Tab：扁平 2.5D 场景 + 7 个交互对象 + HUD + Dock。
///
/// 对应 Web `components/HomeCabinView.tsx` + `BaseDiorama3D.tsx`；
/// 场景由 `CustomPainter` 分层绘制（迁移计划 Phase 6，附录 A 第 42 条）。
class CabinView extends ConsumerStatefulWidget {
  const CabinView({super.key});

  @override
  ConsumerState<CabinView> createState() => _CabinViewState();
}

class _CabinViewState extends ConsumerState<CabinView>
    with TickerProviderStateMixin {
  late final CabinSceneMotion _motion;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _motion = CabinSceneMotion(vsync: this, animate: true);
    // 每分钟刷新本地小时（对齐 Web 的 setInterval(60_000)）。
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      ref.invalidate(cabinHourProvider);
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CabinStats stats = ref.watch(cabinStatsProvider);
    final bool isNight = ref.watch(cabinIsNightProvider);
    final bool showLabels = ref.watch(cabinShowLabelsProvider);
    final UserSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? UserSettings.defaults();
    final AppStateData? appState = ref.watch(appStateProvider).valueOrNull;

    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool animate =
        settings.animationQuality == AnimationQuality.high && !reduceMotion;
    _motion.animate = animate;

    final CabinPalette palette = CabinPalette.of(isNight: isNight);
    final _HudSurface hud = _HudSurface(isNight: isNight);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
        final double safeBottom = MediaQuery.paddingOf(context).bottom;
        final double dockBottom = safeBottom + 74;

        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: RepaintBoundary(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (TapDownDetails details) {
                    final CabinObjectId? id = hitTestCabinObject(
                      details.localPosition,
                      size,
                    );
                    _motion.setActive(id);
                  },
                  onTapUp: (TapUpDetails details) {
                    final CabinObjectId? id = hitTestCabinObject(
                      details.localPosition,
                      size,
                    );
                    _motion.setActive(null);
                    if (id != null) _select(id);
                  },
                  onTapCancel: () => _motion.setActive(null),
                  child: CustomPaint(
                    painter: CabinScenePainter(
                      palette: palette,
                      stats: stats,
                      motion: _motion,
                    ),
                    size: size,
                  ),
                ),
              ),
            ),
            if (showLabels)
              for (final CabinObjectSpec spec in CabinLayout.objects)
                _buildLabel(spec, stats, size, hud),
            Positioned(
              top: 0,
              left: 16,
              right: 16,
              child: Padding(
                padding: EdgeInsets.only(
                  top: MediaQuery.paddingOf(context).top + 12,
                ),
                child: _buildHud(stats, isNight, hud, appState),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: dockBottom,
              child: _buildDock(stats, hud),
            ),
            if (!animate)
              Positioned(
                left: 0,
                right: 0,
                bottom: dockBottom + 58,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: hud.background.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: hud.border),
                    ),
                    child: Text(
                      settings.animationQuality == AnimationQuality.low
                          ? '低画质 · 已关闭粒子与闪烁'
                          : '已按系统设置减弱动效',
                      style: AppTextStyles.sans(
                        size: 10,
                        color: hud.ink.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildLabel(
    CabinObjectSpec spec,
    CabinStats stats,
    Size size,
    _HudSurface hud,
  ) {
    final String? badge = stats.badgeText(spec.id.badge);
    final Offset screen = CabinScenePainter.toScreen(spec.labelAnchor, size);
    // 用文本实测宽度把标签完整钳制在屏幕内（320dp 小屏也不会被裁切）。
    final double halfWidth = _labelHalfWidth(spec.id.label, badge);
    final double minCenter = halfWidth + 4;
    final double maxCenter = size.width - halfWidth - 4;
    final double centerX = maxCenter <= minCenter
        ? size.width / 2
        : screen.dx.clamp(minCenter, maxCenter).toDouble();

    return Positioned(
      left: 0,
      top: 0,
      child: Transform.translate(
        offset: Offset(centerX, screen.dy),
        child: FractionalTranslation(
          translation: const Offset(-0.5, -0.5),
          child: Material(
            color: hud.background,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTapDown: (_) => _motion.setActive(spec.id),
              onTap: () {
                _motion.setActive(null);
                _select(spec.id);
              },
              onTapCancel: () => _motion.setActive(null),
              child: Container(
                constraints: const BoxConstraints(minHeight: 34),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: hud.border),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: hud.isNight ? 0.3 : 0.08,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      spec.id.label,
                      style: AppTextStyles.sans(
                        size: 11,
                        weight: FontWeight.w500,
                        color: hud.ink,
                      ),
                    ),
                    if (badge != null) ...<Widget>[
                      const SizedBox(width: 4),
                      Text(
                        badge,
                        style: AppTextStyles.mono(
                          size: 11,
                          color: hud.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 实测标签宽度（含徽标与内边距），用于把标签完整留在屏幕内。
  double _labelHalfWidth(String label, String? badge) {
    final TextPainter title = TextPainter(
      text: TextSpan(
        text: label,
        style: AppTextStyles.sans(size: 11, weight: FontWeight.w500),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    double width = title.width;
    if (badge != null) {
      final TextPainter badgePainter = TextPainter(
        text: TextSpan(text: badge, style: AppTextStyles.mono(size: 11)),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      width += 4 + badgePainter.width;
    }
    return width / 2 + 10;
  }

  Widget _buildHud(
    CabinStats stats,
    bool isNight,
    _HudSurface hud,
    AppStateData? appState,
  ) {
    final UserSettings? settings = ref.watch(settingsProvider).valueOrNull;
    final String nickname = settings?.nickname ?? '山行者';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _HudButton(
              hud: hud,
              onTap: () => ref
                  .read(overlayControllerProvider.notifier)
                  .open(const BaseModalOverlay(kind: BaseModalKind.handbook)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$nickname的基地',
                    style: AppTextStyles.editorial(
                      size: 16,
                      weight: FontWeight.w600,
                      color: hud.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Lv.${stats.baseTier} · ${isNight ? '星夜微光' : '山间日光'}',
                    style: AppTextStyles.sans(
                      size: 11,
                      color: hud.ink.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _HudButton(
          hud: hud,
          onTap: () => ref.read(cabinShowLabelsProvider.notifier).toggle(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.sell_outlined,
                size: 14,
                color: hud.ink.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 4),
              Text(
                '标签',
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w500,
                  color: hud.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        _HudButton(
          hud: hud,
          onTap: () => ref
              .read(overlayControllerProvider.notifier)
              .open(const StoreOverlay()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.shopping_bag_outlined,
                size: 14,
                color: hud.ink.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 4),
              Text(
                (appState?.isPro ?? false) ? 'Pro' : '商店',
                style: AppTextStyles.sans(
                  size: 11,
                  weight: FontWeight.w500,
                  color: hud.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDock(CabinStats stats, _HudSurface hud) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final CabinObjectId id in CabinObjectId.values) ...<Widget>[
            _HudButton(
              hud: hud,
              dense: true,
              onTap: () => _select(id),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    _dockIcon(id),
                    size: 14,
                    color: hud.ink.withValues(alpha: 0.8),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    id.dockLabel,
                    style: AppTextStyles.sans(
                      size: 11,
                      weight: FontWeight.w500,
                      color: hud.ink,
                    ),
                  ),
                  if (stats.countFor(id.badge) != null) ...<Widget>[
                    const SizedBox(width: 3),
                    Text(
                      '${stats.countFor(id.badge)}',
                      style: AppTextStyles.mono(
                        size: 10,
                        color: hud.ink.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }

  IconData _dockIcon(CabinObjectId id) => switch (id) {
    CabinObjectId.desk => Icons.book_outlined,
    CabinObjectId.cabinet => Icons.auto_awesome_outlined,
    CabinObjectId.postcardrack => Icons.travel_explore,
    CabinObjectId.photos => Icons.photo_camera_outlined,
    CabinObjectId.sofa => Icons.weekend_outlined,
    CabinObjectId.fireplace => Icons.local_fire_department_outlined,
    CabinObjectId.maptable => Icons.map_outlined,
  };

  /// 物件动作映射（与 Web `handleSelectObject` 一一对应）。
  void _select(CabinObjectId id) {
    final OverlayController overlays = ref.read(
      overlayControllerProvider.notifier,
    );
    switch (id) {
      case CabinObjectId.desk:
        overlays.open(const BaseModalOverlay(kind: BaseModalKind.journal));
      case CabinObjectId.cabinet:
        overlays.open(const BookOverlay(kind: BookKind.souvenir));
      case CabinObjectId.photos:
        overlays.open(const BaseModalOverlay(kind: BaseModalKind.photo));
      case CabinObjectId.sofa:
        overlays.open(const BaseModalOverlay(kind: BaseModalKind.handbook));
      case CabinObjectId.fireplace:
        overlays.open(const BookOverlay(kind: BookKind.achievement));
      case CabinObjectId.postcardrack:
        overlays.open(const BookOverlay(kind: BookKind.encounter));
      case CabinObjectId.maptable:
        context.go(AppTab.archive.path);
    }
  }
}

/// 昼 / 夜 HUD 的浮层配色（取自 Web `hudSurfaceClass`）。
class _HudSurface {
  const _HudSurface({required this.isNight});

  final bool isNight;

  Color get background =>
      isNight ? const Color(0xF2181C28) : const Color(0xF0FCFAF5);

  Color get ink => isNight ? const Color(0xFFF5F5F3) : const Color(0xFF23211E);

  Color get inkMuted => ink.withValues(alpha: 0.62);

  Color get border => isNight
      ? Colors.white.withValues(alpha: 0.15)
      : const Color(0xFF23211E).withValues(alpha: 0.15);
}

class _HudButton extends StatelessWidget {
  const _HudButton({
    required this.hud,
    required this.onTap,
    required this.child,
    this.dense = false,
  });

  final _HudSurface hud;
  final VoidCallback onTap;
  final Widget child;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: hud.background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: dense ? 44 : 44),
          padding: EdgeInsets.symmetric(
            horizontal: dense ? 10 : 12,
            vertical: dense ? 8 : 9,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: hud.border),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: hud.isNight ? 0.28 : 0.07,
                ),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
