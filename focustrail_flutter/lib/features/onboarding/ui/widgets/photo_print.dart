import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

/// 一张会「显影」的照片。
///
/// [develop] 为空时直接显示终态；有动画时按进度从模糊 9px + 轻微放大的
/// 状态过渡到清晰。动画结束（t ≥ 0.999）会完全移除滤镜，避免常驻
/// `ImageFiltered` 带来的额外合成开销。
class PhotoPrint extends StatelessWidget {
  const PhotoPrint({
    super.key,
    required this.asset,
    required this.width,
    required this.height,
    this.develop,
    this.semanticLabel,
  });

  final String asset;
  final double width;
  final double height;
  final Animation<double>? develop;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget image = Image.asset(
      asset,
      width: width,
      height: height,
      fit: BoxFit.cover,
      cacheWidth: (width * 2.4).round(),
      semanticLabel: semanticLabel,
    );
    final Animation<double>? animation = develop;
    if (animation == null) {
      return SizedBox(width: width, height: height, child: image);
    }
    return ClipRect(
      child: SizedBox(
        width: width,
        height: height,
        child: AnimatedBuilder(
          animation: animation,
          child: image,
          builder: (BuildContext context, Widget? child) {
            final double t = animation.value.clamp(0.0, 1.0).toDouble();
            if (t >= 0.999) {
              return child!;
            }
            final double blur = (1 - t) * 9;
            return Opacity(
              opacity: t,
              child: Transform.scale(
                scale: 1 + 0.03 * (1 - t),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: blur,
                    sigmaY: blur,
                    tileMode: TileMode.decal,
                  ),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
