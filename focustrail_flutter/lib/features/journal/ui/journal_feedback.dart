import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/theme/design_tokens.dart';

/// 旅记局部轻提示。必须挂在 App/Navigator 根，使 JournalPage、创作台和
/// 工具抽屉的 State context 都是其后代。
///
/// 提示层不参与命中测试，因此不会在显示时挡住翻页/删除等底部操作。
class JournalFeedbackHost extends StatefulWidget {
  const JournalFeedbackHost({super.key, required this.child});

  final Widget child;

  static JournalFeedbackHostState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<JournalFeedbackHostState>();

  @override
  State<JournalFeedbackHost> createState() => JournalFeedbackHostState();
}

class JournalFeedbackHostState extends State<JournalFeedbackHost> {
  String? _message;
  bool _destructive = false;
  Timer? _timer;

  void show(String message, {bool destructive = false}) {
    _timer?.cancel();
    if (!mounted) return;
    setState(() {
      _message = message;
      _destructive = destructive;
    });
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _message = null);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Stack(
      children: <Widget>[
        widget.child,
        if (_message != null)
          Positioned(
            left: 24,
            right: 24,
            bottom: 92,
            child: IgnorePointer(
              child: SafeArea(
                top: false,
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    builder:
                        (BuildContext context, double opacity, Widget? child) =>
                            Opacity(opacity: opacity, child: child),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _destructive
                            ? tokens.danger
                            : tokens.inkPrimary.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Text(
                          _message!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: tokens.bgSurface,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

void showJournalFeedback(
  BuildContext context, {
  required String message,
  bool destructive = false,
}) {
  final host = JournalFeedbackHost.maybeOf(context);
  if (host != null) {
    host.show(message, destructive: destructive);
    return;
  }
  // 独立预览/测试未包 Host 时不制造另一套全局 Overlay。
  debugPrint('Journal feedback: $message');
}
