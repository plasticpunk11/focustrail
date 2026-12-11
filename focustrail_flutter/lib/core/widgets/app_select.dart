import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// 标准下拉选择：shadcn ShadSelect 的薄封装。
///
/// 5 个以上或长文案选项用它；2–4 个短选项用 [AppSegmentedControl]。
///
/// **非受控**：只在首次构建读取 [initialValue]，父级后续改值不会反映。
/// 需要换数据源时请同时换 `key`（或改用受控封装）。
/// 选项以 `值 → 文案` 映射传入，selectedOptionBuilder 自动取文案，
/// feature 不直接接触 raw ShadOption。
class AppSelect<T extends Object> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.options,
    required this.onChanged,
    this.initialValue,
    this.placeholder,
    this.label,
    this.enabled = true,
    this.minWidth = 160,
  });

  /// 选项值到展示文案的映射（顺序即显示顺序）。
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final T? initialValue;

  /// 为空时使用当前语言的「请选择」。
  final String? placeholder;
  final String? label;
  final bool enabled;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final ShadThemeData theme = ShadTheme.of(context);
    final String placeholder =
        this.placeholder ?? AppLocalizations.of(context).commonPleaseSelect;
    return Semantics(
      label: label ?? placeholder,
      enabled: enabled,
      child: ShadSelect<T>(
        minWidth: minWidth,
        enabled: enabled,
        initialValue: initialValue,
        placeholder: Text(placeholder),

        onChanged: (T? value) {
          if (value != null) onChanged(value);
        },
        options: <Widget>[
          for (final MapEntry<T, String> entry in options.entries)
            ShadOption<T>(value: entry.key, child: Text(entry.value)),
        ],
        selectedOptionBuilder: (BuildContext context, T value) =>
            Text(options[value] ?? value.toString(), style: theme.textTheme.p),
      ),
    );
  }
}
