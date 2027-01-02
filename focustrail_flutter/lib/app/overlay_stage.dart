import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../core/theme/design_tokens.dart';
import '../core/theme/layout.dart';
import '../core/theme/motion_tokens.dart';
import '../shared/overlay/overlay_controller.dart';
import '../shared/overlay/overlay_motion.dart';
import '../shared/overlay/overlay_presentation.dart';

/// 把一层 [AppOverlay] 构建为宿主 widget（由 `OverlayHost` 注入）。
typedef OverlayLayerBuilder =
    Widget Function(BuildContext context, AppOverlay overlay);

/// 进入新层时的语义标题（`scopesRoute` / `namesRoute` 用）。
typedef OverlaySemanticLabelBuilder =
    String? Function(BuildContext context, AppOverlay overlay);

/// 覆盖层舞台：把 `OverlayController` 的逻辑栈投影为可打断的转场帧。
///
/// 业务状态（[layers]）在点击时就切换，舞台只负责呈现：
/// - 新帧 `entering`，控制器 0 → 1；
/// - 退场帧 `exiting`，保留到控制器回到 0 再卸载；
/// - 被全屏新层完全盖住的旧帧 `covered`，静止到覆盖者到位 / 退场 / 移除；
/// - 退场中再次打开同一层：复用帧，从当前值继续向前；
/// - 同 `runtimeType` 的载荷替换：复用活帧槽位，不播动画。
///
/// 舞台必须**常驻**（逻辑栈为空时只是没有帧）：若调用方在栈空时提前
/// 返回 `SizedBox.shrink()`，最后一次关闭会连同 State 与控制器一起销毁。
class OverlayStage extends StatefulWidget {
  const OverlayStage({
    super.key,
    required this.layers,
    required this.layerBuilder,
    this.drillProgress,
    this.presentedEmpty,
    this.onDismissOverlay,
    this.semanticLabelBuilder,
  });

  final List<AppOverlay> layers;
  final OverlayLayerBuilder layerBuilder;

  /// 下钻进度（0..1）：所有 drill 帧控制器值的最大值，供 Tab 壳视差使用。
  final ValueNotifier<double>? drillProgress;

  /// 呈现态是否为空（含退场 / 被覆盖帧），供下层交互门禁读取。
  final ValueNotifier<bool>? presentedEmpty;

  /// 底部面板遮罩点击（舞台渲染遮罩，由宿主关闭对应层）。
  final ValueChanged<AppOverlay>? onDismissOverlay;

  /// 新层进入时的语义标题。
  final OverlaySemanticLabelBuilder? semanticLabelBuilder;

  @override
  State<OverlayStage> createState() => _OverlayStageState();
}

enum _Phase { entering, active, exiting, covered }

class _Frame {
  _Frame({
    required this.overlay,
    required this.matchKey,
    required this.motion,
    required this.controller,
    this.returnFocus,
  }) : phase = _Phase.entering;

  AppOverlay overlay;
  String matchKey;
  OverlayMotion motion;
  final AnimationController controller;
  _Phase phase;
  _Frame? coveredBy;
  final Set<_Frame> covered = <_Frame>{};
  _Frame? below;

  /// 打开本层时持有焦点的节点（关闭后焦点回到触发元素）。
  final FocusNode? returnFocus;

  bool get isLive => phase == _Phase.entering || phase == _Phase.active;
}

