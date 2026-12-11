import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';

import '../../../domain/models/cozy_profile.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../controller/cozy_room_controller.dart';
import '../ui/cozy_furniture_l10n.dart';
import 'cozy_room_motion.dart';
import 'iso_furniture_renderer.dart';
import 'iso_math.dart';
import 'sprite_catalog.dart';

/// 场景可能在没有 Localizations 的宿主里单独渲染（golden / 语义测试），
/// 缺失时回落到简体中文，避免只为读文案就抛异常。
AppLocalizations _sceneL10n(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations) ??
    lookupAppLocalizations(const Locale('zh'));

/// 场景整体语义标签：短家具名按语言分隔，最后一项用「和」类连词连接。
String _sceneSemanticsLabel(AppLocalizations l10n) {
  final List<String> names = <String>[
    l10n.cozySceneFurnitureWardrobe,
    l10n.cozySceneFurnitureDeskDiary,
    l10n.cozySceneFurnitureDrawer,
    l10n.cozySceneFurnitureBed,
    l10n.cozySceneFurnitureLamp,
    l10n.cozySceneFurniturePlant,
    l10n.cozySceneFurnitureRug,
  ];
  final String leading = names
      .take(names.length - 1)
      .join(l10n.cozySceneSemanticsSeparator);
  return l10n.cozySceneSemanticsLabel(
    l10n.cozySceneSemanticsJoin(leading, names.last),
  );
}

/// CozyRoom 场景：静态绘制与阶段 2 交互共用同一套投影和热区。
class CozyRoomSceneView extends StatefulWidget {
  const CozyRoomSceneView({
    super.key,
    this.controller,
    this.reduceMotion = false,
    this.active = true,
    this.showFurnitureLabels = false,
    this.onFurnitureActivated,
    this.compact = false,
    this.backgroundColor = const Color(0xFFFFFFFF),
  });

  final CozyRoomController? controller;
  final bool reduceMotion;
  final bool active;
  final bool showFurnitureLabels;
  final void Function(CozyFurnitureItem item)? onFurnitureActivated;

  /// 基地 B 版的上半屏取景：缩小舞台并上移，给陈列面板留空间。
  /// 不改变等距投影、家具坐标或绘制顺序。
  final bool compact;

  /// 场景外部背景；默认保留原白色，沉浸页可跟随应用画布。
  final Color backgroundColor;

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
    final AppLocalizations l10n = _sceneL10n(context);
    final CozyRoomController? controller = widget.controller;
    return ColoredBox(
      color: widget.backgroundColor,
      child: FutureBuilder<CozyRoomSpritePack>(
        future: _loadFuture,
        builder:
            (BuildContext context, AsyncSnapshot<CozyRoomSpritePack> snapshot) {
              if (snapshot.connectionState != ConnectionState.done &&
                  _sprites == null) {
                return Center(
                  child: Text(
                    l10n.cozySceneLoading,
                    style: const TextStyle(
                      color: Color(0xFF1E293B),
                      fontSize: 14,
                    ),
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
                        Text(
                          l10n.cozySceneLoadFailed,
                          style: const TextStyle(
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
                          child: Text(
                            l10n.commonRetry,
                            style: const TextStyle(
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
                  label: _sceneSemanticsLabel(l10n),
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
          viewportHeightFactor: widget.compact ? 0.72 : 0.66,
          centerFactor: widget.compact ? 0.40 : 0.46,
          widthFactor: widget.compact ? 1.08 : 0.94,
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
          furnitureLabels: _furnitureLabels(context),
        );
        final List<Widget> semantics = _semanticsNodes(
          layout,
          sprites,
          controller,
        );
        return Semantics(
          container: true,
          label: _sceneL10n(context).cozySceneInteractiveSemantics,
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

  /// 绘制器没有 context，家具名在这里解析好再传进去。
  Map<CozyFurnitureType, String> _furnitureLabels(BuildContext context) {
    final AppLocalizations l10n = _sceneL10n(context);
    return <CozyFurnitureType, String>{
      for (final CozyFurnitureType type in CozyFurnitureType.values)
        type: cozyFurnitureTypeName(l10n, type),
    };
  }

  List<Widget> _semanticsNodes(
    IsoStageLayout layout,
    CozyRoomSpritePack sprites,
    CozyRoomController controller,
  ) {
    final List<Widget> nodes = <Widget>[];
    final AppLocalizations l10n = _sceneL10n(context);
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
      final String name = cozyFurnitureTypeName(l10n, item.type);
      nodes.add(
        _sceneSemantics(
          key: 'cozyroom-furniture-${item.id}',
          label: item.type == CozyFurnitureType.lamp
              ? (item.isActive
                    ? l10n.cozySceneFurnitureLampOn(name)
                    : l10n.cozySceneFurnitureLampOff(name))
              : name,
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
        label: l10n.cozySceneCharacter,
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
    this.furnitureLabels = const <CozyFurnitureType, String>{},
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
  final Map<CozyFurnitureType, String> furnitureLabels;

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
      furnitureLabels: furnitureLabels,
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
      oldDelegate.showFurnitureLabels != showFurnitureLabels ||
      oldDelegate.furnitureLabels != furnitureLabels;
}
