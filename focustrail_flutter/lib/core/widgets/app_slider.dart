import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准滑块：shadcn ShadSlider 的薄封装。
///
/// [value] 为当前值，配合 [key] 由业务侧控制；ShadSlider 的 initialValue
/// 是内部状态，直接改 value 不会同步，因此封装层用 ValueKey 重建。
/// 提供 value / min / max 语义，键盘与拖动由 shadcn 处理。
class AppSlider extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ShadSlider(
      key: ValueKey<double>(value),
      initialValue: value,
      min: min,
      max: max,
      divisions: divisions,
      label: label,
      enabled: enabled,
      semanticFormatterCallback: semanticsLabel == null
          ? null
          : (double v) => '$semanticsLabel ${v.round()}',
      onChanged: (double? v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
