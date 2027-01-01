import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准滑块（`docs/design.md` §3.6.3）：shadcn ShadSlider 的薄封装。
///
/// B4 对齐：热区 ≥44dp（外层 44 高可点击区 + 轨道 / 滑块按主题 token 绘制），
/// 轨道 4、滑块 20，`action.primary` / `surface.raised`。
///
/// [value] 为受控值：内部持有 [ShadSliderController]，拖动时由 shadcn
/// 更新内部值并回调 [onChanged]；外部值变化（如预设按钮、重置）通过
/// didUpdateWidget 同步到 controller，不重建元素，保证连续拖动手势
/// 不中断（迁移计划 P7 验收项「Slider 拖动与滚动」）。
/// 焦点 + 方向键增减由 ShadSlider 内建支持（§9.1 键盘可达）。
class AppSlider extends StatefulWidget {
  const AppSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.enabled = true,
    this.semanticsLabel,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final bool enabled;
  final String? semanticsLabel;

  @override
  State<AppSlider> createState() => _AppSliderState();
}

class _AppSliderState extends State<AppSlider> {
  static const double _hitHeight = 44;

  late final ShadSliderController _controller = ShadSliderController(
    initialValue: widget.value,
  );

  @override
  void didUpdateWidget(covariant AppSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 外部值变化时同步 controller；拖动回调引起的重建中二者相等，跳过，
    // 避免拖动过程中被外部写入打断。
    if (widget.value != oldWidget.value && _controller.value != widget.value) {
      _controller.value = widget.value.clamp(widget.min, widget.max);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tapAt(double dx, double width) {
    if (!widget.enabled || width <= 0) return;
    final double ratio = (dx / width).clamp(0.0, 1.0);
    double next = widget.min + ratio * (widget.max - widget.min);
    if (widget.divisions != null && widget.divisions! > 0) {
      final double step = (widget.max - widget.min) / widget.divisions!;
      next = (widget.min + ((next - widget.min) / step).round() * step).clamp(
        widget.min,
        widget.max,
      );
    }
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 0;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (TapUpDetails details) =>
              _tapAt(details.localPosition.dx, width),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _hitHeight),
            child: Center(
              child: ShadSlider(
                controller: _controller,
                min: widget.min,
                max: widget.max,
                divisions: widget.divisions,
                label: widget.label,
                enabled: widget.enabled,
                semanticFormatterCallback: widget.semanticsLabel == null
                    ? null
                    : (double v) => '${widget.semanticsLabel} ${v.round()}',
                onChanged: (double? v) {
                  if (v != null) widget.onChanged(v);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
