import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 短选项分段控件：shadcn 单选 `ShadToggleGroup` 的薄封装。
///
/// 用于 2–4 个短文案选项（主题、换算、宽限期等），提供组语义、
/// 方向键导航与选中态；当前值变化时通过 `ValueKey<T>` 重建同步。
/// 图标统一为 Lucide（由调用方传入 [icons]）。
class AppSegmentedControl<T extends Object> extends StatelessWidget {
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

  /// 选项值到 Lucide 图标的可选映射（与 [options] 同 key）。
  final Map<T, IconData>? icons;

  final T value;
  final ValueChanged<T> onChanged;
  final String? label;
  final bool enabled;

  /// 为 true 时让每个选项等分可用宽度（归档/统计页整条分段栏使用）。
  /// 默认 false 保持既有设置页的紧凑布局不变。
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? '选项',
      enabled: enabled,
      child: expand
          ? LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int count = options.length;
                final double? itemWidth =
                    count == 0 || !constraints.hasBoundedWidth
                    ? null
                    : constraints.maxWidth / count;
                return _buildGroup(itemWidth);
              },
            )
          : _buildGroup(null),
    );
  }

  Widget _buildGroup(double? itemWidth) {
    return ShadToggleGroup<T>(
      key: ValueKey<T>(value),
      initialValue: value,
      allowDeselection: false,
      enabled: enabled,
      axis: Axis.horizontal,
      spacing: 0,
      onChanged: (T? next) {
        if (next != null) onChanged(next);
      },
      items: <ShadToggleGroupItem<T>>[
        for (final MapEntry<T, String> entry in options.entries)
          ShadToggleGroupItem<T>(
            value: entry.key,
            width: itemWidth,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icons?[entry.key] != null) ...<Widget>[
                  Icon(icons![entry.key], size: 14),
                  const SizedBox(width: 4),
                ],
                Text(entry.value),
              ],
            ),
          ),
      ],
    );
  }
}
