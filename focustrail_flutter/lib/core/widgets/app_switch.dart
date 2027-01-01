import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/motion_tokens.dart';

/// 标准开关（`docs/design.md` §3.6.3）。
///
/// 视觉轨道 52×32（原 46×27）、热区 ≥44×44；开 `action.primary` + `text.onCta`
/// 滑块，关 `surface.raised` + `border.control`，`radius.pill`。
/// label 必填（可访问性：Switch 必须提供 label/value/enabled/toggled），
/// [showLabel] 只控制视觉呈现：label 左置的设置行中将开关作为 trailing
/// 使用时设为 false，行文案本身可见，语义仍由本组件 Semantics 提供。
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
    final bool actionable = enabled && onChanged != null;
    final bool reduced = MotionTokens.reducedMotionOf(context);
    return Semantics(
      label: label,
      enabled: enabled,
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: actionable ? () => onChanged!(!value) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ShadSwitch(
                  value: value,
                  enabled: enabled,
                  onChanged: onChanged,
                  duration: reduced ? Duration.zero : MotionTokens.toggle,
                  label: showLabel ? Text(label) : null,
                  sublabel: sublabel == null || !showLabel
                      ? null
                      : Text(sublabel!),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
