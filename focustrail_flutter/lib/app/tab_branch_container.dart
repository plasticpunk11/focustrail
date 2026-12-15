import 'package:flutter/widgets.dart';

import '../core/theme/motion_tokens.dart';

/// Tab 分支容器：保留每个 Tab 的导航栈与状态，同时给切换加一层交叉淡入。
///
/// 默认的 `StatefulShellRoute.indexedStack` 只换 `IndexedStack` 的绘制目标，
/// 页面是硬切。这里换成 Stack + 每个分支一层：
/// - **不做位移**：Tab 是平级跳转，顺序没有空间语义；只有底栏胶囊在动。
/// - 旧页 90ms 淡出、新页 180ms 淡入，同帧开始、不做 stagger；
/// - 透明度用线性，避免「控制器已缓动 + opacity 再缓动」的双重曲线；
/// - 每层用 `animateTo` 从当前值重定向，连续快速切换不会叠加；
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
    // 活动分支放在最后：过渡期间它必须画在最上面，否则会先看到旧页面
    // 盖住新页面。
    final List<Widget> layers = <Widget>[
      for (int index = 0; index < widget.children.length; index++)
        if (index != widget.currentIndex)
          _BranchLayer(
            key: ValueKey<int>(index),
            active: false,
            reduceMotion: reduceMotion,
            child: widget.children[index],
          ),
      _BranchLayer(
        key: ValueKey<int>(widget.currentIndex),
        active: true,
        reduceMotion: reduceMotion,
        child: widget.children[widget.currentIndex],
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
      duration: MotionTokens.tabTotal,
      value: widget.active ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _BranchLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;

    if (widget.reduceMotion) {
      _presence.value = widget.active ? 1 : 0;
      return;
    }

    // 不传 curve：透明度本身线性，避免第二层缓动把 180ms 压成硬切。
    _presence.animateTo(
      widget.active ? 1 : 0,
      duration: widget.active ? MotionTokens.tabIn : MotionTokens.tabOut,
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
                child: FadeTransition(opacity: _presence, child: child),
              ),
            ),
          ),
        );
      },
    );
  }
}
