import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// 预烘焙成就贴纸的轻量 Holo 效果。
///
/// 不做运行时抠图；光泽只覆盖贴纸方形绘制区，避免额外引入图片 mask。
/// 减少动态效果时仅保留静态贴纸与很弱的光泽，不启动循环动画。
class HoloStickerCard extends StatefulWidget {
  const HoloStickerCard({
    super.key,
    required this.assetPath,
    required this.claimed,
    required this.claimable,
    this.size = 58,
    this.semanticLabel,
  });

  final String assetPath;
  final bool claimed;
  final bool claimable;
  final double size;
  final String? semanticLabel;

  @override
  State<HoloStickerCard> createState() => _HoloStickerCardState();
}

class _HoloStickerCardState extends State<HoloStickerCard>
    with SingleTickerProviderStateMixin {
  Offset _pointer = Offset.zero;
  bool _active = false;
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant HoloStickerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
  }

  void _syncMotion() {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion || !widget.claimable) {
      _breath.stop();
      _breath.value = 0;
      if (reduceMotion && _active) {
        _pointer = Offset.zero;
        _active = false;
      }
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  void _updatePointer(Offset local, Size size) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    setState(() {
      _pointer = Offset(
        (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
      _active = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final double tiltX = _active && !reduceMotion ? -_pointer.dy * 0.18 : 0;
    final double tiltY = _active && !reduceMotion ? _pointer.dx * 0.18 : 0;
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final Size size = constraints.biggest;
            return MouseRegion(
              onHover: (event) => _updatePointer(event.localPosition, size),
              onExit: (_) => setState(() {
                _pointer = Offset.zero;
                _active = false;
              }),
              child: Listener(
                onPointerDown: (event) =>
                    _updatePointer(event.localPosition, size),
                onPointerMove: (event) =>
                    _updatePointer(event.localPosition, size),
                onPointerUp: (_) => setState(() {
                  _pointer = Offset.zero;
                  _active = false;
                }),
                child: AnimatedBuilder(
                  animation: _breath,
                  builder: (context, child) {
                    final double breath = widget.claimable && !reduceMotion
                        ? math.sin(_breath.value * math.pi) * 0.018
                        : 0;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0012)
                        ..rotateX(tiltX)
                        ..rotateY(tiltY)
                        ..scaleByDouble(1 + breath, 1 + breath, 1, 1),
                      child: child,
                    );
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Image.asset(
                        widget.assetPath,
                        fit: BoxFit.contain,
                        color: widget.claimed ? null : const Color(0xFF8A8A84),
                        colorBlendMode: widget.claimed
                            ? null
                            : BlendMode.saturation,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Color(0xFFE7E5DF)),
                      ),
                      if (widget.claimed || widget.claimable)
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(
                                  -0.8 + _pointer.dx * 0.7,
                                  -0.9,
                                ),
                                end: Alignment(0.8 + _pointer.dx * 0.4, 0.9),
                                colors: <Color>[
                                  const Color(0x00FFF0B0).withValues(
                                    alpha: widget.claimable ? 0.18 : 0.08,
                                  ),
                                  const Color(
                                    0x66B8F0E0,
                                  ).withValues(alpha: _active ? 0.24 : 0.08),
                                  const Color(0x55FFD0E0).withValues(
                                    alpha: widget.claimable ? 0.16 : 0.06,
                                  ),
                                  const Color(
                                    0x00BEDAFF,
                                  ).withValues(alpha: 0.02),
                                ],
                              ),
                              backgroundBlendMode: BlendMode.softLight,
                            ),
                          ),
                        ),
                      if (widget.claimable && !reduceMotion)
                        const Positioned(
                          top: 3,
                          right: 4,
                          child: _Sparkle(size: 9),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _SparklePainter());
  }
}

class _SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = const Color(0xFFFFF7D6)
      ..style = PaintingStyle.fill;
    final Path path = Path()
      ..moveTo(size.width / 2, 0)
      ..quadraticBezierTo(
        size.width / 2,
        size.height / 2,
        size.width,
        size.height / 2,
      )
      ..quadraticBezierTo(
        size.width / 2,
        size.height / 2,
        size.width / 2,
        size.height,
      )
      ..quadraticBezierTo(size.width / 2, size.height / 2, 0, size.height / 2)
      ..quadraticBezierTo(size.width / 2, size.height / 2, size.width / 2, 0);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
