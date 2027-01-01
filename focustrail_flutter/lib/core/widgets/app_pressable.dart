import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../theme/motion_tokens.dart';

/// 「激活」键：Enter / Space / 小键盘 Enter / Select（与 shadcn 对齐）。
///
/// 所有可交互表面共用这一份判断，避免同一页里不同控件对键盘的反应不一致。
bool isActivationKey(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.enter ||
    key == LogicalKeyboardKey.space ||
    key == LogicalKeyboardKey.numpadEnter ||
    key == LogicalKeyboardKey.select;

/// 可交互表面的统一能力：Focus + 键盘激活 + 按压反馈 + Semantics。
///
/// core/widgets 里有多个「成品」（卡片、列表行、导航项），它们此前各自复制
/// 了同一套 Focus/GestureDetector/AnimatedScale 逻辑，键盘支持也各不相同。
/// 这里把「可点」抽成能力，成品只负责外观。
///
/// - 默认按压反馈是缩放（[pressedScale]）；需要背景色反馈时传 [pressedColor]
///   并把 [pressedScale] 设为 1。
/// - [onKeyEvent] 可先处理方向键等自定义键；返回 `ignored` 时回落到激活键。
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.semanticsLabel,
    this.semanticsSelected = false,
    this.excludeChildSemantics = false,
    this.enabled = true,
    this.pressedScale = 0.98,
    this.pressedColor,
    this.behavior = HitTestBehavior.opaque,
    this.cursor = SystemMouseCursors.click,
    this.focusNode,
    this.onKeyEvent,
    this.onFocusChange,
    this.onHoverChange,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final bool semanticsSelected;

  /// 为 true 时只暴露本节点的 label/button/selected（子节点文字不重复朗读）。
  final bool excludeChildSemantics;
  final bool enabled;

  /// 按压时缩放比例；[pressedColor] 非空时通常传 1（只改背景）。
  final double pressedScale;

  /// 按压时叠加的背景色；null 表示不做背景反馈。
  final Color? pressedColor;

  final HitTestBehavior behavior;
  final MouseCursor cursor;
  final FocusNode? focusNode;

  /// 自定义键处理（如方向键）。返回 `ignored` 时继续走激活键判断。
  final KeyEventResult Function(KeyEvent event)? onKeyEvent;
  final ValueChanged<bool>? onFocusChange;
  final ValueChanged<bool>? onHoverChange;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  bool get _actionable => widget.enabled && widget.onTap != null;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    final KeyEventResult custom =
        widget.onKeyEvent?.call(event) ?? KeyEventResult.ignored;
    if (custom == KeyEventResult.handled) return custom;
    if (event is KeyDownEvent && isActivationKey(event.logicalKey)) {
      widget.onTap?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced = MotionTokens.reducedMotionOf(context);
    final Duration duration = reduced
        ? Duration.zero
        : _pressed
        ? MotionTokens.press
        : MotionTokens.release;
    Widget surface = widget.child;
    if (widget.pressedColor != null) {
      surface = AnimatedContainer(
        duration: duration,
        curve: MotionTokens.easePress,
        color: _pressed && _actionable
            ? widget.pressedColor
            : const Color(0x00000000),
        child: surface,
      );
    }
    if (widget.pressedScale != 1) {
      surface = AnimatedScale(
        scale: _pressed && _actionable ? widget.pressedScale : 1,
        duration: duration,
        curve: MotionTokens.easeSpring,
        child: surface,
      );
    }

    final Widget semantics = Semantics(
      button: _actionable,
      enabled: _actionable,
      selected: widget.semanticsSelected,
      label: widget.semanticsLabel,
      excludeSemantics: widget.excludeChildSemantics,
      child: surface,
    );

    if (!_actionable) return semantics;

    // 整块可交互表面的 hover/点击/键盘聚焦都触发内部 Kubai 图标动效。
    return KubaiMotionArea(
      enabled: _actionable,
      child: Focus(
        focusNode: widget.focusNode,
        onKeyEvent: _handleKey,
        onFocusChange: widget.onFocusChange,
        child: MouseRegion(
          cursor: widget.cursor,
          onEnter: (_) => widget.onHoverChange?.call(true),
          onExit: (_) => widget.onHoverChange?.call(false),
          child: GestureDetector(
            behavior: widget.behavior,
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            child: semantics,
          ),
        ),
      ),
    );
  }
}
