import 'package:flutter/widgets.dart';

/// 临时镜头调试面板：拖动 zoom / tilt 实时预览专注页相机，确认后删除。
///
/// 仅开发调试使用，不面向终端用户，文案统一 `i18n-ignore`，不进 ARB。
class DebugCameraPanel extends StatelessWidget {
  const DebugCameraPanel({
    super.key,
    required this.zoom,
    required this.tilt,
    required this.minZoom,
    required this.maxZoom,
    required this.onZoomChanged,
    required this.onTiltChanged,
    required this.onReset,
  });

  final double zoom;
  final double tilt;
  final double minZoom;
  final double maxZoom;
  final ValueChanged<double> onZoomChanged;
  final ValueChanged<double> onTiltChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 216,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xE6171B22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33FFFFFF)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                // i18n-ignore: 仅开发调试面板
                '镜头调试 · 临时',
                style: TextStyle(
                  color: Color(0xFFF2F4F7),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              GestureDetector(
                onTap: onReset,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    // i18n-ignore: 仅开发调试面板
                    '复位',
                    style: TextStyle(color: Color(0xFF9AA4B2), fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _SliderRow(
            // i18n-ignore: 仅开发调试面板
            label: '缩放 zoom',
            readout: zoom.toStringAsFixed(2),
            value: zoom,
            min: minZoom,
            max: maxZoom,
            onChanged: onZoomChanged,
          ),
          const SizedBox(height: 8),
          _SliderRow(
            // i18n-ignore: 仅开发调试面板
            label: '俯仰 tilt',
            readout: '${tilt.toStringAsFixed(0)}°',
            value: tilt,
            min: 0,
            max: 65,
            onChanged: onTiltChanged,
          ),
          const SizedBox(height: 8),
          const Text(
            // i18n-ignore: 仅开发调试面板
            '满意后把这两个数值回填到\nFocusCamera.zoomForRoute / tilt',
            style: TextStyle(
              color: Color(0xFF7F8896),
              fontSize: 10,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.readout,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String readout;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(color: Color(0xFFC9D0DA), fontSize: 11),
            ),
            Text(
              readout,
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        _MiniSlider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}

class _MiniSlider extends StatelessWidget {
  const _MiniSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double span = (max - min) == 0 ? 1 : (max - min);
        final double t = ((value - min) / span).clamp(0.0, 1.0);

        void update(double dx) {
          final double next = (dx / width).clamp(0.0, 1.0);
          onChanged(min + next * span);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails d) => update(d.localPosition.dx),
          onHorizontalDragStart: (DragStartDetails d) =>
              update(d.localPosition.dx),
          onHorizontalDragUpdate: (DragUpdateDetails d) =>
              update(d.localPosition.dx),
          child: SizedBox(
            height: 24,
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: 10,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 10,
                  width: width * t,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F4F7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  left: (width * t - 7).clamp(0.0, width - 14),
                  top: 4,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFFFFF),
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: Color(0x66000000), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
