import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';

import '../../../domain/models/cozy_profile.dart';
import '../controller/cozy_room_controller.dart';
import 'cozy_room_motion.dart';
import 'iso_furniture_renderer.dart';
import 'iso_math.dart';
import 'sprite_catalog.dart';

/// CozyRoom 场景：静态绘制与阶段 2 交互共用同一套投影和热区。
class CozyRoomSceneView extends StatefulWidget {
  const CozyRoomSceneView({
    super.key,
    this.controller,
    this.reduceMotion = false,
    this.active = true,
    this.showFurnitureLabels = false,
    this.onFurnitureActivated,
  });

  final CozyRoomController? controller;
  final bool reduceMotion;
  final bool active;
  final bool showFurnitureLabels;
  final void Function(CozyFurnitureItem item)? onFurnitureActivated;

  @override
  State<CozyRoomSceneView> createState() => _CozyRoomSceneViewState();
}

class _CozyRoomSceneViewState extends State<CozyRoomSceneView>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final CozyRoomSpriteLoader _loader;
  late final Ticker _ticker;
  CozyRoomSpritePack? _sprites;
  late Future<CozyRoomSpritePack> _loadFuture;
  int _lastResetSignal = 0;
  double _zoom = 1;
  Offset _pan = Offset.zero;
  Size _viewport = Size.zero;
  Duration _idleElapsed = Duration.zero;
  DateTime _bounceStarted = DateTime.fromMillisecondsSinceEpoch(0);
  String? _lastTarget;
  Timer? _feedbackTimer;

  bool get _reduceMotion =>
      widget.reduceMotion || MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loader = CozyRoomSpriteLoader();
    _loadFuture = _loader.load();
    _ticker = createTicker(_onTick);
    if (!widget.reduceMotion) _ticker.start();
    widget.controller?.addListener(_onController);
  }

  void _onController() {
    final String? target = widget.controller?.animatingTargetId;
    if (target != _lastTarget) {
      _lastTarget = target;
      _bounceStarted = DateTime.now();
    }
    if ((widget.controller?.cameraResetSignal ?? 0) != _lastResetSignal) {
      _lastResetSignal = widget.controller!.cameraResetSignal;
      _zoom = 1;
      _pan = Offset.zero;
    }
    if (mounted) setState(() {});
  }

  void _onTick(Duration elapsed) {
    if (!_reduceMotion && widget.active && _sprites != null) {
      _idleElapsed = elapsed;
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.active && !_reduceMotion) {
      _ticker.start();
    } else {
      _ticker.stop();
    }
  }

  @override
  void didUpdateWidget(covariant CozyRoomSceneView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onController);
      widget.controller?.addListener(_onController);
      _lastTarget = widget.controller?.animatingTargetId;
      _lastResetSignal = widget.controller?.cameraResetSignal ?? 0;
      _zoom = 1;
      _pan = Offset.zero;
    }
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _ticker.dispose();
    widget.controller?.removeListener(_onController);
    WidgetsBinding.instance.removeObserver(this);
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion || !widget.active) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
    final CozyRoomController? controller = widget.controller;
    return ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: FutureBuilder<CozyRoomSpritePack>(
        future: _loadFuture,
        builder:
            (BuildContext context, AsyncSnapshot<CozyRoomSpritePack> snapshot) {
              if (snapshot.connectionState != ConnectionState.done &&
                  _sprites == null) {
                return const Center(
                  child: Text(
                    '场景加载中…',
                    style: TextStyle(color: Color(0xFF1E293B), fontSize: 14),
                  ),
                );
              }
              if (snapshot.hasError && _sprites == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text(
                          '场景资源加载失败',
                          style: TextStyle(
                            color: Color(0xFF1E293B),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snapshot.error.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          key: const ValueKey<String>('cozyroom-retry-load'),
                          onTap: () =>
                              setState(() => _loadFuture = _loader.load()),
                          child: const Text(
                            '重试',
                            style: TextStyle(
                              color: Color(0xFFEA580C),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final CozyRoomSpritePack sprites = _sprites ?? snapshot.data!;
              if (controller == null) {
                return Semantics(
                  image: true,
                  label: 'CozyRoom 卧室场景：木质衣柜、书桌日记、抽屉柜、床、暖光台灯、盆栽和地毯',
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) =>
                            CustomPaint(
                              key: const ValueKey<String>(
                                'cozyroom-static-scene',
                              ),
                              painter: CozyRoomScenePainter(sprites),
                              size: Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              ),
                            ),
                  ),
                );
              }
              return _buildInteractive(sprites, controller);
            },
      ),
    );
  }

  Widget _buildInteractive(
    CozyRoomSpritePack sprites,
    CozyRoomController controller,
  ) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        _viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final IsoStageLayout layout = IsoStageLayout.compute(
          viewport: _viewport,
          stageImageSize: Size(
            sprites.stage.width.toDouble(),
            sprites.stage.height.toDouble(),
          ),
          zoom: _zoom,
          pan: _pan,
        );
        final double bounce = _reduceMotion
            ? 0
            : CozyRoomMotion.bounce(DateTime.now().difference(_bounceStarted));
        final CozyRoomScenePainter painter = CozyRoomScenePainter(
          sprites,
          furniture: controller.furniture,
          profile: controller.profile,
          zoom: _zoom,
          pan: _pan,
          isBuildMode: controller.isBuildMode,
          selectedFurnitureId: controller.selectedFurnitureId,
          animatingTargetId: controller.animatingTargetId,
          feedbackLabel: controller.feedbackLabel,
          bounceProgress: bounce,
          idleBob: _reduceMotion ? 0 : CozyRoomMotion.idlePhase(_idleElapsed),
          showFurnitureLabels: widget.showFurnitureLabels,
        );
        final List<Widget> semantics = _semanticsNodes(
          layout,
          sprites,
          controller,
        );
        return Semantics(
          container: true,
          label: 'CozyRoom 交互卧室场景',
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ...semantics,
              GestureDetector(
                key: const ValueKey<String>('cozyroom-interactive-canvas'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (TapUpDetails details) => _handleTap(
                  details.localPosition,
                  layout,
                  sprites,
                  controller,
                ),
                onScaleStart: (ScaleStartDetails details) =>
                    _scheduleClearFeedback(controller),
                onScaleUpdate: (ScaleUpdateDetails details) {
                  if (details.pointerCount > 1 || details.scale != 1) {
                    setState(() {
                      _zoom = (_zoom * details.scale).clamp(0.68, 2.25);
                      _pan = Offset(
                        (_pan.dx + details.focalPointDelta.dx).clamp(
                          -_viewport.width * 0.45,
                          _viewport.width * 0.45,
                        ),
                        (_pan.dy + details.focalPointDelta.dy).clamp(
                          -_viewport.height * 0.38,
                          _viewport.height * 0.38,
                        ),
                      );
                    });
                  }
                },
                child: CustomPaint(
                  key: const ValueKey<String>('cozyroom-interactive-paint'),
                  painter: painter,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _semanticsNodes(
    IsoStageLayout layout,
    CozyRoomSpritePack sprites,
    CozyRoomController controller,
  ) {
    final List<Widget> nodes = <Widget>[];
    final List<CozyFurnitureItem> sorted = controller.furniture.toList()
      ..sort((a, b) {
        if (a.type.isGroundLayer != b.type.isGroundLayer) {
          return a.type.isGroundLayer ? -1 : 1;
        }
        return b.depth.compareTo(a.depth);
      });
    for (final CozyFurnitureItem item in sorted) {
      final Rect rect = computeCozySpriteDstRect(
        layout.metrics,
        item,
        sprites.imageFor(item.type),
      ).rect;
      nodes.add(
        _sceneSemantics(
          key: 'cozyroom-furniture-${item.id}',
          label:
              '${item.type.displayName}${item.type == CozyFurnitureType.lamp ? (item.isActive ? '，已开启' : '，已关闭') : ''}',
          rect: rect,
          onActivate: () => _activateFurniture(controller, item),
        ),
      );
    }
    final Rect character = layout.metrics
        .boxBounds(
          gx: characterGx - 0.38,
          gy: characterGy - 0.38,
          gz: 0,
          sx: 0.76,
          sy: 0.76,
          sz: 1.45,
        )
        .inflate(14);
    nodes.add(
      _sceneSemantics(
        key: 'cozyroom-character',
        label: '卧室角色',
        rect: character,
        onActivate: controller.tapCharacter,
      ),
    );
    return nodes;
  }

  Widget _sceneSemantics({
    required String key,
    required String label,
    required Rect rect,
    required VoidCallback onActivate,
  }) {
    return Positioned(
      left: rect.left,
      top: rect.top,
      width: math.max(0, rect.width),
      height: math.max(0, rect.height),
      child: Semantics(
        key: ValueKey<String>(key),
        button: true,
        label: label,
        onTap: onActivate,
        child: FocusableActionDetector(
          enabled: true,
          onShowFocusHighlight: (value) {},
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                onActivate();
                return null;
              },
            ),
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
  }

  void _scheduleClearFeedback(CozyRoomController controller) {
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(CozyRoomMotion.feedback, controller.clearFeedback);
  }

  void _activateFurniture(
    CozyRoomController controller,
    CozyFurnitureItem item,
  ) {
    controller.tapFurniture(item);
    if (!controller.isBuildMode) widget.onFurnitureActivated?.call(item);
  }

  List<CozyFurnitureItem?> _orderedSceneTargets(
    List<CozyFurnitureItem> elevated,
  ) {
    final List<CozyFurnitureItem?> backToFront = <CozyFurnitureItem?>[];
    int index = 0;
    while (index < elevated.length &&
        elevated[index].depth <= characterGx + characterGy) {
      backToFront.add(elevated[index]);
      index += 1;
    }
    backToFront.add(null);
    backToFront.addAll(elevated.skip(index));
    return backToFront.reversed.toList();
  }

  void _handleTap(
    Offset position,
    IsoStageLayout layout,
    CozyRoomSpritePack sprites,
    CozyRoomController controller,
  ) {
    _scheduleClearFeedback(controller);
    final List<CozyFurnitureItem> elevated =
        controller.furniture.where((item) => !item.type.isGroundLayer).toList()
          ..sort((a, b) => b.depth.compareTo(a.depth));
    final Rect character = layout.metrics
        .boxBounds(
          gx: characterGx - 0.38,
          gy: characterGy - 0.38,
          gz: 0,
          sx: 0.76,
          sy: 0.76,
          sz: 1.45,
        )
        .inflate(14);
    final List<CozyFurnitureItem?> frontToBack = _orderedSceneTargets(elevated);
    for (final CozyFurnitureItem? item in frontToBack) {
      if (item == null) {
        if (character.contains(position)) {
          controller.tapCharacter();
          return;
        }
        continue;
      }
      final Rect rect = computeCozySpriteDstRect(
        layout.metrics,
        item,
        sprites.imageFor(item.type),
      ).rect;
      if (rect.inflate(-rect.width * 0.06).contains(position)) {
        _activateFurniture(controller, item);
        return;
      }
    }
    if (controller.isBuildMode && controller.selectedFurnitureId != null) {
      final ({double gx, double gy}) grid = layout.metrics.screenToGrid(
        position,
      );
      if (grid.gx >= 0 &&
          grid.gy >= 0 &&
          grid.gx < roomGridSize &&
          grid.gy < roomGridSize) {
        controller.moveSelected(grid.gx.floor(), grid.gy.floor());
        return;
      }
    }
    for (final CozyFurnitureItem item in controller.furniture.where(
      (item) => item.type.isGroundLayer,
    )) {
      if (computeCozySpriteDstRect(
        layout.metrics,
        item,
        sprites.imageFor(item.type),
      ).rect.contains(position)) {
        _activateFurniture(controller, item);
        return;
      }
    }
  }
}

class CozyRoomScenePainter extends CustomPainter {
  const CozyRoomScenePainter(
    this.sprites, {
    this.furniture = defaultCozyFurniture,
    this.profile = const CozyProfile(),
    this.zoom = 1,
    this.pan = Offset.zero,
    this.isBuildMode = false,
    this.selectedFurnitureId,
    this.animatingTargetId,
    this.feedbackLabel,
    this.bounceProgress = 0,
    this.idleBob = 0,
    this.showFurnitureLabels = false,
  });

  final CozyRoomSpritePack sprites;
  final List<CozyFurnitureItem> furniture;
  final CozyProfile profile;
  final double zoom;
  final Offset pan;
  final bool isBuildMode;
  final String? selectedFurnitureId;
  final String? animatingTargetId;
  final String? feedbackLabel;
  final double bounceProgress;
  final double idleBob;
  final bool showFurnitureLabels;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final IsoStageLayout layout = IsoStageLayout.compute(
      viewport: size,
      stageImageSize: Size(
        sprites.stage.width.toDouble(),
        sprites.stage.height.toDouble(),
      ),
      zoom: zoom,
      pan: pan,
    );
    drawCozyRoomScene(
      canvas,
      layout,
      sprites,
      furniture: furniture,
      profile: profile,
      isBuildMode: isBuildMode,
      selectedFurnitureId: selectedFurnitureId,
      animatingTargetId: animatingTargetId,
      feedbackLabel: feedbackLabel,
      bounceProgress: bounceProgress,
      idleBob: idleBob,
      showFurnitureLabels: showFurnitureLabels,
    );
  }

  @override
  bool shouldRepaint(CozyRoomScenePainter oldDelegate) =>
      oldDelegate.sprites != sprites ||
      oldDelegate.furniture != furniture ||
      oldDelegate.profile != profile ||
      oldDelegate.zoom != zoom ||
      oldDelegate.pan != pan ||
      oldDelegate.isBuildMode != isBuildMode ||
      oldDelegate.selectedFurnitureId != selectedFurnitureId ||
      oldDelegate.animatingTargetId != animatingTargetId ||
      oldDelegate.feedbackLabel != feedbackLabel ||
      oldDelegate.bounceProgress != bounceProgress ||
      oldDelegate.idleBob != idleBob ||
      oldDelegate.showFurnitureLabels != showFurnitureLabels;
}
