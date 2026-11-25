import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 标准进度条：shadcn ShadProgress 的薄封装。
class AppProgress extends StatelessWidget {
  const AppProgress({
    super.key,
    required this.value,
    this.semanticsLabel,
    this.height = 6,
  });

  /// 0.0 ~ 1.0；null 表示不确定进度。
  final double? value;
  final String? semanticsLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ShadProgress(
      value: value,
      minHeight: height,
      semanticsLabel: semanticsLabel,
    );
  }
}
