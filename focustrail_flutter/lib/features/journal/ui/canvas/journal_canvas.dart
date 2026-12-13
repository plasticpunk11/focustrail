import 'package:flutter/widgets.dart';

import '../../../../domain/models/journal_models.dart';
import 'journal_element_views.dart';
import 'paper_painter.dart';

/// 只读/编辑共用的逻辑画布。
///
/// 固定 420×700 逻辑尺寸；外层用 FittedBox 或 Transform.scale 缩放，
/// 所有元素坐标、画笔坐标和命中换算都保持同一坐标系。
class JournalCanvas extends StatelessWidget {
  const JournalCanvas({
    super.key,
    required this.trip,
    required this.paperStyle,
    required this.fontStyle,
    required this.elements,
    required this.strokes,
    this.selectedId,
    this.showSelection = true,
    this.elementKeys,
  });

  final TripData trip;
  final JournalPaperStyle paperStyle;
  final JournalFontStyle fontStyle;
  final List<JournalElement> elements;
  final List<JournalBrushStroke> strokes;
  final String? selectedId;
  final bool showSelection;

  /// 编辑舞台提供的元素外层 key，用于读取真实渲染尺寸做旋转命中。
  final Map<String, GlobalKey>? elementKeys;

  @override
  Widget build(BuildContext context) {
    final List<JournalElement> ordered = <JournalElement>[...elements]
      ..sort((JournalElement a, JournalElement b) {
        final int byZ = a.zIndex.compareTo(b.zIndex);
        return byZ != 0 ? byZ : a.id.compareTo(b.id);
      });

    return JournalCanvasScope(
      paperStyle: paperStyle,
      fontStyle: fontStyle,
      trip: trip,
      child: DefaultTextStyle(
        style: const TextStyle(
          fontFamilyFallback: <String>['NotoSansSC', 'NotoSerifSC'],
        ),
        child: SizedBox(
          width: kJournalCanvasWidth,
          height: kJournalCanvasHeight,
          child: ClipRect(
            child: CustomPaint(
              painter: JournalPaperPainter(style: paperStyle),
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  for (final JournalElement element in ordered)
                    Positioned(
                      left: element.x,
                      top: element.y,
                      width: element.width,
                      child: Transform.rotate(
                        angle: element.rotation * 3.141592653589793 / 180,
                        child: _SelectableElementVisual(
                          key: elementKeys?[element.id],
                          selected: showSelection && element.id == selectedId,
                          child: JournalElementView(
                            key: ValueKey<String>(
                              'journal-element-${element.id}',
                            ),
                            element: element,
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: JournalStrokesPainter(strokes: strokes),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectableElementVisual extends StatelessWidget {
  const _SelectableElementVisual({
    super.key,
    required this.selected,
    required this.child,
  });

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: selected
            ? Border.all(color: const Color(0xFF1F2924), width: 1.2)
            : null,
      ),
      child: child,
    );
  }
}
