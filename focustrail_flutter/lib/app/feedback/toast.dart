import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 全局 Toast 入口：只委托给根级 ShadSonner（迁移计划 §5.6）。
///
/// 重复消息去重由调用方 key 控制；最多同时 3 条由 ShadSonner 默认
/// visibleToastsAmount 约束。不引入第二套 SnackBar/ScaffoldMessenger。
void showAppToast(
  BuildContext context, {
  required String message,
  String? title,
  bool destructive = false,
  Duration? duration,
}) {
  final ShadSonnerState? sonner = ShadSonner.maybeOf(context);
  if (sonner == null) return;
  final ShadToast toast = destructive
      ? ShadToast.destructive(
          title: title == null ? null : Text(title),
          description: Text(message),
          duration: duration,
        )
      : ShadToast(
          title: title == null ? null : Text(title),
          description: Text(message),
          duration: duration,
        );
  sonner.show(toast);
}
