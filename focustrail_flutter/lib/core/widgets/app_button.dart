import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/design_tokens.dart';
import '../theme/layout.dart';
import '../theme/semantic_tokens.dart';
import '../theme/text_styles.dart';
import 'app_spinner.dart';

/// 标准按钮 variant：对应 shadcn Button 的语义变体。
enum AppButtonVariant { primary, outline, ghost, destructive, link }

/// FocusTrail 标准按钮：shadcn ShadButton 的薄封装。
///
/// 只处理项目默认值（48dp 最小 CTA、loading 防重复、expand）与语义，
/// 不复制 shadcn 绘制实现。feature 不直接使用 raw ShadButton。
///
/// B4（B0 A1 修复）：按 variant 取前景色——primary → `text.onCta`、
/// destructive → `text.onDestructive`、outline/ghost/link → `text.primary`；
/// `labelColor` 仅作显式覆盖。同时移除 `FittedBox.scaleDown`，标签在
/// 200% 字号下换行 / 增高而不是被缩小或截断。
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = false,
    this.isBusy = false,
    this.height = 48,
    this.semanticsLabel,
    this.autofocus = false,
    this.labelColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final Widget? icon;
  final bool expand;
  final bool isBusy;
  final double height;
  final String? semanticsLabel;
  final bool autofocus;

  /// 可选：显式覆盖按钮文字颜色；默认按 variant 取语义 token。
  final Color? labelColor;

  bool get _enabled => onPressed != null && !isBusy;

  /// shadcn regular size 的按钮内容预算兜底值（horizontal 16 × 2）。
  static const EdgeInsetsGeometry _fallbackPadding = EdgeInsets.symmetric(
    horizontal: 16,
  );

  /// 图标占位的保守估计：Kubai 常用尺寸 + 8px 间距。
  static const double _iconAllowance = 26;

  @override
  Widget build(BuildContext context) {
    final ShadThemeData theme = ShadTheme.of(context);
    final DesignTokens tokens = context.tokens;
    final AppSemanticTokens sem = tokens.semantic;
    final Color foreground = labelColor ?? _defaultForeground(sem);
    // 语言切换后必须使用「当前 locale」的 CJK fallback 链：主题文本样式
    // 也随构建生成，这里再显式覆盖一次，避免任何缓存路径漏掉字形。
    final TextStyle labelStyle = AppTextStyles.label(
      color: foreground,
    ).copyWith(fontFamilyFallback: AppFonts.sansCjkFallback);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double? textBudget = _resolveTextBudget(
          context,
          theme,
          constraints,
        );
        final Widget text = Text(
          label,
          style: labelStyle,
          textAlign: TextAlign.center,
          softWrap: true,
        );
        final Widget labelWidget = textBudget == null
            ? text
            : Flexible(child: text);

        final Widget row = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              icon!,
              const SizedBox(width: AppSpacing.s2),
            ],
            labelWidget,
          ],
        );
        final Widget content = Semantics(
          button: true,
          enabled: _enabled,
          label: semanticsLabel ?? label,
          child: isBusy
              ? const AppSpinner(size: 18)
              : textBudget == null
              ? row
              : ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: textBudget),
                  child: row,
                ),
        );

        return _buildButton(context, theme, content);
      },
    );
  }

  Color _defaultForeground(AppSemanticTokens sem) => switch (variant) {
    AppButtonVariant.primary => sem.textOnCta,
    AppButtonVariant.destructive => sem.textOnDestructive,
    AppButtonVariant.outline ||
    AppButtonVariant.ghost ||
    AppButtonVariant.link => sem.textPrimary,
  };

  /// 计算文字可用预算；返回 null 表示无需干预（父级未掐宽度或文字放得下）。
  double? _resolveTextBudget(
    BuildContext context,
    ShadThemeData theme,
    BoxConstraints constraints,
  ) {
    if (isBusy || !constraints.maxWidth.isFinite) return null;

    final EdgeInsets resolved =
        (theme.buttonSizesTheme.regular?.padding ?? _fallbackPadding).resolve(
          TextDirection.ltr,
        );
    // ShadButton 内部 Row / 边框可能再占用 1–2dp，预留安全余量避免
    // 文字换行预算比实际可用宽度多出几像素导致 RenderFlex overflow。
    double budget = constraints.maxWidth - resolved.horizontal - 4;
    if (icon != null) budget -= _iconAllowance;
    if (budget <= 0) return null;

    // 只要父级宽度有限，就返回预算：文本在预算内自然换行，不缩小字号。
    return budget;
  }

  Widget _buildButton(
    BuildContext context,
    ShadThemeData theme,
    Widget content,
  ) {
    final VoidCallback? action = _enabled ? onPressed : null;

    // P5-4：实心/描边/危险按钮给语言相关的最小宽度（英文标签更长），
    // 避免 en 下短标签过窄。link/ghost 是行内文字按钮，撑宽会挤坏
    // 其所在的行内布局（如日程行的「编辑 / 删除」），故不施加。
    final bool isInline =
        variant == AppButtonVariant.link || variant == AppButtonVariant.ghost;

    final double? width = expand ? double.infinity : null;
    // height: 0 让 ShadButton 放弃固定高度，由外层 ConstrainedBox 的
    // minHeight 保证 48dp，同时允许 200% 字号下随内容增高。
    final Widget button = switch (variant) {
      AppButtonVariant.primary => ShadButton(
        onPressed: action,
        width: width,
        height: 0,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.outline => ShadButton.outline(
        onPressed: action,
        width: width,
        height: 0,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.ghost => ShadButton.ghost(
        onPressed: action,
        width: width,
        height: 0,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.destructive => ShadButton.destructive(
        onPressed: action,
        width: width,
        height: 0,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.link => ShadButton.link(
        onPressed: action,
        width: width,
        height: 0,
        autofocus: autofocus,
        child: content,
      ),
    };

    return KubaiMotionArea(
      enabled: _enabled,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: height,
          minWidth: expand || isInline ? 0 : AppTextStyles.minButtonWidth,
        ),
        child: button,
      ),
    );
  }
}
