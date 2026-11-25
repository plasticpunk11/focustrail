import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准开关：shadcn ShadSwitch 的薄封装。
///
/// label 必填（可访问性：Switch 必须提供 label/value/enabled/toggled），
/// [showLabel] 只控制视觉呈现：label 左置的设置行中将开关作为 trailing
/// 使用时设为 false，行文案本身可见，语义仍由本组件 Semantics 提供。
/// 默认尺寸由 AppShadTheme 派生，不引入 Material Switch。
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.showLabel = true,
    this.enabled = true,
    this.sublabel,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// 是否在开关旁渲染 label 文本（默认 true）。
  final bool showLabel;
  final bool enabled;
  final String? sublabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      enabled: enabled,
      child: ShadSwitch(
        value: value,
        enabled: enabled,
        onChanged: onChanged,
        label: showLabel ? Text(label) : null,
        sublabel: sublabel == null || !showLabel ? null : Text(sublabel!),
      ),
    );
  }
}
