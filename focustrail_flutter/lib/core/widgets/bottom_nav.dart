import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/generated/app_localizations.dart';
import '../navigation/app_tab.dart';
import '../theme/design_tokens.dart';
import '../theme/text_styles.dart';

/// 底部导航：白色胶囊玻璃托盘承托五个 Tab（选中项 1.4 倍权重加宽）。
///
/// 与 design-demo 的 `.bottomnav` / `.navitem` 对齐：
/// - 未选中只显示 Kubai 图标（灰），选中项平滑展开文字并叠加浅墨底色；
/// - 非严格等宽：选中项 flex 权重 1.4 平滑加宽，给展开文字让出空间；
///   无滑动指示器、无选中圆点；
/// - 探索页拖动地图 / 搜索面板展开时整体让位；
/// - 底部安全区由自身 [SafeArea] 承担。
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    this.hidden = false,
    this.journalClaimableCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final int journalClaimableCount;

  /// 探索页拖动地图 / 搜索面板展开时让位（不可见且不可点击）。
  final bool hidden;

  static const double _barHeight = 70;
  static const double _barInset = 14;
  static const double _barPaddingH = 7;
  static const double _itemHeight = 56;
  static const double _barRadius = 35;
  static const double _itemRadius = 28;
  static const double _iconSize = 24;
  static const double _labelMaxWidth = 80;

  static const Color _ink = Color(0xFF0B0B0C);

  static const Duration _chromeDuration = Duration(milliseconds: 260);
  static const Duration _bgDuration = Duration(milliseconds: 240);
  static const Duration _expandDuration = Duration(milliseconds: 340);
  static const Duration _fadeDuration = Duration(milliseconds: 180);
  static const Duration _pressDuration = Duration(milliseconds: 120);
  static const Curve _expandCurve = Cubic(0.22, 0.9, 0.28, 1);

  /// BottomNav 实际占位：70dp 托盘 + 底部安全区（至少 16dp）。
  static double reservedHeight(BuildContext context) =>
      _barHeight +
      (MediaQuery.paddingOf(context).bottom < 16
          ? 16
          : MediaQuery.paddingOf(context).bottom);

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Duration chromeDuration = reduceMotion
        ? Duration.zero
        : _chromeDuration;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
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
              padding: const EdgeInsets.symmetric(horizontal: _barInset),
              child: SizedBox(
                height: _barHeight,
                child: _GlassTray(
                  currentIndex: currentIndex,
                  onSelect: onSelect,
                  reduceMotion: reduceMotion,
                  journalClaimableCount: journalClaimableCount,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassTray extends StatelessWidget {
  const _GlassTray({
    required this.currentIndex,
    required this.onSelect,
    required this.reduceMotion,
    required this.journalClaimableCount,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool reduceMotion;
  final int journalClaimableCount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(BottomNav._barRadius),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1C000000),
            blurRadius: 34,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(BottomNav._barRadius),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(BottomNav._barRadius),
              color: const Color(0xBDFFFFFF),
              border: Border.all(color: const Color(0x0F000000)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Positioned(
                  top: 0,
                  left: BottomNav._barRadius,
                  right: BottomNav._barRadius,
                  child: Container(
                    height: 1,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          Color(0x00FFFFFF),
                          Color(0xB3FFFFFF),
                          Color(0x00FFFFFF),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BottomNav._barPaddingH,
                  ),
                  child: Row(
                    children: <Widget>[
                      for (int index = 0; index < AppTab.values.length; index++)
                        _NavSlot(
                          active: index == currentIndex,
                          reduceMotion: reduceMotion,
                          child: _NavItem(
                            tab: AppTab.values[index],
                            active: index == currentIndex,
                            reduceMotion: reduceMotion,
                            badgeCount: AppTab.values[index] == AppTab.journal
                                ? journalClaimableCount
                                : 0,
                            onTap: () => onSelect(index),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 单个 Tab 的槽位：选中项 flex 权重放大（1.0 → 1.4），平滑插值。
///
/// 对齐 design-demo `.navitem{flex:1 1 0}` / `.navitem.active{flex-grow:1.4}`：
/// 打破严格等分给展开文字让出空间，配合 label 不可压缩，文字永不裁剪。
class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.active,
    required this.reduceMotion,
    required this.child,
  });

  final bool active;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: active ? 1.4 : 1.0),
      duration: reduceMotion ? Duration.zero : BottomNav._expandDuration,
      curve: BottomNav._expandCurve,
      builder: (BuildContext context, double factor, Widget? child) {
        return Flexible(
          flex: (factor * 10).round(),
          fit: FlexFit.tight,
          child: child!,
        );
      },
      child: child,
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.tab,
    required this.active,
    required this.reduceMotion,
    required this.onTap,
    this.badgeCount = 0,
  });

  final AppTab tab;
  final bool active;
  final bool reduceMotion;
  final int badgeCount;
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
    if (mounted) setState(() {});
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final String tabLabel = widget.tab.label(AppLocalizations.of(context));
    final DesignTokens tokens = context.tokens;
    final bool animate = !widget.reduceMotion;
    final Duration bgDuration = animate ? BottomNav._bgDuration : Duration.zero;
    final Duration expandDuration = animate
        ? BottomNav._expandDuration
        : Duration.zero;
    final Duration fadeDuration = animate
        ? BottomNav._fadeDuration
        : Duration.zero;
    final bool showInteraction = _hovered || _focusNode.hasFocus;

    return Semantics(
      key: ValueKey<String>('nav-tab-${widget.tab.id}'),
      button: true,
      selected: widget.active,
      label: tabLabel,
      excludeSemantics: true,
      child: Focus(
        focusNode: _focusNode,
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            child: AnimatedScale(
              scale: _pressed && animate ? 0.96 : 1,
              duration: animate ? BottomNav._pressDuration : Duration.zero,
              curve: Curves.easeOut,
              child: AnimatedContainer(
                height: BottomNav._itemHeight,
                duration: bgDuration,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.active ? 10 : 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(BottomNav._itemRadius),
                  color: widget.active
                      ? tokens.inkPrimary.withValues(alpha: 0.07)
                      : const Color(0x00000000),
                  border: _focusNode.hasFocus
                      ? Border.all(color: tokens.ctaBg, width: 2)
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    AnimatedScale(
                      scale: widget.active ? 1.03 : 1,
                      duration: expandDuration,
                      curve: BottomNav._expandCurve,
                      child: Opacity(
                        opacity: widget.active
                            ? 1
                            : (showInteraction ? 0.85 : 0.64),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            SvgPicture.asset(
                              widget.tab.iconAsset,
                              key: ValueKey<String>(
                                'nav-icon-${widget.tab.id}',
                              ),
                              width: BottomNav._iconSize,
                              height: BottomNav._iconSize,
                              fit: BoxFit.contain,
                            ),
                            if (widget.badgeCount > 0)
                              Positioned(
                                right: -8,
                                top: -5,
                                child: Container(
                                  key: const ValueKey<String>(
                                    'journal-claimable-badge',
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 15,
                                    minHeight: 15,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF9B463D),
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(
                                      color: const Color(0xFFFFFFFF),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    '${widget.badgeCount > 99 ? '99+' : widget.badgeCount}',
                                    style: const TextStyle(
                                      fontSize: 8,
                                      height: 1.1,
                                      color: Color(0xFFFFFFFF),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Flexible(
                      child: AnimatedAlign(
                        alignment: Alignment.centerLeft,
                        widthFactor: widget.active ? 1 : 0,
                        duration: expandDuration,
                        curve: BottomNav._expandCurve,
                        child: AnimatedOpacity(
                          key: ValueKey<String>('nav-label-${widget.tab.id}'),
                          opacity: widget.active ? 1 : 0,
                          duration: fadeDuration,
                          curve: Curves.easeOut,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: BottomNav._labelMaxWidth,
                              ),
                              child: Text(
                                tabLabel,
                                maxLines: 1,
                                softWrap: false,
                                // 空间不足时溢出绘制而非裁剪（对应 demo
                                // .navlabel 的 flex-shrink:0，文字挤入内边距区）。
                                overflow: TextOverflow.visible,
                                style: AppTextStyles.sans(
                                  size: 14,
                                  weight: FontWeight.w600,
                                  height: 1,
                                  color: BottomNav._ink,
                                ),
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
    );
  }
}
