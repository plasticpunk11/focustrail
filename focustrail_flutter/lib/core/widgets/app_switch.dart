import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准开关：shadcn ShadSwitch 的薄封装。
///
/// label 必填（可访问性：Switch 必须提供 label/value/enabled/toggled）。
/// 默认尺寸由 AppShadTheme 派生，不引入 Material Switch。
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.sublabel,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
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
        label: Text(label),
        sublabel: sublabel == null ? null : Text(sublabel!),
      ),
    );
  }
}
