import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/motion_tokens.dart';
import 'app_pressable.dart';

/// 短选项分段控件：纯 Flutter 实现。
///
/// 历史上是 shadcn `ShadToggleGroup` 的薄封装，但 shadcn 0.61.2 的按钮
/// 内部用 `Row(mainAxisSize: min)` 排布内容，而 Flutter 的 Flex 协议
/// 会给**非 flex 子项无界主轴约束**；`FittedBox(fit: scaleDown)` 只有
/// 拿到**有界**约束时才会缩小内容。两者叠加的后果：一旦外部把分段项
/// 宽度掐死（expand 模式按可用宽度均分），较长文案（如英文
/// "Countdown"）必然溢出，且在子项层面无解——约束信息在 shadcn 内部
/// Row 处已被丢弃，子项拿不到「可用宽度」就无法自我收缩。
///
/// 纯实现把约束传递握在自己手里：
/// - expand 模式：每段 `Expanded` 拿到有界宽度，内容 Row 里用
///   `Flexible(FittedBox)` 让文字自动缩放，任何语言都不会溢出；
/// - 紧凑模式：按内容自然宽度排布（与原行为一致）。
///
/// 视觉对齐 shadcn 默认 primary toggle：高度 36、水平内边距 12、
/// 圆角取主题 radius、选中 accent/accentForeground、悬停 muted/
/// mutedForeground、禁用 0.4 透明度；保留组语义、方向键导航与
/// Enter/Space 激活。图标统一为 Kubai（由调用方传入 [icons]），选中项以
/// `KubaiLineVariant.solidTint` 表达状态，不靠换图标表达选中。
class AppSegmentedControl<T extends Object> extends StatefulWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.icons,
    this.label,
    this.enabled = true,
    this.expand = false,
  });

  /// 选项值到展示文案的映射（顺序即显示顺序）。
  final Map<T, String> options;

  /// 选项值到 Kubai 图标的可选映射（与 [options] 同 key）。
  final Map<T, Widget>? icons;

  final T value;
  final ValueChanged<T> onChanged;
  final String? label;
  final bool enabled;

  /// 为 true 时让每个选项等分可用宽度（归档/统计页整条分段栏使用）。
  /// 默认 false 保持既有设置页的紧凑布局不变。
  final bool expand;

  @override
  State<AppSegmentedControl<T>> createState() => _AppSegmentedControlState<T>();
}

class _AppSegmentedControlState<T extends Object>
    extends State<AppSegmentedControl<T>> {
  /// shadcn 默认 toggle 尺寸（regular）：高度 36、水平内边距 12。
  static const double _itemHeight = 36;
  static const EdgeInsets _itemPadding = EdgeInsets.symmetric(horizontal: 12);

  /// 紧凑模式下每段的最小宽度（shadcn 默认 minWidth = 高度）。
  static const double _compactMinWidth = _itemHeight;

  List<FocusNode> _focusNodes = <FocusNode>[];

  List<T> get _keys => widget.options.keys.toList();

  @override
  void initState() {
    super.initState();
    _syncFocusNodes();
  }

  @override
  void didUpdateWidget(AppSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.options.length != widget.options.length) {
      _syncFocusNodes();
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _syncFocusNodes() {
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    _focusNodes = List<FocusNode>.generate(
      widget.options.length,
      (_) => FocusNode(),
    );
  }

  void _select(T key) {
    if (!widget.enabled || key == widget.value) return;
    widget.onChanged(key);
  }

  /// 方向键在段间移动焦点；Enter/Space 激活当前段（对齐 shadcn 行为）。
  KeyEventResult _handleKey(FocusNode node, KeyEvent event, int index) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowRight) {
      final int delta = key == LogicalKeyboardKey.arrowLeft ? -1 : 1;
      final int target = (index + delta).clamp(0, _focusNodes.length - 1);
      if (target != index) _focusNodes[target].requestFocus();
      return KeyEventResult.handled;
    }
    if (isActivationKey(key)) {
      _select(_keys[index]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final ShadThemeData theme = ShadTheme.of(context);
    final ShadColorScheme scheme = theme.colorScheme;
    final List<T> keys = _keys;

    final Widget group = widget.expand
        ? Row(
            children: <Widget>[
              for (int i = 0; i < keys.length; i++)
                Expanded(child: _buildSegment(theme, scheme, i)),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < keys.length; i++)
                _buildSegment(theme, scheme, i),
            ],
          );

    return Semantics(
      label: widget.label ?? AppLocalizations.of(context).commonOptions,
      enabled: widget.enabled,
      child: group,
    );
  }

  /// shadcn ToggleGroup 的「joined 圆角」：组只圆外侧角——首项圆左、
  /// 末项圆右、中间项全直角、单项全圆（对齐 toggle_group.dart 的
  /// `_joinedDecoration`，水平 LTR）。
  BorderRadius _joinedRadius(BorderRadius radius, int index, int count) {
    if (count == 1) return radius;
    const Radius zero = Radius.zero;
    if (index == 0) {
      return BorderRadius.only(
        topLeft: radius.topLeft,
        bottomLeft: radius.bottomLeft,
        topRight: zero,
        bottomRight: zero,
      );
    }
    if (index == count - 1) {
      return BorderRadius.only(
        topRight: radius.topRight,
        bottomRight: radius.bottomRight,
        topLeft: zero,
        bottomLeft: zero,
      );
    }
    return BorderRadius.zero;
  }

  Widget _buildSegment(ShadThemeData theme, ShadColorScheme scheme, int i) {
    final T key = _keys[i];
    final String text = widget.options[key]!;
    final Widget? icon = widget.icons?[key];
    final bool selected = widget.value == key;

    // expand 模式下内容 Row 拿到有界宽度，可用 Flexible 让 FittedBox
    // 缩放文字；紧凑模式 Row 拿到无界约束（按内容自然撑开），
    // 直接用 FittedBox 度量自然尺寸即可。
    final Widget textContent = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false),
    );

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          AppIcon(
            icon,
            size: 14,
            variant: selected
                ? KubaiLineVariant.solidTint
                : KubaiLineVariant.outline,
          ),
          const SizedBox(width: 4),
        ],
        if (widget.expand) Expanded(child: textContent) else textContent,
      ],
    );

    return _SegmentChip(
      selected: selected,
      enabled: widget.enabled,
      focusNode: _focusNodes[i],
      onKeyEvent: (FocusNode node, KeyEvent event) =>
          _handleKey(node, event, i),
      onTap: () => _select(key),
      height: _itemHeight,
      padding: _itemPadding,
      constraints: widget.expand
          ? null
          : const BoxConstraints(minWidth: _compactMinWidth),
      radius: _joinedRadius(
        theme.radius.resolve(Directionality.of(context)),
        i,
        widget.options.length,
      ),
      textStyle: theme.textTheme.small,
      foreground: scheme.foreground,
      mutedForeground: scheme.mutedForeground,
      accent: scheme.accent,
      accentForeground: scheme.accentForeground,
      muted: scheme.muted,
      ring: scheme.ring,
      child: content,
    );
  }
}

