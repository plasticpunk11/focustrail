import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:focustrail_flutter/core/widgets/app_icon.dart';
import 'package:kubai_icons/kubai_icons.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/design_tokens.dart';
import '../theme/layout.dart';
import '../theme/motion_tokens.dart';
import '../theme/text_styles.dart';
import 'app_pressable.dart';

/// 短选项分段控件：纯 Flutter 实现（`docs/design.md` §3.6.3）。
///
/// B4 规格：整体高 ≥44（原 36）、`radius.pill` 轨道 `surface.raised`、选中项
/// `surface.default` + `shadow.sm` + `text.primary`、未选 `text.muted`；
/// 选中态不只靠颜色（底色 + 字重）。去掉 `FittedBox.scaleDown`，200% 字号下
/// 允许换行 / 增高而不是缩小用户字号。
///
/// 保留组语义、方向键导航与 Enter/Space 激活。图标统一为 Kubai（由调用方
/// 传入 [icons]），选中项以 `KubaiLineVariant.solidTint` 表达状态。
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
  static const double _itemMinHeight = 44;
  static const double _itemMinWidth = 44;
  static const EdgeInsets _itemPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 6,
  );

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
    final DesignTokens tokens = context.tokens;
    final List<T> keys = _keys;

    final Widget group = widget.expand
        ? Row(
            children: <Widget>[
              for (int i = 0; i < keys.length; i++)
                Expanded(child: _buildSegment(tokens, i)),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < keys.length; i++) _buildSegment(tokens, i),
            ],
          );

    return Semantics(
      label: widget.label ?? AppLocalizations.of(context).commonOptions,
      enabled: widget.enabled,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: group,
      ),
    );
  }

  Widget _buildSegment(DesignTokens tokens, int i) {
    final T key = _keys[i];
    final String text = widget.options[key]!;
    final Widget? icon = widget.icons?[key];
    final bool selected = widget.value == key;
    final TextStyle baseStyle = AppTextStyles.label(
      size: 14,
      color: selected ? tokens.textPrimary : tokens.textMuted,
    );
    final TextStyle textStyle = selected
        ? baseStyle
        : baseStyle.copyWith(
            fontWeight: FontWeight.w500,
            fontVariations: const <FontVariation>[
              FontVariation('wght', 500),
              FontVariation('opsz', 14),
            ],
          );

    final Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          AppIcon(
            icon,
            size: 16,
            variant: selected
                ? KubaiLineVariant.solidTint
                : KubaiLineVariant.outline,
          ),
          const SizedBox(width: 4),
        ],
        if (widget.expand)
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              softWrap: true,
              textAlign: TextAlign.center,
            ),
          )
        else
          Text(text, softWrap: true),
      ],
    );

    return _SegmentChip(
      selected: selected,
      enabled: widget.enabled,
      focusNode: _focusNodes[i],
      onKeyEvent: (FocusNode node, KeyEvent event) =>
          _handleKey(node, event, i),
      onTap: () => _select(key),
      padding: _itemPadding,
      constraints: const BoxConstraints(
        minHeight: _itemMinHeight,
        minWidth: _itemMinWidth,
      ),
      textStyle: textStyle,
      foreground: tokens.textPrimary,
      mutedForeground: tokens.textMuted,
      surface: tokens.surfaceDefault,
      hover: tokens.statePressed,
      ring: tokens.borderFocus,
      tokens: tokens,
      child: content,
    );
  }
}

/// 单个分段 chip：悬停/选中/禁用三态 + 键盘焦点。
class _SegmentChip extends StatefulWidget {
  const _SegmentChip({
    required this.selected,
    required this.enabled,
    required this.focusNode,
    required this.onKeyEvent,
    required this.onTap,
    required this.padding,
    required this.constraints,
    required this.textStyle,
    required this.foreground,
    required this.mutedForeground,
    required this.surface,
    required this.hover,
    required this.ring,
    required this.tokens,
    required this.child,
  });

  final bool selected;
  final bool enabled;
  final FocusNode focusNode;
  final KeyEventResult Function(FocusNode, KeyEvent) onKeyEvent;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final BoxConstraints constraints;
  final TextStyle textStyle;
  final Color foreground;
  final Color mutedForeground;
  final Color surface;
  final Color hover;
  final Color ring;
  final DesignTokens tokens;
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
        ? widget.surface
        : hovered
        ? widget.hover
        : const Color(0x00000000);
    final Color foreground = widget.selected
        ? widget.foreground
        : hovered
        ? widget.foreground
        : widget.mutedForeground;
    final bool reduced = MotionTokens.reducedMotionOf(context);
    final BorderRadius pill = BorderRadius.circular(AppRadii.pill);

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
                duration: reduced ? Duration.zero : MotionTokens.segment,
                curve: MotionTokens.easeOutStrong,
                constraints: widget.constraints,
                padding: widget.padding,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: pill,
                  boxShadow: widget.selected
                      ? AppShadows.sm(widget.tokens)
                      : null,
                  border: Border.all(
                    color: _focused ? widget.ring : const Color(0x00000000),
                    width: _focused ? AppBorders.focus : 0,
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
