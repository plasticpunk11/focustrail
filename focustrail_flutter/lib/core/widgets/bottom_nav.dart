import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../app/navigation_tab.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/design_tokens.dart';

/// 底部导航（对应 `components/BottomNav.tsx`）。
///
/// 统一悬浮胶囊设计（所有 Tab 页一致）：
/// - 毛玻璃胶囊（全圆角 r31 / 高 62 / blur 28 / 双层柔和阴影 / hairline 描边）；
/// - 选中态：圆形底与图标处于同一布局容器，文字仅在选中时于图标右侧浮现；
/// - 4 个等宽热区保持稳定，切换时只做当前项的位置、色彩和透明度过渡；
/// - 探索页拖动地图 / 搜索面板展开时整体让位（260ms 滑出，1200ms 后复位）；
/// - 底部安全区由自身 `SafeArea(bottom: true)` 承担。
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    this.hidden = false,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// 探索页拖动地图 / 搜索面板展开时让位（不可见且不可点击）。
  final bool hidden;

  static const double _barHeight = 62;
  static const double _indicatorSize = 34;
  static const double _iconSize = 20;
  static const double _iconLabelGap = 4;
  static const double _labelSlotWidth = 24;
  static const double _activeGroupWidth =
      _indicatorSize + _iconLabelGap + _labelSlotWidth;
  static const double _iconShift =
      (_iconLabelGap + _labelSlotWidth) / 2 / _indicatorSize;

  static const Duration _chromeDuration = Duration(milliseconds: 260);
  static const Duration _selectionDuration = Duration(milliseconds: 220);
  static const Duration _colorDuration = Duration(milliseconds: 180);
  static const Duration _labelExitDuration = Duration(milliseconds: 140);
  static const Duration _pressDuration = Duration(milliseconds: 120);
  static const Curve _selectionCurve = Curves.easeOutCubic;
  static const Curve _emphasisCurve = Curves.easeOutBack;

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Duration chromeDuration = reduceMotion
        ? Duration.zero
        : _chromeDuration;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: AnimatedSlide(
        offset: hidden ? const Offset(0, 1.3) : Offset.zero,
        duration: chromeDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: hidden ? 0 : 1,
          duration: chromeDuration,
          curve: Curves.easeOut,
          child: IgnorePointer(
            ignoring: hidden,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_barHeight / 2),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.14),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_barHeight / 2),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                    child: Container(
                      height: _barHeight,
                      decoration: BoxDecoration(
                        color: tokens.bgSurface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(_barHeight / 2),
                        border: Border.all(color: tokens.hairline),
                      ),
                      child: Row(
                        children: <Widget>[
                          for (final AppTab tab in AppTab.values)
                            Expanded(
                              child: _NavItem(
                                tab: tab,
                                isActive: tab.index == currentIndex,
                                reduceMotion: reduceMotion,
                                onTap: () => onSelect(tab.index),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.tab,
    required this.isActive,
    required this.reduceMotion,
    required this.onTap,
  });

  final AppTab tab;
  final bool isActive;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  final FocusNode _focusNode = FocusNode();
  bool _pressed = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  void _setPressed(bool value) {
    if (_pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  void _setHovered(bool value) {
    if (_hovered == value) {
      return;
    }
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    final bool animate = !widget.reduceMotion;
    final Duration selectionDuration = animate
        ? BottomNav._selectionDuration
        : Duration.zero;
    final Duration colorDuration = animate
        ? BottomNav._colorDuration
        : Duration.zero;
    final Duration labelDuration = animate
        ? (widget.isActive
              ? BottomNav._selectionDuration
              : BottomNav._labelExitDuration)
        : Duration.zero;
    final Color iconColor = widget.isActive ? tokens.ctaInk : tokens.inkMuted;
    final bool showInteraction = _hovered || _focusNode.hasFocus;

    return Semantics(
      key: ValueKey<String>('nav-tab-${widget.tab.label}'),
      button: true,
      selected: widget.isActive,
      label: widget.tab.label,
      excludeSemantics: true,
      child: SizedBox.expand(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: Focus(
            focusNode: _focusNode,
            child: GestureDetector(
              onTap: widget.onTap,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              behavior: HitTestBehavior.opaque,
              child: AnimatedScale(
                scale: _pressed && animate ? 0.96 : 1,
                duration: animate ? BottomNav._pressDuration : Duration.zero,
                curve: Curves.easeOut,
                child: AnimatedContainer(
                  duration: animate ? BottomNav._pressDuration : Duration.zero,
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: showInteraction
                        ? tokens.bgElevated.withValues(alpha: 0.55)
                        : const Color(0x00000000),
                    borderRadius: BorderRadius.circular(18),
                    border: _focusNode.hasFocus
                        ? Border.all(
                            color: tokens.inkPrimary.withValues(alpha: 0.7),
                            width: 2,
                          )
                        : null,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: BottomNav._activeGroupWidth,
                      height: BottomNav._indicatorSize,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          AnimatedSlide(
                            offset: Offset(
                              widget.isActive ? 0 : BottomNav._iconShift,
                              0,
                            ),
                            duration: selectionDuration,
                            curve: BottomNav._selectionCurve,
                            child: SizedBox(
                              width: BottomNav._indicatorSize,
                              height: BottomNav._indicatorSize,
                              child: Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  Positioned.fill(
                                    child: AnimatedScale(
                                      scale: widget.isActive ? 1 : 0.88,
                                      duration: selectionDuration,
                                      curve: BottomNav._emphasisCurve,
                                      child: AnimatedContainer(
                                        key: ValueKey<String>(
                                          'nav-indicator-${widget.tab.label}',
                                        ),
                                        duration: colorDuration,
                                        curve: Curves.easeOut,
                                        decoration: BoxDecoration(
                                          color: widget.isActive
                                              ? tokens.ctaBg
                                              : const Color(0x00000000),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                  TweenAnimationBuilder<Color?>(
                                    tween: ColorTween(end: iconColor),
                                    duration: colorDuration,
                                    curve: Curves.easeOut,
                                    builder:
                                        (
                                          BuildContext context,
                                          Color? color,
                                          Widget? child,
                                        ) => Icon(
                                          widget.tab.icon,
                                          key: ValueKey<String>(
                                            'nav-icon-${widget.tab.label}',
                                          ),
                                          size: BottomNav._iconSize,
                                          color: color ?? iconColor,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: BottomNav._iconLabelGap),
                          SizedBox(
                            width: BottomNav._labelSlotWidth,
                            height: 18,
                            child: AnimatedOpacity(
                              key: ValueKey<String>(
                                'nav-label-${widget.tab.label}',
                              ),
                              opacity: widget.isActive ? 1 : 0,
                              duration: labelDuration,
                              curve: Curves.easeOut,
                              child: AnimatedSlide(
                                offset: widget.isActive
                                    ? Offset.zero
                                    : const Offset(
                                        -BottomNav._iconLabelGap /
                                            BottomNav._labelSlotWidth,
                                        0,
                                      ),
                                duration: labelDuration,
                                curve: BottomNav._selectionCurve,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    widget.tab.label,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: AppTextStyles.sans(
                                      size: 11,
                                      weight: FontWeight.w600,
                                      height: 1,
                                      color: tokens.inkPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
