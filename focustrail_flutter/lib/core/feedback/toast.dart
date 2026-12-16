import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../theme/motion_tokens.dart';

/// 同文案防连击窗口：同一 key 在该真实时间窗口内只显示一次。
///
/// 使用时间窗口而非 Timer，避免给调用方（尤其 widget 测试）留下待清理的
/// 挂起计时器；窗口过后再次触发仍会正常显示。
const Duration _toastDedupeWindow = Duration(milliseconds: 1500);
String? _lastToastKey;
DateTime? _lastToastAt;

/// 全局 Toast 入口：只委托给根级 ShadSonner（迁移计划 §5.6）。
///
/// [dedupeKey] 为空时按「标题 + 文案」去重，可直接防止同一操作连点
/// 造成重复提示；最多同时 3 条由 ShadSonner 默认 visibleToastsAmount 约束。
/// 不引入第二套 SnackBar/ScaffoldMessenger。
void showAppToast(
  BuildContext context, {
  required String message,
  String? title,
  bool destructive = false,
  Duration? duration,
  String? dedupeKey,
}) {
  final ShadSonnerState? sonner = ShadSonner.maybeOf(context);
  if (sonner == null) return;

  final String key = dedupeKey ?? '${title ?? ''}\u0000$message';
  final DateTime now = DateTime.now();
  final DateTime? lastAt = _lastToastAt;
  if (key == _lastToastKey &&
      lastAt != null &&
      now.difference(lastAt) < _toastDedupeWindow) {
    return;
  }
  _lastToastKey = key;
  _lastToastAt = now;

  final ShadToast toast = destructive
      ? ShadToast.destructive(
          title: title == null ? null : Text(title),
          description: Text(message),
          duration: duration,
          animateIn: const [
            FadeEffect(duration: MotionTokens.toastIn, curve: Curves.linear),
            SlideEffect(
              begin: Offset(0, 1),
              end: Offset.zero,
              duration: MotionTokens.toastIn,
              curve: MotionTokens.easeOutStrong,
            ),
          ],
          animateOut: const [
            FadeEffect(
              begin: 1,
              end: 0,
              duration: MotionTokens.lightOut,
              curve: Curves.linear,
            ),
            SlideEffect(
              begin: Offset.zero,
              end: Offset(0, 1),
              duration: MotionTokens.lightOut,
              curve: MotionTokens.easeOutStrong,
            ),
          ],
        )
      : ShadToast(
          title: title == null ? null : Text(title),
          description: Text(message),
          duration: duration,
          animateIn: const [
            FadeEffect(duration: MotionTokens.toastIn, curve: Curves.linear),
            SlideEffect(
              begin: Offset(0, 1),
              end: Offset.zero,
              duration: MotionTokens.toastIn,
              curve: MotionTokens.easeOutStrong,
            ),
          ],
          animateOut: const [
            FadeEffect(
              begin: 1,
              end: 0,
              duration: MotionTokens.lightOut,
              curve: Curves.linear,
            ),
            SlideEffect(
              begin: Offset.zero,
              end: Offset(0, 1),
              duration: MotionTokens.lightOut,
              curve: MotionTokens.easeOutStrong,
            ),
          ],
        );
  sonner.show(toast);
}
