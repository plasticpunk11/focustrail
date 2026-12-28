import 'package:flutter/widgets.dart';
import 'package:kubai_icons/kubai_icons.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/text_styles.dart';
import 'app_spinner.dart';

/// 标准按钮 variant：对应 shadcn Button 的语义变体。
enum AppButtonVariant { primary, outline, ghost, destructive, link }

/// FocusTrail 标准按钮：shadcn ShadButton 的薄封装。
///
/// 只处理项目默认值（48dp 主 CTA、loading 防重复、expand）与语义，
/// 不复制 shadcn 绘制实现。feature 不直接使用 raw ShadButton。
/// 字体与配色由 AppShadTheme（P2）统一注入 ShadTheme。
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

  /// 可选：覆盖按钮文字颜色（如深色主按钮上需要白色文字）。
  /// 为 null 时沿用主题 `textTheme.p` 的颜色。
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
    // 语言切换后必须使用「当前 locale」的 CJK fallback 链：主题是 static final，
    // 其中捕获的 fallback 顺序停留在首次构建时的语言，直接在按钮上复用会出现
    // 日文/繁体字形缺失（tofu）。这里按构建时的 AppFonts 状态覆盖 fallback。
    final TextStyle labelStyle = theme.textTheme.p.copyWith(
      fontFamilyFallback: AppFonts.sansCjkFallback,
      color: labelColor ?? theme.textTheme.p.color,
    );

    // 约束修正：shadcn 0.61.2 的按钮内部用 `Row(mainAxisSize: min)`
    // 排布内容，Flutter 的 Flex 协议给非 flex 子项**无界主轴约束**，
    // 文字拿不到「可用宽度」就不会收缩——一旦父级把按钮宽度掐死
    // （如 Row 内 Expanded / 固定宽容器），较长文案（en）必然溢出。
    // 对策：在约束进入 shadcn 之前用 LayoutBuilder 捕获可用宽度，
    // 仅当文字自然宽度确实超出预算时，用 SizedBox 把有界预算
    // 强行注入内部 Row（SizedBox 不受无界约束影响），再由
    // FittedBox 等比缩小文字。父级未掐宽度时不干预，紧凑布局不变。
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double? textBudget = _resolveTextBudget(
          context,
          theme,
          constraints,
        );
        final Widget labelWidget = textBudget == null
            ? Text(label, style: labelStyle)
            : SizedBox(
                width: textBudget,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: labelStyle, maxLines: 1),
                ),
              );

        final Widget content = Semantics(
          button: true,
          enabled: _enabled,
          label: semanticsLabel ?? label,
          child: isBusy
              ? const AppSpinner(size: 18)
              : Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      icon!,
                      const SizedBox(width: 8),
                    ],
                    labelWidget,
                  ],
                ),
        );

        return _buildButton(context, theme, content);
      },
    );
  }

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
    double budget = constraints.maxWidth - resolved.horizontal;
    if (icon != null) budget -= _iconAllowance;
    if (budget <= 0) return null;

    final TextScaler scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: label,
        style: theme.textTheme.p.copyWith(
          fontFamilyFallback: AppFonts.sansCjkFallback,
          color: labelColor ?? theme.textTheme.p.color,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      textScaler: scaler,
    )..layout();
    if (painter.width <= budget) return null;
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
    final Widget button = switch (variant) {
      AppButtonVariant.primary => ShadButton(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.outline => ShadButton.outline(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.ghost => ShadButton.ghost(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.destructive => ShadButton.destructive(
        onPressed: action,
        width: width,
        height: height,
        autofocus: autofocus,
        child: content,
      ),
      AppButtonVariant.link => ShadButton.link(
        onPressed: action,
        width: width,
        height: height,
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
