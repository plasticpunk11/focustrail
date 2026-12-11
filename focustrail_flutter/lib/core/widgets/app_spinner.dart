import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/design_tokens.dart';

/// 轻量加载指示器：Framework 自绘旋转弧，不使用 Material 组件，也不使用
/// ShadProgress（它是线性进度条，语义不符）。对应迁移计划 §6
/// `CircularProgressIndicator → AppSpinner（Framework 轻量绘制）`。
class AppSpinner extends StatefulWidget {
  const AppSpinner({
    super.key,
    this.size = 18,
    this.semanticsLabel,
    this.color,
  });

  final double size;

  /// 为空时使用当前语言的「加载中」。
  final String? semanticsLabel;
  final Color? color;

  @override
  State<AppSpinner> createState() => _AppSpinnerState();
}

class _AppSpinnerState extends State<AppSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 系统减少动效时停在静止弧线；测试 Harness 同样依赖此开关避免
    // 无限动画让 pumpAndSettle 挂起（迁移计划 §5.3 / §9.5）。
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesignTokens tokens = context.tokens;
    return Semantics(
      label:
          widget.semanticsLabel ?? AppLocalizations.of(context).commonLoading,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: RotationTransition(
          turns: _controller,
          child: CustomPaint(
            painter: _SpinnerPainter(widget.color ?? tokens.inkSecondary),
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final Rect rect = Offset.zero & size;
    canvas.drawArc(rect.deflate(1), 0, 5.3, false, paint);
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => color != oldDelegate.color;
}
