import 'package:flutter/widgets.dart';

import '../core/theme/motion_tokens.dart';

/// Onboarding 容器壳：完成 / 跳过 / 回放关闭时 240ms 淡出，不再硬切露出
/// 下层；回放打开时同值淡入；首次冷启动直接落位（[animateIn] 为 false）。
///
/// 只负责容器级淡入淡出（`onboardingFade`），内部页面切换仍由
/// `OnboardingFlow` 自己的 300ms 编排承担。
class OnboardingHost extends StatefulWidget {
  const OnboardingHost({
    super.key,
    required this.visible,
    required this.child,
    this.animateIn = false,
  });

  final bool visible;

  /// `visible` 由 false 变 true 时是否淡入（回放）；首次冷启动为 false。
  final bool animateIn;

  final Widget child;

  @override
  State<OnboardingHost> createState() => _OnboardingHostState();
}

class _OnboardingHostState extends State<OnboardingHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  late bool _show;
  bool _reduceMotion = false;
  bool _pendingEntrance = false;

  @override
  void initState() {
    super.initState();
    _show = widget.visible;
    _pendingEntrance = widget.visible && widget.animateIn;
    _fade = AnimationController(
      vsync: this,
      duration: MotionTokens.onboardingFade,
      value: widget.visible ? (widget.animateIn ? 0 : 1) : 0,
    );
    _fade.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.dismissed &&
          _show &&
          !widget.visible &&
          mounted) {
        setState(() => _show = false);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_pendingEntrance) {
      _pendingEntrance = false;
      _startEntrance();
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;
    if (widget.visible) {
      _show = true;
      if (widget.animateIn) {
        _startEntrance();
      } else {
        _fade.value = 1;
      }
      return;
    }
    if (!_show) return;
    if (_reduceMotion) {
      _fade.value = 0;
      _show = false;
    } else {
      _fade.animateBack(0, duration: MotionTokens.onboardingFade);
    }
  }

  void _startEntrance() {
    if (_reduceMotion) {
      _fade.value = 1;
      return;
    }
    _fade.duration = MotionTokens.onboardingFade;
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    return IgnorePointer(
      ignoring: !widget.visible,
      child: ExcludeSemantics(
        excluding: !widget.visible,
        child: ExcludeFocus(
          excluding: !widget.visible,
          child: FadeTransition(opacity: _fade, child: widget.child),
        ),
      ),
    );
  }
}
