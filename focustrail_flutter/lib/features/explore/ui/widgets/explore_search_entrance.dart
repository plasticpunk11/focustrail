import 'package:flutter/widgets.dart';

import '../../../../core/theme/motion_tokens.dart';

/// 搜索面板入场动画：从顶部 −8dp 滑下 + 淡入 180ms；减弱动效只做淡入。
class ExploreSearchEntrance extends StatefulWidget {
  const ExploreSearchEntrance({super.key, required this.child});

  final Widget child;

  @override
  State<ExploreSearchEntrance> createState() => _ExploreSearchEntranceState();
}

class _ExploreSearchEntranceState extends State<ExploreSearchEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!_started) {
      _started = true;
      _controller.duration = _reduceMotion
          ? MotionTokens.viewOut
          : MotionTokens.searchPanelIn;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double value = _controller.value.clamp(0.0, 1.0);
        Widget content = Opacity(opacity: value, child: child);
        if (!_reduceMotion) {
          final double eased = MotionTokens.easeOutStrong.transform(value);
          content = Transform.translate(
            offset: Offset(0, -8 * (1 - eased)),
            child: content,
          );
        }
        return content;
      },
    );
  }
}
