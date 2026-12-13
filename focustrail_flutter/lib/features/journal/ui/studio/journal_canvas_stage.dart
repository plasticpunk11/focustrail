import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../../../../domain/models/journal_models.dart';
import '../../controller/journal_studio_controller.dart';
import '../../controller/journal_studio_state.dart';
import '../canvas/journal_canvas.dart';

/// 舞台负责缩放与坐标换算。画布内部只接受逻辑坐标，因此拖动、画笔和
/// 选中命中在不同屏幕密度下使用同一套数学。
class JournalCanvasStage extends StatefulWidget {
  const JournalCanvasStage({
    super.key,
    required this.state,
    required this.controller,
  });

  final JournalStudioState state;
  final JournalStudioController controller;

  @override
  State<JournalCanvasStage> createState() => _JournalCanvasStageState();
}

class _JournalCanvasStageState extends State<JournalCanvasStage> {
  final GlobalKey _canvasKey = GlobalKey();
  final Map<String, GlobalKey> _elementKeys = <String, GlobalKey>{};
  String? _draggingId;
  Offset? _lastLogical;
  bool _gestureCommitted = false;
  JournalBrushStroke? _activeStroke;

  double _scaleFor(BoxConstraints constraints) => math
      .min(
        (constraints.maxWidth - 24) / kJournalCanvasWidth,
        (constraints.maxHeight - 24) / kJournalCanvasHeight,
      )
      .clamp(0.35, 1.4);

  Offset _toLogical(Offset global) {
    final RenderBox box =
        _canvasKey.currentContext!.findRenderObject()! as RenderBox;
    // globalToLocal 已包含 FittedBox/Transform 的累计缩放，不能再除一次。
    return box.globalToLocal(global);
  }

  GlobalKey _keyForElement(String id) =>
      _elementKeys.putIfAbsent(id, GlobalKey.new);

  JournalElement? _hitTest(Offset point) {
    final List<JournalElement> sorted =
        <JournalElement>[...?widget.controller.currentState?.elements]
          ..sort((a, b) {
            final int z = b.zIndex.compareTo(a.zIndex);
            return z != 0 ? z : b.id.compareTo(a.id);
          });
    final RenderBox canvasBox =
        _canvasKey.currentContext!.findRenderObject()! as RenderBox;
    final Offset globalPoint = canvasBox.localToGlobal(point);
    for (final JournalElement element in sorted) {
      final GlobalKey key = _keyForElement(element.id);
      final RenderBox? elementBox =
          key.currentContext?.findRenderObject() as RenderBox?;
      if (elementBox != null && elementBox.hasSize) {
        // 逆变换包含旋转与缩放；以真实子节点尺寸命中，避免长文/照片底部
        // 点不到，也避免透明空白区挡住上层小元素。
        final Offset local = elementBox.globalToLocal(globalPoint);
        if (Rect.fromLTWH(
          -8,
          -8,
          elementBox.size.width + 16,
          elementBox.size.height + 16,
        ).contains(local)) {
          return element;
        }
        continue;
      }
      // 首帧尚未完成布局时的保守兜底。
      final double halfWidth = element.width / 2 + 10;
      final double halfHeight = math.max(34, element.width * 0.32) + 10;
      final double dx = point.dx - (element.x + element.width / 2);
      final double dy = point.dy - (element.y + halfHeight);
      final double radians = -element.rotation * math.pi / 180;
      final double rx = dx * math.cos(radians) - dy * math.sin(radians);
      final double ry = dx * math.sin(radians) + dy * math.cos(radians);
      if (rx.abs() <= halfWidth && ry.abs() <= halfHeight) return element;
    }
    return null;
  }

  void _onPointerDown(PointerDownEvent event) {
    final Offset point = _toLogical(event.position);
    if (widget.state.activeTool == JournalTool.brush) {
      final String id = 'brush-${DateTime.now().microsecondsSinceEpoch}';
      _activeStroke = JournalBrushStroke(
        id: id,
        points: <JournalBrushPoint>[
          JournalBrushPoint(x: point.dx, y: point.dy),
        ],
        color: widget.state.brushColor,
        width: widget.state.brushWidth,
        mode: widget.state.brushMode,
      );
      setState(() {});
      return;
    }
    final JournalElement? hit = _hitTest(point);
    if (hit == null) {
      widget.controller.selectElement(null);
      return;
    }
    widget.controller.selectElement(hit.id);
    _draggingId = hit.id;
    _lastLogical = point;
    _gestureCommitted = false;
  }

  void _onPointerMove(PointerMoveEvent event) {
    final Offset point = _toLogical(event.position);
    final JournalBrushStroke? stroke = _activeStroke;
    if (stroke != null) {
      final List<JournalBrushPoint> points = <JournalBrushPoint>[
        ...stroke.points,
        JournalBrushPoint(x: point.dx, y: point.dy),
      ];
      _activeStroke = JournalBrushStroke(
        id: stroke.id,
        points: points,
        color: stroke.color,
        width: stroke.width,
        mode: stroke.mode,
      );
      setState(() {});
      return;
    }
    final String? id = _draggingId;
    final Offset? last = _lastLogical;
    if (id == null || last == null) return;
    if (!_gestureCommitted) {
      widget.controller.beginGesture();
      _gestureCommitted = true;
    }
    final int index =
        widget.controller.currentState?.elements.indexWhere(
          (JournalElement e) => e.id == id,
        ) ??
        -1;
    if (index < 0) return;
    final JournalElement current =
        widget.controller.currentState!.elements[index];
    final double dx = point.dx - last.dx;
    final double dy = point.dy - last.dy;
    widget.controller.moveElement(id, current.x + dx, current.y + dy);
    _lastLogical = point;
  }

  void _onPointerUp(PointerUpEvent event) => _finishPointer();

  void _onPointerCancel(PointerCancelEvent event) => _finishPointer();

  void _finishPointer() {
    final JournalBrushStroke? stroke = _activeStroke;
    if (stroke != null && stroke.points.isNotEmpty) {
      widget.controller.addStroke(stroke);
    }
    _activeStroke = null;
    if (_gestureCommitted) widget.controller.endGesture();
    _draggingId = null;
    _lastLogical = null;
    _gestureCommitted = false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double scale = _scaleFor(constraints);
        final List<JournalBrushStroke> strokes = <JournalBrushStroke>[
          ...widget.state.strokes,
          ?_activeStroke,
        ];
        return Center(
          child: SizedBox(
            width: kJournalCanvasWidth * scale,
            height: kJournalCanvasHeight * scale,
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              gestures: <Type, GestureRecognizerFactory>{
                // 画布编辑区必须立即赢得手势竞技场，否则横向拖动会被外层
                // PageView/滚动抢走，出现“拖不动元素却翻页”。
                EagerGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      EagerGestureRecognizer
                    >(
                      EagerGestureRecognizer.new,
                      (EagerGestureRecognizer recognizer) {},
                    ),
              },
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _onPointerDown,
                onPointerMove: _onPointerMove,
                onPointerUp: _onPointerUp,
                onPointerCancel: _onPointerCancel,
                child: FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    key: _canvasKey,
                    width: kJournalCanvasWidth,
                    height: kJournalCanvasHeight,
                    child: JournalCanvas(
                      trip: widget.state.trip,
                      paperStyle: widget.state.paperStyle,
                      fontStyle: widget.state.fontStyle,
                      elements: widget.state.elements,
                      strokes: strokes,
                      selectedId: widget.state.selectedId,
                      elementKeys: <String, GlobalKey>{
                        for (final JournalElement element
                            in widget.state.elements)
                          element.id: _keyForElement(element.id),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