/// 单个分段 chip：悬停/选中/禁用三态 + 键盘焦点（对齐 shadcn 视觉）。
class _SegmentChip extends StatefulWidget {
  const _SegmentChip({
    required this.selected,
    required this.enabled,
    required this.focusNode,
    required this.onKeyEvent,
    required this.onTap,
    required this.height,
    required this.padding,
    required this.constraints,
    required this.radius,
    required this.textStyle,
    required this.foreground,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.muted,
    required this.ring,
    required this.child,
  });

  final bool selected;
  final bool enabled;
  final FocusNode focusNode;
  final KeyEventResult Function(FocusNode, KeyEvent) onKeyEvent;
  final VoidCallback onTap;
  final double height;
  final EdgeInsetsGeometry padding;
  final BoxConstraints? constraints;
  final BorderRadiusGeometry radius;
  final TextStyle textStyle;
  final Color foreground;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color muted;
  final Color ring;
  final Widget child;

  @override
  State<_SegmentChip> createState() => _SegmentChipState();
}

class _SegmentChipState extends State<_SegmentChip> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool hovered = _hovered && widget.enabled;
    final Color background = widget.selected
        ? widget.accent
        : hovered
        ? widget.muted
        : const Color(0x00000000);
    final Color foreground = widget.selected
        ? widget.accentForeground
        : hovered
        ? widget.mutedForeground
        : widget.foreground;

    return MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) {
        if (widget.enabled) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: Focus(
        focusNode: widget.focusNode,
        canRequestFocus: widget.enabled,
        onKeyEvent: widget.onKeyEvent,
        onFocusChange: (bool focused) {
          if (_focused != focused) setState(() => _focused = focused);
        },
        child: Semantics(
          button: true,
          selected: widget.selected,
          enabled: widget.enabled,
          child: Opacity(
            opacity: widget.enabled ? 1 : 0.4,
            child: GestureDetector(
              onTap: widget.enabled ? widget.onTap : null,
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : MotionTokens.segment,
                height: widget.height,
                padding: widget.padding,
                constraints: widget.constraints,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: widget.radius,
                  // 键盘焦点环：对齐 shadcn 焦点态的可见反馈。
                  // 始终提供 Border（而非 null↔Border 切换）保证插值安全。
                  border: Border.all(
                    color: _focused ? widget.ring : const Color(0x00000000),
                    width: _focused ? 2 : 0,
                  ),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: DefaultTextStyle.merge(
                    style: widget.textStyle.copyWith(color: foreground),
                    textAlign: TextAlign.center,
                    child: widget.child,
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
