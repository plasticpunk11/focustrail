import 'package:flutter/widgets.dart';

import '../theme/motion_tokens.dart';

/// 页内内容替换：淡入 + 小幅位移，旧内容更快退出。
///
/// 用于同一容器内的"就地替换"（引用轮换、撤销条、空态切换）。
/// - 默认向上 20% 子高度淡入；调用方可用 [begin] 调整起点；
/// - 进入 160ms、退出 100ms，旧内容先走，新内容不排队；
/// - 透明度用线性，位移用 [MotionTokens.easeOutStrong]；
/// - 减弱动效时只保留透明度、时长归零。
///
/// 高频的分段切换不要用它做左右推拉：`AnimatedSwitcher` 的退出动画会
/// 反向播放同一条 tween，两个方向会朝同一侧移动。分段控件应由自己的
/// 指示块驱动（见 AppSegmentedControl）。
class ViewSwap extends StatelessWidget {
  const ViewSwap({
    super.key,
    required this.child,
    this.begin = const Offset(0, 0.2),
    this.duration = MotionTokens.viewIn,
    this.reverseDuration = MotionTokens.viewOut,
  });

  final Widget child;

  /// 新内容进入的起点（相对子尺寸）。默认从下方 20% 处升起。
  final Offset begin;
  final Duration duration;
  final Duration reverseDuration;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Offset from = reduceMotion ? Offset.zero : begin;

    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : duration,
      reverseDuration: reduceMotion ? Duration.zero : reverseDuration,
      switchInCurve: Curves.linear,
      switchOutCurve: Curves.linear,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: from,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// 有方向的有序同容器切换：旧内容 100ms 反向退场、新内容 160ms 同向到位。
///
/// - `direction`：`新索引 − 旧索引`（-1 / 0 / 1）；`0` 时沿用 [ViewSwap]。
/// - 新内容位移 `direction × 12dp → 0`，旧内容位移 `0 → −direction × 4dp`；
///   位移 `easeOutStrong`，透明度线性，同帧开始。
/// - 最多保留两层（old / new）；第 3 次切换直接丢弃最旧一层。
/// - 减弱动效：只做 100ms 淡入、位移 0，旧内容立即移除。
class DirectionalViewSwap extends StatelessWidget {
  const DirectionalViewSwap({
    super.key,
    required this.child,
    this.direction = 0,
    this.duration = MotionTokens.viewIn,
    this.reverseDuration = MotionTokens.viewOut,
  });

  final Widget child;
  final int direction;
  final Duration duration;
  final Duration reverseDuration;

  @override
  Widget build(BuildContext context) {
    return _DirectionalSwap(
      direction: direction,
      duration: duration,
      reverseDuration: reverseDuration,
      child: child,
    );
  }
}

class _DirectionalSwap extends StatefulWidget {
  const _DirectionalSwap({
    required this.child,
    required this.direction,
    required this.duration,
    required this.reverseDuration,
  });

  final Widget child;
  final int direction;
  final Duration duration;
  final Duration reverseDuration;

  @override
  State<_DirectionalSwap> createState() => _DirectionalSwapState();
}

class _DirectionalSwapState extends State<_DirectionalSwap>
    with TickerProviderStateMixin {
  late AnimationController _current;
  late Widget _currentChild;
  AnimationController? _outgoing;
  Widget? _outgoingChild;

  @override
  void initState() {
    super.initState();
    _currentChild = widget.child;
    _current = _makeController(value: 1);
  }

  AnimationController _makeController({
    required double value,
    Duration? duration,
  }) {
    final AnimationController controller = AnimationController(
      vsync: this,
      duration: duration ?? widget.duration,
      value: value,
    );
    controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.dismissed &&
          identical(controller, _outgoing) &&
          mounted) {
        _disposeOutgoing();
      }
    });
    return controller;
  }

  void _disposeOutgoing() {
    final AnimationController? outgoing = _outgoing;
    if (outgoing == null) return;
    _outgoing = null;
    _outgoingChild = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => outgoing.dispose());
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant _DirectionalSwap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (Widget.canUpdate(oldWidget.child, widget.child)) {
      _currentChild = widget.child;
      return;
    }
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    // 最多两层：第 3 次切换丢弃最旧的一层。
    if (_outgoing != null) {
      final AnimationController dropped = _outgoing!;
      dropped.stop();
      _outgoing = null;
      _outgoingChild = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => dropped.dispose());
    }
    final AnimationController previous = _current;
    if (reduceMotion) {
      previous.stop();
      previous.dispose();
      _currentChild = widget.child;
      _current = _makeController(value: 0, duration: MotionTokens.viewOut);
      _current.forward();
      return;
    }
    _outgoing = previous;
    _outgoingChild = _currentChild;
    _outgoing!.animateBack(0, duration: widget.reverseDuration);
    _currentChild = widget.child;
    _current = _makeController(value: 0);
    _current.forward();
  }

  @override
  void dispose() {
    _outgoing?.dispose();
    _current.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final double direction =
        widget.direction.toDouble() *
        (Directionality.maybeOf(context) == TextDirection.rtl ? -1 : 1);
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        if (_outgoing != null && _outgoingChild != null)
          _slot(
            controller: _outgoing!,
            child: _outgoingChild!,
            direction: direction,
            outgoing: true,
            reduceMotion: reduceMotion,
          ),
        _slot(
          controller: _current,
          child: _currentChild,
          direction: direction,
          outgoing: false,
          reduceMotion: reduceMotion,
        ),
      ],
    );
  }

  Widget _slot({
    required AnimationController controller,
    required Widget child,
    required double direction,
    required bool outgoing,
    required bool reduceMotion,
  }) {
    return AnimatedBuilder(
      key: ObjectKey(controller),
      animation: controller,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double value = controller.value.clamp(0.0, 1.0);
        double dx = 0;
        double dy = 0;
        if (!reduceMotion) {
          if (direction == 0) {
            // 无方向替换：沿用 ViewSwap 的向上 20% 淡入（退出同 tween 反向）。
            dy = (1 - value) * 0.2;
          } else {
            final double eased = MotionTokens.easeOutStrong.transform(value);
            dx = outgoing
                ? -direction * MotionTokens.viewShiftOut * (1 - eased)
                : direction * MotionTokens.viewShift * (1 - eased);
          }
        }
        Widget content = Opacity(opacity: value, child: child);
        content = Transform.translate(offset: Offset(dx, 0), child: content);
        content = FractionalTranslation(
          translation: Offset(0, dy),
          child: content,
        );
        if (outgoing) {
          content = IgnorePointer(child: ExcludeSemantics(child: content));
        }
        return content;
      },
    );
  }
}
