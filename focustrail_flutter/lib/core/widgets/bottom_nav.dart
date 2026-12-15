import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/generated/app_localizations.dart';
import '../navigation/app_tab.dart';
import '../theme/design_tokens.dart';
import '../theme/motion_tokens.dart';
import '../theme/text_styles.dart';

/// 底部导航：白色胶囊玻璃托盘承托五个 Tab。
///
/// 视觉与 design-demo 的 `.bottomnav` / `.navitem` 对齐（玻璃托盘、选中项
/// 1.4 倍权重加宽、展开文字），但动效按「一个手势」重写：
/// - 整栏只由一个 [AnimationController] 驱动，胶囊、槽位宽度、文字揭示共用
///   同一条时间线，读数来自同一次插值 —— 不会再出现三条动画互相追赶；
/// - 选中底色不再是每个 Tab 各自淡入，而是**一个胶囊**从旧槽滑到新槽
///   （一个元素在移动，而不是两个背景互相交叉淡入）；
/// - 槽位宽度按权重连续插值（1.0 → 1.4），不再量化成 10 档；
/// - 文字用裁剪揭示，布局不重排；透明度只负责收尾。
///
/// 选中项的 flex 比例仍是 1.4（对齐 design-demo `flex-grow:1.4`），
/// 只是把"跳档"换成了亚像素连续值。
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
  static const double _itemPaddingH = 6;

  static const Color _ink = Color(0xFF0B0B0C);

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
                    vertical:
                        (BottomNav._barHeight - BottomNav._itemHeight) / 2,
                  ),
                  child: _NavBar(
                    currentIndex: currentIndex,
                    onSelect: onSelect,
                    reduceMotion: reduceMotion,
                    journalClaimableCount: journalClaimableCount,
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

/// 五等分（选中项 1.4 倍）的托盘内容：一条时间线同时决定槽位宽度、选中胶囊
/// 的位置和文字的揭示进度。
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

class _NavBarState extends State<_NavBar> with SingleTickerProviderStateMixin {
  /// 选中项相对未选中项的宽度权重（对齐 design-demo `flex-grow:1.4`）。
  static const double _activeWeight = 1.4;

  late final AnimationController _controller;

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
  }

  @override
  void didUpdateWidget(covariant _NavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex == _posTo.round()) {
      if (widget.reduceMotion) {
        // 中途开启"减弱动效"：不等当前动画跑完，直接落到终态。
        _controller.value = 1;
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
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 第 [index] 个槽位在位置 [pos] 的"选中存在感"：相邻槽位线性过渡，
  /// 其余为 0。权重之和恒为常数，槽位总宽不会在切换中呼吸。
  double _presence(int index, double pos) =>
      (1 - (pos - index).abs()).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double available = constraints.maxWidth;
        return AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? _) {
            // 曲线只在这里取一次，槽位宽、胶囊、文字全部读同一个位置。
            final double pos = _posAt(_controller.value);
            final List<double> weights = <double>[
              for (int index = 0; index < AppTab.values.length; index++)
                1 + (_activeWeight - 1) * _presence(index, pos),
            ];
            double total = 0;
            for (final double weight in weights) {
              total += weight;
            }
            final List<double> widths = <double>[
              for (final double weight in weights) available * weight / total,
            ];
            final List<double> lefts = <double>[];
            double offset = 0;
            for (final double width in widths) {
              lefts.add(offset);
              offset += width;
            }

            // 胶囊在相邻槽位之间插值：位置和宽度一起走，读起来是一个元素
            // 在滑动并拉伸，而不是两块底色交替。
            final int lower = pos.floor().clamp(0, AppTab.values.length - 1);
            final int upper = pos.ceil().clamp(0, AppTab.values.length - 1);
            final double fraction = pos - lower;
            final double pillLeft = ui.lerpDouble(
              lefts[lower],
              lefts[upper],
              fraction,
            )!;
            final double pillWidth = ui.lerpDouble(
              widths[lower],
              widths[upper],
              fraction,
            )!;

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
                      borderRadius: BorderRadius.circular(
                        BottomNav._itemRadius,
                      ),
                      color: tokens.inkPrimary.withValues(alpha: 0.07),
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
                          presence: _presence(index, pos),
                          active: index == _posTo.round(),
                          labelMaxWidth:
                              (widths[index] -
                                      BottomNav._iconSize -
                                      BottomNav._itemPaddingH * 2 -
                                      12)
                                  .clamp(0, BottomNav._labelMaxWidth),
                          reduceMotion: widget.reduceMotion,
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
    required this.onTap,
    this.badgeCount = 0,
  });

  final AppTab tab;

  /// 0 = 完全未选中，1 = 完全选中；过渡期间为连续值。
  final double presence;
  final bool active;
  final double labelMaxWidth;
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
  late final SvgPicture _icon;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    // 图标只构建一次：过渡期间每帧重建的是几何，不是矢量资源。
    _icon = SvgPicture.asset(
      widget.tab.iconAsset,
      key: ValueKey<String>('nav-icon-${widget.tab.id}'),
      width: BottomNav._iconSize,
      height: BottomNav._iconSize,
      fit: BoxFit.contain,
    );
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
    final double presence = widget.presence.clamp(0.0, 1.0);
    final bool showInteraction = _hovered || _focusNode.hasFocus;

    // 文字揭示比胶囊晚 18% 起步，让"胶囊先动、文字跟上"读起来是一次动作。
    final double reveal = const Interval(
      0.18,
      1,
      curve: MotionTokens.easeOutStrong,
    ).transform(presence);

    final double restIconOpacity = showInteraction ? 0.85 : 0.64;
    final double iconOpacity =
        restIconOpacity + (1 - restIconOpacity) * presence;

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
            child: DecoratedBox(
              decoration: _focusNode.hasFocus
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        BottomNav._itemRadius,
                      ),
                      border: Border.all(color: tokens.ctaBg, width: 2),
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
                        scale: 1 + 0.03 * presence,
                        child: Opacity(
                          opacity: iconOpacity,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: <Widget>[
                              _icon,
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
                      ),
                    ],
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
    return Container(
      key: const ValueKey<String>('journal-claimable-badge'),
      constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF9B463D),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFFFFFFF), width: 1.5),
      ),
      child: Text(
        '${count > 99 ? '99+' : count}',
        style: const TextStyle(
          fontSize: 8,
          height: 1.1,
          color: Color(0xFFFFFFFF),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