class _OverlayStageState extends State<OverlayStage>
    with TickerProviderStateMixin {
  final List<_Frame> _frames = <_Frame>[];
  bool _reduceMotion = false;
  bool _initialized = false;
  TextDirection _textDirection = TextDirection.ltr;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    if (!_initialized) {
      _initialized = true;
      _sync(widget.layers);
    }
  }

  @override
  void didUpdateWidget(covariant OverlayStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.layers, widget.layers)) {
      _sync(widget.layers);
    } else {
      _publishPresentation();
    }
  }

  @override
  void dispose() {
    for (final _Frame f in _frames) {
      f.controller.dispose();
    }
    _frames.clear();
    super.dispose();
  }

  Duration _inDuration(OverlayMotion motion) {
    if (_reduceMotion) {
      return switch (motion) {
        OverlayMotion.drill || OverlayMotion.fade => MotionTokens.reducedFade,
        OverlayMotion.panel ||
        OverlayMotion.task => MotionTokens.reducedFadeSlow,
        OverlayMotion.result => MotionTokens.reducedFadeResult,
      };
    }
    return switch (motion) {
      OverlayMotion.drill =>
        useFadeForwardsDrill
            ? MotionTokens.fadeForwards
            : MotionTokens.pagePush,
      OverlayMotion.panel => MotionTokens.sheetIn,
      OverlayMotion.task => MotionTokens.modalIn,
      OverlayMotion.result => MotionTokens.resultIn,
      OverlayMotion.fade => MotionTokens.onboardingFade,
    };
  }

  Duration _outDuration(OverlayMotion motion) {
    if (_reduceMotion) {
      return switch (motion) {
        OverlayMotion.drill || OverlayMotion.fade => MotionTokens.reducedFade,
        OverlayMotion.panel ||
        OverlayMotion.task => MotionTokens.reducedFadeSlow,
        OverlayMotion.result => MotionTokens.reducedFadeResult,
      };
    }
    return switch (motion) {
      OverlayMotion.drill =>
        useFadeForwardsDrill ? MotionTokens.fadeForwards : MotionTokens.pagePop,
      OverlayMotion.panel => MotionTokens.sheetOut,
      OverlayMotion.task => MotionTokens.modalOut,
      OverlayMotion.result => MotionTokens.resultOut,
      OverlayMotion.fade => MotionTokens.onboardingFade,
    };
  }

  _Frame? _topLiveOf(List<_Frame> frames) {
    _Frame? top;
    for (final _Frame f in frames) {
      if (f.isLive) top = f;
    }
    return top;
  }

  _Frame _createFrame(AppOverlay overlay) {
    final OverlayMotion motion = overlayMotionOf(overlay);
    final AnimationController controller = AnimationController(
      vsync: this,
      duration: _inDuration(motion),
      value: 0,
    );
    final _Frame frame = _Frame(
      overlay: overlay,
      matchKey: overlayFrameKey(overlay),
      motion: motion,
      controller: controller,
      returnFocus: FocusManager.instance.primaryFocus,
    );
    controller.addStatusListener((AnimationStatus status) {
      _handleStatus(frame, status);
    });
    if (motion == OverlayMotion.drill) {
      controller.addListener(_publishPresentation);
    }
    controller.forward();
    return frame;
  }

  void _sync(List<AppOverlay> layers) {
    final _Frame? previousTop = _topLiveOf(_frames);
    final List<_Frame> previous = List<_Frame>.of(_frames);
    final Map<_Frame, _Frame?> previousBelow = <_Frame, _Frame?>{
      for (int i = 0; i < previous.length; i++)
        previous[i]: i == 0 ? null : previous[i - 1],
    };

    final Set<_Frame> reused = <_Frame>{};
    final List<_Frame> live = <_Frame>[];

    for (final AppOverlay overlay in layers) {
      final String key = overlayFrameKey(overlay);
      final OverlayMotion motion = overlayMotionOf(overlay);

      // 1. 同稳定键：复用（含退场 / 被覆盖的帧复活）。
      _Frame? frame;
      for (final _Frame f in previous) {
        if (!reused.contains(f) && f.matchKey == key) {
          frame = f;
          break;
        }
      }
      if (frame != null) {
        reused.add(frame);
        frame.overlay = overlay;
        frame.motion = motion;
        if (frame.phase == _Phase.exiting || frame.phase == _Phase.covered) {
          frame.coveredBy?.covered.remove(frame);
          frame.coveredBy = null;
          frame.phase = _Phase.entering;
          if (frame.controller.value >= 1) {
            frame.phase = _Phase.active;
          } else {
            // SDK 会按剩余距离缩放时长，等价于从当前位置继续。
            frame.controller.forward();
          }
        }
        live.add(frame);
        continue;
      }

      // 2. 同 runtimeType 的活帧：原位替换，不播动画。
      for (final _Frame f in previous) {
        if (!reused.contains(f) &&
            f.isLive &&
            f.overlay.runtimeType == overlay.runtimeType) {
          frame = f;
          break;
        }
      }
      if (frame != null) {
        reused.add(frame);
        frame.overlay = overlay;
        frame.matchKey = key;
        frame.motion = motion;
        frame.phase = _Phase.active;
        frame.controller.value = 1;
        live.add(frame);
        continue;
      }

      // 3. 新层。
      frame = _createFrame(overlay);
      reused.add(frame);
      live.add(frame);
    }

    // 覆盖者：本轮正在进场的最上层全屏帧。
    _Frame? covering;
    for (final _Frame f in live) {
      if (f.phase == _Phase.entering && f.motion != OverlayMotion.panel) {
        covering = f;
      }
    }

    final Set<_Frame> toRemove = <_Frame>{};
    for (final _Frame f in previous) {
      if (reused.contains(f)) continue;
      if (f.phase == _Phase.exiting || f.phase == _Phase.covered) continue;
      if (covering != null) {
        f.phase = _Phase.covered;
        f.coveredBy = covering;
        covering.covered.add(f);
      } else {
        _beginExit(f, toRemove);
      }
    }

    // 4. 排序：活帧按逻辑栈顺序；残影按上一轮的 below 锚插回。
    final List<_Frame> ordered = List<_Frame>.of(live);
    for (final _Frame f in previous) {
      if (reused.contains(f) || toRemove.contains(f)) continue;
      int index = 0;
      _Frame? cursor = previousBelow[f];
      while (cursor != null) {
        final int i = ordered.indexOf(cursor);
        if (i >= 0) {
          index = i + 1;
          break;
        }
        cursor = previousBelow[cursor];
      }
      ordered.insert(index.clamp(0, ordered.length), f);
    }

    // 5. 立即移除（级联其覆盖的帧）并释放控制器。
    final Set<_Frame> removed = <_Frame>{};
    void collectRemoved(_Frame f) {
      if (!removed.add(f)) return;
      for (final _Frame child in f.covered) {
        collectRemoved(child);
      }
    }

    for (final _Frame f in toRemove) {
      collectRemoved(f);
    }
    ordered.removeWhere(removed.contains);
    for (final _Frame f in removed) {
      f.coveredBy?.covered.remove(f);
      f.coveredBy = null;
      f.covered.clear();
      f.controller.dispose();
    }

    for (int i = 0; i < ordered.length; i++) {
      ordered[i].below = i == 0 ? null : ordered[i - 1];
    }
    _frames
      ..clear()
      ..addAll(ordered);

    // 6. 焦点恢复：原呈现栈顶退场 / 被移除（不是被覆盖）时回到触发元素。
    final _Frame? nextTop = _topLiveOf(_frames);
    if (previousTop != null &&
        previousTop != nextTop &&
        previousTop.phase != _Phase.covered &&
        (previousTop.phase == _Phase.exiting ||
            removed.contains(previousTop))) {
      _scheduleFocusRestore(previousTop.returnFocus);
    }
    _publishPresentation();
  }

  void _beginExit(_Frame frame, Set<_Frame> toRemove) {
    // 退场开始即摘掉它遮住的帧：覆盖者中途退时它们不能留在树上，也不能再露出。
    _detachCovered(frame, toRemove);
    frame.coveredBy?.covered.remove(frame);
    frame.coveredBy = null;
    if (frame.controller.value <= 0) {
      toRemove.add(frame);
      return;
    }
    frame.phase = _Phase.exiting;
    frame.controller.animateBack(0, duration: _outDuration(frame.motion));
  }

  void _detachCovered(_Frame frame, Set<_Frame> toRemove) {
    for (final _Frame child in frame.covered) {
      child.coveredBy = null;
      toRemove.add(child);
      _detachCovered(child, toRemove);
    }
    frame.covered.clear();
  }

  void _handleStatus(_Frame frame, AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed && frame.phase == _Phase.entering) {
      setState(() {
        frame.phase = _Phase.active;
        _removeCoveredBy(frame);
      });
      _publishPresentation();
      return;
    }
    if (status == AnimationStatus.dismissed && frame.phase == _Phase.exiting) {
      setState(() {
        _removeFrameCascade(frame);
      });
      _publishPresentation();
    }
  }

  void _removeCoveredBy(_Frame coverer) {
    if (coverer.covered.isEmpty) return;
    final Set<_Frame> removals = <_Frame>{};
    void collect(_Frame f) {
      if (!removals.add(f)) return;
      for (final _Frame child in f.covered) {
        collect(child);
      }
    }

    for (final _Frame child in coverer.covered) {
      collect(child);
    }
    coverer.covered.clear();
    _disposeFrames(removals);
  }

  void _removeFrameCascade(_Frame frame) {
    final Set<_Frame> removals = <_Frame>{};
    void collect(_Frame f) {
      if (!removals.add(f)) return;
      for (final _Frame child in f.covered) {
        collect(child);
      }
    }

    collect(frame);
    _disposeFrames(removals);
  }

  void _disposeFrames(Set<_Frame> frames) {
    for (final _Frame f in frames) {
      f.coveredBy?.covered.remove(f);
      f.coveredBy = null;
      f.covered.clear();
      _frames.remove(f);
      f.controller.dispose();
    }
  }

  void _scheduleFocusRestore(FocusNode? node) {
    if (node == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final BuildContext? nodeContext = node.context;
      if (nodeContext != null && nodeContext.mounted && node.canRequestFocus) {
        node.requestFocus();
      }
    });
  }

  void _publishPresentation() {
    double progress = 0;
    for (final _Frame f in _frames) {
      if (f.motion == OverlayMotion.drill && f.controller.value > progress) {
        progress = f.controller.value;
      }
    }
    final double drill = progress.clamp(0.0, 1.0).toDouble();
    final bool empty = _frames.isEmpty;

    void apply() {
      if (!mounted) return;
      final ValueNotifier<double>? drillNotifier = widget.drillProgress;
      if (drillNotifier != null && drillNotifier.value != drill) {
        drillNotifier.value = drill;
      }
      final ValueNotifier<bool>? emptyNotifier = widget.presentedEmpty;
      if (emptyNotifier != null && emptyNotifier.value != empty) {
        emptyNotifier.value = empty;
      }
    }

    final SchedulerPhase phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  AnimationController? _drillDriverFor(_Frame? upper) {
    if (upper == null) return null;
    if (upper.motion != OverlayMotion.drill) return null;
    if (upper.phase == _Phase.covered) return null;
    return upper.controller;
  }

  @override
  Widget build(BuildContext context) {
    final _Frame? topLive = _topLiveOf(_frames);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double stageWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            for (int i = 0; i < _frames.length; i++)
              Positioned.fill(
                key: ObjectKey(_frames[i]),
                child: _OverlayFrameView(
                  frame: _frames[i],
                  topLive: _frames[i] == topLive,
                  reduceMotion: _reduceMotion,
                  textDirection: _textDirection,
                  stageWidth: stageWidth,
                  drillDriver: _drillDriverFor(
                    i + 1 < _frames.length ? _frames[i + 1] : null,
                  ),
                  onDismiss:
                      (_frames[i].motion == OverlayMotion.panel ||
                              _frames[i].motion == OverlayMotion.drill) &&
                          widget.onDismissOverlay != null
                      ? () => widget.onDismissOverlay!(_frames[i].overlay)
                      : null,
                  semanticLabel: _frames[i] == topLive
                      ? widget.semanticLabelBuilder?.call(
                          context,
                          _frames[i].overlay,
                        )
                      : null,
                  child: widget.layerBuilder(context, _frames[i].overlay),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OverlayFrameView extends StatelessWidget {
  const _OverlayFrameView({
    required this.frame,
    required this.topLive,
    required this.reduceMotion,
    required this.textDirection,
    required this.stageWidth,
    required this.drillDriver,
    required this.semanticLabel,
    required this.onDismiss,
    required this.child,
  });

  final _Frame frame;
  final bool topLive;
  final bool reduceMotion;
  final TextDirection textDirection;
  final double stageWidth;
  final AnimationController? drillDriver;
  final String? semanticLabel;
  final VoidCallback? onDismiss;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Listenable animation = drillDriver == null
        ? frame.controller
        : Listenable.merge(<Listenable>[frame.controller, drillDriver!]);
    Widget content = RepaintBoundary(
      child: AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (BuildContext context, Widget? child) =>
            _buildTransition(context, child!),
      ),
    );
    if (topLive &&
        frame.motion == OverlayMotion.drill &&
        enableEdgeSwipeBack &&
        onDismiss != null) {
      content = _EdgeSwipeBack(
        controller: frame.controller,
        directionSign: drillDirectionSign(textDirection),
        stageWidth: stageWidth,
        onDismiss: onDismiss!,
        child: content,
      );
    }
    content = OverlayFrameScope(isTop: topLive, child: content);
    if (topLive && semanticLabel != null) {
      content = Semantics(
        container: true,
        explicitChildNodes: true,
        scopesRoute: true,
        namesRoute: true,
        label: semanticLabel,
        child: content,
      );
    }
    return IgnorePointer(
      ignoring: !topLive,
      child: ExcludeSemantics(
        excluding: !topLive,
        child: ExcludeFocus(
          excluding: !topLive,
          child: TickerMode(enabled: topLive, child: content),
        ),
      ),
    );
  }

  double _panelScrimOpacity(double value) {
    if (frame.phase == _Phase.exiting) {
      final double outMs = MotionTokens.sheetOut.inMilliseconds.toDouble();
      final double scrimOutMs = MotionTokens.scrimOut.inMilliseconds.toDouble();
      final double span = scrimOutMs / outMs;
      final double tail = 1 - span;
      return ((value - tail) / span).clamp(0.0, 1.0).toDouble();
    }
    final double inMs = MotionTokens.sheetIn.inMilliseconds.toDouble();
    final double scrimMs = MotionTokens.scrim.inMilliseconds.toDouble();
    return (value * inMs / scrimMs).clamp(0.0, 1.0).toDouble();
  }

  Widget _buildTransition(BuildContext context, Widget child) {
    final double value = frame.controller.value.clamp(0.0, 1.0);

    if (reduceMotion) {
      if (frame.motion == OverlayMotion.panel) {
        return Opacity(
          opacity: value,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ColoredBox(color: context.tokens.semantic.surfaceScrim),
              child,
            ],
          ),
        );
      }
      return Opacity(opacity: value, child: child);
    }

    Widget body;
    switch (frame.motion) {
      case OverlayMotion.drill:
        final double sign = drillDirectionSign(textDirection);
        if (useFadeForwardsDrill) {
          final double eased = Curves.easeInOutCubicEmphasized.transform(value);
          final double opacity = const Interval(0, 0.75).transform(value);
          body = Opacity(
            opacity: opacity,
            child: FractionalTranslation(
              translation: Offset(
                sign * MotionTokens.fadeForwardsShift * (1 - eased),
                0,
              ),
              child: child,
            ),
          );
        } else {
          final double eased = MotionTokens.easePage.transform(value);
          body = FractionalTranslation(
            translation: Offset(sign * (1 - eased), 0),
            child: child,
          );
        }
      case OverlayMotion.panel:
        final double eased = MotionTokens.easeDrawer.transform(value);
        final double scrimOpacity = _panelScrimOpacity(value);
        body = Stack(
          fit: StackFit.expand,
          children: <Widget>[
            IgnorePointer(
              ignoring: scrimOpacity <= 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDismiss,
                child: Opacity(
                  opacity: scrimOpacity,
                  child: ColoredBox(
                    color: context.tokens.semantic.surfaceScrim,
                  ),
                ),
              ),
            ),
            FractionalTranslation(
              translation: Offset(0, 1 - eased),
              child: child,
            ),
          ],
        );
      case OverlayMotion.task:
        final double eased = MotionTokens.easeDrawer.transform(value);
        body = FractionalTranslation(
          translation: Offset(0, 1 - eased),
          child: child,
        );
      case OverlayMotion.result:
        final double eased = MotionTokens.easeOutStrong.transform(value);
        final double distance = frame.phase == _Phase.exiting
            ? MotionTokens.resultFall
            : MotionTokens.resultRise;
        body = Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - eased) * distance),
            child: child,
          ),
        );
      case OverlayMotion.fade:
        body = Opacity(opacity: value, child: child);
    }

    final AnimationController? drill = drillDriver;
    final DrillLowerStyle style = drill == null
        ? const DrillLowerStyle(translationFraction: 0)
        : DrillLowerStyle.at(
            drill.value,
            fadeForwards: useFadeForwardsDrill,
            direction: textDirection,
          );
    return ClipRect(
      child: Transform.translate(
        offset: Offset(style.translationFraction * stageWidth, 0),
        child: Opacity(opacity: style.opacity, child: body),
      ),
    );
  }
}

