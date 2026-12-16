import 'package:flutter/widgets.dart';

import '../core/theme/motion_tokens.dart';

/// Tab 分支容器：保留每个 Tab 的导航栈与状态，同时给切换加一层过渡。
///
/// 默认的 `StatefulShellRoute.indexedStack` 只换 `IndexedStack` 的绘制目标，
/// 页面是硬切。这里换成 Stack + 每个分支一层：
/// - **不做位移**：Tab 是平级跳转，顺序没有空间语义；只有底栏胶囊在动。
/// - **揭示式切换**：当前页以 opacity 1 置底立即就位，旧页作为上层残影
///   180ms 线性淡出后 `Offstage`。两页同时渐隐 / 渐显会在中途只合成约 50%
///   不透明度（闪画布底色），所以只让旧页淡出。
/// - 透明度用线性，避免「控制器已缓动 + opacity 再缓动」的双重曲线；
/// - 快速连续切换：重新成为当前页的残影立即置 1，切走的页从当前值继续
///   `animateTo(0)`，不叠加；
/// - 非活动分支沿用 `Offstage` + `TickerMode(false)`，避免后台 Tab 继续
///   跑动画 / 地图。
class TabBranchContainer extends StatefulWidget {
  const TabBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<TabBranchContainer> createState() => _TabBranchContainerState();
}

class _TabBranchContainerState extends State<TabBranchContainer> {
  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    // 当前分支放在最底层并立即不透明（合成不透明度恒为 1），
    // 切走的旧页作为上层残影淡出；旧实现把活动页放最上层、两页同时
    // 渐隐渐显，中途只合成约 50% 不透明度，会闪画布底色。
    final List<Widget> layers = <Widget>[
      _BranchLayer(
        key: ValueKey<int>(widget.currentIndex),
        active: true,
        reduceMotion: reduceMotion,
        child: widget.children[widget.currentIndex],
      ),
      for (int index = 0; index < widget.children.length; index++)
        if (index != widget.currentIndex)
          _BranchLayer(
            key: ValueKey<int>(index),
            active: false,
            reduceMotion: reduceMotion,
            child: widget.children[index],
          ),
    ];

    return Stack(fit: StackFit.expand, children: layers);
  }
}

class _BranchLayer extends StatefulWidget {
  const _BranchLayer({
    super.key,
    required this.active,
    required this.reduceMotion,
    required this.child,
  });

  final bool active;
  final bool reduceMotion;
  final Widget child;

  @override
  State<_BranchLayer> createState() => _BranchLayerState();
}

class _BranchLayerState extends State<_BranchLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _presence;

  @override
  void initState() {
    super.initState();
    _presence = AnimationController(
      vsync: this,
      duration: MotionTokens.tabOut,
      value: widget.active ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _BranchLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;

    if (widget.active) {
      // 新页立即以不透明底层就位，不做淡入。
      _presence.value = 1;
      return;
    }

    // 旧页在上层从当前值淡出（残影），露出已就位的下一页。
    _presence.animateTo(
      0,
      duration: widget.reduceMotion
          ? MotionTokens.reducedFade
          : MotionTokens.tabOut,
    );
  }

  @override
  void dispose() {
    _presence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _presence,
      // 子页面作为 child 传入：每帧只重建外壳，不重建整棵页面。
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final bool visible = widget.active || _presence.value > 0;

        return Offstage(
          offstage: !visible,
          child: TickerMode(
            enabled: visible,
            child: IgnorePointer(
              ignoring: !widget.active,
              child: ExcludeSemantics(
                excluding: !widget.active,
                child: ExcludeFocus(
                  excluding: !widget.active,
                  child: FadeTransition(opacity: _presence, child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
