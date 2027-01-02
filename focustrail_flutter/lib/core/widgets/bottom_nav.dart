import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../l10n/generated/app_localizations.dart';
import '../navigation/app_tab.dart';
import '../theme/design_tokens.dart';
import '../theme/glass_tokens.dart';
import '../theme/layout.dart';
import '../theme/motion_tokens.dart';
import '../theme/text_styles.dart';
import 'bottom_nav_math.dart';
import 'glass_surface.dart';

/// 底部导航：玻璃托盘承托五个 Tab（`docs/design.md` §3.5 / §3.6）。
///
/// - 托盘统一走共享 [GlassSurface]（`glass.regular`）：light / dark 两套 token
///   派生填充、描边与高光，`solid` 回退自动切 `surface.default`；暗色不再复用
///   浅色玻璃（关闭 B0 V1），模糊 sigma / 回退由 `GlassTokens` 统一（V7 / M5）。
/// - 动效按「一个手势」驱动：整栏只由一个 [AnimationController] 驱动胶囊、
///   槽位宽度与文字揭示；选中底色是**一个胶囊**从旧槽滑到新槽，可中途重定向。
/// - 图标 Kubai Line 2.0 / 2.25 + 选中墨点；图标 pop 走 `MotionTokens.iconPop`
///   与 `easeSpring`；文字 `text.primary`，非激活图标 ≥0.80 不透明度。
/// - 角标 11px `overlay.badge` / `action.destructiveInk`，数量并入 Tab 语义标签；
///   标签文本缩放按例外 E6 上限 1.3×。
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

  /// 探索页拖动地图 / 搜索面板展开 / 全屏课表时让位（不可见、不可点击、不可聚焦）。
  final bool hidden;

  static const double _barHeight = 70;
  static const double _barInset = 14;
  static const double _barPaddingH = 7;
  static const double _itemHeight = 56;
  static const double _iconSize = 24;
  static const double _labelMaxWidth = 80;
  static const double _itemPaddingH = 6;
  static const double _maxLabelTextScale = 1.3;

  /// BottomNav 实际占位：70dp 托盘 + 底部安全区（至少 16dp）。
  static double reservedHeight(BuildContext context) =>
      _barHeight +
      (MediaQuery.paddingOf(context).bottom < 16
          ? 16
          : MediaQuery.paddingOf(context).bottom);

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
      child: ExcludeFocus(
        excluding: hidden,
        child: ExcludeSemantics(
          excluding: hidden,
          child: AnimatedSlide(
            offset: hidden ? const Offset(0, 1.3) : Offset.zero,
            duration: reduceMotion ? Duration.zero : MotionTokens.chrome,
            curve: MotionTokens.easeOutStrong,
            child: AnimatedOpacity(
              opacity: hidden ? 0 : 1,
              duration: reduceMotion ? Duration.zero : MotionTokens.chrome,
              curve: MotionTokens.easeOutStrong,
              child: IgnorePointer(
                ignoring: hidden,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _barInset),
                  child: SizedBox(
                    height: _barHeight,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: _maxLabelTextScale,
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
    final BorderRadius radius = BorderRadius.circular(AppRadii.pill);
    return GlassSurface(
      key: const ValueKey<String>('nav-glass-tray'),
      variant: GlassVariant.regular,
      borderRadius: radius,
      showShadow: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BottomNav._barPaddingH,
          vertical: (BottomNav._barHeight - BottomNav._itemHeight) / 2,
        ),
        child: _NavBar(
          currentIndex: currentIndex,
          onSelect: onSelect,
          reduceMotion: reduceMotion,
          journalClaimableCount: journalClaimableCount,
        ),
      ),
    );
  }
}

/// 五等分（选中项 1.4 倍）的托盘内容：一条时间线同时决定槽位宽度、选中胶囊
/// 的位置和文字的揭示进度；图标 pop 另走 280ms `easeSpring` 时间线。
class _NavBar extends StatefulWidget {
  const _NavBar({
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
  State<_NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<_NavBar> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _popController;

  /// 连续的"选中位置"（Tab 索引的小数值）。用小数而不是整数 from/to，
  /// 是为了让中途再次点击时能从**当前视觉位置**继续，而不是先跳回上一个
  /// 目标位再滑 —— 打断时不能有位置断点。
  late double _posFrom;
  late double _posTo;

  double _posAt(double value) =>
      _posFrom +
      (_posTo - _posFrom) * MotionTokens.easeOutStrong.transform(value);

  @override
  void initState() {
    super.initState();
    _posFrom = widget.currentIndex.toDouble();
    _posTo = _posFrom;
    _controller = AnimationController(
      vsync: this,
      duration: MotionTokens.capsule,
      value: 1,
    );
    _popController = AnimationController(
      vsync: this,
      duration: MotionTokens.iconPop,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(covariant _NavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex == _posTo.round()) {
      if (widget.reduceMotion) {
        // 中途开启"减弱动效"：不等当前动画跑完，直接落到终态。
        _controller.value = 1;
        _popController.value = 1;
      }
      return;
    }
    // 从当前插值位置重定向：连续点击不会产生位移跳变。
    _posFrom = widget.reduceMotion
        ? widget.currentIndex.toDouble()
        : _posAt(_controller.value);
    _posTo = widget.currentIndex.toDouble();
    if (widget.reduceMotion) {
      _controller.value = 1;
      _popController.value = 1;
    } else {
      _controller.forward(from: 0);
      _popController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double available = constraints.maxWidth;
        return AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[
            _controller,
            _popController,
          ]),
          builder: (BuildContext context, Widget? _) {
            // 曲线只在这里取一次，槽位宽、胶囊、文字全部读同一个位置。
            final double pos = _posAt(_controller.value);
            // 几何计算抽成纯函数（bottom_nav_math.dart），便于单测与复用。
            final BottomNavMetrics metrics = computeBottomNavMetrics(
              count: AppTab.values.length,
              availableWidth: available,
              pos: pos,
            );
            final List<double> widths = metrics.widths;
            final double pillLeft = metrics.pillLeft;
            final double pillWidth = metrics.pillWidth;
            final double popCurve = widget.reduceMotion
                ? 1
                : MotionTokens.easeSpring.transform(_popController.value);
            final int popTarget = _posTo.round();

            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  key: const ValueKey<String>('nav-selected-pill'),
                  left: pillLeft,
                  top: 0,
                  width: pillWidth,
                  height: BottomNav._itemHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      color: context.tokens.semantic.stateSelected,
                    ),
                  ),
                ),
                Row(
                  children: <Widget>[
                    for (int index = 0; index < AppTab.values.length; index++)
                      SizedBox(
                        width: widths[index],
                        height: BottomNav._itemHeight,
                        child: _NavItem(
                          tab: AppTab.values[index],
                          presence: metrics.presences[index],
                          active: index == popTarget,
                          labelMaxWidth: bottomNavLabelMaxWidth(
                            widths[index],
                            iconSize: BottomNav._iconSize,
                            itemPaddingH: BottomNav._itemPaddingH,
                            labelMaxWidth: BottomNav._labelMaxWidth,
                          ),
                          reduceMotion: widget.reduceMotion,
                          pop: index == popTarget ? popCurve : 1,
                          badgeCount: AppTab.values[index] == AppTab.journal
                              ? widget.journalClaimableCount
                              : 0,
                          onTap: () {
                            if (index != widget.currentIndex) {
                              HapticFeedback.selectionClick();
                            }
                            widget.onSelect(index);
                          },
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.tab,
    required this.presence,
    required this.active,
    required this.labelMaxWidth,
    required this.reduceMotion,
    required this.pop,
    required this.onTap,
    this.badgeCount = 0,
  });

  final AppTab tab;

  /// 0 = 完全未选中，1 = 完全选中；过渡期间为连续值。
  final double presence;
  final bool active;
  final double labelMaxWidth;
  final bool reduceMotion;

  /// 图标 pop 曲线值（easeSpring，0→1，可过冲）；非目标 Tab 恒为 1。
  final double pop;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  final FocusNode _focusNode = FocusNode();
  bool _pressed = false;
  bool _hovered = false;
  Color? _iconColor;
  KubaiLineIcon? _activeIcon;
  KubaiLineIcon? _inactiveIcon;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  KubaiLineIcon _buildIcon({required bool active, required Color color}) {
    return KubaiLineIcon(
      widget.tab.icon,
      key: ValueKey<String>('nav-icon-${widget.tab.id}'),
      size: BottomNav._iconSize,
      color: color,
      strokeWidth: active ? 2.25 : 2.0,
    );
  }

  KubaiLineIcon _iconFor({required bool active, required Color color}) {
    if (_iconColor != color) {
      _iconColor = color;
      _activeIcon = _buildIcon(active: true, color: color);
      _inactiveIcon = _buildIcon(active: false, color: color);
    }
    return active ? _activeIcon! : _inactiveIcon!;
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DesignTokens tokens = context.tokens;
    final sem = tokens.semantic;
    final String tabLabel = widget.tab.label(l10n);
    final String? badgeLabel = widget.badgeCount > 0
        ? l10n.journalPassportFilterClaimable(widget.badgeCount)
        : null;
    final String semanticsLabel = badgeLabel == null
        ? tabLabel
        : '$tabLabel $badgeLabel';
    final bool animate = !widget.reduceMotion;
    final double presence = widget.presence.clamp(0.0, 1.0);
    final bool showInteraction = _hovered || _focusNode.hasFocus;

    // 文字揭示比胶囊晚 18% 起步，让"胶囊先动、文字跟上"读起来是一次动作。
    final double reveal = bottomNavReveal(presence);
    final double iconOpacity = bottomNavIconOpacity(
      presence,
      interacting: showInteraction,
    );
    final double popFactor = 0.92 + 0.08 * widget.pop;

    return Semantics(
      key: ValueKey<String>('nav-tab-${widget.tab.id}'),
      button: true,
      selected: widget.active,
      label: semanticsLabel,
      excludeSemantics: true,
      child: KubaiMotionArea(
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
              child: DecoratedBox(
                decoration: _focusNode.hasFocus
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(
                          color: sem.borderFocus,
                          width: AppBorders.focus,
                        ),
                      )
                    : const BoxDecoration(),
                child: AnimatedScale(
                  scale: _pressed && animate ? 0.97 : 1,
                  duration: animate ? MotionTokens.press : Duration.zero,
                  curve: MotionTokens.easeOutStrong,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: BottomNav._itemPaddingH,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Transform.scale(
                          scale:
                              bottomNavIconScale(presence) *
                              (widget.active ? popFactor : 1),
                          child: Opacity(
                            opacity: iconOpacity,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: <Widget>[
                                _iconFor(
                                  active: widget.active,
                                  color: sem.textPrimary,
                                ),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: -7,
                                  child: Center(
                                    child: Opacity(
                                      key: ValueKey<String>(
                                        'nav-active-dot-${widget.tab.id}',
                                      ),
                                      opacity: presence,
                                      child: Container(
                                        width: 4,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: sem.textPrimary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (widget.badgeCount > 0)
                                  Positioned(
                                    right: -8,
                                    top: -5,
                                    child: _ClaimableBadge(
                                      count: widget.badgeCount,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Flexible(
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              widthFactor: reveal,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: widget.labelMaxWidth,
                                  ),
                                  child: AnimatedOpacity(
                                    key: ValueKey<String>(
                                      'nav-label-${widget.tab.id}',
                                    ),
                                    opacity: widget.active ? 1 : 0,
                                    duration: animate
                                        ? MotionTokens.label
                                        : Duration.zero,
                                    curve: MotionTokens.easeOutStrong,
                                    child: Text(
                                      tabLabel,
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.visible,
                                      style: AppTextStyles.label(
                                        color: sem.textPrimary,
                                      ),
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
        ),
      ),
    );
  }
}

class _ClaimableBadge extends StatelessWidget {
  const _ClaimableBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final sem = context.tokens.semantic;
    return Container(
      key: const ValueKey<String>('journal-claimable-badge'),
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: sem.overlayBadge,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: sem.surfaceDefault, width: 1.5),
      ),
      child: Text(
        '${count > 99 ? '99+' : count}',
        style: AppTextStyles.badge(color: sem.actionDestructiveInk),
      ),
    );
  }
}
