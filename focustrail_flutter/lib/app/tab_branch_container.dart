import 'package:flutter/widgets.dart';

import '../core/theme/motion_tokens.dart';

/// Tab 分支容器：保留每个 Tab 的导航栈与状态，同时给切换加一层过渡。
///
/// 默认的 `StatefulShellRoute.indexedStack` 只换 `IndexedStack` 的绘制目标，
/// 页面是硬切。这里换成 Stack + 每个分支一层（`docs/design.md` §3.8.3）：
/// - **不做横向位移**：Tab 是平级跳转，顺序没有空间语义；只有底栏胶囊在动。
/// - **交叉淡入 + 8dp 上移**：新页作为上层从 0 → 1 线性淡入，同时自 +8dp
///   上移到 0（位移 `easeOutStrong`）；旧页在下层保持不透明，合成恒为 1，
///   不闪画布底色。新页完成后旧页退回 `Offstage`（不卸载，状态保留）。
/// - 快速连续切换：新目标继续叠在最上层淡入；旧页冻结在当前值，最终目标
///   完成后一起卸载，不叠加、不重建。
/// - 非活动分支沿用 `Offstage` + `TickerMode(false)`，避免后台 Tab 继续
///   跑动画 / 地图；`disableAnimations` 时只保留 120ms 淡入、不位移。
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
  late int _current;
  late Set<int> _outgoing;

  @override
  void initState() {
    super.initState();
    _current = widget.currentIndex;
    _outgoing = <int>{};
  }

  @override
  void didUpdateWidget(covariant TabBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex == _current) return;
    final int previous = _current;
    _current = widget.currentIndex;
    _outgoing = <int>{..._outgoing, previous}..remove(_current);
  }

  void _handleSettled(int index) {
    if (!mounted || index != _current || _outgoing.isEmpty) return;
    setState(() => _outgoing.clear());
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final List<Widget> layers = <Widget>[];
    for (int index = 0; index < widget.children.length; index++) {
      if (index == _current) continue;
      layers.add(
        _BranchLayer(
          key: ValueKey<int>(index),
          active: false,
          visible: _outgoing.contains(index),
          reduceMotion: reduceMotion,
          onSettled: () => _handleSettled(index),
          child: widget.children[index],
        ),
      );
    }
    layers.add(
      _BranchLayer(
        key: ValueKey<int>(_current),
        active: true,
        visible: true,
        reduceMotion: reduceMotion,
        onSettled: () => _handleSettled(_current),
        child: widget.children[_current],
      ),
    );
    return Stack(fit: StackFit.expand, children: layers);
  }
}

class _BranchLayer extends StatefulWidget {
  const _BranchLayer({
    super.key,
    required this.active,
    required this.visible,
    required this.reduceMotion,
    required this.onSettled,
    required this.child,
  });

  final bool active;

  /// 非当前页时是否仍在过渡中可见（旧页残影）；false 时 `Offstage` 但保持挂载。
  final bool visible;
  final bool reduceMotion;
  final VoidCallback onSettled;
  final Widget child;

  @override
  State<_BranchLayer> createState() => _BranchLayerState();
}

class _BranchLayerState extends State<_BranchLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _presence;

  Duration get _duration =>
      widget.reduceMotion ? MotionTokens.reducedFade : MotionTokens.tabContent;

  @override
  void initState() {
    super.initState();
    _presence = AnimationController(
      vsync: this,
      duration: _duration,
      value: widget.active ? 1 : 0,
    );
    _presence.addStatusListener(_handleStatus);
  }

  @override
  void didUpdateWidget(covariant _BranchLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) {
      if (!widget.active && oldWidget.visible && !widget.visible) {
        // 退场残影结束：已 Offstage，复位到 0，下次切回重新淡入。
        _presence.value = 0;
      }
      return;
    }

    if (widget.active) {
      // 成为当前页：叠在旧页之上淡入 + 上移；已完全呈现的层（快速切回）
      // 直接通知父级收尾，不重新从 0 起播，避免中间帧失去不透明底层。
      _presence.duration = _duration;
      if (_presence.value >= 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.active) widget.onSettled();
        });
      } else {
        _presence.forward();
      }
      return;
    }

    // 切走：冻结在当前值，等最终目标淡入完成由父级收起。
    _presence.stop();
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && widget.active) {
      widget.onSettled();
    }
  }

  @override
  void dispose() {
    _presence.removeStatusListener(_handleStatus);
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
        final double value = _presence.value;
        final bool visible = widget.active || widget.visible;
        final double rise = widget.reduceMotion || value >= 1
            ? 0
            : (1 - MotionTokens.easeOutStrong.transform(value)) *
                  MotionTokens.tabRise;
        final Widget content = Transform.translate(
          offset: Offset(0, rise),
          child: child,
        );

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
                  child: FadeTransition(opacity: _presence, child: content),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
