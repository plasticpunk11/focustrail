import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 短选项分段控件：shadcn 单选 `ShadToggleGroup` 的薄封装。
///
/// 用于 2–4 个短文案选项（主题、换算、宽限期等），提供组语义、
/// 方向键导航与选中态；当前值变化时通过 `ValueKey<T>` 重建同步。
class AppSegmentedControl<T extends Object> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.enabled = true,
  });

  /// 选项值到展示文案的映射（顺序即显示顺序）。
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String? label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? '选项',
      enabled: enabled,
      child: ShadToggleGroup<T>(
        key: ValueKey<T>(value),
        initialValue: value,
        allowDeselection: false,
        enabled: enabled,
        axis: Axis.horizontal,
        onChanged: (T? next) {
          if (next != null) onChanged(next);
        },
        items: <ShadToggleGroupItem<T>>[
          for (final MapEntry<T, String> entry in options.entries)
            ShadToggleGroupItem<T>(value: entry.key, child: Text(entry.value)),
        ],
      ),
    );
  }
}