/// iOS 左边缘右滑返回：手势进度直接驱动该层转场控制器（跟手、可取消）。
///
/// 仅覆盖屏幕边缘 [AppSpacing.s6]（24dp）的窄条，不拦截页面内部横向手势；
/// 松手超过 1/3 行程或速度 ≥700dp/s 触发关闭，否则弹回终态。
class _EdgeSwipeBack extends StatefulWidget {
  const _EdgeSwipeBack({
    required this.controller,
    required this.directionSign,
    required this.stageWidth,
    required this.onDismiss,
    required this.child,
  });

  final AnimationController controller;
  final double directionSign;
  final double stageWidth;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<_EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<_EdgeSwipeBack> {
  static const double _dismissProgress = 0.33;
  static const double _dismissVelocity = 700;

  double _startValue = 1;
  double _travelled = 0;
  bool _dragging = false;

  void _handleStart(DragStartDetails details) {
    _startValue = widget.controller.value;
    _travelled = 0;
    _dragging = true;
  }

  void _handleUpdate(DragUpdateDetails details) {
    if (!_dragging || widget.stageWidth <= 0) return;
    _travelled +=
        (details.primaryDelta ?? 0) * widget.directionSign / widget.stageWidth;
    final double next = (_startValue - _travelled).clamp(0.0, 1.0);
    widget.controller.value = next;
  }

  void _handleEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;
    final double progress = 1 - widget.controller.value;
    final double velocity =
        details.velocity.pixelsPerSecond.dx * widget.directionSign;
    if (progress >= _dismissProgress || velocity >= _dismissVelocity) {
      widget.onDismiss();
    } else {
      widget.controller.forward();
    }
  }

  void _handleCancel() {
    if (!_dragging) return;
    _dragging = false;
    widget.controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final bool fromLeft = widget.directionSign > 0;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        Positioned(
          left: fromLeft ? 0 : null,
          right: fromLeft ? null : 0,
          top: 0,
          bottom: 0,
          width: AppSpacing.s6,
          child: GestureDetector(
            key: const ValueKey<String>('overlay-edge-back'),
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: _handleStart,
            onHorizontalDragUpdate: _handleUpdate,
            onHorizontalDragEnd: _handleEnd,
            onHorizontalDragCancel: _handleCancel,
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}
