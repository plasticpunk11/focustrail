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
